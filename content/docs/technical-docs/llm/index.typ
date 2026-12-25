#import "../../../../config.typ": template, tufted

#import "../../../_components.typ": chapter-list

#show: template.with(title: "大语言模型的漫游指南")

#context {
  if target() == "html" {
    html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/"))[← 返回技术文档]
  }
}

#heading(level: 1, outlined: false)[大语言模型的漫游指南]

== 推荐阅读顺序

#chapter-list("大语言模型专题", (
  ("rag/", "检索增强生成（RAG）", "索引、检索、重排序与生成"),
  ("reinforcement-learning/", "强化学习入门", "价值函数、策略梯度与 Actor-Critic"),
  ("agent-memory/", "智能体记忆系统", "记忆类型与记忆架构"),
  ("enterprise-ontology/", "企业级 Agent 与本体模型（Ontology）", "从知识图谱到企业本体"),
))
