#import "../../../config.typ": template, tufted
#import "../../_components.typ": section-cover

#show: template.with(
  title: "阅读记录",
)

#section-cover("阅读记录", "homer", "docs")

#html.elem("nav", attrs: (class: "section-index", aria-label: "阅读记录"))[
  #html.elem("a", attrs: (href: "example/"))[#html.elem("span")[示例阅读记录] #html.elem("b")[→]]
]
