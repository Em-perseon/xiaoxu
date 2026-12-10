#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "Score-Based Model 与 SDE 统一视角",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[3. Score-Based Model 与 SDE 统一视角]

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

== 从真实分布 $p_"data"$ 出发：直接求梯度为什么失效

前两章反复提到，真实图像只集中在高维像素空间里极小的一片区域，记作 $p_"data" (x)$。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "doc-figure-wide"))[
      #html.elem("div", attrs: (class: "screenshot-comparison"))[
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[高维空间中的尖峰状真实分布 $p_"data"$]
          #image("score-pdata-3d.png", width: 100%)
        ]
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[清晰合理图对应高密度，失真图对应低密度]
          #image("score-pdata-samples.png", width: 100%)
        ]
      ]
      #html.elem("figcaption")[真实数据分布 $p_"data"$ 的直观理解：合理图像集中在极少数高密度尖峰上，其余广大空间概率密度接近于 0。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。]
    ]
  } else {
    figure(
      grid(
        columns: (1fr, 1fr),
        gutter: 10pt,
        image("score-pdata-3d.png", width: 100%),
        image("score-pdata-samples.png", width: 100%),
      ),
      caption: [真实数据分布 $p_"data"$ 的三维尖峰示意与高低密度样本对比。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
    )
  }
}

假设我们现在已经知道了 $p_"data" (x)$，想从空间里随机撒一个点，沿着概率密度增大的方向（梯度上升）把它推向真实图像分布——很快就会碰壁：*真实分布之外的广大区域几乎全是空白噪声，概率密度几乎恒为 $0$，导数也几乎是 $0$。* 随机初始点一旦落在这些低密度区，梯度根本给不出方向，完全动弹不得。

#doc-figure(
  "score-zero-gradient.png",
  [直接对真实分布求梯度 $nabla_x p_"data" (x)$：只有在高密度峰附近存在清晰箭头，周围广大低密度区域的梯度几乎全为 0，随机初始点无法移动。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
)

== Score 函数的两大威力

解决“低密度区梯度消失”的思路出人意料地简洁：不要直接对 $p(x)$ 求梯度，而是对*对数概率密度*求梯度，这就是 *Score 函数（Stein Score Function）*：

$ s(x) = nabla_x log p(x) = frac(nabla_x p(x), p(x)) $

这个简单的 $log$ 带来了两个决定性好处：

1. *放大低密度区的方向信号：* 即使 $p(x)$ 极小、变化极微弱，除以 $p(x)$ 之后相对变化依然清晰可见，向量场在远离流形的地方也能准确指向高密度区域。
2. *彻底绕开难算的配分函数 $Z(theta)$：* 如果想用神经网络 $f_theta (x)$ 建模概率密度，因为密度必须非负且积分为 $1$，通常写成能量模型形式：
   $ p_theta (x) = frac(exp(-E_theta (x)), Z(theta)), quad Z(theta) = integral exp(-E_theta (x)) dif x $
   归一化常数（配分函数）$Z(theta)$ 需要对整个几万维空间做积分，完全算不出来。但一旦取对数再对 $x$ 求梯度，$Z(theta)$ 与 $x$ 无关，求导直接为 $0$：
   $ nabla_x log p_theta (x) = -nabla_x E_theta (x) - underbrace(nabla_x log Z(theta), = 0) = -nabla_x E_theta (x) $
   因此我们可以直接训练一个神经网络 $s_theta (x)$ 去拟合向量场 $nabla_x log p(x)$，完全不用关心归一化常数。

#doc-figure(
  "score-energy-net.png",
  [能量模型建模密度需要指数化并除以高维积分配分函数 $Z_theta$，而直接对 $log p_theta (x)$ 求梯度可以自然消掉 $Z_theta$。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
)

== 两个现实难题与多尺度加噪的解法

就算转向学习 Score 函数，实战中还有两道坎：

1. *低密度区没有训练样本：* 训练集里全是清晰图片（高密度区），网络根本没见过低密度区的样本，在那些地方估计出来的分数向量毫无意义；
2. *真实的 $nabla_x log p_"data" (x)$ 写不出来：* 我们手里只有样本，没有解析表达式，拿什么当监督标签？

*多尺度高斯加噪（Denoising Score Matching, DSM）*一箭双雕地解决了这两个问题：

- 给训练图片 $x$ 加上不同强度的噪声 $sigma_1 > sigma_2 > dots > sigma_L$，得到加噪分布 $q_sigma (tilde(x) | x) = cal(N)(tilde(x); x, sigma^2 I)$。噪声加得越多，样本越往低密度区扩散，相当于人为把整片低密度空间铺满了可学习的训练数据；
- 更妙的是，加噪后的条件对数梯度有精确闭式解：
  $ nabla_(tilde(x)) log q_sigma (tilde(x) | x) = -frac(tilde(x) - x, sigma^2) = -frac(epsilon, sigma) $
  其中 $tilde(x) = x + sigma epsilon$。于是训练 Score 网络只需最小化：
  $ cal(L)_"DSM" = bb(E)_(x, epsilon) [norm(s_theta (tilde(x), sigma) + frac(epsilon, sigma))^2] $

#doc-figure(
  "score-multiscale-noise.png",
  [多尺度加噪对分布支持域的影响：噪声等级 $sigma_t$ 越大，支持的空间越广、低密度区越容易学但细节模糊；$sigma_t$ 越小，细节越清晰但覆盖范围越窄，因此需要由大到小配合多级噪声。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
  cls: "doc-figure-wide",
)

#note-box("一眼看出 DDPM 与 Score 模型的等价性")[
  对比上面的公式与上一章 DDPM 的噪声预测目标：
  $ s_theta (x_t, t) = -frac(epsilon_theta (x_t, t), sqrt(1 - bar(alpha)_t)) $
  *预测加进去的高斯噪声 $epsilon$，本质上就是在预测加噪分布的负 Score 向量（只差一个噪声标准差缩放系数）！* 沿着 Score 指向的方向走，其实就是把噪声去掉、往真实数据流形靠近。
]

== 采样问题：从梯度上升到退火朗之万动力学

学好 Score 向量场 $s_theta (x)$ 之后，怎么采样生成新图？

=== 为什么不能只做梯度上升

如果纯粹沿着 $x_(k+1) = x_k + eta s_theta (x_k)$ 走，所有点最后都会塌缩到少数几个局部极大值（概率峰顶），生成结果严重缺乏多样性。生成任务不是求最优解，而是要*按概率密度比例覆盖整个分布*。

=== 朗之万动力学（Langevin Dynamics）

为了避免塌缩，在每一步梯度更新后面额外叠加一项微小的随机高斯噪声：

$ x_(k+1) = x_k + frac(eta, 2) s_theta (x_k) + sqrt(eta) z_k, quad z_k ~ cal(N)(0, I) $

- 第二项（确定性漂移）把样本拉向高密度区域；
- 第三项（随机扰动）让样本在高密度区域内按真实概率比例自由游走，而不是死锁在几个峰顶上。

#doc-figure(
  "score-langevin-compare.png",
  [左：纯梯度上升最终只收敛到少数局部极值点，缺乏多样性；右：引入随机噪声项的朗之万动力学能按真实概率密度均匀覆盖整个分布。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
  cls: "doc-figure-wide",
)

=== 退火朗之万动力学（Annealed Langevin Dynamics）

如果真实分布有多个彼此隔开的孤立高密度岛屿（比如猫和狗两个流形），低噪声下的采样点很难跨过中间的低密度鸿沟。

*退火朗之万动力学*把前面训练的多尺度噪声用上了：先在*最大噪声等级 $sigma_1$* 下跑朗之万采样（此时高噪声把整片空间抹平，样本可以轻松跨越孤岛之间的鸿沟，充分探索全局多样性），再逐步把噪声等级从 $sigma_1$ 降到 $sigma_L approx 0$，最后在精细流形上收口得到锐利图像。

#doc-figure(
  "score-annealed-langevin.png",
  [退火朗之万动力学采样轨迹（黑线为确定性分数漂移，红线为随机噪声扰动）：初期的高噪声分布帮助样本跨过两个高密度峰之间的低密度鸿沟，增强生成多样性。出处：B 站 UP 主 RethinkFun Score-Based Model 教学视频笔记截图。],
)

== SDE 统一视角：把 DDPM 与 Score 模型合二为一

2021 年 Song et al. 提出用*连续时间随机微分方程（Stochastic Differential Equation, SDE）*统一扩散与分数生成模型，把离散的时间步 $t in {1, dots, T}$ 推广为连续时间 $t in [0, T]$。

=== 前向 SDE 与逆向 SDE

前向加噪过程可以统一写成一条 Itô SDE：

$ dif x = f(x, t) dif t + g(t) dif w $

其中 $f(x, t)$ 是确定性漂移系数（drift），$g(t)$ 是扩散系数（diffusion），$w$ 是标准布朗运动（维纳过程）。两种经典模型恰好只是这条方程的两个特例：

#table(
  columns: (1.2fr, 1.8fr, 1.5fr),
  align: (left, left, left),
  inset: 7pt,
  stroke: 0.6pt + luma(75%),
  table.header(
    [*离散模型*],
    [*对应的连续前向 SDE*],
    [*核心特征*],
  ),
  [*DDPM*], [$dif x = -frac(1, 2) beta(t) x dif t + sqrt(beta(t)) dif w$], [*VP-SDE*（方差保持，终态收敛到 $cal(N)(0, I)$）],
  [*Score-Based (SMLD)*], [$dif x = sqrt(frac(dif [sigma^2 (t)], dif t)) dif w$], [*VE-SDE*（方差递增，无漂移项缩放）],
)

更惊人的是，Anderson（1982）早已证明：任何前向 SDE 都对应一条精确的*逆向时间 SDE*，而其中唯一未知的量正是 Score 函数 $nabla_x log p_t (x)$：

$ dif x = [f(x, t) - g(t)^2 nabla_x log p_t (x)] dif t + g(t) dif bar(w) $

只要神经网络学好了 $s_theta (x, t) approx nabla_x log p_t (x)$，从 $t = T$ 往 $t = 0$ 数值求解这条逆向 SDE，就能完成生成。

=== 概率流 ODE（Probability Flow ODE）：通往 Flow Matching 的桥梁

SDE 框架还带来一个极其重要的推论：每一条前向 SDE 都存在一条*完全确定性、不含随机布朗运动项的常微分方程（ODE）*，它在任意时刻 $t$ 具有与原 SDE *完全相同的边缘概率密度 $p_t (x)$*：

$ dif x = [f(x, t) - frac(1, 2) g(t)^2 nabla_x log p_t (x)] dif t $

这条方程被称为*概率流 ODE（Probability Flow ODE）*：
- 因为去掉了随机项，可以用高阶 ODE 求解器（如 DDIM、DPM-Solver）大幅减少采样步数；
- 它把“生成”直接刻画成了一个确定性的*速度场驱动概率密度平滑流动*的过程。

到这里，一个再自然不过的问题浮出水面：*既然最终都能落到一条 ODE 概率流上，那为什么还要绕远路先写复杂的加噪 SDE、再推导 Score 函数、最后转成概率流 ODE？能不能一开始就直接设计一条最直、最简单的概率流路径，让神经网络直接学速度场？*

这正是下一章 *Flow Matching* 的出发点。

== 参考与导航

- B 站 UP 主 *RethinkFun* Score-Based Model 与扩散模型系列讲解
- 相关参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 上一章：#link("../ddpm/")[← 2. DDPM：去噪扩散概率模型]
- 下一章：#link("../flow-matching/")[4. Flow Matching：从扩散到直线概率流 →]
