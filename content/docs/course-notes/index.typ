#import "../../../config.typ": template, tufted

#import "../../_components.typ": courses, entry, section-cover

#show: template.with(title: "课程笔记")

#section-cover("课程笔记", "homer", "docs")

#html.nav(class: "entries", aria-label: "课程专题", {
  for (path, name, description) in courses {
    entry(path, name, description)
  }
})
