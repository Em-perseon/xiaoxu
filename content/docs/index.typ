#import "../../config.typ": template, tufted
#import "../_components.typ": page-title, painting, group-heading, guides, entry

#show: template.with(title: "Docs")

#painting("school")
#page-title("Docs")[上课和自学时攒下的学习笔记。]

#group-heading("漫游指南")
#guides

#group-heading("分类浏览")
#html.nav(class: "entries", aria-label: "文档分类", {
  entry("course-notes/", "课程笔记", "AI Agents、人工智能与经管研究等")
  entry("technical-docs/", "技术文档", "大语言模型、AI Infra、视觉生成与强化学习")
  entry("reading-notes/", "阅读记录", "读书笔记与摘录")
  entry("writing-example/", "写作示例", "Typst 排版、插图、边注与脚注")
})
