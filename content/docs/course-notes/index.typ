#import "../../../config.typ": template
#import "../../_components.typ": courses, topic-list, section-cover

#show: template.with(title: "课程笔记")

#section-cover("课程笔记", "homer", "docs")

#html.div(class: "directory")[
  #topic-list("课程笔记", "", courses)
]
