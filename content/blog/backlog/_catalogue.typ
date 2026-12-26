#import "_journal.typ": sections
#import "_screen.typ": shelf-cards, work-name
#import "series/index.typ": shows
#import "anime/index.typ": anime
#import "movies/index.typ": movies
#import "games/index.typ": games

// 只写了标题或注释的页面仍然保留在作品里，有正文后才列到 Blog。
#let has-review(path) = {
  let source = read(path + "/index.typ")
  source.replace(regex("(?m)^[ \t]*(?://|#import |#show:|=+ ).*$"), "").trim() != ""
}

#let shelves = (anime: anime, series: shows, movies: movies, games: games)
#let base = "/xiaoxu/blog/backlog/"

// 全部作品使用系列的主封面。电影筛选单独使用院线版封面和点评。
#let works = shelves.pairs().map(((kind, items)) => {
  let films = if kind == "anime" { movies } else { (:) }
  shelf-cards(items, films: films).map(card => {
    let paths = card.members.map(slug => kind + "/" + slug) + card.films.map(slug => "movies/" + slug)
    let written = paths.find(has-review)
    let note = if written != none {
      let (section, slug) = written.split("/")
      (kind: section, href: base + written + "/", name: work-name(slug, shelves.at(section).at(slug)))
    }
    (
      kind: kind, slug: card.key, title: card.title, label: card.label,
      href: base + kind + "/" + card.key + "/", note: note,
      filter-only: kind == "movies" and card.family in anime,
      soundtrack: "soundtrack" in items.at(card.key),
    )
  })
}).flatten()

#let notes = works.filter(work => not work.filter-only and work.note != none).map(work => work.note)

#let short-reviews(limit: 3) = html.nav(class: "recent", aria-label: "补坑手记", {
  for work in notes.slice(0, calc.min(limit, notes.len())) {
    html.a(href: work.href, html.span(work.name) + html.small(sections.at(work.kind).first()))
  }
})
