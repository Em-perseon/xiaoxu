#import "../config.typ": template, tufted

#import "_components.typ": group-heading, guides, painting, portrait, social, recent

#show: template.with(title: "Xiaoxu · Home")

#html.div(class: "home-page")[
  #painting("creation")
  #html.div(class: "profile")[
    #html.div(class: "identity")[
      #portrait
      #html.h1[Xiaoxu]
      #html.p(class: "tagline")[想做一个不一样的商科生 · 天天开心]
    ]
    #html.div(class: "intro")[
      #html.p[上课和自学的笔记放在 #link("/xiaoxu/docs/")[Docs]。我在 #link("/xiaoxu/blog/")[Blog] 里聊论文、瞎折腾，也记点生活小事。]
      #html.p[爱听 Imagine Dragons，看番偏爱反乌托邦。看过、玩过、读过的，慢慢写进#link("/xiaoxu/blog/backlog/")[补坑手记]。]
    ]
    #social
  ]

  #group-heading("最近写下", href: "/xiaoxu/timeline/", more: "完整时间线")
  #html.nav(class: "recent", aria-label: "最近写下")[
    #recent("/xiaoxu/blog/small-town-test-taker", "小镇做题家", "2026-12-21")
    #recent("/xiaoxu/blog/family-and-marriage", "关于家庭与婚姻的一些思考", "2026-12-16")
    #recent("/xiaoxu/docs/technical-docs/ai-infra", "大模型 Infra 的漫游指南", "2026-12-12")
    #recent("/xiaoxu/docs/technical-docs/llm/enterprise-ontology", "企业级 Agent 与本体模型（Ontology）", "2026-12-11")
    #recent("/xiaoxu/blog/sense-of-order", "关于秩序感", "2026-12-10")
  ]

  #group-heading("漫游指南", href: "/xiaoxu/docs/", more: "全部文档")
  #guides
]
