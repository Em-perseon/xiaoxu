#import "../config.typ": template, tufted

#import "_components.typ": group-heading, guides, portrait, social, recent

#show: template.with(title: "Xiaoxu · Home")

#html.div(class: "home-page")[
  #html.div(class: "profile")[
    #html.div[
      #html.h1[Xiaoxu]
      #html.p(class: "tagline")[想做一个不一样的商科生 · #html.span[天天开心]]
    ]
    #portrait
    #html.div(class: "intro")[
      #html.p[你好，我是 Xiaoxu。这里有我学技术时整理的#link("/xiaoxu/docs/")[文档与课程笔记]。读论文、瞎折腾，还有生活里的小事，我都记在 #link("/xiaoxu/blog/")[Blog] 里。]
      #html.p[学习之外最爱听音乐。常听的歌手几乎年年换，最喜欢的乐队是 Imagine Dragons（梦龙）。看番口味很杂，推理悬疑、热血漫、搞笑日常都看，偏爱带点反乌托邦气质的作品。玩过的游戏、看过的影视和动漫、读过的书，慢慢写在#link("/xiaoxu/blog/backlog/")[补坑手记]里。]
    ]
    #social
  ]

  #group-heading("漫游指南", href: "/xiaoxu/docs/", more: "全部文档")
  #guides

  #group-heading("最近写下", href: "/xiaoxu/timeline/", more: "完整时间线")
  #html.nav(class: "recent", aria-label: "最近写下")[
    #recent("/xiaoxu/docs/technical-docs/ai-infra", "大模型 Infra 的漫游指南", "2026-12-12")
    #recent("/xiaoxu/docs/technical-docs/llm/enterprise-ontology", "企业级 Agent 与本体模型（Ontology）", "2026-12-11")
    #recent("/xiaoxu/blog/sense-of-order", "关于秩序感", "2026-12-10")
    #recent("/xiaoxu/docs/technical-docs/cv-generative", "视觉生成模型的漫游指南", "2026-12-10")
    #recent("/xiaoxu/blog/first-steps-in-design-science-research", "初入 Design Science Research 有感", "2026-11-25")
  ]
]
