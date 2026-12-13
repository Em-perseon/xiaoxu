#import "../../../config.typ": template, tufted

#import "../../_components.typ": entry, still

#show: template.with(title: "课程笔记")

#still(3, "美绪和祐子一起走在街上")
#html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/"))[← 返回 Docs]

= 课程笔记

#html.nav(class: "entries", aria-label: "课程专题", {
  entry("cmu-ai-agents-fall-2026/", "code", "CMU 11-768 · AI Agents", "2026 秋季 · 工具使用与长上下文管理")
  entry("ai-and-management-research/", "graph", "人工智能与经管研究", "期中复习 · 从感知机到 LLM Agent")
  entry("advanced-econometrics/", "chart", "高级计量经济学", "尚未发布笔记")
  entry("advanced-microeconomics/", "book", "高级微观经济学", "尚未发布笔记")
})
