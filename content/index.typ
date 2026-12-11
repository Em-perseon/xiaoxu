#import "../config.typ": template, tufted

#show: template.with(
  title: "Home",
)

#html.elem("div", attrs: (class: "home-page"))[
  #html.elem("div", attrs: (class: "home-hero"))[
    #html.elem("div", attrs: (class: "home-hero-text"))[
      #html.elem("h1", attrs: (class: "home-name"))[Xiaoxu]
      #html.elem("p", attrs: (class: "home-tagline"))[想做一个不一样的商科生 · 天天开心]
    ]
    #html.elem(
      "img",
      attrs: (
        class: "home-avatar",
        src: "/xiaoxu/assets/avatar.png",
        alt: "Xiaoxu 头像",
        width: "96",
        height: "96",
      ),
    )
  ]

  #html.elem("div", attrs: (class: "home-intro"))[
    #html.elem("p")[你好，我是 Xiaoxu。这里是我的个人小站，用来放学技术时慢慢整理的#link("/xiaoxu/docs/")[文档与课程笔记]，也在 #link("/xiaoxu/blog/")[Blog] 里随手记点论文随看、折腾记录和日常想法。]
    #html.elem("p")[学习之外最大的爱好是听音乐——最喜欢的乐队是 Imagine Dragons（梦龙），常听的歌手几乎每年都会换。平时看番也比较杂，推理悬疑、热血漫、搞笑日常都看，偏爱带一点反乌托邦气质的作品；偶尔也会打打游戏，顺手往#link("/xiaoxu/blog/backlog/")[补坑清单]里塞新坑。]
  ]

  #html.elem("div", attrs: (class: "home-group"))[
    #html.elem("div", attrs: (class: "home-group-head"))[
      #html.elem("span", attrs: (class: "home-kicker"))[漫游指南]
      #html.elem("a", attrs: (class: "home-group-more", href: "/xiaoxu/docs/"))[全部文档 →]
    ]
    #html.elem("nav", attrs: (class: "home-list", aria-label: "漫游指南"))[
      #html.elem("a", attrs: (href: "/xiaoxu/docs/technical-docs/llm/"))[#html.elem("span", attrs: (class: "home-list-title"))[大语言模型的漫游指南]#html.elem("span", attrs: (class: "home-list-sub"))[RAG · 强化学习 · 智能体记忆 · 企业本体]]
      #html.elem("a", attrs: (href: "/xiaoxu/docs/technical-docs/cv-generative/"))[#html.elem("span", attrs: (class: "home-list-title"))[视觉生成模型的漫游指南]#html.elem("span", attrs: (class: "home-list-sub"))[VAE · DDPM · Flow Matching · DiT · CLIP]]
    ]
  ]

  #html.elem("div", attrs: (class: "home-group"))[
    #html.elem("div", attrs: (class: "home-group-head"))[
      #html.elem("span", attrs: (class: "home-kicker"))[最近写下]
      #html.elem("a", attrs: (class: "home-group-more", href: "/xiaoxu/timeline/"))[完整时间线 →]
    ]
    #html.elem("nav", attrs: (class: "home-list", aria-label: "最近写下"))[
      #html.elem("a", attrs: (href: "/xiaoxu/docs/technical-docs/llm/enterprise-ontology/"))[#html.elem("span", attrs: (class: "home-list-title"))[企业级 Agent 与本体模型（Ontology）]#html.elem("span", attrs: (class: "home-list-date"))[2026 · 12 · 11]]
      #html.elem("a", attrs: (href: "/xiaoxu/blog/sense-of-order/"))[#html.elem("span", attrs: (class: "home-list-title"))[关于秩序感]#html.elem("span", attrs: (class: "home-list-date"))[2026 · 12 · 10]]
      #html.elem("a", attrs: (href: "/xiaoxu/docs/technical-docs/cv-generative/"))[#html.elem("span", attrs: (class: "home-list-title"))[视觉生成模型的漫游指南]#html.elem("span", attrs: (class: "home-list-date"))[2026 · 12 · 10]]
      #html.elem("a", attrs: (href: "/xiaoxu/blog/first-steps-in-design-science-research/"))[#html.elem("span", attrs: (class: "home-list-title"))[初入 Design Science Research 有感]#html.elem("span", attrs: (class: "home-list-date"))[2026 · 11 · 25]]
      #html.elem("a", attrs: (href: "/xiaoxu/blog/inspiration-from-experiments/"))[#html.elem("span", attrs: (class: "home-list-title"))[做实验有感]#html.elem("span", attrs: (class: "home-list-date"))[2026 · 11 · 19]]
    ]
  ]

  #html.elem("div", attrs: (class: "home-connect"))[
    #html.elem("span", attrs: (class: "home-kicker"))[找到我]
    #html.elem("div", attrs: (class: "home-social"))[
      #html.elem("a", attrs: (href: "https://github.com/Em-perseon", target: "_blank", rel: "noopener noreferrer"))[GitHub]
      #html.elem("span", attrs: (class: "home-social-sep"))[·]
      #html.elem("a", attrs: (href: "https://steamcommunity.com/profiles/76561199195950873", target: "_blank", rel: "noopener noreferrer"))[Steam]
      #html.elem("span", attrs: (class: "home-social-sep"))[·]
      #html.elem("details", attrs: (class: "home-qr"))[
        #html.elem("summary")[WeChat]
        #html.elem("div", attrs: (class: "home-qr-card"))[
          #html.elem("img", attrs: (src: "/xiaoxu/assets/wechat-qr.jpg", alt: "WeChat 二维码"))
        ]
      ]
      #html.elem("span", attrs: (class: "home-social-sep"))[·]
      #html.elem("details", attrs: (class: "home-qr"))[
        #html.elem("summary")[QQ]
        #html.elem("div", attrs: (class: "home-qr-card"))[
          #html.elem("img", attrs: (src: "/xiaoxu/assets/qq-qr.jpg", alt: "QQ 二维码"))
        ]
      ]
    ]
  ]
]
