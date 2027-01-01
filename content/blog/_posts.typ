#import "../_components.typ": group-heading, recent, section-cover

#let groups = (
  life: (name: "生活随笔", articles: (
    ("jinri-shoubang", "今日首蚌", "2026-12-30"),
    ("small-town-test-taker", "小镇做题家", "2026-12-21"),
    ("family-and-marriage", "关于家庭与婚姻的一些思考", "2026-12-16"),
    ("sense-of-order", "关于秩序感", "2026-12-10"),
    ("best-and-worst-of-times", "这是一个很好的时代，这也是一个很坏的时代", "2026-10-29"),
    ("2026-06-23-throatache", "生病小记", "2026-06-23"),
    ("2026-05-25-first", "为什么想要随笔", "2026-05-25"),
  )),
  research: (name: "研究随笔", articles: (
    ("first-steps-in-design-science-research", "初入 Design Science Research 有感", "2026-11-25"),
    ("inspiration-from-experiments", "做实验有感", "2026-11-19"),
    ("agent-evaluation-harness", "别只看 Agent 的最后一句话", "2026-10-02"),
    ("2026-06-01-experiment-notes", "实验小记", "2026-06-01"),
  )),
  tinkering: (name: "瞎折腾", articles: (
    ("tinkering/vtuber-and-zotero", "新年第一天，我和 Zotero 都有了新装备", "2027-01-01"),
    ("tinkering/can-jev-do-scheduling", "Can JEV Do Scheduling?", "2026-09-23"),
    ("tinkering/clash-verge-node", "我要成为菲律宾人", "2026-09-05"),
  )),
)

#let articles(section) = groups.at(section).articles.sorted(key: row => row.last()).rev()

#let post-list(name, rows) = html.nav(class: "recent", aria-label: name, {
  for (path, title, date) in rows {
    recent("/xiaoxu/blog/" + path, title, date)
  }
})

#let previews(limit: 3) = {
  for (section, group) in groups.pairs() {
    let items = articles(section)
    if items.len() == 0 { continue }
    if section == "tinkering" {
      group-heading(group.name, href: "/xiaoxu/blog/tinkering/", more: "全部记录")
    } else if items.len() > limit {
      group-heading(group.name, href: "/xiaoxu/blog/" + section + "/", more: "全部 " + str(items.len()) + " 篇")
    } else {
      group-heading(group.name)
    }
    post-list(group.name, items.slice(0, calc.min(limit, items.len())))
  }
}

#let archive(section) = {
  let name = groups.at(section).name
  let items = articles(section)
  let years = items.map(row => row.last().slice(0, 4)).dedup()
  section-cover(name, (life: "luncheon", research: "astronomer", tinkering: "orrery").at(section), "blog")
  for year in years {
    let rows = items.filter(row => row.last().starts-with(year))
    html.details(class: "archive-year", open: year == years.first())[
      #html.summary[#year]
      #post-list(name + " " + year, rows)
    ]
  }
}
