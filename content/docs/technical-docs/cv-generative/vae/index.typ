#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "VAE：隐空间与变分自编码器",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/cv-generative/"))[← 返回视觉生成模型的漫游指南]
  }
}

#heading(level: 1, outlined: false)[1. VAE：隐空间与变分自编码器]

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

== 图片生成问题的本质与难点

一张 $100 times 100$ 的 RGB 彩色图像，本质上是一个 $30000$ 维的向量。把每个像素看成一个随机变量，整个图像数据集对应的就是这几万维空间上的一个联合概率分布 $p_"data" (x)$。

如果我们真的掌握了 $p_"data" (x)$，图像生成就很简单：直接从 $p_"data" (x)$ 里采样即可。但现实中有三大障碍：

1. *有效区域极度稀疏：* 在几万维空间里，像“清晰人脸”这样有意义的图像只占微乎其微的一小块流形，绝大多数坐标对应的都是毫无意义的雪花噪声。
2. *分布极其复杂、无法解析写出：* $p_"data" (x)$ 不像正态分布或泊松分布那样只需几个参数就能刻画，像素之间存在高度非线性的语义约束（比如眼睛对称、发际线连续）。
3. *即使写出了密度函数也很难直接采样：* 高维非归一化的复杂密度难以直接抽样。

#doc-figure(
  "vae-problem-essence.png",
  [图像生成问题的本质与难点：在高维像素空间中，有意义的图像分布 $P(x)$ 只占极小一块核心区域，周围绝大部分都是噪声，且 $P(x)$ 过于复杂难以求解与直接采样。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

== 引入隐变量：从像素空间到潜空间

与其在 $30000$ 维空间里硬碰硬，不如假设每张真实图像背后都由一组*低维隐变量（latent variable）* $z$ 控制——比如发量、脸型宽高比、姿态、光照等抽象因子。这样立刻带来两个好处：

- *维度大幅降低：* 只需较少的维度就能表达图像的主要语义结构；
- *容易采样：* 我们可以直接规定 $z$ 服从简单的先验分布 $p(z) = cal(N)(0, I)$，再交给一个神经网络（解码器）把 $z$ 映射回高维像素空间。

#doc-figure(
  "vae-latent-intro.png",
  [引入低维隐变量（例如把 $30000$ 维图像压缩为 $128$ 维语义因子）：先从简单分布采样隐变量 $z$，再经神经网络映射回复杂的真实图像分布。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

== 为什么普通 Auto-Encoder 不能直接用来生成

最直观的想法是先训一个*自编码器（Auto-Encoder, AE）*：
- 编码器 $E$ 把高维图像 $x$ 压缩成低维隐向量 $z$；
- 解码器 $D$ 再把 $z$ 还原成重建图像 $hat(x)$；
- 训练时最小化重构误差 $norm(x - hat(x))^2$。

#doc-figure(
  "vae-ae-arch.png",
  [经典 Auto-Encoder（自编码器）架构：Encoder 将高维图像压缩为低维 Code，Decoder 再将其还原回原始图像。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

那能不能训完 AE 之后扔掉编码器，在隐空间里随机采一个向量 $z$ 扔给解码器，让它画一张新图？*答案是不行的。*

原因在于：AE 给每张训练图片映射出来的都是隐空间里一个个*孤立的确定点*。解码器只见过训练样本对应的那些离散点，点与点之间的广大空白区域它从未学过——随机采样大概率会落进这些空白“空洞”里，解码出来的依然是扭曲或无意义的噪声。

#doc-figure(
  "vae-ae-holes.png",
  [普通 Auto-Encoder 的隐空间只覆盖训练样本对应的离散点，从空白区域随机采样无法解码出合理图像。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

== VAE 的核心思想：从“映射成点”到“映射成分布”

*变分自编码器（Variational Autoencoder, VAE）*的突破非常巧妙：不再让编码器把一张图片映射成一个确定点，而是映射成一个*高斯分布* $cal(N)(mu(x), op("diag")(sigma^2 (x)))$，然后从这个分布中随机采样一个 $z$ 送入解码器，要求还原出原图。

这样一来，隐空间的性质发生了根本变化：

1. *局部连续与语义插值：* 原来只对应一个点，现在对应一片区域。当两张不同人脸对应的分布发生重叠时，落在重叠区的点在训练时会被要求同时靠近两张人脸的特征——推理时从这里采样，就能自然生成一张*兼具两者特征、训练集中从未出现过的新人脸*。

#doc-figure(
  "vae-overlap-interpolation.png",
  [VAE 将每张图片编码为一个分布，两个分布的重叠区域采样出的点兼具两张样本的特征，从而生成训练集中不存在的新人脸。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

2. *用标准正态分布把所有区域“聚拢”起来：* 如果放任每个样本的 $mu$ 和 $sigma$ 自由漂移，不同样本的分布还是会散落在隐空间各处，中间仍然留有大片空白，或者方差缩成 0 退化成普通 AE。因此 VAE 引入正则约束，把每个样本编码出的分布都拉向同一个标准正态先验 $p(z) = cal(N)(0, I)$，让有效编码紧密填充在原点附近——这样推理时直接从 $cal(N)(0, I)$ 采样，落点几乎总能对应有意义的图像。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "doc-figure-wide"))[
      #html.elem("div", attrs: (class: "screenshot-comparison"))[
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[未约束时：各分布散落，仍有空白]
          #image("vae-scattered-latent.png", width: 100%)
        ]
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #html.elem("p", attrs: (class: "screenshot-label"))[加入 KL 正则：向标准正态聚拢]
          #image("vae-standard-normal.png", width: 100%)
        ]
      ]
      #html.elem("figcaption")[左：若不加正则，各样本编码出的分布散落各处、难以覆盖隐空间；右：通过 KL 散度调整均值与方差，将分布聚拢到标准正态先验 $cal(N)(0, I)$ 附近（实现时神经网络常输出对数方差 $log sigma^2$，再取指数保证方差恒正）。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。]
    ]
  } else {
    figure(
      grid(
        columns: (1fr, 1fr),
        gutter: 10pt,
        image("vae-scattered-latent.png", width: 100%),
        image("vae-standard-normal.png", width: 100%),
      ),
      caption: [未加 KL 约束（左）与拉向标准正态先验（右）的隐空间分布对比。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
    )
  }
}

== 概率符号与重参数化技巧

=== 核心符号定义

- $p(z) = cal(N)(0, I)$：隐变量的先验分布；
- $p_theta (x | z)$：解码器（生成模型），给定隐变量 $z$ 生成图像 $x$ 的条件分布；
- $p_theta (z | x) = frac(p_theta (x | z) p(z), p_theta (x))$：真实后验分布。因为分母边缘似然 $p_theta (x) = integral p_theta (x | z) p(z) dif z$ 难以积分计算，真实后验无法直接求解；
- $q_phi (z | x) = cal(N)(z; mu_phi (x), op("diag")(sigma_phi^2 (x)))$：编码器（变分近似后验），用神经网络参数 $phi$ 来逼近真实后验 $p_theta (z | x)$。

#doc-figure(
  "vae-prob-mapping.png",
  [概率符号与网络结构的对应关系：左侧编码器定义近似后验 $q_phi (z | x)$，中间潜空间对齐先验 $p(z)$，右侧解码器定义生成似然 $p_theta (x | z)$。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

=== 反向传播难题与重参数化（Reparameterization Trick）

普通 AE 的隐向量是确定性算出来的，梯度可以直接从解码器传回编码器。但 VAE 的编码器输出的是均值 $mu$ 和方差 $sigma^2$，随后需要*随机采样* $z ~ cal(N)(mu, sigma^2)$——随机采样节点本身无法直接对 $mu, sigma$ 求导，导致重构损失的梯度断在了采样这一步。

#doc-figure(
  "vae-sampling-grad-break.png",
  [未经重参数化时，重构损失的反向传播梯度会在随机采样节点处中断，无法更新编码器参数 $phi$。出处：个人学习笔记示意图。],
)

*重参数化技巧*把“随机性”从计算图的参数路径里剥离出来：先从固定分布独立采样一个标准高斯噪声 $epsilon ~ cal(N)(0, I)$，再通过确定性仿射变换构造隐变量：

$ z = mu_phi (x) + sigma_phi (x) dot.o epsilon, quad epsilon ~ cal(N)(0, I) $

此时 $z$ 对 $mu_phi$ 和 $sigma_phi$ 都是光滑可微的，梯度就能畅通无阻地反向传播回编码器。

== ELBO 与 VAE 损失函数的数学推导

我们的终极目标是最大化训练数据的对数似然 $log p_theta (x)$。引入任意近似后验分布 $q_phi (z | x)$，利用贝叶斯恒等式可以将其严格拆成两项：

$
  log p_theta (x)
  &= integral q_phi (z | x) log p_theta (x) dif z \
  &= integral q_phi (z | x) log frac(p_theta (x, z), p_theta (z | x)) dif z \
  &= integral q_phi (z | x) log (frac(p_theta (x, z), q_phi (z | x)) dot frac(q_phi (z | x), p_theta (z | x))) dif z \
  &= underbrace(integral q_phi (z | x) log frac(p_theta (x, z), q_phi (z | x)) dif z, "ELBO" (theta, phi; x))
   + underbrace(D_"KL" (q_phi (z | x) || p_theta (z | x)), >= 0)
$

因为 KL 散度恒非负，所以第一项是 $log p_theta (x)$ 的*证据下界（Evidence Lower Bound, ELBO）*。最大化 ELBO 不仅能抬高数据似然下界，还会顺带压低 $D_"KL" (q_phi (z | x) || p_theta (z | x))$，让近似后验越来越贴近真实后验。

将联合分布展开为 $p_theta (x, z) = p_theta (x | z) p(z)$，ELBO 可以写成极其优雅的两项：

$
  "ELBO"(theta, phi; x)
  = bb(E)_(z ~ q_phi (z | x))[log p_theta (x | z)]
    - D_"KL" (q_phi (z | x) || p(z))
$

取负号即得到最小化的 *VAE 损失函数*（第一项为重构损失 $cal(L)_"rec"$，第二项为 KL 正则项 $cal(L)_"KL"$）：

$
  cal(L)_"VAE"
  = underbrace(-bb(E)_(z ~ q_phi (z | x)) [log p_theta (x | z)], cal(L)_"rec")
  + underbrace(D_"KL" (q_phi (z | x) || p(z)), cal(L)_"KL")
$

#doc-figure(
  "vae-loss-overview.png",
  [VAE 两项损失在结构上的直观落点：上方对比输入与重建图像得到重构损失 $cal(L)_"rec"$，下方约束潜空间分布贴近标准正态得到分布相似损失 $cal(L)_"KL"$。出处：B 站 UP 主 RethinkFun《VAE 算法讲解（BV1xFxMz1EMS）》。],
)

=== 高斯 KL 散度的闭式解

当 $q_phi (z | x) = cal(N)(mu, op("diag")(sigma^2))$、$p(z) = cal(N)(0, I)$ 且隐空间维度为 $d$ 时，将高斯概率密度代入 $D_"KL" (q || p) = integral q(z) log frac(q(z), p(z)) dif z$ 逐维积分展开：

1. 第一部分（$q$ 的负熵）：
   $ integral q(z_j) log q(z_j) dif z_j = -frac(1, 2) log(2 pi e sigma_j^2) = -frac(1, 2) (1 + log(2 pi) + log sigma_j^2) $
2. 第二部分（交叉项）：
   $ -integral q(z_j) log p(z_j) dif z_j = frac(1, 2) log(2 pi) + frac(1, 2) bb(E)_q [z_j^2] = frac(1, 2) log(2 pi) + frac(1, 2)(mu_j^2 + sigma_j^2) $
3. 两部分相加，常数 $frac(1, 2) log(2 pi)$ 恰好消掉，对所有 $d$ 个维度求和即得经典闭式解：

$
  D_"KL" (cal(N)(mu, op("diag")(sigma^2)) || cal(N)(0, I))
  = -frac(1, 2) sum_(j=1)^d (1 + log sigma_j^2 - mu_j^2 - sigma_j^2)
$

在像素重构假设为各向同性高斯时，重构项退化为均方误差（MSE），因此实践中常见的完整 VAE 损失就是：

$
  cal(L)_"VAE" = norm(x - hat(x))^2 - frac(1, 2) sum_(j=1)^d (1 + log sigma_j^2 - mu_j^2 - sigma_j^2)
$

#note-box("两项损失之间的博弈")[
  VAE 的训练本质上是两个力量在拉扯：
  - *重构损失 $cal(L)_"rec"$* 希望不同图片映射到差异明显、方差很小的区域，这样解码器才能分清谁是谁、精准还原细节；
  - *KL 散度 $cal(L)_"KL"$* 希望每张图片的后验都贴近同一个 $cal(N)(0, I)$，保证隐空间连续、没有空洞。

  如果只靠 VAE 自己直接生成图像，这种折中往往会让像素级细节偏模糊；但在现代视觉生成体系里，VAE 找到了最适合它的历史定位——*充当潜空间编解码器*。
]

== 在现代视觉生成体系中的位置

在 Stable Diffusion（Latent Diffusion Models）、SD3、FLUX 乃至视频生成模型里，VAE 不再直接负责“从纯噪声一步画图”，而是被用作*前端压缩器与后端还原器*：

- *训练时：* 先用冻结的 VAE Encoder 把高分辨率图像 $x$（如 $512 times 512 times 3$）压缩成低维潜变量 $z_0$（如 $64 times 64 times 4$），把像素空间冗余的高频噪声剥离掉，只保留语义和空间布局；
- *生成时：* 让更擅长建模复杂分布的 *DDPM* 或 *Flow Matching* 在这个低维潜空间里把高斯噪声逐步去噪成干净的 $z_0$，最后交由 VAE Decoder 一次性还原成高清像素图像。

有了紧凑平滑的潜空间之后，下一个核心问题就是：*在这个空间里，如何稳定且高质量地把噪声一步步变成目标分布？* 这正是下一章 DDPM 要解决的问题。

== 参考与导航

- B 站 UP 主 *RethinkFun*：#link("https://www.bilibili.com/video/BV1xFxMz1EMS")[VAE 算法讲解（变分自编码器 Variational Auto-Encoder）]
- 相关参考视频：#link("https://www.bilibili.com/video/BV1Y8mtBpEUi")[BV1Y8mtBpEUi]
- 下一章：#link("../ddpm/")[2. DDPM：去噪扩散概率模型 →]
