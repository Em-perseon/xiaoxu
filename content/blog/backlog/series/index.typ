#import "../_journal.typ": category, spoiler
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
  unnatural: (
    title: "非自然死亡", original: "アンナチュラル",
    cast: "石原里美、井浦新、洼田正孝", genre: "日剧 / 法医 / 悬疑",
    seasons: ((year: "2018", count: 10),),
  ),
  signal: (
    title: "信号", original: "시그널 / 두번째 시그널",
    cast: "李帝勋、金惠秀、赵震雄", genre: "韩剧 / 悬疑 / 犯罪",
    seasons: ((year: "2016", count: 16), (year: "2026", count: 8)),
  ),
  the-long-season: (
    title: "漫长的季节", original: "The Long Season",
    cast: "范伟、秦昊、陈明昊", genre: "国产剧 / 悬疑 / 家庭",
    seasons: ((year: "2023", count: 12),),
  ),
  stranger-things: (
    title: "怪奇物语", original: "Stranger Things",
    cast: "米莉·波比·布朗、薇诺娜·瑞德、大卫·哈伯", genre: "美剧 / 科幻 / 悬疑",
    seasons: (
      (year: "2016", count: 8), (year: "2017", count: 9), (year: "2019", count: 8),
      (year: "2022", count: 9), (year: "2025", count: 8),
    ),
  ),
  dark: (
    title: "暗黑", original: "Dark",
    cast: "路易斯·霍夫曼、丽莎·维卡里", genre: "德剧 / 科幻 / 悬疑",
    seasons: ((year: "2017", count: 10), (year: "2019", count: 8), (year: "2020", count: 8)),
  ),
)

#let drama(key, body) = screen-page(key, shows.at(key), body)

#show: category.with("series")

#shelf(shows, "电视剧手记")
