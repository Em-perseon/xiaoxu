#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "Flow Matching：从扩散到直线概率流",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[4. Flow Matching：从扩散到直线概率流]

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

== 回到生成任务的本质：概率密度的“流动”

再回看第一章的起点：在一个 $30000$ 维的像素空间里随机采一个向量，它几乎总是毫无意义的雪花噪声；真正像人脸的图像分布极度不均衡、极度复杂。

#doc-figure(
  "fm-uniform-vs-pdata.png",
  [均匀随机采样（左）绝大部分点都对应无意义的噪声，而真实数据分布 $p_"data" (x)$（右）高度集中在局部结构区域，生成任务的本质就是找到并采样这个复杂分布。出处：个人学习笔记示意图。],
)

*Flow Matching* 给出了一个极其直观的物理视角：把生成看成*概率密度在空间里的平滑流动*——在时刻 $t = 0$，所有概率质量都安安稳稳地躺在已知的简单先验分布 $p_0 = cal(N)(0, I)$ 上；随着时间从 $t = 0$ 推进到 $t = 1$，一股“水流”把这团概率密度平稳地推挤、塑形，最终在 $t = 1$ 时正好变成真实的数据分布 $p_1 = p_"data"$。

相比传统 DDPM 必须设计复杂的噪声调度、走曲折的随机扩散轨迹，Flow Matching 直接学习这股概率流的速度场，因此*公式更简洁、训练更稳定、采样路径更直、推理步数大幅减少*。

#doc-figure(
  "fm-probability-flow.png",
  [Flow Matching 的核心直觉：将已知的简单初始分布 $p_"init"$ 视作可流动的概率质量，通过空间变形一步步搬运到复杂目标数据分布 $p_"data"$。出处：B 站 UP 主 RethinkFun Flow Matching 教学视频笔记截图。],
)

== 关于“流”的四个基础概念

要把“概率密度流动”写成可训练的数学对象，只需要理清四个概念：

1. *轨迹（Trajectory）：* 单个样本粒子从 $t = 0$ 到 $t = 1$ 随时间移动留下的路径 $x_t$，起点 $x_0 ~ p_0$，终点 $x_1 ~ p_1$。
2. *向量场 / 速度场（Vector Field / Velocity Field）：* 一个随位置和时间变化的函数 $v_t (x): [0, 1] times bb(R)^d arrow.r bb(R)^d$，它规定了在时刻 $t$、处于位置 $x$ 的粒子应该朝哪个方向、以多快的速度移动。

#doc-figure(
  "fm-vector-field.png",
  [速度场（向量场）为空间中每个点在每个时刻指定运动方向与速率，配合初始点 $x_0$ 即由常微分方程（ODE）唯一确定粒子轨迹。出处：B 站 UP 主 RethinkFun Flow Matching 教学视频笔记截图。],
)
3. *流（Flow）：* 一族随时间演化的空间映射 $psi_t: bb(R)^d arrow.r bb(R)^d$，把任意起点 $x_0$ 映射到它在时刻 $t$ 所处的新位置 $psi_t (x_0)$，且满足初始条件 $psi_0 (x_0) = x_0$。
4. *向量场与流的关系（常微分方程 ODE）：* 流 $psi_t$ 正是由速度场 $v_t$ 积分生成的：

$ frac(dif, dif t) psi_t (x) = v_t (psi_t (x)), quad psi_0 (x) = x $

反过来说，只要神经网络学好了速度场 $v_theta (x, t)$，推理生成就非常简单：先从 $p_0 = cal(N)(0, I)$ 采一个随机噪声点 $x_0$，然后用最基础的欧拉法（或中点法、Runge-Kutta 等 ODE 求解器）从 $t = 0$ 一路积分走到 $t = 1$：

$ x_(t + Delta t) = x_t + Delta t dot v_theta (x_t, t) $

#doc-figure(
  "fm-vector-field-flow.png",
  [向量场（速度场）与流（粒子轨迹族）的关系：给定每个位置的瞬时速度，从任意初始点 $x_0$ 出发沿常微分方程积分即可确定唯一轨迹 $psi_t (x_0)$。出处：B 站 UP 主 RethinkFun Flow Matching 教学视频笔记截图。],
)

== Conditional Flow Matching：为什么“不可算的目标”变成了一行 MSE

如果我们直接写理想的边际速度场回归损失：

$ cal(L)_"FM" (theta) = bb(E)_(t ~ "Uniform"[0, 1], x ~ p_t) [norm(v_theta (x, t) - u_t (x))^2] $

这里遇到和 DDPM 贝叶斯推导一模一样的拦路虎：边际概率路径 $p_t (x)$ 和边际速度场 $u_t (x)$ 涉及对所有训练数据求平均，根本写不出来。

Lipman et al.（2023）证明了一个极其漂亮的定理（*Conditional Flow Matching, CFM*）：*把目标换成“给定某一个具体训练样本 $x_1$ 时的条件速度场 $u_t (x | x_1)$”，最小化条件损失产生的梯度与最小化边际损失完全等价！*

$ cal(L)_"CFM" (theta) = bb(E)_(t, x_0 ~ p_0, x_1 ~ p_"data") [norm(v_theta (x_t, t) - u_t (x_t | x_0, x_1))^2] $

=== 最优传输直线路径（Rectified Flow / OT Path）

既然条件路径可以自由设计，最简单、最省步数的路径当然是*两点之间线段最短*——直接把噪声 $x_0$ 和真实图像（或 VAE 潜变量）$x_1$ 用直线线性插值连起来：

$ x_t = (1 - t) x_0 + t x_1, quad t in [0, 1] $

对时间 $t$ 求导，这条直线路径上每时每刻的速度竟然是一个*与时间无关的常数向量*：

$ u_t (x_t | x_0, x_1) = frac(dif x_t, dif t) = x_1 - x_0 $

于是整个 Flow Matching 的训练过程简洁到了极致：

1. 采一个真实样本 $x_1 ~ p_"data"$（实际常为 VAE 编码后的潜变量 $z_1$）；
2. 采一个同形状标准高斯噪声 $x_0 ~ cal(N)(0, I)$ 和随机时间 $t ~ "Uniform"[0, 1]$；
3. 线性插值构造中间态 $x_t = (1 - t) x_0 + t x_1$；
4. 让网络（U-Net 或 DiT）预测当前速度 $v_theta (x_t, t)$，最小化最朴素的均方误差：

$ cal(L)_"CFM" (theta) = bb(E)_(t, x_0, x_1) [norm(v_theta (x_t, t) - (x_1 - x_0))^2] $

#note-box("为什么直线路径让采样快得多")[
  在 DDPM 中，前向轨迹是弯曲的三角/根号调度，逆向还要不断注入随机噪声，数值求解时步长稍微迈大一点就会偏离轨道，因此往往需要 50–1000 步。

  而 Flow Matching 学出的平均速度场尽量保持*平直*（尤其经过 Rectified Flow 的 Reflow 进一步拉直后），粒子几乎沿着匀速直线从噪声飞向目标图像——即使只用 10–30 步（甚至蒸馏后 1–4 步）欧拉积分，误差也非常小。
]

== 串联回顾：VAE、DDPM、Score/SDE 与 Flow Matching 的统一关系

走到这里，我们已经把视觉生成范式的演进脉络完全打通了：

#table(
  columns: (1.1fr, 1.4fr, 1.4fr, 1.5fr),
  align: (left, left, left, left),
  inset: 7pt,
  stroke: 0.6pt + luma(75%),
  table.header(
    [*模型范式*],
    [*学的是什么*],
    [*如何从噪声生成*],
    [*核心特点与定位*],
  ),
  [*VAE*], [近似后验 $q_phi (z|x)$ 与解码似然 $p_theta (x|z)$], [一次前向解码 $z arrow.r x$], [单步生成易偏糊，但提供平滑低维潜空间底座],
  [*DDPM*], [离散时间步噪声 $epsilon_theta (x_t, t)$], [多步随机去噪马尔可夫链], [画质高、多样性强，但轨迹弯曲、采样步数多],
  [*Score / SDE*], [对数密度梯度 $nabla_x log p_t (x)$], [退火朗之万 / 逆向 SDE / 概率流 ODE], [消去配分函数，用 SDE 统一 DDPM 与 Score],
  [*Flow Matching*], [连续时间速度场 $v_theta (x_t, t)$], [确定性 ODE 数值积分], [直线传输路径、训练稳定、少步高效，SD3/FLUX 主流],
)

从工程上看，现代大模型（如 Stable Diffusion 3、FLUX）正是把两端强强联合：先用 *VAE* 把图像压进低维潜空间，再在潜空间里用 *Flow Matching* 做直线概率流生成。

#doc-figure(
  "fm-pixel-vs-latent.png",
  [像素空间生成 vs 潜空间生成（Latent Diffusion / Latent Flow Matching）：先经 VAE 将高维图像压缩到低维潜空间，再用 DDPM 或 Flow Matching 完成分布变换并解码还原。出处：个人学习笔记示意图。],
  cls: "doc-figure-compact",
)

#doc-figure(
  "fm-unified-map.png",
  [视觉生成范式统一脉络：VAE 决定在哪一个空间生成，Score-Based / DDPM 与 Flow Matching / ODE 共同服务于将 $cal(N)(0, I)$ 搬运到 $p_"data"$ 的同一目标。出处：个人学习笔记示意图。],
  cls: "doc-figure-compact",
)

现在生成范式（“学什么目标”）已经彻底讲透了，接下来只剩两个拼图：
1. *用什么神经网络来当 $epsilon_theta$ 或 $v_theta$？*（下一章：U-Net → ViT → DiT）
2. *怎么把自然语言文字变成控制信号喂给它？*（第六章：CLIP）

== 参考与导航

- B 站 UP 主 *RethinkFun* Flow Matching 系列讲解
- 相关参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 上一章：#link("../score-and-sde/")[← 3. Score-Based Model 与 SDE 统一视角]
- 下一章：#link("../backbone-unet-dit/")[5. 去噪骨干演进：U-Net、ViT 与 DiT →]
