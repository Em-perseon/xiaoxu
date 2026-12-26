#import "../config.typ": template, tufted

#import "_components.typ": group-heading, guides, painting, portrait, social, recent

#import "timeline/_entries.typ": entries

#show: template.with(title: "Xiaoxu · Home")

#html.div(class: "home-page")[
  #painting("creation")
  #html.div(class: "profile")[
    #html.div(class: "identity")[
      #portrait
      #html.h1[Xiaoxu]
      #html.p(class: "tagline")[想做一个不一样的商科生 · 天天开心]
    ]
    #html.p(class: "intro")[人类你好，我是 Xiaoxu，这里是我的个人网站，我会在这里记录一些关于我的杂七杂八的东西，希望通过这些你对我有一个大概的印象，也欢迎你来和我沟通和交流。]
    #social
  ]

  #group-heading("最近写下", href: "/xiaoxu/timeline/", more: "完整时间线")
  #html.nav(class: "recent", aria-label: "最近写下", {
    let posts = entries.filter(item => item.home)
    for item in posts.slice(0, calc.min(5, posts.len())) {
      recent("/xiaoxu/" + item.path, item.title, item.date)
    }
  })

  #group-heading("漫游指南", href: "/xiaoxu/docs/", more: "全部文档")
  #guides
]
