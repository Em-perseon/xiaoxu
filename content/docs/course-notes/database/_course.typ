#import "../../../../config.typ": template

#let note(title, sql: false, toc: true, body) = template(title: title + " · 数据库概论")[
  #html.elem("link", attrs: (rel: "stylesheet", href: "/xiaoxu/assets/course-notes/database/notes.css"))
  #html.a(class: "back-link database-note", href: "../")[← #if sql [返回第三章 · SQL] else [返回数据库概论]]
  #heading(level: 1, outlined: false, title)
  #if toc { outline(title: [目录], depth: 2) }
  #body
]

#let diagram(file, alt, width, caption: none) = {
  let src = "/xiaoxu/assets/course-notes/database/" + file + ".webp"
  html.elem("figure", attrs: (class: "database-figure",))[
    #html.a(href: src)[
      #html.elem("img", attrs: (src: src, width: str(width), alt: alt, loading: "lazy"))
    ]
    #if caption != none { html.elem("figcaption", caption) }
  ]
}
