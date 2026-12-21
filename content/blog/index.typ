#import "../index.typ": template, tufted
#import "../_components.typ": page-title, still, group-heading, entry, recent

#show: template.with(title: "Blog")

#page-title("Blog", art: still(14, "名乃笑着抱住阪本"))[读论文、瞎折腾，也聊聊日常小事。]

#group-heading("专题")
#html.nav(class: "entries collections", aria-label: "博客专题", {
  entry("paper-reading/", "book", "论文随看", "精读与随手记")
  entry("tinkering/", "tools", "瞎折腾", "小工具与实验记录")
  entry("backlog/", "bookmark", "补坑手记", "玩过、看过、读过的作品")
})

#group-heading("文章", href: "/xiaoxu/timeline/", more: "完整时间线")
#html.nav(class: "recent", aria-label: "博客文章")[
  #for (path, title, date) in (
    ("small-town-test-taker", "小镇做题家", "2026-12-21"),
    ("family-and-marriage", "关于家庭与婚姻的一些思考", "2026-12-16"),
    ("sense-of-order", "关于秩序感", "2026-12-10"),
    ("first-steps-in-design-science-research", "初入 Design Science Research 有感", "2026-11-25"),
    ("inspiration-from-experiments", "做实验有感", "2026-11-19"),
    ("best-and-worst-of-times", "这是一个很好的时代，这也是一个很坏的时代", "2026-10-29"),
    ("agent-evaluation-harness", "别只看 Agent 的最后一句话", "2026-10-02"),
    ("2026-06-23-throatache", "生病小记", "2026-06-23"),
    ("2026-06-01-experiment-notes", "实验小记", "2026-06-01"),
    ("2026-05-25-first", "为什么想要随笔", "2026-05-25"),
  ) {
    recent(path, title, date)
  }
]
