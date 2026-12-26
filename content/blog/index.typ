#import "../../config.typ": template, tufted
#import "../_components.typ": page-title, painting, group-heading
#import "_posts.typ": previews
#import "backlog/_catalogue.typ": short-reviews

#show: template.with(title: "Blog")

#painting("spring")
#page-title("Blog")[读论文、瞎折腾，也聊聊日常小事。]

#html.div(class: "directory")[
  #previews()
  #group-heading("补坑手记", href: "/xiaoxu/blog/backlog/", more: "全部作品")
  #short-reviews()
]
