#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "分布式训练：从 DP、DDP 到 DeepSpeed ZeRO",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[1. 分布式训练：从 DP、DDP 到 DeepSpeed ZeRO]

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

== 为什么需要分布式训练

训练一个大语言模型时，很快就会撞上两个天花板：一是*单卡算力不够*，跑完一个 epoch 要花以月计的时间；二是*单卡显存装不下*，混合精度训练下除了模型权重，还要存梯度和极其庞大的优化器状态。

最直观的横向扩展思路是*数据并行（Data Parallelism）*：把一个大 Batch 切成多份，分给多张 GPU 并行前向与反向计算，再同步梯度更新参数。但“怎么切、怎么同步梯度、显存里的状态要不要每张卡都存一份”，直接决定了集群能不能线性加速、大模型能不能塞进显存——这正是从 *DP → DDP → DeepSpeed ZeRO* 一步步演进的逻辑主线。

== DP（Data Parallel）：最朴素的数据并行

早期 PyTorch 的 `DataParallel`（DP）思路非常直接：

1. 由主进程所在 CPU 把一个 Batch 的数据拆分并分发到各个 GPU 上；
2. 每张 GPU 各自持有完整模型副本，独立完成前向传播并算出本地梯度；
3. 所有 GPU 把算好的梯度汇总到主卡（GPU 0）上求平均，由 GPU 0 完成参数更新；
4. 最后 GPU 0 再把更新后的新参数广播同步回其他所有 GPU。

#doc-figure(
  "dp-bottleneck.png",
  [DP 的通信瓶颈分析：设模型参数量为 $Psi$、GPU 数量为 $N$，主卡 GPU 0 在每一步需要接收 $(N - 1) Psi$ 的梯度并广播 $(N - 1) Psi$ 的参数，通信与计算压力高度集中在单卡上。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
  cls: "doc-figure-wide",
)

这种星型集中架构存在两个致命短板：

- *单进程多线程受限于 GIL：* 整个训练只有一个 Python 进程，靠多线程驱动多张卡，只能吃满一个 CPU 核心，数据加载与调度本身就容易成为瓶颈，且仅支持单机多卡。
- *主卡（GPU 0）成为通信与显存热点：* 其他卡只传出 $Psi$、传入 $Psi$，而 GPU 0 要承担 $(N - 1) Psi$ 的梯度汇聚和 $(N - 1) Psi$ 的参数分发，卡数一多，GPU 0 既慢又容易爆显存。

== DDP（Distributed Data Parallel）：去中心化与 Ring-AllReduce

为了彻底去掉主卡瓶颈，*DDP* 做了两项根本性重构：一是改为*多进程架构*（每张 GPU 绑定一个独立进程，各自拥有独立的 CPU 线程和梯度同步通道，天然支持多机多卡）；二是用去中心化的 *Ring-AllReduce* 取代星型汇聚，让每张卡地位完全平等。

=== Ring-AllReduce 的两阶段接力

把 $N$ 张 GPU 逻辑上连成一个首尾相接的环，把每张卡上长度为 $Psi$ 的梯度向量均匀切成 $N$ 份（下图中以 3 张 GPU、每张卡的梯度切成 $a, b, c$ 三块为例）。整个梯度求和同步拆成两轮接力：

1. *第一阶段：Scatter-Reduce（分散规约）。* 每张卡沿着环向下一张卡发送自己负责的梯度块，同时接收上一张卡发来的块并与本地对应块相加。经过 $N - 1$ 步传递后，*每张 GPU 上都恰好拥有某一块的全局完整梯度和*（例如 GPU 0 拿齐了 $b_0 + b_1 + b_2$，GPU 1 拿齐了 $c_0 + c_1 + c_2$，GPU 2 拿齐了 $a_0 + a_1 + a_2$）。
2. *第二阶段：AllGather（全局收集）。* 接下来继续沿环传递 $N - 1$ 步，但不再做加法，而是直接把各自手里已经算好的“完整梯度块”覆盖同步给邻居。最终，*每一张 GPU 都拿到了全部块的完整梯度和*，并且各自独立做一次完全相同的优化器更新，保证各卡参数始终严格一致。

#doc-figure(
  "ring-scatter-reduce-start.png",
  [Ring-AllReduce 起点（Scatter-Reduce 第 1 步）：三张 GPU 将各自的梯度切分为 $a, b, c$ 三份，同时沿着环向下一张卡发送不同分片，充分利用每张卡的上行与下行带宽。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
)

#doc-figure(
  "ring-scatter-reduce-end.png",
  [Scatter-Reduce 阶段结束：经过 $N - 1$ 步累加后，每张 GPU 各自汇聚出一个分片的全局梯度总和（GPU 0 拥有完整 $b$，GPU 1 拥有完整 $c$，GPU 2 拥有完整 $a$）。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
)

#doc-figure(
  "ring-allgather-end.png",
  [AllGather 阶段结束：再沿环广播 $N - 1$ 步后，每张 GPU 都获得了全部梯度分片的完整总和，随后各卡在本地完成相同的参数更新。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
)

=== 为什么 Ring-AllReduce 与集群规模无关

设模型参数量为 $Psi$，GPU 进程数为 $N$。对单张 GPU 而言，每一步发送和接收的数据量都是 $Psi / N$：

- *Scatter-Reduce 阶段*共 $N - 1$ 步，单卡传入/传出量为 $(N - 1) dot Psi / N approx Psi$；
- *AllGather 阶段*同样共 $N - 1$ 步，单卡传入/传出量也为 $(N - 1) dot Psi / N approx Psi$；
- *单卡总通信量*恒为 $2 (N - 1) / N dot Psi approx 2 Psi$。

这意味着无论集群扩展到 8 卡还是 1024 卡，每张卡的通信开销几乎是一个常数 $2 Psi$，不会像 DP 那样随卡数 $N$ 线性爆炸，而且每张卡在每一步同时发、同时收，把全双工互联带宽吃满。

#doc-figure(
  "ddp-architecture.png",
  [DDP 整体架构：一卡一进程并行读取数据与前向反向计算，所有卡通过 Ring-AllReduce 平等完成梯度同步，彻底消除 DP 的单进程与主卡热点。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
  cls: "doc-figure-wide",
)

=== 梯度分桶与计算通信重叠

DDP 还有一个极其巧妙的工程细节：反向传播是从网络*输出层往输入层*逐层求梯度的。如果傻等整张网络所有层都算完梯度再统一发 Ring-AllReduce，GPU 在通信期间就会完全闲置。

因此 DDP 按反向传播的顺序把相邻层的梯度打包成若干个*桶（Bucket）*：靠后的层一旦算满一个 Bucket，立刻异步触发这个 Bucket 的 Ring-AllReduce，与此同时 GPU 继续往前计算更靠前层的梯度——让*梯度通信隐藏在反向计算的时间里*，大幅压缩端到端单步耗时。

#doc-figure(
  "ddp-bucket-overlap.png",
  [DDP 的反向梯度分桶（Bucketing）与计算通信重叠：沿着反向传播方向（图中从上到下），第 1 号桶一旦算完立刻触发 Ring-AllReduce，同时各卡继续计算后续桶的梯度。出处：B 站 UP 主 RethinkFun 分布式训练系列讲解。],
  cls: "doc-figure-wide",
)

== DeepSpeed ZeRO（Zero Redundancy Optimizer）

DDP 解决了通信和扩展性问题，却没解决*显存冗余*：在 DDP 里，每一张 GPU 都完整存着一份一模一样的模型参数、一份梯度和一份优化器状态。当模型大到单卡根本放不下时，DDP 直接 OOM。

=== 训练显存到底被谁吃掉了？

以工业界最常见的 *FP16/BF16 混合精度 + Adam 优化器* 为例，假设模型参数量为 $Psi$：

- *FP16 模型参数（Parameters）：* $2 Psi$ 字节；
- *FP16 梯度（Gradients）：* $2 Psi$ 字节；
- *FP32 优化器状态（Optimizer States）：* 为防止低精度下更新值下溢，Adam 需要额外维护 FP32 主权重副本（$4 Psi$）、FP32 一阶动量（$4 Psi$）和 FP32 二阶动量（$4 Psi$），合起来占 $12 Psi$ 字节（如果连同 FP32 梯度缓存则更大）。

合在一起，光是静态模型状态就要吃掉 $(2 + 2 + 12) Psi = 16 Psi$ 字节——一个 7.5B 参数的模型，静态状态就高达 *120 GB*，其中 *75% 都被优化器状态占走了*。

#doc-figure(
  "zero-baseline-memory.png",
  [DDP 混合精度训练时的显存布局：三张 GPU 上各自冗余保存着完整的 FP16 参数、FP16 梯度以及占绝对大头的 FP32 优化器状态（深蓝色块）。出处：B 站 UP 主 RethinkFun DeepSpeed ZeRO 讲解。],
  cls: "doc-figure-wide",
)

DeepSpeed 提出的 *ZeRO（零冗余优化器）* 核心洞察极其干脆：既然数据并行集群里有 $N_d$ 张卡，为什么不把这三样冗余状态均匀切分到 $N_d$ 张卡上，每张卡只保管属于自己的 $1 / N_d$，需要用时再按需通信？按照切分彻底程度，ZeRO 分为三个阶段。

=== ZeRO-1（$P_"os"$）：切分优化器状态

ZeRO-1 先动最大头——只把 *FP32 优化器状态* 均匀切成 $N_d$ 份，每张卡只负责更新自己分到的那 $1 / N_d$ 参数。

#doc-figure(
  "zero1-sharding.png",
  [ZeRO-1 显存布局：每张 GPU 仍保留完整的 FP16 参数和梯度，但体积最大的 FP32 优化器状态被均匀切分到 3 张卡上，各卡仅维护 $1 / N_d$。出处：B 站 UP 主 RethinkFun DeepSpeed ZeRO 讲解。],
  cls: "doc-figure-wide",
)

反向传播时，每张卡算出全量梯度后，只需把对应分片的梯度通过 *Reduce-Scatter* 发给保管该分片优化器状态的 GPU（例如 GPU 0 和 GPU 1 把末尾梯度发给 GPU 2，同时各卡继续算前面层的梯度）。各卡用本地的 $1 / N_d$ 优化器状态更新完自己负责的参数分片后，再通过 *AllGather* 把更新后的参数广播给所有卡。

- *通信量：* 梯度收集 $approx Psi$ + 参数广播 $approx Psi$ = $2 Psi$，*与 DDP 完全相同*！
- *显存收益：* 对 7.5B 模型（$N_d = 64$），单卡显存从 *120 GB 骤降至 31.4 GB*（几乎白嫖近 4 倍显存节省）。

=== ZeRO-2（$P_"os+g"$）：再把梯度也切分

既然每张卡最后只会用自己负责的那 $1 / N_d$ 梯度来更新优化器，那其他 $(N_d - 1) / N_d$ 的梯度算出来之后根本没必要长留本地显存！

#doc-figure(
  "zero2-sharding.png",
  [ZeRO-2 显存布局：在切分优化器状态的基础上，将 FP16 梯度也按同样规则切分——非本卡负责的梯度一旦反向算出并规约发送给对应 GPU 后，立刻释放显存。出处：B 站 UP 主 RethinkFun DeepSpeed ZeRO 讲解。],
  cls: "doc-figure-wide",
)

反向传播逐层推进时，梯度照常计算，但只要算出某一段并规约发给负责它的 GPU，本地立刻丢弃释放。

- *通信量：* 依然是梯度规约 $Psi$ + 参数广播 $Psi$ = $2 Psi$，*还是与 DDP 持平*！
- *显存收益：* 7.5B 模型（$N_d = 64$）单卡显存进一步降到 *16.6 GB*。

=== ZeRO-3（$P_"os+g+p"$）：连模型参数本身也切分

ZeRO-3 把去冗余做到极致：连 *FP16 模型参数* 也切成 $N_d$ 份，每张卡平时只存自己的 $1 / N_d$。

#doc-figure(
  "zero3-sharding.png",
  [ZeRO-3 显存布局：优化器状态、梯度与模型参数三者全部按 $1 / N_d$ 切分，每张卡只持有属于自己的一小片，真正做到零冗余。出处：B 站 UP 主 RethinkFun DeepSpeed ZeRO 讲解。],
  cls: "doc-figure-wide",
)

由于单卡不再存完整参数，前向传播算到某一层时，负责该层参数的 GPU 会先通过 *AllGather* 把参数临时广播给所有卡，算完该层后非所属卡立刻释放参数显存；到了反向传播需要该层参数求梯度时，再 AllGather 收集一次并用完即丢。

- *通信量：* 前向参数收集 $Psi$ + 反向参数收集 $Psi$ + 梯度规约 $Psi$ = $3 Psi$，仅为 DDP 通信量的 *1.5 倍*。
- *显存收益：* 静态显存严格按卡数线性缩小至 $(2 + 2 + K) Psi / N_d$——7.5B 模型在 64 卡上每卡仅需 *1.9 GB*，使万亿参数级别模型训练成为可能。

#doc-figure(
  "zero-memory-comparison.png",
  [ZeRO 三个阶段的显存节省对比（以混合精度 Adam、$K = 12$、参数量 $Psi = 7.5"B"$、数据并行度 $N_d = 64$ 为例）：从 Baseline 的 120 GB 一路压缩至 31.4 GB、16.6 GB 与 1.9 GB。出处：ZeRO 论文及 RethinkFun 讲解。],
  cls: "doc-figure-wide",
)

== 总结对比：DP、DDP 与 ZeRO 1 / 2 / 3

#note-box("分布式数据并行方案速查")[
  #table(
    columns: (1.05fr, 1.35fr, 1.15fr, 1.45fr),
    align: (left, left, left, left),
    inset: 7pt,
    stroke: 0.6pt + luma(75%),
    table.header(
      [*方案*],
      [*切分的状态*],
      [*单卡通信量*],
      [*核心特点与适用场景*],
    ),
    [*DP*], [无（全量复制）], [主卡 $2(N-1) Psi$], [单进程多线程、主卡瓶颈严重，已基本淘汰],
    [*DDP*], [无（全量复制）], [$approx 2 Psi$], [Ring-AllReduce + 分桶重叠，单卡能装下模型时的标准基线],
    [*ZeRO-1*], [优化器状态], [$approx 2 Psi$], [不增加通信量即可砍掉最大头的优化器显存],
    [*ZeRO-2*], [优化器状态 + 梯度], [$approx 2 Psi$], [同样不增加通信量，显存更省，中小集群性价比极高],
    [*ZeRO-3*], [优化器 + 梯度 + 参数], [$approx 3 Psi$（1.5x）], [极致零冗余，以 50% 额外通信换取显存线性扩展],
  )
]

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../"))[#html.elem("span")[← 返回专题总览] #html.elem("b")[大模型 Infra 的漫游指南]]
      #html.elem("a", attrs: (href: "../flash-attention/"))[#html.elem("span")[下一章：2. FlashAttention：IO 感知的精确注意力] #html.elem("b")[继续阅读　→]]
    ]
  }
}
