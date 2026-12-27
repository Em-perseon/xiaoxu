#import "../../config.typ": template
#import "../_components.typ": painting
#import "_map.typ": atlas, memory

#show: template.with(title: "Travel · 旅行手记")

// 这里只记去过的地方，顺序不代表出行时间。国内可用（地图地名，展示名）标注具体景点。
#let visits = (
  CN: (
    "北京", "天津", "上海", "南京", "芜湖", "合肥", "香港", "澳门", "昆明", "武汉",
    "长沙", "信阳", "成都", "乐山", "秦皇岛", ("承德", "雾灵山"), ("湖州", "南浔古镇"),
    "厦门", "泉州", "福州", "威海",
  ),
  GB: ("伦敦", "剑桥"),
  IN: ("新德里",),
)

#painting("wanderer")
#show: atlas.with(visits: visits)

// 新手记写在最上面。第一个参数填地图上的城市名或省名，第二个填标题。
// #memory("武汉", "手记标题")[
//   在这里写下旅途中的片段。
// ]
//
// 日期、博客和照片都可省略。post 填 content/blog/ 下的目录名，照片放进 assets/travel/。
// 其他国家或地区可从世界地图选中后复制网址里的 region 代码，如 JP。
// #memory("GB", "手记标题", city: "伦敦")[正文]
// #memory("湖北", "手记标题", date: "年.月", post: "文章目录名", photo: "照片文件名.webp", alt: "照片说明")[正文]
