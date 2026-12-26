#import "_journal.typ": sections
#import "_screen.typ": screen-label
#import "series/index.typ": shows
#import "anime/index.typ": anime

// 只写了标题或注释的页面仍然保留在作品里，有正文后才列到 Blog。
#let has-review(path) = {
  let source = read(path + "/index.typ")
  source.replace(regex("(?m)^[ \t]*(?://|#import |#show:|=+ ).*$"), "").trim() != ""
}

#let screen-works(kind, catalogue) = catalogue.pairs().map(pair => {
  let (slug, item) = pair
  let path = kind + "/" + slug
  let label = screen-label(slug, item)
  (
    kind: kind, slug: slug, title: item.title, label: label,
    name: if "seasons" in item { item.title } else { item.title + " · " + label },
    href: "/xiaoxu/blog/backlog/" + path + "/",
    written: has-review(path), soundtrack: "soundtrack" in item,
  )
})

#let works = screen-works("anime", anime) + screen-works("series", shows)
#let notes = works.filter(work => work.written)

#let short-reviews(limit: 3) = html.nav(class: "recent", aria-label: "补坑手记", {
  for work in notes.slice(0, calc.min(limit, notes.len())) {
    html.a(href: work.href, html.span(work.name) + html.small(sections.at(work.kind).first()))
  }
})
