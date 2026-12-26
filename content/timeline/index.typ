#import "../../config.typ": template, tufted

#show: template.with(
  title: "Timeline",
)

#import "../_components.typ": page-title, painting

#import "_entries.typ": entries

#painting("port")
#page-title("Timeline")[按时间记录小站里的新变化。]

#html.div(class: "timeline", {
  for item in entries {
    html.elem("article", attrs: (class: "timeline-item",))[
      #html.elem("time", attrs: (datetime: item.date,), item.date.replace("-", " · "))
      #html.div(class: "timeline-content")[
        #html.h3(if item.path == none { item.title } else {
          link("/xiaoxu/" + item.path + "/", item.title)
        })
        #html.p(item.summary)
      ]
    ]
  }
})
