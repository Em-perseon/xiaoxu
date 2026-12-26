#import "../../../config.typ": template, tufted
#import "../../_components.typ": topic-list, guide-topics, section-cover

#show: template.with(
  title: "技术文档",
)

#section-cover("技术文档", "station", "docs")

#topic-list("漫游指南", "/xiaoxu/docs/technical-docs/", guide-topics)
