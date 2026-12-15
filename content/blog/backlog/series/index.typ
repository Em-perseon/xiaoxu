#import "../index.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still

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
    soundtrack: (
      src: "/xiaoxu/assets/series/rounds.m4a", title: "総回診",
      description: "加古隆 · 院内广播与查房配乐选段",
    ),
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

#let drama(key, ..options) = screen-page(key, shows.at(key), ..options)

#show: category.with("series")

== 日剧

#shelf(shows, "日剧手记")
