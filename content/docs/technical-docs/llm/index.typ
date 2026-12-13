#import "../../../index.typ": template, tufted

#import "../../../_components.typ": entry

#show: template.with(title: "大语言模型的漫游指南")

#html.elem("a", attrs: (class: "back-link", href: "/xiaoxu/docs/technical-docs/"))[← 返回技术文档]

= 大语言模型的漫游指南

#html.nav(class: "entries", aria-label: "大语言模型专题", {
  entry("rag/", "search", "检索增强生成（RAG）", "索引、检索、重排序与生成")
  entry("reinforcement-learning/", "chart", "强化学习入门", "价值函数、策略梯度与 Actor-Critic")
  entry("agent-memory/", "stack", "智能体记忆系统", "记忆类型与记忆架构")
  entry("enterprise-ontology/", "graph", "企业级 Agent 与本体模型（Ontology）", "从知识图谱到企业本体")
})
