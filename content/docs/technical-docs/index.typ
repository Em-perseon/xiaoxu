#import "../../../config.typ": template, tufted

#show: template.with(
  title: "技术文档",
)

#html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/"))[← 返回 Docs]

= 技术文档

#import "../../_components.typ": topic-list, guide-topics
#topic-list("漫游指南", "/xiaoxu/docs/technical-docs/", guide-topics)
