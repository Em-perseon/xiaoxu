#import "../../../config.typ": template, tufted

#import "../../_components.typ": courses, entry, still

#show: template.with(title: "课程笔记")

#still(3, "美绪和祐子一起走在街上")
#html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/"))[← 返回 Docs]

= 课程笔记

#html.nav(class: "entries", aria-label: "课程专题", {
  for (path, name, description) in courses {
    entry(path, name, description)
  }
})
