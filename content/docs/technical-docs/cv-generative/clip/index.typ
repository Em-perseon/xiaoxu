#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "CLIP：视觉与语言的语义桥梁",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[6. CLIP：视觉与语言的语义桥梁]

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

== 为什么视觉生成绕不开 CLIP

前面五章已经搭好了一套强大的图像生成引擎（VAE + DDPM/Flow Matching + U-Net/DiT）。但如果只做到这里，模型顶多只能做两件事：
- *无条件生成：* 随机画一张符合训练集分布的图，画成什么全凭运气；
- *固定类别生成：* 给一个离散标签（如 ImageNet 1000 类里的 `class = 281`），让它画一只虎斑猫——一旦你想画“一只戴墨镜、坐在火星咖啡馆里喝拿铁的猫”，固定类别表立刻失效。

要实现真正的*文本生成图像（Text-to-Image）*，必须先解决一个根本问题：*怎样把一段自由的自然语言，编码成图像去噪网络能“听懂”的语义向量？*

传统纯文本语言模型（如 BERT）只读过文字，并不清楚“赛博朋克霓虹反光”在视觉上长什么样；而传统图像分类模型只认识固定类别编号。*CLIP（Contrastive Language-Image Pre-training, OpenAI 2021）*通过大规模图文对比学习，第一次把*图像*和*自然语言*强行投影并对齐到了同一个共享语义向量空间里。

== 核心架构：双塔编码器与共享嵌入空间

CLIP 的结构非常简洁，是一个对称的*双塔（Dual-Encoder）*架构：

1. *图像编码器（Image Encoder $f_I$）：* 通常采用 *ViT*（如 ViT-L/14）或 ResNet，将输入图像 $I$ 编码为一个视觉特征向量；
2. *文本编码器（Text Encoder $f_T$）：* 采用 Causal Transformer，将自然语言文本 $T$ 分词后编码为文本特征向量（取 `[EOS]` 位置的表示）；
3. *线性投影与 $L_2$ 归一化：* 两个编码器的输出分别经过线性投影头 $W_I, W_T$ 映射到相同维度 $d$，再做 $L_2$ 归一化，落到单位超球面上：

$ u_i = frac(W_I f_I (I_i), norm(W_I f_I (I_i))_2), quad v_j = frac(W_T f_T (T_j), norm(W_T f_T (T_j))_2) $

由于向量都在单位球面上，任意一张图 $I_i$ 与任意一段文字 $T_j$ 之间的语义相似度，直接就是它们的点积（余弦相似度）：$u_i^top v_j$。

== 对比学习训练：对称 InfoNCE 损失

CLIP 不去逐字预测图像的完整描述（那样计算太重且会被无关语法细节分散注意力），而是把任务简化成一个极其高效的*批量配对游戏*：

在互联网上收集 $4$ 亿对 `(图像, 文本)`（WIT 数据集）。训练时，每个 Batch 取出 $N$ 对配对好的图文 $(I_1, T_1), dots, (I_N, T_N)$（例如 $N = 32768$），算出所有图文两两之间的缩放余弦相似度，构成一个 $N times N$ 矩阵：

$ S_(i, j) = exp(tau) dot (u_i^top v_j) $

其中 $tau$ 是可学习的温度参数（logit scale）。矩阵中：
- *主对角线上的 $N$ 个元素 $(I_i, T_i)$* 是真正的图文配对（*正样本*），相似度要尽量拉高；
- *非对角线上的 $N^2 - N$ 个元素 $(I_i, T_j) (i != j)$* 是错配组合（*负样本*），相似度要尽量压低。

对这个矩阵分别按*行*（给定图像找匹配文本）和按*列*（给定文本找匹配图像）计算交叉熵损失，再取平均，即得*对称对比损失（Symmetric InfoNCE）*：

$
  cal(L)_(I arrow.r T) = -frac(1, N) sum_(i=1)^N log frac(exp(S_(i, i)), sum_(j=1)^N exp(S_(i, j))),
  quad
  cal(L)_(T arrow.r I) = -frac(1, N) sum_(j=1)^N log frac(exp(S_(j, j)), sum_(i=1)^N exp(S_(i, j)))
$

$ cal(L)_"CLIP" = frac(1, 2) (cal(L)_(I arrow.r T) + cal(L)_(T arrow.r I)) $

大 Batch Size 是 CLIP 成功的关键之一：Batch 越大，每个正样本面对的“干扰项（负样本）”越多，模型就越被迫学会细致、泛化的跨模态视觉语义，而不只是记住粗糙关键词。

== 视觉理解能力：Zero-Shot 零样本分类

训好的 CLIP 直接赋予了视觉模型前所未有的*零样本迁移（Zero-Shot Transfer）*能力。

遇到一个从未训练过的分类任务（比如识别 100 种宠物），不再需要标注数据重新训分类头，只需：
1. 把每个类别名套进文本提示模板（Prompt Template），例如 `"a photo of a {class_name}"`，全部送进 CLIP Text Encoder 得到 $K$ 个类别文本向量 $v_1, dots, v_K$；
2. 把待测图片送进 CLIP Image Encoder 得到图像向量 $u$；
3. 计算 $u$ 与所有 $v_k$ 的余弦相似度，取最大者即为预测类别：

$ hat(y) = op("argmax")_(k in {1, dots, K}) u^top v_k $

这也是上一章提到的：*ViT 作为 CLIP 的视觉编码器，负责“看懂图片”并把它对齐到语言语义里。*

== CLIP 在文生图生成链路中的核心作用

到了生成模型这里，CLIP 的角色发生了一次华丽转身——*在 Stable Diffusion、SDXL、SD3、FLUX 等文生图系统里，我们通常只取用冻结好的 CLIP Text Encoder*（把它当成“视觉语义翻译官”）。

为什么直接拿 CLIP Text Encoder 比拿普通纯文本编码器（如 BERT）好得多？因为 CLIP 的文本表示是在 $4$ 亿张图片的视觉对比监督下练出来的，*它天然编码了“文字对应的视觉外观、风格、材质与构图”*。

=== 1. 条件注入的两种主流方式

CLIP Text Encoder 输出文本的 Token 序列特征 $c_"seq"$（逐词细粒度语义）以及全局池化向量 $c_"pool"$（整句概要），它们通过不同机制进入去噪骨干：

- *在 U-Net（SD 1.5 / SDXL）中：* 主要通过 *Cross-Attention* 注入——图像潜空间特征充当 Query（$Q$），CLIP 文本 Token 序列 $c_"seq"$ 充当 Key（$K$）和 Value（$V$）。去噪时，图像的每个空间位置都会去“查询”文本里和自己相关的词（例如“墨镜”激活猫眼附近区域，“火星”激活背景区域）。
- *在 DiT / MM-DiT（SD3 / FLUX）中：*
  - 全局池化向量 $c_"pool"$ 与时间步 $t$ 相加，通过 *adaLN-Zero* 调制每一层归一化参数；
  - 细粒度文本序列 $c_"seq"$（常进一步拼接 *T5* 等大语言模型编码器，补足 CLIP 在长句语法、空间方位与文字渲染上的短板）与图像 Patch Token 拼成同一条序列，在 *MM-DiT（Multimodal DiT）* 中做双向联合 Self-Attention，让图文 Token 深度交互。

=== 2. Classifier-Free Guidance（CFG）：把“听话程度”调出来

光把文本条件 $c$ 塞进网络，生成结果往往还是偏保守、不够贴合 Prompt。现代扩散与 Flow Matching 模型几乎标配 *无分类器引导（Classifier-Free Guidance, CFG）*：

- *训练时：* 以一定概率（如 10%）把文本条件 $c$ 随机置空（替换为空字符串 `""` 的嵌入 $emptyset$），让同一个网络同时学会*条件预测* $epsilon_theta (x_t, t, c)$ 和*无条件预测* $epsilon_theta (x_t, t, emptyset)$。
- *推理时：* 每一步做两次前向推理（有条件与无条件），沿着“条件相对于无条件的偏移方向”放大 $w$ 倍（通常 $w approx 5$–$7.5$）：

$ tilde(epsilon)_theta (x_t, t, c) = epsilon_theta (x_t, t, emptyset) + w dot (epsilon_theta (x_t, t, c) - epsilon_theta (x_t, t, emptyset)) $

（在 Flow Matching 中，把噪声 $epsilon_theta$ 直接换成速度场 $v_theta$，形式完全一致。）

直觉上，$epsilon_theta (x_t, t, c) - epsilon_theta (x_t, t, emptyset)$ 正是“文字 Prompt 额外施加的语义推力”。增大引导系数 $w$，画面会更严格地遵循文本描述、构图更锐利，但 $w$ 过大也会牺牲多样性、导致过饱和。

#note-box("CLIP 的短板与现代多编码器组合")[
  CLIP 虽然对齐了视觉语义，但也有两个广为人知的局限：
  1. *上下文短（通常仅 77 tokens）：* 长 Prompt 后半段会被截断；
  2. *偏“词袋”式对齐：* 擅长物体与画风，但在复杂属性绑定（“红立方体在蓝球左边”）和画面内文字拼写上容易混淆。

  因此 *SD3 / FLUX* 等新一代架构采用*双/三文本编码器方案*：保留 CLIP 提供强视觉风格与全局对齐，同时引入 *T5-XXL* 提供深层语言理解与长文本跟随能力。
]

== 终章收束：把六章拼成一次完整的文生图推理

现在，闭上眼睛把整套专题的六个核心组件一次性串起来，看看输入一句 Prompt 到吐出一张高清图片，背后究竟发生了什么：

1. *文本理解（CLIP + T5）：* 用户输入 `"一只戴墨镜的宇航员猫"`，冻结的 CLIP Text Encoder（在 SD3/FLUX 中搭配 T5）将其编码为条件向量 $c$；
2. *潜空间起点（VAE 定义的空间）：* 不在 $1024 times 1024 times 3$ 的像素空间里折腾，而是在低维潜空间采样一团纯高斯噪声 $z_T ~ cal(N)(0, I)$；
3. *迭代去噪 / 概率流积分（DDPM / Score-SDE / Flow Matching）：* 设定好采样步数（DDPM 走逆向去噪，Flow Matching 沿直线 ODE 走速度场积分）；
4. *每一步的预测执行（U-Net / DiT + CFG）：* 每一步把当前带噪潜变量 $z_t$、时间步 $t$ 和文本条件 $c$ 送入去噪骨干（SD 1.5 用带 Cross-Attention 的 U-Net，SD3/FLUX 用带 adaLN 与联合注意力的 DiT），结合 CFG 算出最终去噪/速度方向，更新到下一步；
5. *像素重建（VAE Decoder）：* 迭代结束得到干净的潜变量 $z_0$，交由冻结的 VAE Decoder 一次性解码，输出高清图像。

#doc-figure(
  "t2i-full-pipeline.png",
  [现代文生图端到端推理全流程：用户 Prompt 经 CLIP Text Encoder 编码，与随机高斯噪声一起进入 U-Net / DiT + Scheduler 的多步反向循环，最后由 VAE Decoder 解码为高清图像。出处：个人学习笔记示意图。],
  cls: "doc-figure-compact",
)

回过头看，*VAE、DDPM、Score/SDE、Flow Matching、U-Net、ViT、DiT、CLIP* 从来不是八个互不相干的孤立名词——它们恰恰共同构成了现代视觉生成大厦的四根支柱：*潜空间、生成范式、去噪骨干与跨模态条件*。

== 参考与导航

- B 站 UP 主 *RethinkFun* 视觉生成模型系列讲解
- B 站参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 原论文：Radford et al. (2021), *Learning Transferable Visual Models From Natural Language Supervision (CLIP)*
- 上一章：#link("../backbone-unet-dit/")[← 5. 去噪骨干演进：U-Net、ViT 与 DiT]
- 返回总览：#link("../")[视觉生成模型的漫游指南]
