#import "../../../../../config.typ": template, tufted

#show: template.with(
  title: "vLLM 与 PagedAttention：像操作系统一样管显存",
)

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/ai-infra/"))[← 返回大模型 Infra 的漫游指南]
  }
}

#heading(level: 1, outlined: false)[6. vLLM 与 PagedAttention：像操作系统一样管显存]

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

== 推理服务的隐形杀手：KV Cache 显存碎片

在前几章我们看到，KV Cache 是大模型自回归推理的显存大户。就算用了 GQA、MLA 和量化把单个 Token 的 KV Cache 压得很小，一旦把模型放到线上提供高并发推理服务，传统推理框架（如早期 PyTorch / HuggingFace / FasterTransformer）依然会撞上一堵极其荒谬的墙：*KV Cache 显存的实际利用率竟然只有 20%–40%！*

为什么超过一半甚至八成的显存被白白浪费了？根源在于传统框架要求每个请求的 KV Cache 必须存放在*一整块连续的物理显存*里。而由于生成开始前谁也不知道模型最终会吐出多少个 Token，系统只能悲观地*按照最大允许序列长度（如 2048 或 4096 Token）一次性预分配一大块连续显存*。这直接制造了三类严重浪费：

1. *预分配但永远用不到（内部碎片）：* 假设给请求预留了 1000 个 Token 的空间，结果模型说到第 100 个 Token 就输出 `<EOS>` 结束了，剩下 900 个槽位在请求存活期间一直白占着不放；
2. *预分配但尚未用到（保留浪费）：* 哪怕请求最终真的能生成到 1000 个 Token，在刚生成第 50 个 Token 时，后面 950 个槽位也被提前锁死，别的新请求根本借用不了；
3. *显存间隔碎片（外部碎片）：* 不同请求长度各异、不断申请和释放，导致显存里散落着大量零碎空隙——明明加起来剩余显存还很充裕，却拼不出一整块足够大的*连续显存*来接纳下一个新请求。

这就把线上服务的并发 Batch Size 死死按在了地板上，GPU 算力明明还空着，吞吐量却怎么也上不去。

== PagedAttention：向操作系统借虚拟内存分页

vLLM 的作者敏锐地意识到：*“程序逻辑上希望看到连续内存，但物理内存又不想连续预分配以防碎片”*——这不就是几十年前操作系统（OS）已经完美解决过的*虚拟内存与分页（Virtual Memory & Paging）*问题吗！

#doc-figure(
  "os-virtual-memory.png",
  [操作系统的虚拟内存与页管理机制：Process 1 与 Process 2 的逻辑地址空间看似连续，但在物理内存上被切分成固定大小的 Page 离散存放，彻底消除外部碎片。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

vLLM 把这套经典思想原封不动搬进了 GPU 的 KV Cache 管理中，提出了 *PagedAttention*：

- 把整个物理 KV 显存池划成无数个固定大小的*物理块（KV Block）*，每个 Block 只装固定数量的 Token（例如每块存 4 个或 16 个 Token 的 $K, V$）；
- 每个请求的 KV Cache 在*逻辑上*依然是连续的一排逻辑 Block，并通过一张轻量的*块映射表（Block Table）*把逻辑 Block 映射到物理显存上任意离散的物理 Block。

#doc-figure(
  "paged-kv-blocks.png",
  [PagedAttention 对物理 KV Cache 的分页管理：Request 1 与 Request 2 不再需要连续大块显存，而是离散占用物理池中的固定大小 KV Block。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

=== 按需分配（On-Demand Allocation）如何运转

来看一个具体例子：假设每个 KV Block 容量为 4 个 Token，当前请求已经处理了 5 个 Token「中国 / 的 / 历史 / 非常 / 悠久」：

- 逻辑 Block 1 填满了前 4 个 Token，通过映射表指向物理 Block 1（已填充 4/4）；
- 第 5 个 Token「悠久」到来时，vLLM 才*按需申请*一块新的空闲物理块（物理 Block 3），填进 1 个槽位（已填充 1/4）；
- 至于逻辑 Block 3、Block 4？*此刻根本不分配任何物理显存*，直到物理 Block 3 彻底塞满 4 个 Token，系统才会去领下一块空闲物理 Block。

#doc-figure(
  "paged-attention-mapping.png",
  [单请求的逻辑 KV Cache → 映射表（Block Table）→ 物理显存 KV Cache：逻辑上连续的 Block 1 和 Block 2 映射到物理上不相邻的 Block 1 和 Block 3，其余未用块完全不占用物理显存。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

当多个请求同时涌入时，每个请求各自维护一张极小的映射表，所有请求的 KV Block 见缝插针地共享同一片物理显存池：

#doc-figure(
  "multi-request-blocks.png",
  [多请求并发共享物理 KV 池：左侧请求「中国的历史非常悠久」占用物理 Block 1、3，右侧请求「我喜欢学习数学和英语。」占用物理 Block 4、5，互不干扰且无需连续地址。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

算一笔账就明白威力有多大：

- *外部碎片彻底清零：* 因为所有物理 Block 尺寸完全一致，任何释放出来的空闲 Block 都能立刻被任意新请求复用；
- *内部碎片被封死在单个 Block 以内：* 每个请求最多只会在最后一块未填满的 Block 里浪费不到 1 个 Block（比如最多 3 个 Token 的槽位），而不是动辄几千个 Token。

结果立竿见影：*KV Cache 显存利用率从传统的 20%–40% 直接飙升至约 96%*，同等显卡上能同时服务的并发请求数与系统吞吐量成倍跃升。

#doc-figure(
  "paged-memory-utilization.png",
  [PagedAttention 三大核心收益：按需分配、按固定 Block 切分、虚拟内存式映射，将显存利用率从 20%–40% 拉升至 96%。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

== Sharing KV Blocks 与 Copy-on-Write（写时复制）

分页映射表不仅治好了显存碎片，还顺理成章解锁了一项极其实用的高阶能力——*跨序列 KV Block 共享（Prefix / Parallel Sampling / Beam Search Sharing）*。

现实推理场景中，大量请求共享完全相同的前缀：比如同一个 System Prompt、同一份长文档的多轮提问，或者对同一个问题并行采样多条回答（如 `n=2` 或 Beam Search）。如果把相同前缀的 KV Cache 存两份，显存白白翻倍。

借助 Block Table，两个逻辑序列可以直接把前几个逻辑 Block *指向同一组物理 KV Block*，并在每个物理 Block 上维护一个*引用计数（Reference Count）*：

#doc-figure(
  "kv-sharing-before-cow.png",
  [共享前缀阶段的 KV Block 映射：左右两条并行采样分支共享相同的输入「请把下边这句话翻译为英文：色即是空」，它们的逻辑 Block 1–4 指向完全相同的物理 Block 1、3、4、2，物理块引用计数均为 2。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

那么问题来了：当两条分支开始往后生成*不同*的下一个词时（例如左边打算在「空」后面生成 `Color`，右边打算生成 `Matter`），如果直接往共享的物理 Block 2 里写，岂不是把另一条分支的缓存覆盖污染了？

vLLM 再次祭出操作系统的经典绝招——*写时复制（Copy-on-Write, CoW）*：

1. 左边分支准备写入 `Color` 到自己的逻辑 Block 4 时，发现它指向的物理 Block 2 当前*引用计数为 2（$> 1$）*，说明别人也在共用这块物理内存，不能原地修改；
2. 于是系统立刻触发 *Copy-on-Write*：新申请一块空闲的物理 Block 5，把物理 Block 2 里已有的「空」拷进物理 Block 5，再把新词 `Color` 写入物理 Block 5；同时把左边分支的映射表改指向物理 Block 5（引用 = 1），并把物理 Block 2 的引用计数减 1（变为 1）；
3. 紧接着右边分支准备写入 `Matter` 时，检查物理 Block 2 的引用计数已经是 *1*（归自己独占），于是*无需拷贝、直接原地写入*即可！

#doc-figure(
  "kv-sharing-cow-result.png",
  [Copy-on-Write 完成后的最终状态：相同前缀（物理 Block 1、3、4）继续零冗余共享（引用 = 2），仅在分叉的最后一个块上分裂出物理 Block 5（`Color`）与物理 Block 2（`Matter`），空间开销降到最低。出处：B 站 UP 主 RethinkFun《vLLM》讲解。],
  cls: "doc-figure-wide",
)

#note-box("回看整条大模型 Infra 优化链")[
  把六章连起来看，你会发现 *KV Cache 的优化是一场跨层接力*：第 3 章的 *GQA / MLA* 从*算法与模型架构层*把单个 Token 的 KV 体积压到极致，第 5 章的 *量化* 从*数值表示层*压缩权重与缓存精度，而本章的 *vLLM PagedAttention* 从*系统与显存调度层*彻底消灭碎片并实现前缀共享——三层叠加，才撑起了今天长上下文、高并发的现代大模型推理服务。
]

#context {
  if target() == "html" {
    html.elem("nav", attrs: (class: "section-index", aria-label: "章节导航"))[
      #html.elem("a", attrs: (href: "../quantization/"))[#html.elem("span")[← 上一章：5. 模型量化：从基础映射到 LLM.int8()] #html.elem("b")[上一章]]
      #html.elem("a", attrs: (href: "../"))[#html.elem("span")[返回专题总览：大模型 Infra 的漫游指南] #html.elem("b")[回到目录　→]]
    ]
  }
}
