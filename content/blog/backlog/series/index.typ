#import "../../../../config.typ": template
#import "../index.typ": category, spoiler

// 有 seasons 的作品显示选集，其余作品只显示总体评价。
#let legal-high = (
  title: "Legal High", cast: "堺雅人、新垣结衣", genre: "律政 / 喜剧",
  editions: (legal-high: "正片", legal-high-sp1: "2013 特别篇", legal-high-sp2: "2014 特别篇"),
)

#let shows = (
  the-great-white-tower: (
    title: "白色巨塔", original: "白い巨塔",
    cast: "唐泽寿明、江口洋介", genre: "医疗 / 剧情",
    seasons: ((year: "2003", count: 21),),
  ),
  legal-high: (
    ..legal-high, original: "リーガル・ハイ",
    seasons: ((year: "2012", count: 11), (year: "2013", count: 10)),
  ),
  legal-high-sp1: (
    ..legal-high, original: "校园欺凌案", date: "2013.04.13",
  ),
  legal-high-sp2: (
    ..legal-high, original: "医疗诉讼案", date: "2014.11.22",
  ),
  hanzawa-naoki: (
    title: "半泽直树", original: "半沢直樹",
    cast: "堺雅人、上户彩", genre: "职场 / 剧情",
    seasons: ((year: "2013", count: 10), (year: "2020", count: 10)),
  ),
)

#let cover(key) = html.elem("img", attrs: (
  class: "series-cover", src: "/xiaoxu/assets/series/" + key + ".webp",
  alt: "", width: "480", height: "640",
))

#let total(info) = info.seasons.map(s => s.count).sum()

#let episode(group, n, label, text) = {
  let id = group + "-" + str(n)
  let state = if text == none { "暂无点评" } else { "已有点评" }
  html.div(class: "episode")[
    #html.elem("input", attrs: (
      type: "radio", name: group, id: id,
      aria-label: label + "，" + state, aria-controls: id + "-review",
      ..if n == 1 { (checked: "",) } else { (:) },
    ))
    #html.elem("label", attrs: (
      "for": id, class: if text == none { "unwritten" } else { "written" },
    ))[#str(n)]
    #html.div(class: "episode-text", id: id + "-review")[
      #html.p(class: "episode-number")[#label]
      #if text == none { html.p(class: "review-empty")[本集暂无点评。] } else { text }
    ]
  ]
}

#let season-panel(i, season, notes, multiple) = {
  let group = if multiple { "season-" + str(i + 1) } else { "episode" }
  let name = if multiple { numbering("第一季", i + 1) } else { "" }
  html.div(class: "season")[
    #if multiple {
      html.elem("input", attrs: (
        type: "radio", name: "season", id: group, aria-controls: group + "-list",
        ..if i == 0 { (checked: "",) } else { (:) },
      ))
      html.elem("label", attrs: ("for": group,))[#name · #season.year]
    }
    #html.div(class: "episode-list", id: group + "-list", role: "radiogroup", aria-label: name + "选集", {
      for n in range(1, season.count + 1) {
        let prefix = if multiple { name + " · " } else { "" }
        episode(group, n, prefix + "第 " + str(n) + " 集", notes.at(str(n), default: none))
      }
    })
  ]
}

#let drama(key, overall: none, episodes: (:)) = {
  let info = shows.at(key)
  let seasons = info.at("seasons", default: ())
  let multiple = seasons.len() > 1
  let entries = if seasons.len() == 0 { () } else if multiple { episodes } else { (episodes,) }
  assert(entries.len() == seasons.len(), message: "请为每季预留点评位置")
  let notes = entries.enumerate().map(((i, season)) => {
    let valid = range(1, seasons.at(i).count + 1).map(str)
    let saved = (:)
    for (number, body) in season.pairs() {
      assert(number in valid, message: "集号超出了本季范围：" + number)
      if body != [] and body != none { saved.insert(number, body) }
    }
    saved
  })
  let title = if seasons.len() == 0 { info.title + " · " + info.editions.at(key) } else { info.title }
  template(title: title + " · 补坑手记")[
    #html.div(class: "drama")[
      #html.a(class: "back-link", href: "/xiaoxu/blog/backlog/series/")[← 返回电视剧]
      #html.div(class: "drama-info")[
        #html.div(class: "season-art", {
          cover(key)
          if multiple { cover(key + "-2") }
        })
        #html.div[
          #html.h2[#info.title]
          #html.p(class: "drama-original")[#info.original]
          #html.p[
            #if multiple {
              [全 #seasons.len() 季 · #total(info) 集]
            } else if seasons.len() == 1 {
              [#seasons.first().year 年版 · 全 #total(info) 集]
            } else {
              [#info.date · 特别篇]
            }
          ]
          #html.p[#info.genre]
          #html.p[主演　#info.cast]
        ]
      ]
      #if "editions" in info {
        html.nav(class: "edition-nav", aria-label: "切换作品", {
          for (slug, name) in info.editions {
            if slug == key {
              html.elem("span", attrs: (aria-current: "page"))[#name]
            } else {
              html.a(href: "../" + slug + "/", name)
            }
          }
        })
      }
      #html.h3[总体评价]
      #if overall == none or overall == [] {
        html.p(class: "review-empty")[还没写下总体评价。]
      } else {
        html.div(class: "overall-text")[#overall]
      }
      #if seasons.len() > 0 {
        html.div(class: "episode-heading")[
          #html.h3[分集点评]
          #html.span[已写 #notes.map(s => s.len()).sum() / #total(info) 集]
        ]
        html.div(class: "seasons", {
          for (i, season) in seasons.enumerate() {
            season-panel(i, season, notes.at(i), multiple)
          }
        })
      }
    ]
  ]
}

#show: category.with("series")

== 日剧

#html.nav(class: "series-shelf", aria-label: "日剧手记", {
  for (key, info) in shows.pairs() {
    let subtitle = if "seasons" in info {
      let edition = if info.seasons.len() == 1 { info.seasons.first().year } else { str(info.seasons.len()) + " 季" }
      [#edition · #total(info) 集]
    } else {
      info.editions.at(key)
    }
    html.a(href: key + "/", cover(key) + html.strong[#info.title] + html.small[#subtitle])
  }
})
