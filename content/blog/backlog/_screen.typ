#import "../../../config.typ": template
#import "index.typ": sections

// Stills are inline, non-interactive figures. Source credits live in assets/series/.
#let still(path, alt, caption: none, width: 1000, height: 563) = html.figure(class: "review-still")[
  #html.elem("img", attrs: (
    src: "/xiaoxu/assets/series/" + path + ".webp", alt: alt, loading: "lazy",
    width: str(width), height: str(height),
  ))
  #if caption != none { html.figcaption[#caption] }
]

#let cover(key) = html.elem("img", attrs: (
  class: "series-cover", src: "/xiaoxu/assets/series/" + key + ".webp",
  alt: "", width: "480", height: "640",
))

#let total(info) = info.seasons.map(s => s.count).sum()

#let episode(group, n, label, text, scene: none) = {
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
      #if scene != none {
        html.h3[#scene.title]
        still(scene.path, scene.alt)
      }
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
        let scene = if "scenes" in season { season.scenes.at(n - 1) }
        episode(group, n, prefix + "第 " + str(n) + " 集", notes.at(str(n), default: none), scene: scene)
      }
    })
  ]
}

#let soundtrack-script = html.elem("script", attrs: (
  src: "/xiaoxu/assets/series/soundtrack.js", defer: "",
))[]

#let screen-page(key, info, section: "series", overall: none, episodes: (:)) = {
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
  let title = if seasons.len() == 0 and "editions" in info { info.title + " · " + info.editions.at(key) } else { info.title }
  let animated = section == "anime"
  template(title: title + " · 补坑手记")[
    #html.div(class: if animated { "drama anime" } else { "drama" })[
      #html.a(class: "back-link", href: "/xiaoxu/blog/backlog/" + section + "/")[← 返回#(sections.at(section).first())]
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
              [#seasons.first().year #if animated [年] else [年版] · 全 #total(info) 集]
            } else {
              [#info.date · 特别篇]
            }
          ]
          #html.p[#info.genre]
          #if "creator" in info { html.p[原作　#info.creator] }
          #html.p[#if animated [配音] else [主演]　#info.cast]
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
      #if "soundtrack" in info {
        let track = info.soundtrack
        html.div(class: "review-soundtrack")[
          #html.div[
            #html.strong[#track.title]
            #html.elem("span", attrs: (class: "playback-hint", hidden: "", role: "status"))[轻点页面即可播放]
            #html.p[#track.description]
          ]
          #html.elem("audio", attrs: (
            src: track.src, controls: "", autoplay: "", preload: "auto",
            aria-label: track.title + " · " + track.description,
          ))[]
        ]
        soundtrack-script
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

#let shelf(shows, label) = html.nav(class: "series-shelf", aria-label: label, {
  for (key, info) in shows.pairs() {
    let subtitle = if "seasons" in info {
      let edition = if info.seasons.len() == 1 { info.seasons.first().year } else { str(info.seasons.len()) + " 季" }
      [#edition · #total(info) 集]
    } else {
      info.editions.at(key)
    }
    html.elem("a", attrs: (
      href: key + "/", ..if "soundtrack" in info { (data-soundtrack: "",) } else { (:) },
    ), cover(key) + html.strong[#info.title] + html.small[#subtitle])
  }
}) + if shows.values().any(info => "soundtrack" in info) { soundtrack-script } else { [] }
