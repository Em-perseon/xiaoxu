#import "../../../../config.typ": template
#import "../../../_components.typ": chapter-list, guide-index

#let title = "大语言模型的漫游指南"
#let book = "https://arxiv.org/html/2606.24937v2"
#show: template.with(title: title)

#guide-index(title, "astronomer")[
  == 专题选读

  本系列参考 Haggai Roitman 的#link(book)[《The Hitchhiker’s Guide to Agentic AI: From Foundations to Systems》]，围绕大语言模型与智能体系统展开。各专题按原书的知识脉络组织，部分章节有所取舍，并结合个人研究兴趣作适当延伸。

  #chapter-list("大语言模型专题", (
    ("reinforcement-learning/", "强化学习入门", "价值估计与策略优化"),
    ("rag/", "检索增强生成（RAG）", "检索、重排序与生成"),
    ("agent-memory/", "智能体记忆系统", "记忆的写入、检索与更新"),
    ("enterprise-ontology/", "企业级 Agent 与本体模型（Ontology）", "业务对象、关系与操作权限"),
  ))
]
