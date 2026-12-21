#import "../index.typ": template, tufted

#show: template.with(title: "小镇做题家")

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/blog/"))[← 返回 Blog]
  }
}

= 小镇做题家

深度用了 GPT-6.3 Astra 一段时间，整个人越来越割裂。哪怕只是今年上半年和下半年之间，都像是隔了一道巨大的技术鸿沟。上半年对未来和科研还带着点“人定胜天”的劲头，觉得只要肯下功夫，总能发得出 pub；可一进下半年，看着美国大厂一个接一个放出新模型，连千禧难题都被拿下了，我是真有点瘫坐眩晕麻了——在真正的业界巨无霸面前，那种无力感铺天盖地。上半年还跟朋友打趣，说大厂随便漏点边角料出来就够我们发好几篇文章；现在回头看，还真不是玩笑。极强的通用基模仿佛正在把一切都碾过去：不管是做 harness、做理论还是做具身，在一个足够强的通用模型面前似乎都算不上什么，因为它自己就能把这些能力一股脑吞进去。（难怪都说去基模厂实习的人才是真巨佬，他们做的才是真正的 AGI。）

上半年还在拿“大睡、大水、薄肌”当段子调侃，现在越琢磨越觉得挺有道理。智力平权之后，真正只属于我们自己的领地，好像也就剩这副身体了。最近刷到不少关于#link("https://www.bilibili.com/video/BV1rpUVzyENc")[做题王]的视频，看得特别有共鸣。在 AI 时代之前，自己又何尝不是一路这么走过来的呢？高中的压轴题，大学的微积分、概率论、线性代数，闷头刷题就行了。可现在这些你可以通通不懂——只要有一张嘴、能跟 skydive 对话，有审美就能当前端程序员，有玩法点子就能做游戏开发者，有脚本想法也能当视频创作者，全都不在话下（唯一门槛大概就是得充个 Pro 会员）。这不得不提到xQc了，之前只是关于看到他的一些关于csgo的切片，其实不太了解这个主播，但他最近也开始vibe coding了，就是这样一个可能连基本的计算机的知识都不懂的人，他开通了claude，他只要在直播间对着claude说，swarm it！，一群subagents就能开始帮他干活，然后他应该是第一个大主播开始在直播间干这个事情的人，随着直播间的爆火，tibo和potato姐也来了，tibo给他了无限额度，potato教他如何做游戏，拥有了无限额度的xQc更是想要做什么就能得到什么，他也开始知道要如何说一个详细的prompt，以及如何去调整，以及知道用git管理。可能看完一乐呵之后，会有一种割裂和无力感：我们过去引以为傲的做题和刷题，在 AI 面前几乎是一瞬间就被抹平了。就是他可以是一个没接受过相关教育的人，但在ai的帮助下，他就可以做到，只要他有无限额度，只要他有想法，就好像我们过去的十几年的教育像是玩一样。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "doc-figure"))[
      #html.elem("div", attrs: (class: "screenshot-comparison"))[
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #image("xqc-token-genius.jpg", width: 100%, alt: "xQc 梗图：天才就是 1% 的灵感加 99% 的 token")
        ]
        #html.elem("div", attrs: (class: "screenshot-comparison-item"))[
          #image("xqc-ai-ghost-human.jpg", width: 100%, alt: "xQc 直播截图梗图：晚了兄弟晚了，AI 把鬼变成人，字幕为我再去学点东西读几本书")
        ]
      ]
      #html.elem("figcaption")[1% 的灵感加 99% 的 token——看着挺乐呵，笑完又忍不住琢磨半天。]
    ]
  } else {
    figure(
      grid(
        columns: (1fr, 1fr),
        gutter: 10pt,
        image("xqc-token-genius.jpg", width: 100%),
        image("xqc-ai-ghost-human.jpg", width: 100%),
      ),
      caption: [1% 的灵感加 99% 的 token],
    )
  }
}

但转念又想了想，有一样东西——虽然以后说不定也会被 AI 攻克，但至少眼下还算留给人的——那就是创造性。还是拿上面那个#link("https://www.bilibili.com/video/BV1rpUVzyENc")[做题王]视频来说，哪怕画面本身也是 AI 生成的，可整条片子的意境、运镜编排和 BGM 踩点里，能清清楚楚看到创作者藏在背后的小心思；这种味道，目前还不是 AI 脱离人类指导就能自己拿出来的。做 research 时也有同样的体会：AI 随手就能甩给我十几二十个 idea，可扫一眼就会发现，大半都挺扯、也没什么真用。就像之前想过的那样，哪怕 AI 已经能解出千禧难题，可要是让它自己提出一个堪比千禧难题级别的研究问题，它依然很难做到。它缺的还是人类那种带着直觉的 insight，毕竟归根结底它仍是在已有资料里训练和拟合；以后能不能真正涌现出“灵光一闪”我说不准，但至少现在还不行。（当然，要是哪天 O 家或 A 家把一批顶尖学者拉在一起，不断蒸馏他们的思考过程，搞出一个专门做 research 的模型，那倒真说不好了。）

以前嘴上总挂着“走一步看一步”，其实心里对未来多少还是有憧憬、有规划的；现在倒真是彻底走一步看一步了，压根想象不出明年会是什么光景。上半年用的还是 GPT-5.5，下半年转眼就到了 GPT-6.3 Astra，中间满打满算才九、十个月。到了 2027 年，怕是还要再井喷一波，现有的评价体系只会被进一步压垮（其实眼下就已经崩得差不多了）。未来的世界到底会变成什么样，我真不知道了。

#context {
  if target() == "html" {
    html.elem("figure", attrs: (class: "doc-figure-compact"))[
      #image("prank-28-years-ai.jpg", width: 100%, alt: "梗图：[整人大挑战] 骗他们去学校整整 28 年，然后用 AI 代替他们")
      #html.elem("figcaption")[最后用一张最近看一次绷不住一次的图收个尾吧。]
    ]
  } else {
    figure(
      image("prank-28-years-ai.jpg", width: 65%),
      caption: [最后用一张最近看一次绷不住一次的图收个尾吧。],
    )
  }
}