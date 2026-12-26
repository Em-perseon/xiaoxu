#import "../../config.typ": template, tufted
#import "../_components.typ": page-title, painting, group-heading, guides, guide-topics, guide-limit, topic-list, courses

#show: template.with(title: "Docs")

#painting("school")
#page-title("Docs")[上课和自学时攒下的学习笔记。]

#html.div(class: "directory")[
  #group-heading("漫游指南", href: if guide-topics.len() > guide-limit { "technical-docs/" }, more: "全部指南")
  #guides

  #group-heading("课程笔记", href: "course-notes/", more: "全部课程")
  #topic-list("课程笔记", "course-notes/", courses, limit: 4)

  #html.footer[#html.a(href: "writing-example/")[Typst 写作示例]]
]
