#import "../../config.typ": template, tufted
#import "../_components.typ": page-title, portrait, group-heading, social

#show: template.with(title: "CV")

#page-title("CV", art: portrait)[Xiaoxu · 想做一个不一样的商科生]

#let education(name, english, program, city, start, end, expected: false) = {
  let month(date) = html.elem("time", attrs: (datetime: date,))[#date.slice(0, 7).replace("-", ".")]
  html.div(class: "education")[
    #html.h3[#name]
    #html.p(class: "school-name", lang: "en")[#english]
    #html.p(class: "program")[#program]
    #html.p(class: "study-period")[#month(start) — #if expected [预计 ]#month(end)]
    #html.p(class: "location")[#city]
  ]
}

#group-heading("Education")
#education(
  "武汉大学", "Wuhan University",
  "科技商学院 · 硕士在读", "湖北武汉",
  "2025-09-01", "2028-06-01", expected: true,
)
#education(
  "北京科技大学", "University of Science and Technology Beijing",
  "经济管理学院 · 学士", "北京",
  "2021-09-01", "2025-06-01",
)

#group-heading("Research Interests")
#html.p(class: "research-interests")[在商科与计算机科学之间反复横跳。对实证研究、#html.span[设计科学研究（DSR）]以及人工智能都抱有好奇心。]

#group-heading("Experience")
#html.div(class: "section-empty")[积极产粮中。]

#group-heading("Contact")
#social
