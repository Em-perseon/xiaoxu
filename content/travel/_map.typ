#let world = json("../../assets/travel/world.json")
#let china = json("../../assets/travel/china.json")
#let domestic = china.values().flatten()
#let groups = ("亚洲", "欧洲", "非洲", "北美洲", "南美洲", "大洋洲", "南极洲", "其他地区")

#let memory(region, place, date: none, post: none, photo: none, alt: "", body) = {
  // 短名可直接用作索引。吉林省和吉林市等同名情况可用全称。
  let local = domestic.find(r => (r.name, r.label, r.id).contains(region))
  let country = if local != none { "CN" } else { region }
  assert(world.regions.any(r => r.id == country), message: "请检查地名或地区代码 " + region)
  let attrs = (class: "memory", data-country: country)
  if local != none {
    attrs.insert("data-province", local.id.slice(0, 2) + "0000")
    attrs.insert("data-region", local.id)
  }
  html.elem("article", attrs: attrs)[
    #html.div(class: "place")[
      #html.h3[#place]
      #if date != none { html.small(date) }
    ]
    #if photo != none {
      html.elem("img", attrs: (src: "/xiaoxu/assets/travel/" + photo, alt: alt, loading: "lazy"))
    }
    #body
    #if post != none {
      html.a(class: "read-trip", href: "/xiaoxu/blog/" + post + "/")[读这篇游记 →]
    }
  ]
}

#let region-picker = html.elem("select", attrs: (id: "region-picker", aria-label: "选择国家或地区", hidden: ""), {
  html.elem("option", attrs: (value: "world",))[全部地区]
  for (i, name) in groups.enumerate() {
    html.elem("optgroup", attrs: (label: name,), {
      for r in world.regions.filter(r => r.group == i) {
        html.elem("option", attrs: (value: r.id,), r.name)
      }
    })
  }
})

#let land(r) = html.elem("path", attrs: (
  class: "land", d: r.d, data-code: r.id, data-name: r.name,
  data-x: str(r.x), data-y: str(r.y),
))[]

#let maps = html.elem("svg", attrs: (
  class: "travel-map", viewBox: "0 0 1000 670", role: "img", aria-label: "中国地图，也可通过选择框浏览手记",
), {
  html.elem("g", attrs: (data-layer: "world",), {
    html.elem("path", attrs: (class: "ocean", d: world.outline))[]
    html.elem("path", attrs: (class: "graticule", d: world.grid))[]
    for r in world.regions { land(r) }
  })
  for (id, regions) in china {
    html.elem("g", attrs: (data-layer: id, class: if id == "CN" { "active" } else { "" }), {
      if ("CN", "460000").contains(id) {
        html.elem("rect", attrs: (class: "inset", x: "837", y: "475", width: "122", height: "172"))[]
        html.elem("text", attrs: (class: "inset-name", x: "898", y: "632"))[南海诸岛]
      }
      for r in regions { land(r) }
      for r in regions {
        html.elem("text", attrs: (data-for: r.id, data-radius: str(r.r), x: str(r.x), y: str(r.y)), r.label)
      }
    })
  }
})

#let atlas(body) = [
  #html.elem("link", attrs: (rel: "stylesheet", href: "/xiaoxu/assets/travel/map.css"))
  #html.div(class: "atlas")[
    #html.div(class: "page-title atlas-title")[
      #html.h1[Travel]
      #html.div(class: "map-scope", role: "group", aria-label: "地图范围")[
        #html.elem("button", attrs: (type: "button", id: "show-china", aria-pressed: "true"))[中国]
        #html.elem("button", attrs: (type: "button", id: "show-world", aria-pressed: "false"))[世界]
      ]
      #html.div(class: "map-pickers")[
        #html.elem("select", attrs: (id: "province-picker", aria-label: "选择省份"), {
          html.elem("option", attrs: (value: "CN",))[全部省份]
          for r in china.CN { html.elem("option", attrs: (value: r.id,), r.label) }
        })
        #html.elem("select", attrs: (id: "city-picker", aria-label: "选择城市", hidden: ""))[]
        #region-picker
      ]
    ]
    #html.div(class: "map-frame", maps + html.elem("span", attrs: (class: "map-label", hidden: ""))[])
    #html.div(class: "map-tools")[
      #html.div[
        #html.elem("button", attrs: (type: "button", id: "back-china", hidden: ""))[← 全国]
        #html.a(id: "china-credit", href: "https://github.com/BarbarossaWang/cn-atlas")[cn-atlas]
        #html.elem("a", attrs: (id: "world-credit", href: "https://www.naturalearthdata.com/", hidden: ""))[Natural Earth]
      ]
      #html.div(role: "group", aria-label: "地图缩放")[
        #html.elem("button", attrs: (type: "button", id: "zoom-out", aria-label: "缩小地图"))[−]
        #html.elem("button", attrs: (type: "button", id: "zoom-in", aria-label: "放大地图"))[+]
        #html.elem("button", attrs: (type: "button", id: "reset-map"))[复位]
      ]
    ]
    #html.div(class: "memories")[
      #html.h2(id: "region-title", aria-live: "polite")[旅行手记]
      #html.elem("p", attrs: (id: "no-memories", ..if body != [] { (hidden: "",) } else { (:) }))[还没有写下第一篇游记。]
      #body
    ]
  ]
  #html.elem("script", attrs: (src: "/xiaoxu/assets/travel/map.js", defer: ""))[]
]
