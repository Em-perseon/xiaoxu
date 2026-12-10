#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "去噪骨干演进：U-Net、ViT 与 DiT",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[5. 去噪骨干演进：U-Net、ViT 与 DiT]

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

== 骨干网络的角色：输入与输出必须同尺寸

无论是 DDPM 预测噪声 $epsilon_theta (x_t, t)$，还是 Flow Matching 预测速度场 $v_theta (x_t, t)$，它们对神经网络都有一个硬性要求：*输入一张带噪图像（或潜空间特征图）$x_t$，输出一张与 $x_t$ 尺寸完全一致的张量*，同时还能把当前时间步 $t$ 和条件信息 $c$（如文本或类别）融进去。

在视觉生成发展史上，承担这个核心角色的网络经历了从 *U-Net* 到 *DiT（Diffusion Transformer）* 的大迁徙。

== 第一代主力：从普通 U-Net 到扩散 U-Net

=== 普通 U-Net：编码、解码与跳跃连接

U-Net 最初诞生于医学图像分割任务，天然满足“输入输出同分辨率”的要求。它的形状像一个字母 `U`：

- *左侧下采样路径（Encoder）：* 通过卷积与下采样不断缩小空间分辨率、增加通道数，逐步提取高层语义特征（“这是一只猫”）；
- *底部瓶颈层（Bottleneck）：* 分辨率最小、语义最抽象；
- *右侧上采样路径（Decoder）：* 逐步恢复空间分辨率，重建像素/潜空间细节；
- *跨层跳跃连接（Skip Connection）：* 把左侧同分辨率的特征图直接拼接到右侧，防止下采样丢掉边缘、纹理等精细空间定位信息。

#doc-figure(
  "unet-paper-arch.png",
  [经典 U-Net 架构：左侧下采样提取语义、右侧上采样恢复分辨率，中间由横向 Skip Connection 传递多尺度空间细节。出处：Ronneberger et al. (2015), U-Net 原论文。],
)

#doc-figure(
  "unet-skip-concat.png",
  [Skip Connection 的具体拼接方式：将左侧编码器保存的高分辨率特征与下方上采样得到的特征沿通道维 Concat，再经卷积融合回目标通道数。出处：个人学习笔记示意图。],
  cls: "doc-figure-compact",
)

=== 带噪声时间步与条件的扩散 U-Net

直接拿普通 U-Net 做扩散还不够，因为同一个网络要在 $t = 1$（微弱噪声，修细节）到 $t = 1000$（几乎纯噪声，定构图）的所有时刻复用。因此 DDPM 与 Stable Diffusion 对 U-Net 做了两项关键改造：

1. *注入时间步嵌入（Timestep Embedding）：* 把标量 $t$ 经过正弦位置编码和 MLP 映射成向量，以通道加偏置或缩放的方式加进每一层 ResBlock，明确告诉网络“当前图像有多糊、这一步该去多粗的噪声”；
2. *插入注意力层（Self-Attention & Cross-Attention）：* 在中低分辨率特征图上加入 Self-Attention 补一点全局视野，再通过 Cross-Attention 接收外部文本条件（如 CLIP 文本编码器输出的特征序列），实现文生图控制。

#doc-figure(
  "unet-diffusion-io.png",
  [潜空间扩散 U-Net 的输入输出示意：单次前向接收带噪潜变量 $x_t$（如 $4 times 64 times 64$），经编码、跳跃连接与解码融合，输出同尺寸的预测噪声 $hat(epsilon)$。出处：个人学习笔记示意图。],
  cls: "doc-figure-compact",
)

=== U-Net 的瓶颈：为什么后来要换掉它

随着模型参数量与训练数据规模持续扩大，以卷积为主体的 U-Net 暴露出两个结构性短板：

1. *局部感受野的固有局限：* U-Net 依然高度依赖局部卷积核逐层提取局部特征，对大范围空间结构与长距离语义一致性（例如画面左右两端的物体透视、人物多肢体协调）把握不足；
2. *扩展性（Scaling Law）存在瓶颈：* 简单加宽或加深 U-Net，模型生成质量（FID）与计算投入（Gflops）之间并不遵守平滑可预测的扩展规律，堆算力的边际收益很快变平。

这直接催生了后续 *Diffusion Transformer（DiT）* 的提出——把在 NLP 和视觉理解里展现超强 Scaling 能力的 Transformer 搬进扩散生成。

== 先看清前身：ViT（Vision Transformer）

要理解 DiT，先看它的直接母体 *ViT（Vision Transformer，2020）*。

ViT 的核心想法极其干脆：既然 Transformer 擅长处理 1D Token 序列，那就把 2D 图像也切成序列——把一张 $224 times 224$ 的图片切成 $16 times 16$ 的不重叠小块（*Patch*），得到 $14 times 14 = 196$ 个 Patch，每个 Patch 经过线性投影（Patch Embedding）加上位置编码，就变成了标准 Token 序列，直接送入多层 Transformer Encoder 做全局 Self-Attention。

ViT 的主要舞台在*视觉理解*：
- 图像分类、目标检测与分割骨干；
- 通用视觉特征提取（如 DINOv2）；
- 多模态大模型与 *CLIP* 的视觉编码器。

== 第二代主力：DiT（Diffusion Transformer）

*DiT（Peebles & Xie, 2023）*在 ViT 的基础上，针对潜空间扩散生成做了干净利落的改造，彻底用纯 Transformer 替代了 U-Net：

1. *潜空间 Patchify：* 不直接在高维像素上切块，而是先由 *VAE Encoder* 压缩成潜变量特征图 $z_t$（如 $32 times 32 times 4$），再切成 Patch Token 序列（如 $p = 2$ 得到 $256$ 个 Token）并加上二维位置编码；

#doc-figure(
  "dit-patching-butterfly.png",
  [DiT 的 Patchify 序列化过程：将二维带噪特征切分为小块（Patching），线性投影为 Token 序列（Tokenization），再交由多层 Transformer Block 做全局自注意力建模。出处：B 站参考视频 BV1Y8mtBpEUi。],
)
2. *全局 Self-Attention 建模：* 每一个 Patch Token 在每一层都能直接与画面中任意其他位置的 Token 交互，天然具备全局构图视野；
3. *条件注入机制——adaLN-Zero（Adaptive Layer Norm）：* 这是 DiT 最关键的设计细节。不同于 U-Net 的简单相加，DiT 把时间步嵌入 $t$ 和条件嵌入 $c$ 拼合后，通过 MLP 回归出每一层 LayerNorm 的缩放系数 $gamma$、平移系数 $beta$，以及残差分支的门控缩放系数 $alpha$（初始化为 $0$，即 Zero-Initialization，保证训练初期每个 Block 近似恒等映射、大幅稳定深层训练）：
   $ "adaLN"(h, c) = gamma(c) dot.o "LayerNorm"(h) + beta(c) $
4. *线性解码与 Unpatchify：* 经过 $N$ 层 DiT Block 后，用线性层将每个 Token 映射回 Patch 维度并重新拼回与 $z_t$ 同尺寸的噪声/速度预测张量。

#doc-figure(
  "dit-paper-arch.png",
  [DiT 潜空间扩散整体架构与三种条件注入模块对比（左：Latent Diffusion Transformer 主干；中：最核心的 adaLN-Zero Block；右：Cross-Attention 与 In-Context Conditioning 变体）。出处：Peebles & Xie (2023), DiT 原论文（wpeebles.com）。],
  cls: "doc-figure-wide",
)

#note-box("DiT 最震撼的实验结论：清晰的 Scaling Law")[
  原论文系统对比了不同模型尺寸（S/B/L/XL）与不同 Patch 大小下的计算量（Gflops）与图像质量（FID），发现*只要增大 DiT 的前向计算量（加宽加深或减小 Patch 尺寸），FID 就会沿着近乎单调平滑的曲线持续下降*。这一特性让视觉生成真正走上了和大语言模型一样的“大力出奇迹”路线，成为 *SD3（MM-DiT）、FLUX、Sora* 等新一代文生图与视频生成模型的共同底座。
]

== ViT 与 DiT 的对照总结

原始 DiT 本质上就是在 ViT 架构之上，围绕“迭代去噪”与“条件控制”做出的专门改造：

#table(
  columns: (1fr, 1.5fr, 1.8fr),
  align: (left, left, left),
  inset: 7pt,
  stroke: 0.6pt + luma(75%),
  table.header(
    [*对比维度*],
    [*ViT*],
    [*DiT*],
  ),
  [全称], [Vision Transformer], [Diffusion Transformer],
  [核心目的], [视觉理解（看懂图像）], [内容生成（画出图像 / 视频）],
  [输入], [清晰图像的 Patch Token], [带噪潜空间 Patch Token + 时间步 $t$ + 条件 $c$],
  [输出], [语义特征向量或分类概率], [同尺寸的噪声 $hat(epsilon)$ 或速度场 $hat(v)$],
  [推理方式], [通常一次前向传播], [配合 DDPM / Flow Matching 多步迭代去噪],
  [核心结构], [标准 Self-Attention + MLP], [Self-Attention + 条件注入（如 adaLN-Zero / MM-DiT）],
  [典型应用], [DINOv2、CLIP 视觉编码器], [DiT-XL、SD3、FLUX、Sora],
)

*一句话记住三者关系：*
- *Transformer* 是通用基础架构；
- *ViT* 把 Transformer 用于视觉理解——负责*“看懂图片”*；
- *DiT* 把 Transformer 用于扩散/流生成——负责*“画出图片”*。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "doc-figure-wide"))[
      #html.elem("div", attrs: (class: "screenshot-comparison"))[
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[ViT：单次前向做视觉理解]
          #image("vit-flow.png", width: 100%)
        ]
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[DiT：注入时间步与条件，多步迭代去噪]
          #image("dit-flow.png", width: 100%)
        ]
      ]
      #html.elem("figcaption")[ViT 与 DiT 工作流直观对比：两者共享 Patchify 与 Transformer 主体，但任务目标与推理方式截然不同。出处：个人学习笔记示意图。]
    ]
  } else {
    figure(
      grid(
        columns: (1fr, 1fr),
        gutter: 10pt,
        image("vit-flow.png", width: 100%),
        image("dit-flow.png", width: 100%),
      ),
      caption: [ViT（视觉理解）与 DiT（多步扩散生成）工作流对比。出处：个人学习笔记示意图。],
    )
  }
}

回到前文反复强调的解耦视角：不论底层是 DDPM 还是 Flow Matching，换上 DiT 之后*训练流程与去噪逻辑本身完全不变*，变的只是承担预测任务的骨干网络。

到这里，我们已经拥有了潜空间（VAE）、生成范式（DDPM / Score-SDE / Flow Matching）以及强大的去噪骨干（U-Net / DiT）。最后一块拼图是：*我们反复提到的“条件嵌入 $c$”究竟从哪来？如何让模型精准理解人类的一句自然语言 Prompt？* 下一章我们来看跨模态语义桥梁——*CLIP*。

== 参考与导航

- B 站 UP 主 *RethinkFun* 视觉生成模型系列讲解
- B 站参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 原论文：Ronneberger et al. (2015) *U-Net*；Peebles & Xie (2023) *Scalable Diffusion Models with Transformers (DiT)*
- 上一章：#link("../flow-matching/")[← 4. Flow Matching：从扩散到直线概率流]
- 下一章：#link("../clip/")[6. CLIP：视觉与语言的语义桥梁 →]
