#let icon(name) = html.span(class: "icon")[
  #html.elem("svg", attrs: (aria-hidden: "true",))[
    #html.elem("use", attrs: (href: "/xiaoxu/assets/theme/icons.svg#" + name))[]
  ]
]

#let qr-contact(id, label) = {
  html.elem("button", attrs: (type: "button", popovertarget: id))[
    #icon(id)#label
  ]
  html.elem("div", attrs: (class: "qr", id: id, popover: "auto"))[
    #html.elem("button", attrs: (type: "button", popovertarget: id, aria-label: "关闭二维码"))[#icon("close")]
    #html.elem("img", attrs: (src: "/xiaoxu/assets/" + id + "-qr.jpg", alt: label + " 二维码", loading: "lazy"))
  ]
}

#let group-heading(heading, href: none, more: none) = html.div(class: "group-heading")[
  #html.h2[#heading]
  #if href != none { html.a(href: href)[#more#icon("arrow")] }
]

#let guide(id, title, topics) = html.a(
  class: "guide",
  href: "/xiaoxu/docs/technical-docs/" + id + "/",
)[
  #html.strong[#title#icon("arrow-up")]
  #html.span(class: "topics")[#topics]
]

#let guides = html.nav(class: "guides", aria-label: "漫游指南")[
  #guide("llm", "大语言模型的漫游指南", "RAG · 强化学习 · 智能体记忆 · 企业本体")
  #guide("ai-infra", "大模型 Infra 的漫游指南", "分布式训练 · FlashAttention · MLA · MoE · 量化 · vLLM")
  #guide("cv-generative", "视觉生成模型的漫游指南", "VAE · DDPM · Flow Matching · DiT · CLIP")
]

#let social = html.div(class: "social", role: "group", aria-label: "找到我")[
  #html.a(href: "https://github.com/Em-perseon", target: "_blank", rel: ("noopener", "noreferrer"))[#icon("github")GitHub]
  #html.a(href: "https://steamcommunity.com/profiles/76561199195950873", target: "_blank", rel: ("noopener", "noreferrer"))[#icon("steam")Steam]
  #qr-contact("wechat", "WeChat")
  #qr-contact("qq", "QQ")
]

#let portrait = html.div(class: "portrait")[
  #html.elem("img", attrs: (
    src: "/xiaoxu/assets/theme/avatar.webp",
    alt: "Xiaoxu 的蓝发卡通头像",
    width: "704", height: "560",
  ))
]

// Episode credits are kept in assets/theme/nichijou/credits.txt.
#let still(episode, description) = html.div(class: "still")[
  #html.elem("img", attrs: (
    src: "/xiaoxu/assets/theme/nichijou/" + str(episode) + ".webp",
    alt: "《日常》第 " + str(episode) + " 话，" + description,
    width: "720", height: "405",
  ))
]

#let page-title(name, intro, art: none) = html.div(class: "page-title")[
  #html.div[
    #html.h1[#name]
    #html.p[#intro]
  ]
  #art
]

#let entry(href, symbol, name, description) = html.a(
  href: href,
  icon(symbol) + html.span[#html.strong[#name]#html.small[#description]] + icon("arrow"),
)

#let recent(path, title, date) = html.a(href: path + "/")[
  #html.span[#title]
  #html.elem("time", attrs: (datetime: date))[#date.replace("-", ".")]
]

#let gloss(term, meaning) = term + html.span(
  class: "marginnote gloss",
  html.span(term + "指") + meaning + html.span("。"),
)
