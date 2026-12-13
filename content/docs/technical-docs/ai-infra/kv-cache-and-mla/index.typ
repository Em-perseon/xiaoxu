#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "KV Cache 与 MLA：注意力显存压缩演进",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[3. KV Cache 与 MLA：注意力显存压缩演进]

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

== 从多头注意力（MHA）到 KV Cache

在标准的多头自注意力（Multi-Head Attention, MHA）中，每个输入 Token 向量 $x$ 分别乘上权重矩阵 $W^Q, W^K, W^V$，映射出多组不同子空间的 $Q, K, V$（多个 Head）；随后每个 Head 内计算当前 Token 的 $Q$ 与所有历史及当前 Token 的 $K$ 的注意力权重，再对 $V$ 加权求和，最后拼接输出。

#doc-figure(
  "mha-computation.png",
  [多头注意力（MHA）计算示意：每个 Token 经由 $W^Q, W^K, W^V$ 映射出多个注意力头各自独立的 $Q, K, V$ 向量，再在各头内计算注意力得分并汇总输出。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

到了自回归推理（Decoding）阶段，模型是一个 Token 一个 Token 往外吐字的。生成第 $t$ 个 Token（例如“天 → 生 → 我”中的“我”）时，它只需要拿自己的 $Q_t$ 去和前面所有 Token 的 $K_(1:t)$ 和 $V_(1:t)$ 做注意力计算。前面那些 Token 的 $K$ 和 $V$ 早就已经算过一遍且永远不会再变——如果每生成一个新词都把历史 Token 重新投影一遍，计算量会浪费到无法接受。

于是所有现代 LLM 推理都开启了 *KV Cache*：把历史 Token 算好的 $K$ 和 $V$ 缓存在显存里，生成新 Token 时只需算当前这一个 Token 的 $Q, K, V$，再把新 $K, V$ 追加进缓存即可。

#doc-figure(
  "kv-cache-reuse.png",
  [KV Cache 的“空间换时间”机制：历史 Token（“天”“生”）的 $K, V$ 直接从显存缓存中读取，新到来的 Token（“我”）只需计算自身的 $Q, K, V$ 并与缓存拼接完成注意力计算。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

但 KV Cache 本质上是*典型的空间换时间*：每层、每个注意力头、每个 Token 都要存一份 $K$ 和 $V$。当并发请求数（Batch Size）和上下文长度拉大时，KV Cache 甚至会比模型权重本身更占显存，直接把推理吞吐卡死。

== 第一步压缩：从 MHA 到 MQA 与 GQA

既然 MHA 里每个头都存一对独立的 $K, V$ 太奢侈，最自然的想法就是*让多个 Query 头共享更少的 KV 头*：

=== MQA（Multi-Query Attention）

所有 Query 头依然各自独立，但整层*只保留 1 组共享的 $K$ 和 $V$*。这样 KV Cache 显存瞬间缩小为原来的 $1 / n_h$（$n_h$ 为头数），省显存效果拉满，但表达能力受限太狠，训练效果和收敛质量容易下降。

#doc-figure(
  "mqa-sharing.png",
  [MQA（Multi-Query Attention）示意：多个头仍保有各自不同的 $Q$ 投影，但 $W^K, W^V$ 极度瘦身，所有头共享同一对 $K, V$ 向量（虚线框表示复用/广播）。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

=== GQA（Grouped-Query Attention）

为了在“效果”和“显存”之间取折中，Llama 2/3、Qwen 等主流模型普遍采用了 *GQA*：把所有 Query 头分成 $G$ 组，*每组共享 1 对 $K, V$*。当 $G = 1$ 时退化为 MQA，当 $G = n_h$ 时就是标准 MHA。

#doc-figure(
  "gqa-grouping.png",
  [GQA（Grouped-Query Attention）结构：将 Query 头划分为若干组，组内共享同一对 Key/Value，在 KV Cache 压缩比与模型表达能力之间取得稳健平衡。出处：GQA 原论文及 RethinkFun 讲解。],
  cls: "doc-figure-compact",
)

== 终极压缩：DeepSeek MLA（Multi-Head Latent Attention）

GQA 虽然实用，但本质上是在“砍掉不同头的 KV 多样性”来换显存。DeepSeek-V2 提出了一个更惊艳的思路——*MLA（多头潜在注意力）*：*能不能既保留多头各自丰富的 KV 表达能力，又把 KV Cache 压得比 GQA 还小？*

=== 核心思想一：低秩联合压缩（Low-Rank Key-Value Joint Compression）

MLA 不再直接把每个 Token 投影成庞大的多头 $K$ 和 $V$ 去缓存，而是先用一个下投影矩阵 $W^"DKV"$，把输入隐藏状态 $h_t$ 压缩成一个*极短的低维潜向量（Latent Vector）*：

$ c_t^"KV" = h_t W^"DKV" $

显存里*只缓存这个紧凑的 $c_t^"KV"$*！等需要用到多头 $K$ 和 $V$ 时，再分别用两个上投影矩阵 $W^"UK"$ 和 $W^"UV"$ 把它升维还原成所有头的 $K$ 和 $V$：

$ K_t = c_t^"KV" W^"UK", quad V_t = c_t^"KV" W^"UV" $

#doc-figure(
  "mla-low-rank-kv.png",
  [MLA 的低秩联合压缩：输入向量先经 $W^"DKV"$ 压成极短的潜向量 $c^"KV"$ 存入 Cache，使用时再经 $W^"UK"$ 和 $W^"UV"$ 还原为各头的 $K, V$，从而在极小缓存下保留多头多样性。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

=== 核心思想二：矩阵吸收（Matrix Absorption）——推理时根本不用解压！

看到这里你可能会立刻产生一个疑问：“推理时每次都要把历史缓存的 $c^"KV"$ 乘上 $W^"UK"$ 和 $W^"UV"$ 解压回完整的 $K, V$，那岂不是既多花了计算、又把显存占用涨回去了？”

*妙就妙在：线性代数结合律让这件事完全不会发生！*

写出注意力打分中 $Q$ 与历史 $K$ 的内积：

$ Q K^T = (X W^Q) (C^"KV" W^"UK")^T = X underbrace((W^Q (W^"UK")^T), W^"QUK") (C^"KV")^T $

因为 $W^Q$ 和 $W^"UK"$ 都是推理阶段固定不变的权重矩阵，*完全可以提前相乘合并为一个吸收矩阵 $W^"QUK" = W^Q (W^"UK")^T$*！这样一来，推理时直接用变换后的 Query 去和缓存里的低维潜向量 $C^"KV"$ 点积即可，*全程不需要把 $K$ 解压出来*！（同理，$V$ 的上投影矩阵 $W^"UV"$ 也可以吸收到输出投影矩阵 $W^O$ 中。）

#doc-figure(
  "mla-matrix-absorption.png",
  [带缓存推理时的矩阵吸收对比：上方为传统 KV Cache 直接取 $K, V$；下方为 MLA，借助矩阵乘法结合律将 $W^Q$ 与 $(W^"UK")^T$ 合并为 $W^"QUK"$，直接拿压缩态 $C^"KV"$ 算注意力，免去解压显存开销。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

顺便一提，训练时为了减少激活值显存占用，MLA 还会对称地对 Query 做同样的低秩压缩（$h_t -> W^"DQ" -> c_t^Q -> W^"UQ" -> Q$）：

#doc-figure(
  "mla-q-compression.png",
  [MLA 同时对 Query 引入低秩压缩通路（$W^"DQ" -> W^"UQ"$），进一步降低训练过程中的激活显存占用，同时 KV 侧依然只需缓存紧凑的 $c^"KV"$。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

=== 核心思想三：解耦 RoPE（Decoupled Rotary Position Embedding）

矩阵吸收看似完美，却在遇到大模型标配的 *旋转位置编码（RoPE）* 时撞上了墙。为什么？

加上 RoPE 后，第 $i$ 个 Token 的 $q_i$ 要乘旋转矩阵 $R_i$，第 $j$ 个 Token 的 $k_j$ 要乘旋转矩阵 $R_j$。展开注意力内积：

$ (q_i R_i) (k_j R_j)^T = h_i W^Q R_i R_j^T (W^"UK")^T (c_j^"KV")^T $

你会发现中间硬生生插进了一个与位置 $(i, j)$ 强相关的旋转项 $R_i R_j^T$！它卡在了 $W^Q$ 和 $(W^"UK")^T$ 之间，导致两个权重矩阵*再也无法提前合并吸收*。

DeepSeek 给出的解法堪称神来之笔——*解耦 RoPE（把“语义内容”和“位置信息”拆成两路拼接）*：

1. *语义通路（不加 RoPE）：* 继续走上面的低秩潜向量 $c^"KV"$，因为不含位置矩阵，所以 $W^Q$ 和 $(W^"UK")^T$ 依然可以完美做矩阵吸收；
2. *位置通路（单独加 RoPE）：* 额外用一个小矩阵 $W^"QR"$ 为每个头的 $q$ 生成一小段专带位置信息的向量 $q_i^R$ 并施加 RoPE；而在 $k$ 侧，用小矩阵 $W^"KR"$ 生成一段*所有头共享的*极短位置向量 $k_j^R$，施加 RoPE 后单独存入 Cache（推理时广播给所有头）；
3. *最终内积相加：* 两个向量的拼接内积，恰好等于各自内积之和——语义部分的吸收内积 $h_i W^"QUK" (c_j^"KV")^T$ 加上位置部分的内积 $q_i^R (k_j^R)^T$。

#doc-figure(
  "mla-decoupled-rope.png",
  [MLA 的解耦 RoPE 完整架构：主干语义部分不含 RoPE 因而保留矩阵吸收能力；位置信息单独经 $W^"QR"$ 和多头共享的 $W^"KR"$ 注入并拼接在各头尾部，最终缓存仅需存极小的 $c^"KV"$ 与共享的 $k^R$。出处：B 站 UP 主 RethinkFun《DeepSeek MLA》讲解。],
  cls: "doc-figure-wide",
)

#note-box("注意力 KV Cache 压缩演进对照")[
  #table(
    columns: (0.85fr, 1.45fr, 1.35fr, 1.35fr),
    align: (left, left, left, left),
    inset: 7pt,
    stroke: 0.6pt + luma(75%),
    table.header(
      [*机制*],
      [*Cache 中存什么*],
      [*显存节省程度*],
      [*核心取舍*],
    ),
    [*MHA*], [每个头各自的 $K, V$], [基准（1x）], [表达力最强，但长文本下 KV Cache 极易爆显存],
    [*MQA*], [全层共享的 1 组 $K, V$], [极大（$1 / n_h$）], [最省显存，但所有头强行共用 KV 易掉点],
    [*GQA*], [分 $G$ 组共享的 $G$ 组 $K, V$], [高（$G / n_h$）], [结构简单、工程成熟，当前开源模型最常用],
    [*MLA*], [低秩潜向量 $c^"KV"$ + 共享 $k^R$], [极高（甚至低于 GQA）], [靠矩阵吸收与解耦 RoPE 兼得强表达力与极低缓存],
  )
]

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../flash-attention/"))[#html.elem("span")[← 上一章：2. FlashAttention：IO 感知的精确注意力] #html.elem("b")[上一章]]
      #html.elem("a", attrs: (href: "../moe/"))[#html.elem("span")[下一章：4. MoE 与 DeepSeekMoE：稀疏激活架构] #html.elem("b")[继续阅读　→]]
    ]
  }
}
