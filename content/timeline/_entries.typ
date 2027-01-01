// 新记录放在最前面，同一天的记录按这里的顺序展示。站点变动用 home: false。
#let entry(date, path, title, summary, home: true) = (
  date: date, path: path, title: title, summary: summary, home: home and path != none,
)

#let entries = (
  entry("2027-01-01", "blog/tinkering/vtuber-and-zotero", "新年第一天，我和 Zotero 都有了新装备")[
    元旦折腾了两件事：让 Codex 不到半小时把日常照做成能直播的 VTuber 模型，还自己搓了个 Zotero 插件（zotero-verso），把论文对话按篇绑定并分出 main / sub 问题。
  ],
  entry("2026-12-30", "blog/jinri-shoubang", "今日首蚌")[
    早上醒来发现寝室断电到晚上七点，手机和充电宝凑一块儿也只续命到 27 个电；两小时紧急凑完比赛队伍，躲去实验室又撞上大检查，被老师戳着问学院和导师时甚至当场自爆。真切体会了一把地球 Online 是个开放世界。
  ],
  entry("2026-12-26", "docs/course-notes/database", "数据库概论")[
    最近翻到大二下的数据库笔记，才发现当时记得这么详细。王老师讲得很好，我最后却没考好。把五章笔记和 MySQL 的常用操作放上来，希望还能帮到有需要的人。
  ],
  entry("2026-12-26", "travel", "旅行地图", home: false)[
    给 Travel 放了一张地图。先从中国开始，点开省份就能选城市。以后写了游记，就把它放到对应的地方。
  ],
  entry("2026-12-21", "blog/small-town-test-taker", "小镇做题家")[
    深度用了 GPT-6.3 Astra，又刷到做题王视频和 xQc 在直播间对着 Claude 喊“swarm it”搓游戏。笑完回过神来挺割裂的——刷了十几年的题好像一瞬间被抹平了，只能真的走一步看一步。
  ],
  entry("2026-12-16", "blog/family-and-marriage", "关于家庭与婚姻的一些思考")[
    刚看完《章鱼哔的原罪》，又在海底捞撞见两桌各刷各手机的一家人。一边还是向往两个人的温暖，一边又怕走着走着变沉默，趁脑子还热记了下来。
  ],
  entry("2026-12-15", "blog/backlog/anime/takopi", "章鱼哔的原罪")[
    一听说这部番很致郁，就让它在收藏夹里吃了好久的灰。看完最忘不掉的是，章鱼哔还以为茉莉奈放学后约小新见面，是想和她和好。
  ],
  entry("2026-12-12", "docs/technical-docs/ai-infra", "大模型 Infra 的漫游指南")[
    新开独立的 AI Infra 专题，围绕显存墙、带宽墙与算力墙，把分布式训练（DP / DDP / DeepSpeed ZeRO）、FlashAttention、KV Cache 与 MLA、MoE、模型量化（LLM.int8()）以及 vLLM（PagedAttention）串成完整的六章体系。
  ],
  entry("2026-12-11", "docs/technical-docs/llm/enterprise-ontology", "企业级 Agent 与本体模型（Ontology）")[
    在《大语言模型的漫游指南》下新增本体专题，梳理从 RAG / MCP / Skill 的局限、数据孤岛与知识图谱，到 Palantir 式现代企业本体如何作为 Agent 语义中间件落地。
  ],
  entry("2026-12-10", "blog/sense-of-order", "关于秩序感")[
    等 AI 吐结果的空档顺手刷起短视频，一抬头天都黑了。突然很怀念以前去图书馆坐一上午、吃完麻辣香锅再回去小睡的日子，试着在新学校里把那种秩序感找回来。
  ],
  entry("2026-12-10", "docs/technical-docs/cv-generative", "视觉生成模型的漫游指南")[
    整理了这段时间学的 CV 生成模型脉络，顺便补齐了 CLIP 与 SDE 视角，把 VAE、DDPM、Score/SDE、Flow Matching、U-Net/DiT 到文生图条件控制串成了一个完整专题。
  ],
  entry("2026-11-25", "blog/first-steps-in-design-science-research", "初入 Design Science Research 有感")[
    刚看 DSR 论文时还觉得有点“套皮”，听完师兄组会才明白它搭的是能长久沿用的框架；顺带也被 autoresearch 吐出来的一堆廉价 idea 逼着想了想，AI 时代什么问题才真值钱。
  ],
  entry("2026-11-19", "blog/inspiration-from-experiments", "做实验有感")[
    不想再把论文当故事会刷完就忘，干脆让 AI 把那篇 Agent Harness 论文拆成交互式 HTML 点着看，顺便把冒出来的几个念头记了下来。
  ],
  entry("2026-11-09", "docs/course-notes/cmu-ai-agents-fall-2026/tool-use", "CMU AI Agents · 工具使用")[
    新增 Lecture 2 笔记，梳理工具调用、CodeAct、结构化输出、MCP、凭证管理与并行执行，配合图解和可展开的边注；边注图片支持点击放大。
  ],
  entry("2026-11-09", "docs/course-notes/cmu-ai-agents-fall-2026/long-context", "CMU AI Agents · 长上下文管理")[
    新增 Lecture 3 笔记，从模型与 Harness 两层梳理长上下文训练、KV Cache、前缀复用、上下文压缩与长程任务评估，补充图表和推导边注。
  ],
  entry("2026-10-30", "blog/best-and-worst-of-times", "这是一个很好的时代，这也是一个很坏的时代")[
    晚上让 Codex 一句话把两年前的 PPO 代码跑快了好几倍，想起大二照着 CSDN 装 Anaconda 都能装进 C 盘的自己——享了 AI 这么多红利，却还是总怕被这趟快车甩在后面。
  ],
  entry("2026-10-16", none, "优化强化学习与课程笔记排版")[
    完善 Actor-Critic、PPO、OPD 和人工智能与经管研究笔记的公式、步骤说明与示例排版。
  ],
  entry("2026-10-15", "docs/technical-docs/llm/reinforcement-learning/llm-actor-critic", "Actor-Critic 更新动画")[
    跟随机器人经历三轮回答，观看优势如何改变候选答案的概率，以及 Critic 如何逐轮校准预估。
  ],
  entry("2026-10-15", "docs/course-notes/ai-and-management-research", "人工智能与经管研究")[
    新增人工智能与经管研究课程及期中复习笔记，涵盖神经网络、文本表示、Attention、Transformer、模型微调、RAG 与 Agent。
  ],
  entry("2026-10-02", "blog/agent-evaluation-harness", "别只看 Agent 的最后一句话")[
    将 Agent Evaluation Harness 笔记重组为一篇完整文章：沿一次 episode 的生命周期串起实验契约、交互执行、状态与轨迹评分、可靠性、安全审计和线上失败回流，并重绘分层架构图。
  ],
  entry("2026-09-23", "blog/tinkering/can-jev-do-scheduling", "Can JEV Do Scheduling? A 200-Event Pilot with Structured State and Objective History")[
    依据新的初步测试口径重写：使用统一紧凑状态与客观历史，在三个队列网络、五个种子和每条 200 事件上比较 Jev4Schedule 与 cμ、CMuQ、MaxPressure，并记录一段真实闭环调度轨迹。
  ],
  entry("2026-09-15", "docs/technical-docs/llm/reinforcement-learning/on-policy-distillation", "On-Policy Distillation（OPD）")[
    新增独立专题，整理 student 自生成轨迹上的 teacher 反馈、reverse KL、训练流程与搜索 Agent 示例，并讨论它与 RL、普通蒸馏及 credit assignment 的关系；补充 Critic 回报预测与动作真实贡献之间的区别。
  ],
  entry("2026-09-15", "docs/technical-docs/llm/reinforcement-learning/llm-actor-critic", "LLM 中的 Actor-Critic")[
    新增独立专题，通过 Search Agent 和 token 生成例子讲解终局奖励、return、Critic 价值估计与 advantage 如何指导 Actor 更新，以及长链训练中的 credit assignment 难题。
  ],
  entry("2026-09-05", "blog/tinkering/clash-verge-node", "我要成为菲律宾人")[
    眼馋别人低价开菲律宾区 ChatGPT，结果 OpenAI 把切换国家按钮藏没了。本以为点两下就能搞定，硬是拿 Clash Verge 和代理节点折腾了一整晚，顺手给「瞎折腾」开了个张。
  ],
  entry("2026-08-23", "docs/technical-docs/llm/agent-memory", "智能体记忆系统深化")[
    补充多轮对话记忆、多智能体共享记忆、强化学习训练记忆系统、记忆评估指标与长期评估缺口，并总结记忆系统的架构、操作和开放问题。
  ],
  entry("2026-08-20", "docs/technical-docs/llm/reinforcement-learning/grpo", "群组相对策略优化（GRPO）")[
    整理 GRPO 与 PPO 的差异、组内相对优势、裁剪目标、参考模型 KL 正则，以及 LLM 中去掉 Critic 后的训练流程。
  ],
  entry("2026-08-19", "docs/technical-docs/llm/reinforcement-learning/ppo", "PPO 与 LLM 对齐")[
    整理 PPO 的重要性采样、GAE、裁剪目标与 Actor-Critic 流程，并补充 LLM 中 policy、reference、value、reward 四类模型、per-token KL 奖励和实际损失实现。
  ],
  entry("2026-08-18", "docs/technical-docs/llm/agent-memory", "智能体记忆系统")[
    创建智能体记忆系统专题，整理认知架构中的四类记忆，并补充基于 RAG、摘要和知识图谱的记忆组织方式。
  ],
  entry("2026-08-17", "docs/technical-docs/llm/rag", "智能体 RAG、评估与微调")[
    补充智能体式 RAG 的 MDP 与路由视角、Search-R1 训练范式、RAG 检索与生成评估指标、常见失败模式，以及 RAFT 和检索器—生成器联合训练。
  ],
  entry("2026-08-16", "docs/technical-docs/llm/rag", "高级 RAG 模式")[
    整理文档分块、查询转换、重排序、上下文压缩、Self-RAG、CRAG、Adaptive RAG、Graph RAG 与 RAG-Fusion，并补充 Graph RAG 的适用场景判断。
  ],
  entry("2026-08-15", "docs/technical-docs/llm/rag", "检索增强生成笔记")[
    补充 SPLADE、SPLADEv2 与 ColBERT 的原理、公式和示例，完善完整词汇空间与权重共享的页边注，并增强文档标题层级。
  ],
  entry("2026-08-13", "docs/technical-docs/llm/reinforcement-learning", "强化学习专题")[
    整理强化学习基础、DQN、策略梯度与 Actor-Critic。
  ],
  entry("2026-08-05", "docs", "文档体系", home: false)[
    建立“大语言模型的漫游指南”与检索增强生成内容框架，同时加入高级计量经济学和高级微观经济学分类。
  ],
  entry("2026-06-23", "blog/2026-06-23-throatache", "生病小记")[
    周四晚上狂炫 KFC 炸鸡，结果喉咙直接肿到连喝水都疼。淋着小雨开完组会回来吞了两颗阿莫西林，趁等药效的工夫碎碎念了一篇——“祝你身体健康”真是句顶大的祝福。
  ],
  entry("2026-06-01", "blog/2026-06-01-experiment-notes", "实验小记")[
    拍脑袋让 Codex 写脚本跑了两天实验，回头一看对比条件压根不公平，时间和钱一块打了水漂。痛定思痛决定老老实实列清单、用 Zotero 管文献，顺便放张瑞士风景眼馋一下。
  ],
  entry("2026-05-25", "blog/2026-05-25-first", "为什么想要随笔")[
    想写随笔的念头拖了半年，趁课程和杂事刚忙完终于敲下了第一篇。虽然写的时候还有点羞耻，也不知道能坚持多久，但总比留在 B 站那个没下文的《多元函数微分》好吧。
  ],
)
