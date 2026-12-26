#import "../../../config.typ": template
#import "../../_components.typ": section-cover
#import "_journal.typ": sections, journal-link, category, spoiler, review
#import "_catalogue.typ": works
#import "_screen.typ": cover, soundtrack-script

#show: template.with(title: "补坑手记")

#section-cover("补坑手记", "rehearsal", "blog")

#html.div(class: "collection")[
  #html.elem("div", attrs: (class: "collection-tools", hidden: ""))[
    #html.div(class: "collection-kinds", role: "group", aria-label: "作品分类", {
      for key in ("all", "series", "anime", "movies", "games", "books") {
        let name = if key == "all" { "全部" } else { sections.at(key).first() }
        html.elem("button", attrs: (
          type: "button", data-kind: key, aria-pressed: repr(key == "all"),
        ))[#name]
      }
    })
    #html.elem("label")[#html.elem("input", attrs: (type: "checkbox", id: "written"))#html.span[只看有手记的作品]]
  ]
  #html.nav(class: "series-shelf works", aria-label: "全部作品", {
    for work in works {
      let info = html.small[
        #work.label
        #if work.note != none { html.span[有手记] }
      ]
      html.elem("a", attrs: (
        href: work.href, data-type: work.kind, data-written: repr(work.note != none),
        ..if work.note != none { (data-review: work.note.href,) } else { (:) },
        ..if work.filter-only { (data-filter-only: "", hidden: "") } else { (:) },
        ..if work.soundtrack { (data-soundtrack: "",) } else { (:) },
      ), cover(work.slug) + html.strong(work.title) + info)
    }
  })
  #html.elem("p", attrs: (class: "collection-empty", role: "status", hidden: ""))[]
  #html.elem("div", attrs: (class: "collection-pages", hidden: ""))[
    #html.button(type: "button")[上一页]
    #html.elem("span", attrs: (aria-live: "polite",))[]
    #html.button(type: "button")[下一页]
  ]
  #html.elem("noscript")[
    #for (key, (name, _)) in sections.pairs() { html.a(href: key + "/")[#name] }
  ]
]
#html.elem("script", attrs: (src: "/xiaoxu/assets/theme/collection.js", defer: ""))[]
#soundtrack-script
