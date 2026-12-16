#import "../../config.typ": template, tufted

#show: template.with(
  title: "Timeline",
)

#import "../_components.typ": page-title, still

#page-title("Timeline", art: still(5, "名乃拉开窗帘"))[按时间记录小站里的新变化。]

#html.elem("div", attrs: (class: "timeline"))[
  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-12-16"))[2026 · 12 · 16]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[关于家庭与婚姻的一些思考]
      #html.elem("p")[看完《章鱼哔的原罪》和在海底捞看到两桌家庭后的一点真实记录：聊了聊心里对理想伴侣与温暖家庭的向往，也诚实写下对生育成本、冷漠关系与柴米油盐的隐忧。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/family-and-marriage/")[阅读文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-12-12"))[2026 · 12 · 12]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[大模型 Infra 的漫游指南]
      #html.elem("p")[新开独立的 AI Infra 专题，围绕显存墙、带宽墙与算力墙，把分布式训练（DP / DDP / DeepSpeed ZeRO）、FlashAttention、KV Cache 与 MLA、MoE、模型量化（LLM.int8()）以及 vLLM（PagedAttention）串成完整的六章体系。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/ai-infra/")[阅读大模型 Infra 专题 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-12-11"))[2026 · 12 · 11]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[企业级 Agent 与本体模型（Ontology）]
      #html.elem("p")[在《大语言模型的漫游指南》下新增本体专题，梳理从 RAG / MCP / Skill 的局限、数据孤岛与知识图谱，到 Palantir 式现代企业本体如何作为 Agent 语义中间件落地。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/enterprise-ontology/")[阅读企业本体专题 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-12-10"))[2026 · 12 · 10]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[关于秩序感]
      #html.elem("p")[一次久违的自省：聊聊 AI 与短视频带来的时间碎片化，怀念曾经连贯充实的日子，也在新环境里试着慢慢找回自己的秩序感。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/sense-of-order/")[阅读文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-12-10"))[2026 · 12 · 10]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[视觉生成模型的漫游指南]
      #html.elem("p")[整理了这段时间学的 CV 生成模型脉络，顺便补齐了 CLIP 与 SDE 视角，把 VAE、DDPM、Score/SDE、Flow Matching、U-Net/DiT 到文生图条件控制串成了一个完整专题。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/cv-generative/")[阅读视觉生成专题 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-11-25"))[2026 · 11 · 25]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[初入 Design Science Research 有感]
      #html.elem("p")[刚开始接触 DSR 的一点想法：聊了聊对“理论驱动设计”的改观，也顺带想了想 AI 时代该怎么找真正有价值的研究问题。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/first-steps-in-design-science-research/")[阅读文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-11-19"))[2026 · 11 · 19]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[做实验有感]
      #html.elem("p")[不想再只把论文当故事会刷了，试着用 AI 把 Agent Harness 论文做成交互式 HTML 跑一遍，顺手记下一点关于工程与研究的随想。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/inspiration-from-experiments/")[阅读文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-11-09"))[2026 · 11 · 09]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[CMU AI Agents · 工具使用]
      #html.elem("p")[新增 Lecture 2 笔记，梳理工具调用、CodeAct、结构化输出、MCP、凭证管理与并行执行，配合图解和可展开的边注；边注图片支持点击放大。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/course-notes/cmu-ai-agents-fall-2026/tool-use/")[阅读工具使用笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-11-09"))[2026 · 11 · 09]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[CMU AI Agents · 长上下文管理]
      #html.elem("p")[新增 Lecture 3 笔记，从模型与 Harness 两层梳理长上下文训练、KV Cache、前缀复用、上下文压缩与长程任务评估，补充图表和推导边注。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/course-notes/cmu-ai-agents-fall-2026/long-context/")[阅读长上下文笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-10-30"))[2026 · 10 · 30]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[这是一个很好的时代，这也是一个很坏的时代]
      #html.elem("p")[从初识 ChatGPT 到用 AI 辅助科研，记录便利、感触与时代变化中的焦虑。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/best-and-worst-of-times/")[阅读文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-10-16"))[2026 · 10 · 16]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[优化强化学习与课程笔记排版]
      #html.elem("p")[完善 Actor-Critic、PPO、OPD 和人工智能与经管研究笔记的公式、步骤说明与示例排版。]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-10-15"))[2026 · 10 · 15]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[Actor-Critic 更新动画]
      #html.elem("p")[跟随机器人经历三轮回答，观看优势如何改变候选答案的概率，以及 Critic 如何逐轮校准预估。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/llm-actor-critic/")[查看 Actor-Critic 动画 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-10-15"))[2026 · 10 · 15]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[人工智能与经管研究]
      #html.elem("p")[新增人工智能与经管研究课程及期中复习笔记，涵盖神经网络、文本表示、Attention、Transformer、模型微调、RAG 与 Agent。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/course-notes/ai-and-management-research/")[阅读课程笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-10-02"))[2026 · 10 · 02]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[别只看 Agent 的最后一句话]
      #html.elem("p")[将 Agent Evaluation Harness 笔记重组为一篇完整文章：沿一次 episode 的生命周期串起实验契约、交互执行、状态与轨迹评分、可靠性、安全审计和线上失败回流，并重绘分层架构图。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/agent-evaluation-harness/")[阅读 Agent 评测文章 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-09-23"))[2026 · 09 · 23]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[Can JEV Do Scheduling? A 200-Event Pilot with Structured State and Objective History]
      #html.elem("p")[依据新的初步测试口径重写：使用统一紧凑状态与客观历史，在三个队列网络、五个种子和每条 200 事件上比较 Jev4Schedule 与 cμ、CMuQ、MaxPressure，并记录一段真实闭环调度轨迹。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/tinkering/can-jev-do-scheduling/")[阅读这次折腾 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-09-15"))[2026 · 09 · 15]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[On-Policy Distillation（OPD）]
      #html.elem("p")[新增独立专题，整理 student 自生成轨迹上的 teacher 反馈、reverse KL、训练流程与搜索 Agent 示例，并讨论它与 RL、普通蒸馏及 credit assignment 的关系；补充 Critic 回报预测与动作真实贡献之间的区别。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/on-policy-distillation/")[阅读 OPD 专题 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-09-15"))[2026 · 09 · 15]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[LLM 中的 Actor-Critic]
      #html.elem("p")[新增独立专题，通过 Search Agent 和 token 生成例子讲解终局奖励、return、Critic 价值估计与 advantage 如何指导 Actor 更新，以及长链训练中的 credit assignment 难题。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/llm-actor-critic/")[阅读 Actor-Critic 专题 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-09-05"))[2026 · 09 · 05]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[我要成为菲律宾人]
      #html.elem("p")[记录在 ChatGPT 方案页面变化后，如何通过 Clash Verge 和代理节点继续折腾菲律宾区方案的过程。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/tinkering/clash-verge-node/")[阅读这次折腾 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-23"))[2026 · 08 · 23]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[智能体记忆系统深化]
      #html.elem("p")[补充多轮对话记忆、多智能体共享记忆、强化学习训练记忆系统、记忆评估指标与长期评估缺口，并总结记忆系统的架构、操作和开放问题。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/agent-memory/")[阅读智能体记忆系统 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-20"))[2026 · 08 · 20]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[群组相对策略优化（GRPO）]
      #html.elem("p")[整理 GRPO 与 PPO 的差异、组内相对优势、裁剪目标、参考模型 KL 正则，以及 LLM 中去掉 Critic 后的训练流程。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/grpo/")[阅读 GRPO 笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-19"))[2026 · 08 · 19]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[PPO 与 LLM 对齐]
      #html.elem("p")[整理 PPO 的重要性采样、GAE、裁剪目标与 Actor-Critic 流程，并补充 LLM 中 policy、reference、value、reward 四类模型、per-token KL 奖励和实际损失实现。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/ppo/")[阅读 PPO 笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-18"))[2026 · 08 · 18]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[智能体记忆系统]
      #html.elem("p")[创建智能体记忆系统专题，整理认知架构中的四类记忆，并补充基于 RAG、摘要和知识图谱的记忆组织方式。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/agent-memory/")[阅读智能体记忆系统 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-17"))[2026 · 08 · 17]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[智能体 RAG、评估与微调]
      #html.elem("p")[补充智能体式 RAG 的 MDP 与路由视角、Search-R1 训练范式、RAG 检索与生成评估指标、常见失败模式，以及 RAFT 和检索器—生成器联合训练。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/rag/")[阅读 RAG 笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-16"))[2026 · 08 · 16]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[高级 RAG 模式]
      #html.elem("p")[整理文档分块、查询转换、重排序、上下文压缩、Self-RAG、CRAG、Adaptive RAG、Graph RAG 与 RAG-Fusion，并补充 Graph RAG 的适用场景判断。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/rag/")[阅读 RAG 笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-15"))[2026 · 08 · 15]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[检索增强生成笔记]
      #html.elem("p")[补充 SPLADE、SPLADEv2 与 ColBERT 的原理、公式和示例，完善完整词汇空间与权重共享的页边注，并增强文档标题层级。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/rag/")[阅读 RAG 笔记 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-13"))[2026 · 08 · 13]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[强化学习专题]
      #html.elem("p")[整理强化学习基础、DQN、策略梯度与 Actor-Critic。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/technical-docs/llm/reinforcement-learning/")[阅读强化学习入门 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-08-05"))[2026 · 08 · 05]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[文档体系]
      #html.elem("p")[建立“大语言模型的漫游指南”与检索增强生成内容框架，同时加入高级计量经济学和高级微观经济学分类。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/docs/")[浏览文档 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-06-23"))[2026 · 06 · 23]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[生病小记]
      #html.elem("p")[一篇关于生病与生活状态的短记。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/2026-06-23-throatache/")[阅读随笔 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-06-01"))[2026 · 06 · 01]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[实验小记]
      #html.elem("p")[记录实验过程中的片段与想法。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/2026-06-01-experiment-notes/")[阅读随笔 →]]
    ]
  ]

  #html.elem("article", attrs: (class: "timeline-item"))[
    #html.elem("time", attrs: (datetime: "2026-05-25"))[2026 · 05 · 25]
    #html.elem("div", attrs: (class: "timeline-content"))[
      #html.elem("h3")[为什么想要随笔]
      #html.elem("p")[这个网站最初的一篇随笔。]
      #html.elem("p", attrs: (class: "timeline-link"))[#link("/xiaoxu/blog/2026-05-25-first/")[阅读随笔 →]]
    ]
  ]
]
