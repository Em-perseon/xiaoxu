#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "FlashAttention：IO 感知的精确注意力",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[2. FlashAttention：IO 感知的精确注意力]

#outline(title: [目录], depth: 3)

#let note-box(title, body) = context {
  if target() == "html" {
    html.elem("div", attrs: (class: "router-policy-box"))[
      *#title*
      #body
    ]
  } else {
    rect(
      width: 100%,
      fill: luma(96%),
      stroke: 0.6pt + luma(70%),
      radius: 3pt,
      inset: 10pt,
    )[
      *#title*
      #body
    ]
  }
}

#let doc-figure(path, caption, cls: "doc-figure") = context {
  if target() == "html" {
    html.elem("figure", attrs: (class: cls))[
      #image(path, width: 100%)
      #html.elem("figcaption")[#caption]
    ]
  } else {
    figure(
      image(path, width: 92%),
      caption: caption,
    )
  }
}

== 标准 Attention 到底慢在哪里？

在 FlashAttention 之前，绝大多数加速 Attention 的研究都在想办法做*近似*（稀疏注意力、线性注意力、低秩投影），试图减少浮点计算量（FLOPs）。但 FlashAttention 的作者 Tri Dao 等人一针见血地指出：*标准 Attention 的真正瓶颈根本不是算力（FLOPs），而是 GPU 显存读写（Memory IO）！*

先看标准 Attention 在 GPU 上是如何一步步执行的。设输入序列长度为 $N$、单头维度为 $d$，矩阵 $Q, K, V in RR^(N times d)$ 存放在 GPU 显存（HBM）中：

1. 从 HBM 加载 $Q, K$ 到片上高速缓存 SRAM，计算 $S = Q K^T in RR^(N times N)$；
2. *把庞大的 $N times N$ 矩阵 $S$ 写回 HBM*；
3. 再从 HBM 读回 $S$ 到 SRAM，执行 Mask 与 Softmax 得到 $P = "softmax"(S) in RR^(N times N)$；
4. *把 $P$ 再次写回 HBM*（如果还有 Dropout，还要再读写一轮）；
5. 从 HBM 加载 $P$ 和 $V$ 到 SRAM，计算输出 $O = P V in RR^(N times d)$；
6. 把最终结果 $O$ 写回 HBM。

#doc-figure(
  "standard-attention-hbm.png",
  [标准 Attention 的十步执行过程：中间矩阵 $S$ 与 $P$ 尺寸均为 $N times N$，在 HBM 与 SRAM 之间来回搬运。以 Llama 3-8B（$N = 8192, d = 128$）为例，$N^2$ 的体量远超 $N d$，迅速拖垮显存容量与带宽。出处：B 站 UP 主 RethinkFun《FlashAttention》讲解。],
  cls: "doc-figure-wide",
)

随着上下文长度 $N$ 增长，$S$ 和 $P$ 的大小按 $O(N^2)$ 暴涨。GPU 的算力单元其实非常快，大量时间都白白花在了“把 $N times N$ 矩阵搬出 SRAM、写进 HBM、再从 HBM 搬回 SRAM”上。

== Compute-Bound vs Memory-Bound 与 GPU 存储层级

要理解 FlashAttention，必须先看清 GPU 的物理存储金字塔：

#doc-figure(
  "gpu-memory-hierarchy.png",
  [GPU 存储层级金字塔（以 A100 为例）：片上 SRAM 带宽高达 19 TB/s，但容量只有约 20 MB；GPU 显存 HBM 容量达 40 GB，但带宽骤降至 1.5 TB/s（差一个数量级）；CPU 主存 DRAM 则更慢。出处：FlashAttention 原论文及 RethinkFun 讲解。],
)

GPU 上的算子通常按瓶颈分为两类：

- *Compute-Bound（计算受限）：* 计算密度极高、数据搬运占比小，算力单元接近满载，典型代表是大矩阵乘法（GEMM）和多通道卷积。
- *Memory-Bound（访存受限）：* 计算本身极其简单，但需要不断读写 HBM，算力单元大部分时间在空等数据加载，典型代表是按元素操作（ReLU、Dropout、Mask）和规约操作（Sum、Softmax）。

对 GPT-2 中 PyTorch 原生 Attention 的耗时剖析证明了这一点：真正做矩阵乘法（Matmul）的时间只占很小一截，绝大部分时间都耗在了 *Mask、Softmax、Dropout* 这些 Memory-Bound 算子的 HBM 读写上！

#doc-figure(
  "compute-vs-memory-bound.png",
  [Compute-Bound 与 Memory-Bound 对比及 GPT-2 注意力耗时剖析：PyTorch 原生实现大部分时间耗在 Dropout / Softmax / Mask 的显存读写上；FlashAttention 通过融合核函数（Fused Kernel）将整段 Attention 耗时压到接近纯矩阵乘法的水平。出处：FlashAttention 原论文及 RethinkFun 讲解。],
  cls: "doc-figure-wide",
)

对于 Memory-Bound 算子，经典的系统优化手段是*算子融合（Kernel Fusion）*：把多步操作合并进同一个 CUDA Kernel，数据留在高速 SRAM 里一气呵成算完，不再把中间结果写回 HBM。但直接把整个 Attention 融进 SRAM 面临两大拦路虎：

1. *SRAM 容量太小（仅 20 MB）：* 根本装不下整个 $N times N$ 的注意力矩阵 $S$ 和 $P$；
2. *Softmax 需要看完整一行：* 分母 $sum_(j=1)^N e^(S_(i j))$ 似乎要求必须先算完一整行 $S$ 才能归一化，怎么分块？

FlashAttention 正是用 *Tiling（分块）+ Online Softmax（在线分块 Softmax）+ 反向重计算（Recomputation）* 这三板斧，同时解开了这两个死结。

== 核心机制一：Tiling（分块加载到 SRAM）

既然 SRAM 装不下完整的 $Q, K, V$ 和 $N times N$ 矩阵，那就把它们切成能塞进 SRAM 的小块（Tile）：

- 外层循环遍历 $K, V$ 的分块（每次只把一小段 $K_j, V_j$ 从 HBM 加载到 SRAM）；
- 内层循环遍历 $Q$ 的分块（每次加载一小段 $Q_i$ 和对应的局部输出 $O_i$ 到 SRAM）；
- 在 SRAM 内部直接算出局部注意力分数 $S_(i j) = Q_i K_j^T$、局部权重和局部输出，并立刻把这部分贡献累加修正回 $O_i$，*全程根本不在 HBM 中实例化完整的 $N times N$ 矩阵 $S$ 和 $P$*！

#doc-figure(
  "tiling-pass1.png",
  [FlashAttention 分块计算第 1 轮：先将前一半 $K^T$ 和 $V$ 块加载入 SRAM，再分块载入 $Q$，在片上 SRAM 内连续完成 $Q K^T$ 与乘 $V$，写出当前局部结果 $O'$ 到 $O$ 中（此时尚未计入后半段 $K, V$ 的权重）。出处：B 站 UP 主 RethinkFun《FlashAttention》讲解。],
  cls: "doc-figure-wide",
)

#doc-figure(
  "tiling-pass2.png",
  [FlashAttention 分块计算第 2 轮：换入后一半 $K^T$ 和 $V$ 块，再次遍历 $Q$ 分块计算新的局部结果，并通过 Online Softmax 的缩放因子把第 1 轮与第 2 轮的结果精确融合，得到与全局标准 Attention 数学上完全一致的输出 $O$。出处：B 站 UP 主 RethinkFun《FlashAttention》讲解。],
  cls: "doc-figure-wide",
)

== 核心机制二：Safe Softmax 与 Online Softmax

分块计算最关键的数学难题在于 *Softmax*。先回顾标准 Softmax 为什么必须做“安全化（Safe Softmax）”：在 FP16 精度下，浮点数最大只能表示到 $65536$，而 $e^(12) approx 162754$ 就已经直接上溢成 `NaN`。因此实际实现都会先减去该行最大值 $m(x) = max_i x_i$：

$ "softmax"(x)_i = frac(e^(x_i - m(x)), sum_(j=1)^N e^(x_j - m(x))) $

现在假设一整行向量 $x = [x^((1)), x^((2))]$ 被切成了前后两块。我们在算第 1 块 $x^((1))$ 时，还根本不知道第 2 块 $x^((2))$ 里藏着更大的数！于是我们在每块里维护三个极小的统计量：

- 块内最大值：$m(x^((k))) = max(x^((k)))$；
- 块内未归一化指数向量：$p(x^((k))) = e^(x^((k)) - m(x^((k))))$；
- 块内指数和（局部归一化分母）：$l(x^((k))) = sum_i p(x^((k)))_i$。

当第 2 块算完、需要合并两块时，新的全局最大值是：

$ m(x) = max(m(x^((1))), m(x^((2)))) $

如何把之前用旧最大值 $m(x^((1)))$ 算出的结果，无损修正成以全局新最大值 $m(x)$ 为基准的结果？只需乘上一个修正系数 $e^(m(x^((1))) - m(x))$ 即可：

$ p(x) = [ e^(m(x^((1))) - m(x)) dot p(x^((1))), quad e^(m(x^((2))) - m(x)) dot p(x^((2))) ] $

$ l(x) = e^(m(x^((1))) - m(x)) dot l(x^((1))) + e^(m(x^((2))) - m(x)) dot l(x^((2))) $

$ "softmax"(x) = frac(p(x), l(x)) $

直观理解：如果第 1 块原本以为最大值是 $m_1$，遇到第 2 块后发现真正的全局最大值是更大的 $m_"new"$，那么第 1 块的所有指数项都比正确值多放大了 $e^(m_"new" - m_1)$ 倍——只需整体乘上 $e^(m_1 - m_"new")$ 把它缩回来，就能把之前“暂时不算准确”的局部输出 $O^((1))$ 瞬间校准为*数学上 100% 精确*的全局结果！

这也是为什么论文标题强调 *Exact Attention*：FlashAttention 没有任何数值近似，输出与标准 Attention 完全等价。

== 核心机制三：反向传播重计算（Recomputation）

做完算子融合后，前向传播已经不需要在 HBM 中保存 $N times N$ 的 $S$ 和 $P$ 矩阵了。但训练时还有个问题：*反向传播计算梯度本来需要用到前向的注意力权重矩阵 $P$，如果不存下来怎么办？*

FlashAttention 给出了一种看似反直觉却极其划算的权衡——*用便宜的片上计算，换昂贵的 HBM 显存与 IO*：

- 前向传播结束时，*绝不保存 $N times N$ 的 $S$ 和 $P$*，只把极小的逐行统计量 $m$ 和 $l$（每个序列长度 $N$ 仅需 $O(N)$ 空间）存入 HBM；
- 反向传播时，按同样的方式把 $Q, K, V$ 分块载入高速 SRAM，利用保存下来的 $m, l$ 在片上*瞬间重算*出当前块的 $S_(i j)$ 和 $P_(i j)$ 并立刻算出梯度。

虽然总 FLOPs 比标准实现略微增加了一点，但省掉了反复读写 $O(N^2)$ 大矩阵的 HBM IO 开销，*不仅显存占用从 $O(N^2)$ 降为线性 $O(N)$（节省 10–20 倍），端到端运行速度反而快了 2–4 倍！*

#doc-figure(
  "flash-attention-benchmark.png",
  [FlashAttention 在 A100 上的实测效果：随着序列长度增加，端到端加速比达到 2–4 倍，显存占用降低 10–20 倍（序列越长、省下的 $O(N^2)$ 读写越多，收益越夸张）。出处：FlashAttention 原论文及 RethinkFun 讲解。],
  cls: "doc-figure-wide",
)

#note-box("一句话记住 FlashAttention")[
  它没有减少 Attention 的数学计算量，而是看穿了 GPU 上 *SRAM 极快但很小、HBM 很大但很慢* 的硬件真相：通过 *Tiling 分块* 让中间矩阵永不离开 SRAM，通过 *Online Softmax* 实现逐块精确归一化，通过 *反向重计算* 彻底告别 $O(N^2)$ 显存墙。
]

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../distributed-training/"))[#html.elem("span")[← 上一章：1. 分布式训练：DP、DDP 与 ZeRO] #html.elem("b")[上一章]]
      #html.elem("a", attrs: (href: "../kv-cache-and-mla/"))[#html.elem("span")[下一章：3. KV Cache 与 MLA：注意力显存压缩演进] #html.elem("b")[继续阅读　→]]
    ]
  }
}
