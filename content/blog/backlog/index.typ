#import "../../../config.typ": template
#import "../../_components.typ": icon

#show: template.with(title: "补坑手记")

#let sections = (
  games: ("游戏", "难忘的关卡、剧情和通关感想。"),
  movies: ("电影", "散场后还记得的镜头和台词。"),
  series: ("电视剧", "从第一集到大结局，聊聊剧里的人。"),
  anime: ("动漫", "追过的番、看过的漫画和想重温的片段。"),
  books: ("书籍", "划过线的句子和合上书后的想法。"),
)

#let journal-link(path, title, summary: none) = html.div(
  class: "journal-link",
  html.a(href: path, html.span[
    #html.strong[#title]
    #if summary != none { html.small[#summary] }
  ] + icon("arrow")),
)

// 分类页可以直接写正文，也可以用 journal-link 列出独立的作品手记。
#let category(key, body) = {
  let (name, intro) = sections.at(key)
  template(title: name + " · 补坑手记")[
    #html.a(class: "back-link", href: "/xiaoxu/blog/backlog/")[← 返回补坑手记]
    #heading(level: 1)[#name]
    #html.p[#intro]
    #if body == [] {
      html.div(class: "journal-empty")[还没有发表手记。]
    } else {
      body
    }
  ]
}

#let spoiler(body) = html.details(class: "journal-spoiler")[
  #html.summary[以下内容涉及剧透]
  #body
]

#let review(key, title, subtitle: none, body) = {
  let name = sections.at(key).first()
  template(title: title)[
    #html.a(class: "back-link", href: "/xiaoxu/blog/backlog/" + key + "/")[← 返回#name]
    #heading(level: 1, outlined: false)[#title]
    #if subtitle != none { html.p(class: "article-subtitle")[#subtitle] }
    #body
  ]
}

#html.a(class: "back-link", href: "/xiaoxu/blog/")[← 返回 Blog]

= 补坑手记

有时候刚看完一部电影就想写两句，有时候游戏通关了很久，才想聊聊当初的某个选择。

#html.nav(class: "journal-index", aria-label: "手记分类", {
  for (key, (name, intro)) in sections.pairs() {
    journal-link(key + "/", name, summary: intro)
  }
})
