#import "@preview/tufted:0.1.1"

#let web-template = tufted.tufted-web.with(
  header-links: (
    "/xiaoxu/": "Home",
    "/xiaoxu/docs/": "Docs",
    "/xiaoxu/blog/": "Blog",
    "/xiaoxu/travel/": "Travel",
    "/xiaoxu/timeline/": "Timeline",
    "/xiaoxu/cv/": "CV",
  ),
  title: "Xiaoxu",
  lang: "zh",
  css: (
    "/xiaoxu/assets/theme/type.css",
    "/xiaoxu/assets/theme/site.css",
    "/xiaoxu/assets/tufted.css",
    "/xiaoxu/assets/custom.css",
  ),
)

// The website uses Tufted's HTML template. For PDF/PNG/SVG exports, the HTML
// shell is ignored, so provide a simple paged fallback while keeping the same
// content source for both targets.
#let template = (title: "Xiaoxu", body) => context {
  if target() == "html" {
    web-template(title: title)[
      #show table: it => html.div(class: "table-wrap", it)
      #body
      #html.elem("script", attrs: (src: "/xiaoxu/assets/theme/site.js", defer: ""))[]
    ]
  } else {
    set page(margin: (x: 2.2cm, y: 2cm))
    set text(font: ("Songti SC", "Libertinus Serif"), size: 11pt)
    body
  }
}
