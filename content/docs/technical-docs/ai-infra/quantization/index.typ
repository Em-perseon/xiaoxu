#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "模型量化：从基础映射到 LLM.int8()",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[5. 模型量化：从基础映射到 LLM.int8()]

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

== 什么是量化，为什么要量化

*模型量化（Quantization）* 是指把原本用高精度浮点数（FP32、FP16/BF16）存储和计算的模型参数与激活值，压缩映射为低比特整数（INT8、INT4 等），同时尽可能控制推理精度损失。

以 *Llama-13B* 为例，不同数值精度下仅模型权重所需的显存相差悬殊：

#note-box("Llama-13B 权重显存占用对比")[
  #table(
    columns: (1fr, 1fr, 1fr, 1.5fr),
    align: (left, left, left, left),
    inset: 7pt,
    stroke: 0.6pt + luma(75%),
    table.header(
      [*精度格式*],
      [*每参数字节数*],
      [*权重显存*],
      [*单卡部署门槛*],
    ),
    [*FP32*], [4 Bytes], [约 52 GB], [24 GB 消费卡完全装不下],
    [*FP16 / BF16*], [2 Bytes], [约 26 GB], [仍超出单张 24 GB 显卡],
    [*INT8*], [1 Byte], [约 13 GB], [单张 24 GB 显卡轻松运行],
    [*INT4*], [0.5 Byte], [约 6.5 GB], [普通笔记本 / 12 GB 显卡即可本地部署],
  )
]

量化带来的工程红利不止“省显存”一项，而是三重加速：

1. *大幅降低显存与磁盘占用：* 让更大参数量的模型塞进更少、更便宜的显卡；
2. *减少 HBM 到 Tensor Core 的数据搬运量：* 大模型解码（Decoding）阶段高度受限于显存带宽（Memory-Bound），权重比特数减半，读取耗时直接腰斩；
3. *硬件整数算力更强：* 现代 GPU 的 INT8 Tensor Core 吞吐显著高于 FP16/FP32 浮点单元。

而且神经网络对量化天生具有较强的鲁棒性：一是权重和激活经过 LayerNorm / RMSNorm 后数值范围通常较集中；二是非线性激活函数对微小扰动有平滑作用；三是语言模型最终输出的是词表概率分布，只要正确 Token 的相对排序保持领先，微小的绝对数值偏差并不致命。

== 怎么量化与反量化：对称 vs 非对称

量化不是粗暴地“把小数点后面砍掉”，而是把一段连续的浮点区间线性映射到有限的整数网格上，并在需要时能尽可能准确地*反量化（Dequantize）*回浮点数。

=== 对称量化（Symmetric Quantization）

以 $0$ 为中心对称映射：取张量中绝对值最大的数 $max(|x|)$，把它对齐到有符号整数的边界（例如 INT8 的 $[-127, 127]$）：

$ s = frac(max(|x|), 127), quad x_q = "round"(frac(x_f, s)), quad hat(x)_f = x_q dot s $

#doc-figure(
  "symmetric-quant.png",
  [对称量化示例：以绝对值最大值 $2.11$ 确定缩放因子 $s = 2.11 / 127 approx 0.016614$，完成浮点到 $[-127, 127]$ 的映射及反量化还原（标红数字为微小量化误差）。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

对称量化的最大优势是*矩阵乘法极其干净*：

$ X_f W_f approx (s_x X_q)(s_w W_q) = (s_x s_w) dot (X_q W_q) $

核心矩阵乘法 $X_q W_q$ 全程在纯 INT8 下完成，最后只乘一次浮点缩放标量 $s_x s_w$ 即可。缺点是当原始数据分布不对称（比如 ReLU 输出全为正数，或者最小值为 $-1.53$、最大值为 $+2.11$）时，负半轴会白白浪费一大段整数刻度。

=== 非对称量化（Asymmetric Quantization）

为了消除刻度浪费，非对称量化引入了一个平移量*零点（Zero Point, $z$）*，把数据的真实区间 $[min(x), max(x)]$ 严丝合缝地铺满整个无符号整数区间 $[0, 2^n - 1]$（如 UINT8 的 $[0, 255]$）：

$ s = frac(max(x) - min(x), 2^n - 1), quad z = "round"(frac(-min(x), s)) $

$ x_q = "clamp"("round"(frac(x_f, s)) + z, 0, 2^n - 1), quad hat(x)_f = (x_q - z) dot s $

#doc-figure(
  "asymmetric-quant.png",
  [非对称量化示例：通过 scale 和 zero_point 把 $[-1.53, 2.11]$ 完整拉伸铺满 $[0, 255]$，整数刻度利用率更高，反量化误差明显减小。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

#doc-figure(
  "sym-vs-asym.png",
  [对称量化 vs 非对称量化直观对比：对称量化计算简单但区间利用有冗余、精度略低；非对称量化把区间吃满、精度更高，但矩阵乘法会引入额外的零点交叉项。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

不过非对称量化在矩阵乘法时要付出额外计算代价——展开后多出了三项零点修正项：

$ X_f W_f approx s_x s_w (X_q - Z_x)(W_q - Z_w) = s_x s_w (X_q W_q - X_q Z_w - Z_x W_q + Z_x Z_w) $

因此工程上常常混用：对分布接近零对称的*权重*用对称量化，对偏移明显的*激活值*用非对称量化。

=== 异常值（Outliers）的破坏力

无论是对称还是非对称量化，最怕遇到的都是*异常大值（Outliers）*：

#doc-figure(
  "outlier-waste.png",
  [异常值如何摧毁量化精度：仅仅因为出现了一个孤立的大数 $8$，整个 $[0, 255]$ 的绝大部分刻度都被拉去迁就空白区域，导致原本集中在 $[-1.53, 2.11]$ 的大量正常数值被挤扁到同一个整数格子里，信息严重丢失。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

这个现象正是后面大模型专属量化算法（如 LLM.int8()、SmoothQuant、AWQ）要攻克的核心难关。

== 神经网络量化的三条工程路线

把量化放进多层神经网络里，按“量化参数何时确定、是否参与训练”分为三种经典方案：

=== 1. 训练后动态量化（PTQ - Dynamic）

模型训练完后，离线把权重提前量化成 INT8 存起来；推理时，*每经过一层都在现场统计当前输入的极值并动态算出 scale/zero_point*，做完 INT8 矩阵乘后再反量化回 FP32 传给下一层。

#doc-figure(
  "ptq-dynamic.png",
  [训练后动态量化流程：权重离线量化为 INT8，但每次推理时每层都要临时量化输入、算完又反量化回 FP32。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

缺点很明显：每次推理都要在线统计量化参数耗时，且层与层之间反复用 FP32 写显存、吃带宽。

=== 2. 训练后静态量化（PTQ - Static）

静态量化用两招解决上面的痛点：

- *离线校准（Calibration）：* 拿一小批有代表性的校准数据（Calibration Dataset）跑一遍 FP32 前向传播，提前统计并固定每一层激活值的 scale 和 zero_point；
- *层间直传 INT8：* 既然下一层反正还要量化输入，不如在本层输出时直接把反量化与下一层的再量化合并（Requantization），直接把 INT8 激活传给下一层。

#doc-figure(
  "ptq-static.png",
  [训练后静态量化流程：借助代表性校准集提前确定每层激活的量化参数，推理时直接以 INT8 在层间流转，消除在线统计与 FP32 显存往返开销。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

=== 3. 量化感知训练（QAT, Quantization-Aware Training）

PTQ 再怎么精细校准，权重毕竟是在高精度下训出来的，强行压低比特总有误差。既然神经网络最擅长通过梯度下降来适应误差，*QAT* 干脆在训练阶段就在权重和激活路径上插入*伪量化节点（Fake Quantization：先量化再立刻反量化回 FP32）*，让模型在前向时真实体验量化舍入误差、在反向时（借助直通估计器 STE）主动调整参数以适应低比特网格。精度最高，代价是需要重新训练/微调。

#doc-figure(
  "qat-flow.png",
  [量化感知训练（QAT）流程：在 FP32 训练计算图中插入“模拟量化 + 反量化”伪量化节点，让模型参数在训练中主动适应量化误差。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

== 大模型专属突破：LLM.int8()

把普通 INT8 量化直接套在小模型（$< 6.7"B"$）上表现还不错，但 Tim Dettmers 等人发现：*当 Transformer 参数规模跨过 6.7B 门槛时，普通 INT8 量化的零样本准确率会断崖式崩塌！*

罪魁祸首正是大模型涌现出的*异常特征维度（Emergent Features / Outliers）*：在超过 6.7B 参数的模型里，虽然 99.9% 的激活值都在 $[-2, +2]$ 的正常区间，但会有极少数固定特征通道（约占 0.1%）系统性地飙出高达 $50$ 甚至 $60+$ 的极大值——比如特征向量 `[-0.10, -0.23, 57.0, ..., -45, ..., -67.0]`：

- 如果*保留异常值一起做 INT8 量化*，所有小数值全被压成 `0.00` 或粗颗粒阶梯，毁掉正常特征；
- 如果*强行截断丢掉异常值*，这些极少数的 Emergent Features 恰恰承载了大模型最关键的语义信息，模型性能一样崩溃。

=== LLM.int8() 的混合精度矩阵分解

LLM.int8() 用极其优雅的线性代数拆解破解了这个两难——*按列分块矩阵乘法的加法可分性*：

假设要计算 $X W$，只要扫描输入矩阵 $X$ 的每一列，把包含异常值（超过阈值如 $|x| > 6.0$）的极少数列（约 0.1%）抽出来组成小矩阵 $X_"outlier"$，对应抽出权重矩阵 $W$ 的相应行组成 $W_"outlier"$；剩下 99.9% 干净的正常部分组成 $X_"normal"$ 和 $W_"normal"$：

$ X W = underbrace(X_"normal" W_"normal", "INT8 vector-wise (99.9%)") + underbrace(X_"outlier" W_"outlier", "FP16 outliers (0.1%)") $

#doc-figure(
  "llmint8-decomposition.png",
  [矩阵分块分解直觉：将含异常大值的特征列（橙色）与对应权重行单独剥离出来做乘法，与其余正常部分（蓝色）的乘积相加，数学结果与原矩阵乘法完全等价。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

#doc-figure(
  "llmint8-pipeline.png",
  [LLM.int8() 完整双路流水线：正常 99.9% 的部分采用更精细的向量级量化（输入逐行算 scale、权重逐列算 scale）在 INT8 下计算再反量化；仅 0.1% 的异常通道走 FP16 计算，最终两路结果相加。出处：B 站 UP 主 RethinkFun《模型量化》讲解。],
  cls: "doc-figure-wide",
)

最终实测结果非常惊艳：跨过 6.7B 之后，传统 8-bit 量化彻底崩盘，而 *LLM.int8() 在 6.7B 到 175B 全尺度上几乎完美贴合 FP16 基线*，显存占用比 FP16 减半，唯一的代价是异常值拆分与动态量化带来约 20% 的推理延迟开销（后续的 SmoothQuant、AWQ、GPTQ 等方法进一步把这种异常值转移或离线吸收，实现既保精度又真加速）。

#doc-figure(
  "llmint8-scaling-curve.png",
  [不同参数量模型上的零样本准确率曲线：6.7B 处出现显著的异常值涌现拐点，普通 8-bit 量化断崖下跌，而 LLM.int8()（蓝线）与 16-bit 基线（绿线）几乎完全重合。出处：LLM.int8() 原论文及 RethinkFun 讲解。],
  cls: "doc-figure-wide",
)

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../moe/"))[#html.elem("span")[← 上一章：4. MoE 与 DeepSeekMoE：稀疏激活架构] #html.elem("b")[上一章]]
      #html.elem("a", attrs: (href: "../vllm/"))[#html.elem("span")[下一章：6. vLLM 与 PagedAttention：像操作系统一样管显存] #html.elem("b")[继续阅读　→]]
    ]
  }
}
