#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "DDPM：去噪扩散概率模型",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[2. DDPM：去噪扩散概率模型]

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

== 整体思路：把一步登天拆成 $T$ 步微小去噪

VAE 想用解码器一步从 $z ~ cal(N)(0, I)$ 跨到清晰图像 $x$，一步跨度太大，细节容易糊。*DDPM（Denoising Diffusion Probabilistic Models）*换了一个极具物理直觉的思路：

1. *正向加噪过程（Forward / Diffusion Process）：* 既然从噪声变图像很难，反过来却极其简单——只需不断往清晰图像 $x_0$ 里加入一点点高斯噪声，经过 $T$ 步（如 $T = 1000$），任何图像都会彻底退化成纯标准高斯噪声 $x_T ~ cal(N)(0, I)$。
2. *逆向去噪过程（Reverse / Denoising Process）：* 既然正向每一步都只加了极其微小的噪声，那么逆向每一步也只需去掉一点点噪声。我们训练一个神经网络学习这个微小的去噪步骤，推理时从纯噪声 $x_T$ 出发，一步步去噪 $T$ 次，就能还原出清晰且高度多样化的图像。

#doc-figure(
  "ddpm-overview.png",
  [DDPM 整体流程：正向通过 $T$ 步（如 1000 步）把清晰图像 $x_0$ 逐步加噪为纯噪声 $x_T$，逆向学习逐步去噪还原图像。出处：B 站 UP 主 RethinkFun 扩散模型教学视频笔记截图。],
)

== 正向加噪过程与方差调度

正向过程是一个马尔可夫链，$q(x_t | x_(t-1))$ 表示在给定上一时刻图像 $x_(t-1)$ 的条件下，加入一步噪声得到 $x_t$ 的条件概率分布。

=== 为什么不能直接简单叠加噪声

如果只是粗糙地写 $x_t = x_(t-1) + sqrt(beta) epsilon$，会出现两个问题：

1. *方差不断膨胀、均值不归零：* 随着 $t$ 增大，均值始终停留在 $x_0$，方差会一直累加发散，无法让最终的 $x_T$ 收敛到均值为 $0$、方差为 $1$ 的标准正态分布 $cal(N)(0, I)$；
2. *固定噪声步长 $beta$ 不合理：* 越往后图像已经被破坏得越模糊，若想保持与前一步相当的“破坏力度”，需要更大的 $beta_t$。因此 DDPM 采用随时间递增的*方差调度（noise schedule）* $0 < beta_1 < beta_2 < dots < beta_T < 1$（例如从 $10^(-4)$ 线性递增到 $0.02$）。

#doc-figure(
  "ddpm-naive-noise.png",
  [若采用朴素叠加 $x_t = x_0 + t beta epsilon$，均值始终停留在原图 $x_0$ 且方差不断发散，无法收敛到标准正态分布 $cal(N)(0, I)$。出处：B 站 UP 主 RethinkFun 扩散模型教学视频笔记截图。],
)

=== 缩放加噪公式与一步采样闭式

为保证方差守恒且最终收敛到 $cal(N)(0, I)$，DDPM 在加噪前先对上一帧按 $sqrt(1 - beta_t)$ 缩小：

$ q(x_t | x_(t-1)) = cal(N)(x_t; sqrt(1 - beta_t) x_(t-1), beta_t I) $

令 $alpha_t = 1 - beta_t$，并定义累积乘积 $bar(alpha)_t = product_(s=1)^t alpha_s$。利用“两个独立高斯随机变量之和仍服从高斯分布，且方差相加”的性质，通过递推展开可以直接从 $x_0$ *一步跳到任意时刻 $t$*，无需循环加噪 $t$ 次：

$
  x_t = sqrt(alpha_t) x_(t-1) + sqrt(1 - alpha_t) epsilon_(t-1)
      = dots
      = sqrt(bar(alpha)_t) x_0 + sqrt(1 - bar(alpha)_t) epsilon, quad epsilon ~ cal(N)(0, I)
$

写成条件分布形式即：

$ q(x_t | x_0) = cal(N)(x_t; sqrt(bar(alpha)_t) x_0, (1 - bar(alpha)_t) I) $

检查极限行为：当 $t$ 很大时，$bar(alpha)_t arrow.r 0$，于是 $sqrt(bar(alpha)_t) x_0 arrow.r 0$、$1 - bar(alpha)_t arrow.r 1$，无论原始图像 $x_0$ 长什么样，最终的 $x_T$ 都会干净地落入 $cal(N)(0, I)$。

== 从加噪过程中学习去噪

逆向过程希望学习 $q(x_(t-1) | x_t)$：看到当前带噪图 $x_t$，推算出上一步更清晰一点的 $x_(t-1)$ 的分布。

反向去噪的每一步，都是从这个条件高斯分布里*随机采样*一张稍微清晰一点的图。可以这样直观理解：一张模糊照片在这一步里“可能被去掉的噪声”有多种合理可能，不同可能对应不同概率；随机从中采出一种并去除，正是这种逐步累积的随机性，让 DDPM 生成的图像比确定性模型拥有更丰富的多样性。

=== 贝叶斯公式与引入 $x_0$ 的关键一步

如果我们直接对 $q(x_(t-1) | x_t)$ 用贝叶斯公式：

$ q(x_(t-1) | x_t) = q(x_t | x_(t-1)) frac(q(x_(t-1)), q(x_t)) $

这里立刻卡住：边缘分布 $q(x_(t-1))$ 表示“所有可能的原始图像加噪到第 $t-1$ 步”的混合分布，根本无法计算。

但前面我们已经知道*给定一张确定原图 $x_0$* 时的前向分布 $q(x_t | x_0)$ 和 $q(x_(t-1) | x_0)$，因此把 $x_0$ 放进条件里，再利用马尔可夫性 $q(x_t | x_(t-1), x_0) = q(x_t | x_(t-1))$，后验分布瞬间变得完全可解：

$
  q(x_(t-1) | x_t, x_0)
  = q(x_t | x_(t-1), x_0) frac(q(x_(t-1) | x_0), q(x_t | x_0))
  = q(x_t | x_(t-1)) frac(q(x_(t-1) | x_0), q(x_t | x_0))
$

#doc-figure(
  "ddpm-bayes-graph.png",
  [引入原图 $x_0$ 后，逆向条件分布 $q(x_(t-1) | x_t, x_0)$ 可以通过贝叶斯公式完全由已知的前向分布表示出来，并成为神经网络 $p_theta (x_(t-1) | x_t)$ 的拟合目标。出处：B 站 UP 主 RethinkFun 扩散模型教学视频笔记截图。],
)

把三个高斯密度相乘并配方整理，可以得到一个精确的高斯分布 $cal(N)(x_(t-1); tilde(mu)_t (x_t, x_0), tilde(beta)_t I)$，其中方差是与图像无关的常数：

$ tilde(beta)_t = frac(1 - bar(alpha)_(t-1), 1 - bar(alpha)_t) beta_t $

均值则是 $x_t$ 与 $x_0$ 的加权组合：

$ tilde(mu)_t (x_t, x_0) = frac(sqrt(bar(alpha)_(t-1)) beta_t, 1 - bar(alpha)_t) x_0 + frac(sqrt(alpha_t)(1 - bar(alpha)_(t-1)), 1 - bar(alpha)_t) x_t $

=== 为什么神经网络改成“预测噪声”

上面公式虽然精确，但推理生成时我们*并不知道 $x_0$*——$x_0$ 恰恰是我们想画出来的最终答案（相当于 true label），总不能知道答案才去生成答案。

不过，把正向一步采样公式反解一下，就能用 $x_t$ 和噪声 $epsilon$ 表示 $x_0$：

$ x_0 = frac(1, sqrt(bar(alpha)_t)) (x_t - sqrt(1 - bar(alpha)_t) epsilon) $

代入 $tilde(mu)_t (x_t, x_0)$ 并化简，神奇的事情发生了——$x_0$ 彻底消失，逆向均值只依赖当前带噪图 $x_t$ 和加进去的噪声 $epsilon$：

$ tilde(mu)_t = frac(1, sqrt(alpha_t)) (x_t - frac(beta_t, sqrt(1 - bar(alpha)_t)) epsilon) $

因此，我们只需训练一个神经网络 $epsilon_theta (x_t, t)$，在*训练阶段*（此时有真实图像 $x_0$，也有我们亲手加进去的真实噪声 $epsilon$）学习预测这份噪声：

$ cal(L)_"simple" = bb(E)_(t, x_0, epsilon) [norm(epsilon - epsilon_theta (sqrt(bar(alpha)_t) x_0 + sqrt(1 - bar(alpha)_t) epsilon, t))^2] $

等到*推理阶段*，网络看到纯噪声 $x_t$，预测出噪声 $hat(epsilon) = epsilon_theta (x_t, t)$，代入上面的均值公式，就能算出下一步的分布均值 $mu_theta (x_t, t)$，再叠加一点随机扰动采出 $x_(t-1)$：

$ x_(t-1) = frac(1, sqrt(alpha_t)) (x_t - frac(beta_t, sqrt(1 - bar(alpha)_t)) epsilon_theta (x_t, t)) + sigma_t z, quad z ~ cal(N)(0, I) $

#doc-figure(
  "ddpm-intuition-eyes.png",
  [DDPM 逆向拟合的直观理解：训练阶段拥有真实原图 $x_0$，神经网络学习在给定残缺/带噪输入 $x_t$ 时拟合多种合理补全（如不同眼睛样式）的条件分布，从而在生成阶段产出多样性结果。出处：B 站 UP 主 RethinkFun 扩散模型教学视频笔记截图。],
)

== DDPM 与 U-Net / DiT 的解耦关系

很多初学者容易把“DDPM”和“U-Net / DiT”混为一谈。其实二者是*训练范式*与*骨干网络*的彻底解耦关系——DDPM 规定了整套训练循环，而里面的噪声预测器可以自由替换：

1. *取原图（或潜变量）：* 从训练集取出 $x_0 in bb(R)^(3 times 64 times 64)$（在 Latent Diffusion 中则是 VAE 编码出的 $z_0$）。
2. *DDPM 一步加噪：* 随机抽时间步 $t ~ "Uniform"{1, dots, T}$ 与同形状高斯噪声 $epsilon ~ cal(N)(0, I)$，算出 $x_t = sqrt(bar(alpha)_t) x_0 + sqrt(1 - bar(alpha)_t) epsilon$。

#doc-figure(
  "ddpm-add-noise-cat.png",
  [训练期一步加噪示意：原始图像 $x_0$ 与随机高斯噪声 $epsilon$ 按调度系数混合得到带噪图像 $x_500$（此步纯属数学加噪，U-Net 或 DiT 尚未参与计算）。出处：个人学习笔记示意图。],
)
3. *骨干网络预测噪声：* 把 $(x_t, t)$ 送入网络，得到 $hat(epsilon) = epsilon_theta (x_t, t)$。
4. *计算 MSE Loss 并反传：* 计算 $cal(L) = norm(epsilon - hat(epsilon))^2$。
   - 若骨干是 *U-Net*，就更新 U-Net 内部的卷积核、时间步嵌入与 Attention 参数；
   - 若骨干是 *DiT*，就更新 DiT 内部的 Patchify、$Q/K/V$、MLP 与 adaLN 参数。

#doc-figure(
  "ddpm-backbone-swap.png",
  [DDPM 与去噪骨干网络解耦：输入相同的带噪张量与时间步 $(x_t, t)$，中间既可以接 U-Net，也可以直接替换为 DiT，均输出同形状的预测噪声 $hat(epsilon)$。出处：个人学习笔记示意图。],
)

#doc-figure(
  "ddpm-sampling-loop.png",
  [DDPM 推理采样循环：从纯噪声 $x_1000$ 出发，在多个时间步上反复调用同一个训练好的 U-Net / DiT 与 DDPM 更新公式，逐步去噪得到最终图像 $x_0$。出处：个人学习笔记示意图。],
)

#note-box("一个关键认知")[
  把 U-Net 换成 DiT，*DDPM 的加噪公式、损失函数和采样逻辑一行都不用改*。同样地，后面把 DDPM 换成 Flow Matching 时，骨干网络也可以继续沿用 U-Net 或 DiT。把“生成范式”和“网络骨干”拆开看，整个视觉生成领域立刻清爽一半。
]

== 局限与过渡：从离散步数走向连续视角

DDPM 虽然画质惊艳，但也留下两个值得深挖的问题：

- *为什么预测噪声就能把随机点推向真实分布？* 背后有没有更统一的几何解释？
- *推理需要几百上千步迭代，能不能更快？*

下一章的 *Score-Based Model 与 SDE* 会从“对数概率密度梯度（分数场）”的角度揭开扩散模型的几何本质，把 DDPM 与 Score 模型统一到同一套微分方程框架中。

== 参考与导航

- B 站 UP 主 *RethinkFun* 扩散模型（DDPM）系列讲解
- 相关参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 上一章：#link("../vae/")[← 1. VAE：隐空间与变分自编码器]
- 下一章：#link("../score-and-sde/")[3. Score-Based Model 与 SDE 统一视角 →]
