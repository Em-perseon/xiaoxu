#import "../../../../config.typ": template, tufted

#show: template.with(
  title: "大模型 Infra 的漫游指南",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/"))[← 返回技术文档]
  }
}

#heading(level: 1, outlined: false)[大模型 Infra 的漫游指南]

#outline(title: [目录], depth: 3)

#let summary-box(title, body) = context {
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

== 为什么把这些系统技术串在一起看

当我们把视线从模型公式和 Agent 编排往下沉一层，就会撞上大模型落地时最真实的物理边界——*硬件资源*。无论模型在纸面上多优雅，只要规模冲到数十亿甚至数千亿参数、上下文拉到几万 Token，工程上几乎所有难题都绕不开三堵墙：

1. *显存墙（Memory Capacity）：* 训练时不仅要存模型权重，还要存梯度和占据绝对大头的 Adam 优化器状态（混合精度下高达参数量的数倍）；推理时随着并发和上下文拉长，历史 Token 的 *KV Cache* 会迅速把显存吃干。
2. *带宽墙（Memory & Interconnect IO）：* 很多时候 GPU 算力单元并不是在忙着算矩阵乘法，而是在空等数据从慢速 HBM 搬进片上 SRAM，或者在等跨卡梯度同步完成。
3. *算力与吞吐墙（Compute & Serving）：* 稠密网络对每个 Token 都激活全部参数，计算代价随参数量线性膨胀；线上服务时，如果按最大长度静态预分配 KV 显存，大量空间会被内部和外部碎片白白浪费，吞吐量根本上不去。

本专题整理了六项最核心的大模型 Infra 技术——*分布式训练（DP / DDP / ZeRO）*、*FlashAttention*、*KV Cache 与 MLA*、*MoE*、*模型量化*、*vLLM（PagedAttention）*。它们并非彼此割裂的技巧，而是分别站在训练集群、GPU 算子、Transformer 架构和推理引擎四层，逐一凿穿上述三堵墙。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "agent-eval-figure"))[
      #image("infra-roadmap.svg")
      #html.elem("figcaption")[大模型 Infra 六大核心模块全景：左侧解决大规模训练的显存与多卡通信瓶颈，中间在算子与架构层打破注意力 IO 墙、KV Cache 膨胀和稠密算力上限，右侧在推理部署层通过低比特量化与分页显存管理拉满吞吐。]
    ]
  } else {
    figure(
      image("infra-roadmap.svg", width: 100%),
      caption: [大模型 Infra 六大核心模块全景图。],
    )
  }
}

== 三段式演进逻辑

如果把一个大模型从“开始训练”到“上线服务”拉成一条生命周期，六章内容刚好对应三个环环相扣的阶段：

=== 第一段：先让模型训得起来（分布式训练）

单卡显存和算力很快见顶，于是引入多卡数据并行。早期的 *DP* 受限于单进程多线程和主卡（GPU 0）的星型通信瓶颈；*DDP* 改为多进程 + *Ring-AllReduce*（Scatter-Reduce 与 AllGather 两阶段），把单卡通信量压到与集群规模无关的 $2 Psi$，并通过梯度分桶实现反向计算与通信重叠。但 DDP 每张卡仍冗余存着完整的优化器状态、梯度和参数——*DeepSpeed ZeRO* 则按 Stage 1 / 2 / 3 逐层消除这三类冗余，把显存占用砍到原来的几分之一乃至几十分之一。

=== 第二段：把最贵的计算和缓存省下来（FlashAttention / MLA / MoE）

训练与推理中，Transformer 最吃资源的两个部件是 *Attention* 和 *FFN*：

- *FlashAttention* 发现标准 Attention 慢不是因为算得太多，而是因为巨大的 $N times N$ 注意力矩阵在慢速 HBM 与高速 SRAM 之间来回读写（Memory-Bound）。它通过*分块（Tiling）+ 算子融合 + Online Softmax + 反向重计算*，在完全不损失数学精度的前提下避开 $O(N^2)$ 中间矩阵落盘。
- *KV Cache 与 MLA* 聚焦推理阶段不断膨胀的历史键值缓存：架构上先从 *MHA* 演化到共享 KV 的 *MQA / GQA*，再到 DeepSeek 提出的 *MLA（Multi-Head Latent Attention）*——把 KV 压进低秩潜向量再缓存，推理时通过*矩阵吸收*避免显式解压，并用*解耦 RoPE* 解决位置编码与矩阵合并冲突的难题。
- *MoE（混合专家模型）* 则改造占参数大头的 FFN 层：把单个超大稠密 FFN 拆成多个专家网络，每个 Token 由路由器动态选出 Top-$k$ 个专家激活，配合负载均衡辅助损失防止专家坍塌；*DeepSeekMoE* 进一步提出*细粒度专家切分*与*共享专家隔离*，兼顾通用知识与领域专精。

=== 第三段：把线上推理成本打下来、并发拉上去（量化 / vLLM）

模型训完进入部署阶段，瓶颈变成单卡能不能装下、单位时间内能吐出多少 Token：

- *模型量化* 把 FP32/FP16 权重与激活映射到 INT8/INT4 等低比特整数，既砍半显存占用，又减少 HBM 搬运并利用整数算力加速。针对大参数模型（6.7B 以上）涌现出的激活异常值（Emergent Features），*LLM.int8()* 用混合精度分解把 0.1% 的异常通道单独走 FP16、其余 99.9% 走 INT8，几乎零精度损失地把显存减半。
- *vLLM* 瞄准推理服务中 KV Cache 按最大长度预分配导致的严重碎片问题（传统利用率仅 20%–40%）。它借鉴操作系统虚拟内存分页思路设计了 *PagedAttention*，按需以固定大小的 Block 分配物理显存并通过映射表管理，把显存利用率拉升至 96% 左右，还顺带实现了多请求间的 *KV Block 共享*与*写时复制（Copy-on-Write）*。

#summary-box("全专题速览对照")[
  #table(
    columns: (1.15fr, 0.95fr, 1.85fr, 1.55fr),
    align: (left, left, left, left),
    inset: 7pt,
    stroke: 0.6pt + luma(75%),
    table.header(
      [*模块*],
      [*主攻阶段*],
      [*解决的核心瓶颈*],
      [*关键机制*],
    ),
    [*分布式训练*], [训练], [单卡显存不足、主卡通信拥塞、多卡状态冗余], [Ring-AllReduce、梯度分桶、ZeRO 1/2/3],
    [*FlashAttention*], [训练 & 推理], [标准 Attention 频繁读写 HBM，受限于内存带宽], [Tiling、算子融合、Online Softmax、重计算],
    [*KV Cache 与 MLA*], [推理 & 架构], [长上下文推理时 KV Cache 显存爆炸], [MQA/GQA、低秩潜变量压缩、矩阵吸收、解耦 RoPE],
    [*MoE*], [架构 & 训练], [稠密 FFN 扩大参数时计算量同步暴涨], [Top-$k$ 稀疏路由、负载均衡损失、细粒度 + 共享专家],
    [*模型量化*], [推理部署], [权重显存占用大、访存搬运慢、大模型异常值难量化], [对称/非对称量化、PTQ/QAT、LLM.int8() 混合分解],
    [*vLLM*], [推理引擎], [KV Cache 静态预分配造成严重显存浪费与碎片], [PagedAttention 分页映射、KV 共享、Copy-on-Write],
  )
]

== 推荐阅读顺序

本专题按“先训得起来 → 再优化核心算子与架构 → 最后做好低比特与高并发推理”的顺序组织，建议顺着往下读：

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "大模型 Infra 专题文章"))[
      #html.elem("a", attrs: (href: "distributed-training/"))[#html.elem("span")[1. 分布式训练：从 DP、DDP 到 DeepSpeed ZeRO] #html.elem("b")[训练并行　→]]
      #html.elem("a", attrs: (href: "flash-attention/"))[#html.elem("span")[2. FlashAttention：IO 感知的精确注意力] #html.elem("b")[算子优化　→]]
      #html.elem("a", attrs: (href: "kv-cache-and-mla/"))[#html.elem("span")[3. KV Cache 与 MLA：注意力显存压缩演进] #html.elem("b")[显存压缩　→]]
      #html.elem("a", attrs: (href: "moe/"))[#html.elem("span")[4. MoE 与 DeepSeekMoE：稀疏激活的混合专家架构] #html.elem("b")[稀疏架构　→]]
      #html.elem("a", attrs: (href: "quantization/"))[#html.elem("span")[5. 模型量化：从基础映射到 LLM.int8()] #html.elem("b")[低比特压缩　→]]
      #html.elem("a", attrs: (href: "vllm/"))[#html.elem("span")[6. vLLM 与 PagedAttention：像操作系统一样管显存] #html.elem("b")[推理引擎　→]]
    ]
  } else {
    [
      - #link("distributed-training/")[1. 分布式训练：从 DP、DDP 到 DeepSpeed ZeRO]
      - #link("flash-attention/")[2. FlashAttention：IO 感知的精确注意力]
      - #link("kv-cache-and-mla/")[3. KV Cache 与 MLA：注意力显存压缩演进]
      - #link("moe/")[4. MoE 与 DeepSeekMoE：稀疏激活的混合专家架构]
      - #link("quantization/")[5. 模型量化：从基础映射到 LLM.int8()]
      - #link("vllm/")[6. vLLM 与 PagedAttention：像操作系统一样管显存]
    ]
  }
}

== 主要参考资料

本专题的学习笔记与部分示意图整理自以下优质教学视频与原始论文，特此致谢：

- B 站 UP 主 *RethinkFun* 的大模型底层原理与 Infra 系列讲解（分布式训练与 DeepSpeed ZeRO、FlashAttention、DeepSeek MLA、MoE、模型量化与 LLM.int8()、vLLM / PagedAttention 等）
- 核心原始论文：ZeRO（Rajbhandari et al., 2020）、FlashAttention（Dao et al., 2022）、GQA（Ainslie et al., 2023）、DeepSeekMoE（Dai et al., 2024）、DeepSeek-V2 / MLA（DeepSeek-AI, 2024）、LLM.int8()（Dettmers et al., 2022）、vLLM / PagedAttention（Kwon et al., 2023）
