#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "MoE 与 DeepSeekMoE：稀疏激活的混合专家架构",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[4. MoE 与 DeepSeekMoE：稀疏激活的混合专家架构]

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

== 为什么要用 MoE 打破稠密模型的算力瓶颈

在传统的*稠密大模型（Dense Model）*中，每个 Transformer Block 的 FFN（Feed-Forward Network）通常先把输入向量升维（例如 $4096 -> 16384$）做丰富的非线性变换，再降维回 $4096$。FFN 占据了整个模型绝大部分的参数量与计算量。

#doc-figure(
  "dense-ffn.png",
  [传统稠密大模型（Dense）结构：每个 Token 经过 FFN 时都要完整激活全部 $4096 times 16384$ 的大权重矩阵，总参数量扩大一倍，单 Token 计算量就必须同步翻倍。出处：B 站 UP 主 RethinkFun《MoE》讲解。],
  cls: "doc-figure-wide",
)

这带来了一个尖锐的矛盾：根据 Scaling Law，把模型参数量做大能持续提升能力，但稠密架构下“每个 Token 都要走完所有参数”，导致训练和推理成本随参数量线性暴涨。

*MoE（Mixture of Experts，混合专家模型）* 的核心思想正是*把“总参数容量”和“单次激活计算量”解耦*：把原本一整块巨大的 FFN 拆成多个并行的“专家网络（Expert）”，前端加一个轻量级*路由器（Router / Gate）*。每个 Token 进来时，路由器动态挑出最适合它的 Top-$k$ 个专家激活，其余专家直接休眠不参与计算。

== MoE 的核心原理与特性

#doc-figure(
  "moe-layer.png",
  [MoE 大模型结构：用 MoE Layer 替换传统 FFN。每个 Token 先经过 Router 计算各专家的路由概率，仅激活得分最高的 Top-$k$（图中为 2 个）专家并按路由权重加权求和输出。出处：B 站 UP 主 RethinkFun《MoE》讲解。],
  cls: "doc-figure-wide",
)

假设单个 MoE 层有 $N$ 个专家 $E_1, dots, E_N$，路由器是一个简单的线性投影加 Softmax：

$ g(x) = "softmax"(x W_g) in RR^N $

对每个 Token $x$，只选出概率最大的前 $k$ 个专家集合 $cal(T)_k$，将其输出按路由概率加权求和：

$ y = sum_(i in cal(T)_k) g_i (x) dot E_i (x) $

从系统资源视角看，MoE 具有非常鲜明的“四升一不变一变难”特征：

1. *同等计算代价下，总参数量可以大得多*，模型知识容量和表现显著更强；
2. *相比同等总参数量的稠密模型，单 Token 计算量大幅下降*（训练更快、推理 FLOPs 更低）；
3. *显存占用基本不变*——因为不同 Token 可能随时路由到任意专家，*所有专家的权重依然必须全部常驻显存*（因此 MoE 省的是算力而非显存，往往需要配合专家并行与量化部署）；
4. *训练难度增大*——核心痛点是*专家负载不均衡（Routing Collapse）*。

== 专家负载均衡与辅助损失

如果完全放任路由器自由学习，训练中极易出现“马太效应”：少数几个专家早期表现稍好，路由器就把越来越多 Token 派给它们，导致这几个专家越训越强、其他专家几乎收不到梯度而彻底荒废——不仅浪费了大量参数，多卡专家并行时还会出现“一张卡忙死、其他卡干等”的严重木桶效应。

工程上常见三类负载均衡手段：

1. *探索式路由：* 训练时为每个 Token 至少选 2 个专家（如选 Top-1 后按概率采样第 2 个，或给路由 logits 加噪声），避免路由过早锁死；
2. *专家容量上限（Capacity Factor）：* 给每个专家设置单批最多处理的 Token 上限，超额 Token 直接跳过该专家（输出置 0），靠残差连接继续往后传；
3. *负载均衡辅助损失（Auxiliary Load-Balancing Loss）：* 在主交叉熵损失之外加一项惩罚项，显式鼓励各专家被均匀调用。

=== 为什么辅助损失要写成 $sum f_i p_i$ 而不是 $sum f_i^2$？

设一个 Batch 中专家 $i$ 实际被选中的 Token 占比为 $f_i$（所有 $N$ 个专家满足 $sum_(i=1)^N f_i = 1$）。直觉上，为了让所有 $f_i$ 尽量相等（各为 $1 / N$），最自然的损失函数似乎是平方和：

$ L_"naive" = sum_(i=1)^N f_i^2 $

比如 2 个专家时：极端倾斜 $(1, 0)$ 的损失为 $1^2 + 0^2 = 1$，偏斜 $(0.8, 0.2)$ 为 $0.68$，而完全均衡 $(0.5, 0.5)$ 取得最小值 $0.5$。

*但 $L_"naive"$ 根本没法用梯度下降优化！* 因为 $f_i$ 是通过离散的 `torch.topk` 硬选择统计出来的计数比例，*不可微分*，反向传播时梯度传不回路由器权重 $W_g$。

因此 Switch Transformer 等经典 MoE 把其中一个 $f_i$ 替换成了*连续可微的路由概率均值 $p_i$*（一个 Batch 内所有 Token 经过 Softmax 后分给专家 $i$ 的平均概率）：

$ L_"balance" = N sum_(i=1)^N f_i p_i $

由于 $p_i$ 直接来自可微的 Softmax 输出，当某个专家实际负载 $f_i$ 偏高时，梯度会自动压低该专家的路由概率 $p_i$，从而把流量平滑地推给较空闲的专家。且仅当 $f_i = p_i = 1/N$ 时，这项乘积和才能达到全局最小值。

== DeepSeekMoE：细粒度切分与共享专家隔离

传统 MoE（如 Mixtral 8x7B）虽然有效，但 DeepSeek 团队发现了两个结构性浪费：

1. *专家太粗、知识混杂：* 传统 MoE 专家总数少、单个专家很肥，一个专家被迫同时塞进多种不相关领域的知识，专精程度不够；
2. *多个专家重复学习通用知识：* 语法结构、常见连接词等基础通用能力几乎每个 Token 都需要，如果只靠路由专家，所有专家都不得不各自浪费一部分参数去重复学这套通用知识。

DeepSeekMoE 针对性地提出了两项架构革新：

- *细粒度专家切分（Fine-grained Expert Segmentation）：* 在保持总参数量和总激活计算量完全不变的前提下，把每个大专家切成更细的 $m$ 个小专家（例如专家总数翻倍为 $2N$、每个专家隐藏维度减半、每次激活数也翻倍为 $2k$），让组合空间指数级暴增，每个专家只专注极细分的能力；
- *共享专家隔离（Shared Expert Isolation）：* 单独划出少量*始终处于激活状态的共享专家（Shared Expert）*，专门吸收跨领域通用知识，让其余路由专家（Routed Experts）彻底解放出来专攻特定知识。

#doc-figure(
  "deepseek-moe.png",
  [从传统 Top-2 MoE 到 DeepSeekMoE 的演进：(a) 传统粗粒度路由；(b) 细粒度专家切分，专家数翻倍、单专家瘦身、激活数同步翻倍；(c) 隔离出常驻激活的 Shared Expert（绿色），专责通用能力。出处：DeepSeekMoE 原论文及 RethinkFun 讲解。],
  cls: "doc-figure-wide",
)

== 极简 PyTorch 代码实现对照

下面给出标准 MoE 层与 DeepSeekMoE 层（含细粒度切分 + 共享专家）的极简可运行 PyTorch 实现，方便直观对照两者的前向数据流（注：教学实现为了清晰直接对所有专家计算后再 `gather`，真实生产框架如 MegaBlocks / DeepEP 会先按路由索引分组或用 Grouped GEMM 仅计算被激活的 Token）：

=== 标准 Top-$k$ MoE 层

```python
import torch
import torch.nn as nn
import torch.nn.functional as F


class Expert(nn.Module):
    def __init__(self, hidden_dim, ffn_dim):
        super().__init__()
        self.net = nn.Sequential(
            nn.Linear(hidden_dim, ffn_dim),
            nn.SiLU(),
            nn.Linear(ffn_dim, hidden_dim),
        )

    def forward(self, x):
        return self.net(x)


class MoELayer(nn.Module):
    def __init__(self, hidden_dim, ffn_dim, num_experts=4, top_k=2):
        super().__init__()
        self.top_k = top_k
        self.gate = nn.Linear(hidden_dim, num_experts, bias=False)
        self.experts = nn.ModuleList(
            [Expert(hidden_dim, ffn_dim) for _ in range(num_experts)]
        )

    def forward(self, x):
        # x: (batch_size, hidden_dim)
        gate_probs = F.softmax(self.gate(x), dim=-1)
        topk_probs, topk_idx = torch.topk(gate_probs, self.top_k, dim=-1)
        topk_probs = topk_probs / topk_probs.sum(dim=-1, keepdim=True)

        # (batch_size, num_experts, hidden_dim)
        all_outputs = torch.stack([e(x) for e in self.experts], dim=1)
        idx = topk_idx.unsqueeze(-1).expand(-1, -1, x.size(-1))
        selected = all_outputs.gather(1, idx)

        return (topk_probs.unsqueeze(-1) * selected).sum(dim=1)
```

=== DeepSeekMoE 层（细粒度专家 + 共享专家）

```python
class DeepSeekMoELayer(nn.Module):
    def __init__(
        self,
        hidden_dim,
        ffn_dim,
        num_routed_experts=8,   # 专家数翻倍、单专家宽度减半
        num_shared_experts=1,
        top_k=3,                # 1 个共享专家 + 3 个路由专家 = 保持同等激活算力
    ):
        super().__init__()
        self.top_k = top_k
        half_dim = ffn_dim // 2

        self.shared_experts = nn.ModuleList(
            [Expert(hidden_dim, half_dim) for _ in range(num_shared_experts)]
        )
        self.routed_experts = nn.ModuleList(
            [Expert(hidden_dim, half_dim) for _ in range(num_routed_experts)]
        )
        self.gate = nn.Linear(hidden_dim, num_routed_experts, bias=False)

    def forward(self, x):
        # 1. 常驻激活的共享专家分支
        shared_out = sum(e(x) for e in self.shared_experts)

        # 2. 细粒度稀疏路由专家分支
        gate_probs = F.softmax(self.gate(x), dim=-1)
        topk_probs, topk_idx = torch.topk(gate_probs, self.top_k, dim=-1)
        topk_probs = topk_probs / topk_probs.sum(dim=-1, keepdim=True)

        all_routed = torch.stack([e(x) for e in self.routed_experts], dim=1)
        idx = topk_idx.unsqueeze(-1).expand(-1, -1, x.size(-1))
        routed_out = (topk_probs.unsqueeze(-1) * all_routed.gather(1, idx)).sum(dim=1)

        return shared_out + routed_out
```

#note-box("MoE 与 DeepSeekMoE 要点总结")[
  MoE 用“稀疏激活”打破了稠密模型的算力墙，代价是引入路由负载均衡难题与全专家显存驻留需求；DeepSeekMoE 通过*细粒度切分*提升专精组合度、通过*共享专家*消除通用知识冗余，已成为当代旗舰稀疏大模型的标准设计范式。
]

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../kv-cache-and-mla/"))[#html.elem("span")[← 上一章：3. KV Cache 与 MLA：注意力显存压缩演进] #html.elem("b")[上一章]]
      #html.elem("a", attrs: (href: "../quantization/"))[#html.elem("span")[下一章：5. 模型量化：从基础映射到 LLM.int8()] #html.elem("b")[继续阅读　→]]
    ]
  }
}
