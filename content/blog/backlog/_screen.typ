#import "../../../config.typ": template
#import "_journal.typ": sections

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

#let note-key(season, number) = str(season) + "/" + str(number)

#let season-panel(i, season, notes, multiple) = {
  let group = if multiple { "season-" + str(i + 1) } else { "episode" }
  let name = if multiple { season.at("name", default: numbering("第一季", i + 1)) } else { "" }
  html.div(class: "season")[
    #if multiple {
      html.elem("input", attrs: (
        type: "radio", name: "season", id: group, aria-controls: group + "-list",
        ..if i == 0 { (checked: "",) } else { (:) },
      ))
      html.elem("label", attrs: ("for": group,))[#name#html.span(class: "season-year")[ · #season.year]]
    }
    #html.div(class: "episode-list", id: group + "-list", role: "radiogroup", aria-label: name + "选集", {
      for n in range(1, season.count + 1) {
        let prefix = if multiple { name + " · " } else { "" }
        let scene = if "scenes" in season { season.scenes.at(n - 1) }
        let note = notes.at(note-key(i + 1, n), default: none)
        episode(group, n, prefix + "第 " + str(n) + " 集", note, scene: scene)
      }
    })
  ]
}

#let soundtrack-script = html.elem("script", attrs: (
  src: "/xiaoxu/assets/series/soundtrack.js", defer: "",
))[]

// A review is a regular Typst article. Only top-level episode headings
// switch the destination of the following text. Ordinary subheadings stay in it.
#let review-notes(body, seasons) = {
  let notes = (:)
  let key = "overall"
  let marker = regex("^(?:第([0-9]+)季)?第([0-9]+)集$")
  for part in body.at("children", default: (body,)) {
    if part.func() == heading and part.at("depth", default: 1) == 1 {
      let title = part.body.at("text", default: "").replace(regex("\s+"), "")
      if title == "总体评价" {
        key = "overall"
        continue
      }
      let match = title.match(marker)
      if match != none {
        let (season, number) = match.captures
        season = if season == none { 1 } else { int(season) }
        number = int(number)
        assert(season >= 1 and season <= seasons.len(), message: "季数超出范围 " + title)
        assert(number >= 1 and number <= seasons.at(season - 1).count, message: "集数超出范围 " + title)
        key = note-key(season, number)
        continue
      }
    }
    // A heading followed by only blank lines or comments is still unwritten.
    if key not in notes and part in ([], [ ], parbreak()) { continue }
    notes.insert(key, notes.at(key, default: []) + part)
  }
  notes
}

#let work-name(key, info) = {
  if "editions" in info and "date" in info {
    info.title + " · " + info.editions.at(key)
  } else { info.title }
}

#let screen-page(key, info, body, section: "series", related: ()) = {
  let seasons = info.at("seasons", default: ())
  let multiple = seasons.len() > 1
  let notes = review-notes(body, seasons)
  let overall = notes.remove("overall", default: none)
  let title = work-name(key, info)
  let animated = section == "anime"
  let path = section + "/" + key
  let links = if "editions" in info {
    info.editions.pairs().map(((slug, name)) => (section + "/" + slug, name))
  } else { related }
  template(title: title + " · 补坑手记")[
    #html.div(class: "drama " + section)[
      #html.a(class: "back-link", href: "/xiaoxu/blog/backlog/" + section + "/")[← 返回#(sections.at(section).first())]
      #html.div(class: "drama-info")[
        #html.div(class: "season-art", {
          cover(key)
          for i in range(2, seasons.len() + 1) { cover(key + "-" + str(i)) }
        })
        #html.div[
          #html.h2[#info.title]
          #html.p(class: "drama-original")[#info.original]
          #html.p[
            #if multiple {
              [全 #seasons.len() 季 · #total(info) 集]
            } else if "season-name" in info {
              [#seasons.first().year 年 · #info.season-name · #total(info) 集]
            } else if seasons.len() == 1 {
              [#seasons.first().year #if animated [年] else [年版] · 全 #total(info) 集]
            } else if "year" in info {
              [#info.year 年 · #info.format]
            } else {
              [#info.date · 特别篇]
            }
          ]
          #html.p[#info.genre]
          #if "creator" in info { html.p[原作　#info.creator] }
          #if "studio" in info { html.p[动画制作　#info.studio] }
          #if "developer" in info { html.p[开发　#info.developer] }
          #if "dlc" in info { html.p[扩展内容　#info.dlc] }
          #if "cast" in info {
            let names = info.cast.split("、").map(name => html.span(class: "cast-name", name))
            html.p[#if animated [配音] else [主演]　#names.join([、])]
          }
        ]
      ]
      #if links.len() > 0 {
        html.nav(class: "edition-nav", aria-label: "切换作品", {
          for (slug, name) in links {
            if slug == path {
              html.elem("span", attrs: (aria-current: "page"))[#name]
            } else {
              html.a(href: "/xiaoxu/blog/backlog/" + slug + "/", name)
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
      #if overall == none {
        html.p(class: "review-empty")[还没写下总体评价。]
      } else {
        html.div(class: "overall-text")[#overall]
      }
      #if seasons.len() > 0 {
        html.div(class: "episode-heading")[
          #html.h3[分集点评]
          #html.span[已写 #notes.len() / #total(info) 集]
        ]
        html.div(class: "seasons", {
          for (i, season) in seasons.enumerate() {
            season-panel(i, season, notes, multiple)
          }
        })
      }
    ]
  ]
}

#let screen-label(key, info) = {
  if "seasons" in info {
    let edition = if info.seasons.len() == 1 {
      info.at("season-name", default: info.seasons.first().year)
    } else { str(info.seasons.len()) + " 季" }
    edition + " · " + str(total(info)) + " 集"
  } else if "year" in info {
    info.year + " · " + info.at("developer", default: info.format)
  } else {
    info.editions.at(key)
  }
}

// 同一个系列在每个书架上只出现一次。手记仍然按作品分别保存。
#let shelf-cards(items, films: (:)) = {
  let groups = (:)
  for (key, info) in items.pairs() {
    let family = if "editions" in info { info.editions.keys().first() } else { info.at("tv", default: key) }
    groups.insert(family, groups.at(family, default: ()) + (key,))
  }
  groups.pairs().map(((family, keys)) => {
    let key = keys.first()
    let info = items.at(key)
    let films-here = films.keys().filter(slug => films.at(slug).tv == family)
    let label = if "shelf-label" in info {
      info.shelf-label
    } else if films-here.len() > 0 {
      let tv = if info.seasons.len() == 1 { str(total(info)) + " 集" } else { str(info.seasons.len()) + " 季" }
      tv + " · " + str(films-here.len()) + " 部剧场版"
    } else if keys.len() == 1 {
      screen-label(key, info)
    } else if "tv" in info {
      str(keys.len()) + " 部剧场版"
    } else if "seasons" in info {
      str(info.seasons.len()) + " 季 · " + str(keys.len() - 1) + " 部特别篇"
    } else {
      str(keys.len()) + " 款游戏 · " + info.developer
    }
    (
      key: key, members: keys, films: films-here, family: family,
      title: info.at("series-title", default: info.title), label: label,
    )
  })
}

#let shelf(shows, label, films: (:)) = html.nav(class: "series-shelf", aria-label: label, {
  for card in shelf-cards(shows, films: films) {
    let key = card.key
    html.elem("a", attrs: (
      href: key + "/", ..if "soundtrack" in shows.at(key) { (data-soundtrack: "",) } else { (:) },
    ), cover(key) + html.strong(card.title) + html.small(card.label))
  }
}) + if shows.values().any(info => "soundtrack" in info) { soundtrack-script } else { [] }
