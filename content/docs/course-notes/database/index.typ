#import "../../../../config.typ": template

#show: template.with(title: "数据库概论")

#html.a(class: "back-link", href: "/xiaoxu/docs/course-notes/")[← 返回课程笔记]

= 数据库概论

大二下学期的课程笔记，沿用当时的章号。SQL 例题在第三章，MySQL 的常用操作放在最后。部分代码是课堂速记，可能有笔误。

#html.nav(class: "section-index", aria-label: "课程章节")[
  #html.a(href: "introduction/")[#html.span[第一章　绪论] #html.b[→]]
  #html.a(href: "relational-database/")[#html.span[第二章　关系数据库] #html.b[→]]
  #html.a(href: "sql/")[#html.span[第三章　关系数据库标准语言 SQL] #html.b[→]]
  #html.a(href: "relational-theory/")[#html.span[第六章　关系数据理论] #html.b[→]]
  #html.a(href: "recovery-and-concurrency/")[#html.span[第八章　数据库恢复和并发控制技术] #html.b[→]]
  #html.a(href: "mysql/")[#html.span[MySQL 数据库] #html.b[→]]
]
