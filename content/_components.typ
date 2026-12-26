#let icon(name) = html.span(class: "icon")[
  #html.elem("svg", attrs: (aria-hidden: "true",))[
    #html.elem("use", attrs: (href: "/xiaoxu/assets/theme/icons.svg#" + name))[]
  ]
]

#let qr-contact(id, label) = {
  html.elem("button", attrs: (type: "button", popovertarget: id))[
    #label
  ]
  html.elem("div", attrs: (class: "qr", id: id, popover: "auto"))[
    #html.elem("button", attrs: (type: "button", popovertarget: id, aria-label: "关闭二维码"))[#icon("close")]
    #html.elem("img", attrs: (src: "/xiaoxu/assets/" + id + "-qr.jpg", alt: label + " 二维码", loading: "lazy"))
  ]
}

#let group-heading(heading, href: none, more: none) = html.div(class: "group-heading")[
  #html.h2[#heading]
  #if href != none { html.a(href: href)[#more] }
]

#let topic-link(href, title, topics) = html.a(class: "guide", href: href)[
  #html.strong[#title]
  #html.span(class: "topics")[#topics.replace(" · ", "\u{a0}· ")]
]

#let topic-list(label, base, items, limit: none) = html.nav(
  class: "guides", aria-label: label, {
    let rows = if limit == none { items } else { items.slice(0, calc.min(items.len(), limit)) }
    for (path, title, note) in rows {
      topic-link(base + path, title, note)
    }
  },
)

// 首页按这里的顺序展示，完整目录保留所有条目。
#let guide-topics = (
  ("llm/", "大语言模型", "RAG · 强化学习 · 智能体记忆 · 企业本体"),
  ("ai-infra/", "大模型 Infra", "分布式训练 · FlashAttention · MLA · MoE · 量化 · vLLM"),
  ("cv-generative/", "视觉生成模型", "VAE · DDPM · Flow Matching · DiT · CLIP"),
)
#let guide-limit = 3
#let guides = topic-list("漫游指南", "/xiaoxu/docs/technical-docs/", guide-topics, limit: guide-limit)

#let courses = (
  ("cmu-ai-agents-fall-2026/", "CMU 11-768 · AI Agents", "2026 秋季 · 工具使用与长上下文管理"),
  ("ai-and-management-research/", "人工智能与经管研究", "期中复习 · 从感知机到 LLM Agent"),
  ("database/", "数据库概论", "关系模型、SQL、事务与并发控制、MySQL"),
  ("advanced-econometrics/", "高级计量经济学", "尚未发布笔记"),
  ("advanced-microeconomics/", "高级微观经济学", "尚未发布笔记"),
)

// Build each row in code so Typst doesn't parse the number as a separate list.
#let chapter-list(label, chapters) = context {
  if target() == "html" {
    html.nav(class: "section-index chapters", aria-label: label, {
      for (i, (path, title, note)) in chapters.enumerate() {
        html.a(
          href: path,
          html.span(class: "chapter-number", str(i + 1) + ".")
            + html.span(title)
            + html.small(note),
        )
      }
    })
  } else {
    for (path, title, _) in chapters {
      enum.item(link(path, title))
    }
  }
}

#let social = html.div(class: "social", role: "group", aria-label: "找到我")[
  #html.a(href: "https://github.com/Em-perseon", target: "_blank", rel: ("noopener", "noreferrer"))[GitHub]
  #html.a(href: "https://steamcommunity.com/profiles/76561199195950873", target: "_blank", rel: ("noopener", "noreferrer"))[Steam]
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

// Local reproductions and sources live in assets/theme/paintings/.
#let painting(name) = {
  let (label, width, height) = (
    creation: ("米开朗基罗《创造亚当》局部，两只手的指尖即将相触", 3524, 1599),
    school: ("拉斐尔《雅典学院》局部，柏拉图和亚里士多德并肩交谈", 1552, 1067),
    spring: ("波提切利《春》局部，橘林中的人们", 1664, 1094),
    port: ("克洛德·洛兰《示巴女王登船的海港》局部，晨光下的帆船与码头", 1664, 1265),
  ).at(name)
  let base = "/xiaoxu/assets/theme/paintings/" + name
  html.div(class: "painting " + name)[
    #html.elem("picture")[
      #if name == "creation" {
        html.elem("source", attrs: (media: "(max-width: 38rem)", srcset: base + "-small.webp"))
      }
      #html.elem("img", attrs: (
        src: base + ".webp", width: str(width), height: str(height),
        alt: label, title: label, fetchpriority: "high",
      ))
    ]
  ]
}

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

#let entry(href, name, description) = html.a(
  href: href,
  [#html.strong[#name]#html.small[#description]],
)

#let recent(path, title, date) = html.a(href: path + "/")[
  #html.span[#title]
  #html.elem("time", attrs: (datetime: date))[#date.replace("-", ".")]
]

#let gloss(term, meaning) = term + html.span(
  class: "marginnote gloss",
  html.span(term + "指") + meaning + html.span("。"),
)
