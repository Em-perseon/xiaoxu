#import "../../../../config.typ": template, tufted

#show: template.with(
  title: "视觉生成模型的漫游指南",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/"))[← 返回技术文档]
  }
}

#heading(level: 1, outlined: false)[视觉生成模型的漫游指南]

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

== 为什么把这些概念串在一起看

初学者看视觉生成模型时，很容易被一堆名词淹没：*VAE*、*DDPM*、*Score-Based Model*、*SDE*、*Flow Matching*、*U-Net*、*ViT*、*DiT*、*CLIP*……它们看起来像是各自独立的算法，但放进今天的文生图系统（从 Stable Diffusion 到 SD3 / FLUX）里看，其实是在分别回答*四个正交的核心问题*：

1. *空间问题（在哪生成）：* 直接在几万维像素空间里建模太贵、太稀疏，能否先把图像压进一个紧凑平滑的低维潜空间？——*VAE* 负责这件事。
2. *范式问题（怎么从噪声变成图像）：* 如何把标准高斯噪声一步步搬运到复杂的数据分布 $p_"data"$ 上？——这条主线经历了 *DDPM → Score-Based & SDE → Flow Matching* 的演进。
3. *骨干问题（用什么网络来预测噪声或速度）：* 负责每一步去噪的神经网络长什么样？——架构上经历了 *U-Net → ViT / DiT* 的升级，而且它与上面的生成范式是解耦的。
4. *条件问题（怎么听懂人类自然语言）：* 如何让生成过程严格按照文字描述来画，而不是随机盲画？——*CLIP* 负责对齐图文语义，再配合 Cross-Attention、adaLN 与 Classifier-Free Guidance（CFG）把条件注入去噪网络。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "agent-eval-figure"))[
      #image("generative-roadmap.svg")
      #html.elem("figcaption")[四大模块如何拼装成现代文生图系统：VAE 负责像素与潜空间互转，DDPM / Score-SDE / Flow Matching 定义分布搬运的数学目标，U-Net / DiT 担任去噪骨干，CLIP 提供跨模态文本条件。]
    ]
  } else {
    figure(
      image("generative-roadmap.svg", width: 100%),
      caption: [四大模块拼装成现代文生图系统的全景架构。],
    )
  }
}

== 两条主线的演进逻辑

把所有模型放进同一张坐标系里看，其实只有两条演进主线：

=== 主线一：生成范式（从隐空间重建，到随机去噪，再到直线概率流）

- *VAE* 率先用“隐变量 + 概率分布”绕开了直接建模高维像素分布 $p(x)$ 的死胡同，但它追求一步解码，重构损失与 KL 正则的博弈容易让生成图偏糊；不过它训练出的*平滑低维潜空间*成了现代 Latent Diffusion 的底座。
- *DDPM* 换了思路：不一步到位，而是把“生成”拆成 $T$ 步微小去噪。每一步都只需拟合一个简单的条件高斯噪声，极大提升了画质与多样性，代价是采样步数多、轨迹弯曲。
- *Score-Based Model & SDE* 从更本质的几何视角指出：去噪本质上是在学对数密度梯度 $nabla_x log p_t (x)$（Score 函数），并利用随机微分方程（SDE）把 DDPM 与 Score 模型统一在同一框架下，同时引出等价的确定性*概率流 ODE*。
- *Flow Matching* 进一步抛开复杂的噪声调度与曲折的随机轨迹，直接规定一条从噪声到真实数据的*直线概率路径*，让网络直接学速度场 $v_theta (x_t, t)$——训练目标更简洁，采样只需十几到几十步就能走出高质量结果。

=== 主线二：骨干与条件（从局部卷积到全局注意力，再到图文对齐）

- 早期扩散模型普遍采用 *U-Net* 作为去噪网络，靠编码器—解码器加跳跃连接保留多尺度细节，并通过时间步嵌入与 Cross-Attention 接收条件；但它受限于卷积的局部感受野，且扩大参数量时性能提升不平滑。
- *DiT* 把视觉理解领域大放异彩的 *ViT* 改造成潜空间去噪骨干，用全局 Self-Attention + *adaLN-Zero* 条件注入取代 U-Net，展示出类似大语言模型的清晰 Scaling Law。
- 无论骨干是 U-Net 还是 DiT，都需要 *CLIP*（以及后续搭配的 T5 等编码器）先把自然语言 Prompt 翻译成与视觉对齐的语义向量，才能实现可控的文生图生成。

#summary-box("全专题速览对照")[
  #table(
    columns: (1.1fr, 1.1fr, 1.8fr, 1.5fr),
    align: (left, left, left, left),
    inset: 7pt,
    stroke: 0.6pt + luma(75%),
    table.header(
      [*模块*],
      [*所属角色*],
      [*解决的核心痛点*],
      [*典型位置*],
    ),
    [*VAE*], [空间压缩器], [高维像素分布太稀疏、直接扩散算力太贵], [SD / SD3 / FLUX 潜空间编解码],
    [*DDPM*], [生成范式], [一步生成太难，拆成多步高斯去噪], [SD 1.5 / SDXL 核心训练框架],
    [*Score / SDE*], [统一理论], [无配分函数建模 + 统一离散扩散与连续流], [连接 DDPM 与 ODE 采样的桥梁],
    [*Flow Matching*], [生成范式], [扩散轨迹弯曲、采样慢；改学直线速度场], [SD3 / FLUX / 现代视频生成],
    [*U-Net / DiT*], [去噪骨干], [用卷积或 Transformer 预测每步噪声/速度], [SD 1.5 (U-Net) → SD3/FLUX (DiT)],
    [*CLIP*], [条件编码器], [打通文本与图像语义空间，支持自然语言控制], [文生图文本条件 + 零样本理解],
  )
]

== 推荐阅读顺序

本专题按“先建空间 → 再懂生成范式 → 再换骨干网络 → 最后接上文本条件”的顺序组织，各章之间前后衔接，建议顺着往下读：

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "视觉生成模型专题文章"))[
      #html.elem("a", attrs: (href: "vae/"))[#html.elem("span")[1. VAE：隐空间与变分自编码器] #html.elem("b")[空间压缩　→]]
      #html.elem("a", attrs: (href: "ddpm/"))[#html.elem("span")[2. DDPM：去噪扩散概率模型] #html.elem("b")[离散扩散　→]]
      #html.elem("a", attrs: (href: "score-and-sde/"))[#html.elem("span")[3. Score-Based Model 与 SDE 统一视角] #html.elem("b")[连续统一　→]]
      #html.elem("a", attrs: (href: "flow-matching/"))[#html.elem("span")[4. Flow Matching：从扩散到直线概率流] #html.elem("b")[现代范式　→]]
      #html.elem("a", attrs: (href: "backbone-unet-dit/"))[#html.elem("span")[5. 去噪骨干演进：U-Net、ViT 与 DiT] #html.elem("b")[网络架构　→]]
      #html.elem("a", attrs: (href: "clip/"))[#html.elem("span")[6. CLIP：视觉与语言的语义桥梁] #html.elem("b")[条件控制　→]]
    ]
  } else {
    [
      - #link("vae/")[1. VAE：隐空间与变分自编码器]
      - #link("ddpm/")[2. DDPM：去噪扩散概率模型]
      - #link("score-and-sde/")[3. Score-Based Model 与 SDE 统一视角]
      - #link("flow-matching/")[4. Flow Matching：从扩散到直线概率流]
      - #link("backbone-unet-dit/")[5. 去噪骨干演进：U-Net、ViT 与 DiT]
      - #link("clip/")[6. CLIP：视觉与语言的语义桥梁]
    ]
  }
}

== 主要参考资料

本专题的直觉梳理与部分示意图整理自以下优质教学视频与经典论文，特此致谢：

- B 站 UP 主 *RethinkFun* 的视觉生成模型系列讲解（如 #link("https://www.bilibili.com/video/BV1xFxMz1EMS")[VAE 算法讲解（BV1xFxMz1EMS）] 及同系列 DDPM、Score-Based Model、Flow Matching 教程）
- B 站视频教程：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 原论文参考：U-Net（Ronneberger et al., 2015）、DDPM（Ho et al., 2020）、Score-SDE（Song et al., 2021）、CLIP（Radford et al., 2021）、Flow Matching（Lipman et al., 2023）、DiT（Peebles & Xie, 2023）
