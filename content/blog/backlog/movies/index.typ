#import "../_journal.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still

#let psycho = (
  tv: "psycho-pass", series-title: "心灵测量者", format: "剧场版", studio: "Production I.G",
  genre: "日本动画 / 科幻 / 犯罪",
)
#let abyss = (
  tv: "made-in-abyss", series-title: "来自深渊", format: "剧场版", studio: "Kinema Citrus",
  creator: "土笔章人", genre: "日本动画 / 奇幻 / 冒险",
)
#let kuroko = (
  tv: "kuroko", series-title: "黑子的篮球", format: "剧场版", studio: "Production I.G",
  creator: "藤卷忠俊", genre: "日本动画 / 运动 / 校园",
)

#let movies = (
  chainsaw-man-reze: (
    title: "电锯人：蕾塞篇", original: "劇場版 チェンソーマン レゼ篇",
    tv: "chainsaw-man", short: "蕾塞篇", year: "2025", format: "剧场版",
    creator: "藤本树", studio: "MAPPA", genre: "日本动画 / 动作 / 奇幻",
  ),
  psycho-pass-movie: (
    ..psycho, title: "心灵测量者 剧场版", original: "劇場版 PSYCHO-PASS サイコパス",
    year: "2015", short: "剧场版",
  ),
  psycho-pass-ss1: (
    ..psycho, title: "心灵测量者 SS 1：罪与罚",
    original: "PSYCHO-PASS Sinners of the System Case.1 罪と罰",
    year: "2019", short: "SS 1",
  ),
  psycho-pass-ss2: (
    ..psycho, title: "心灵测量者 SS 2：第一卫士",
    original: "PSYCHO-PASS Sinners of the System Case.2 First Guardian",
    year: "2019", short: "SS 2",
  ),
  psycho-pass-ss3: (
    ..psycho, title: "心灵测量者 SS 3：在恩怨的彼方",
    original: "PSYCHO-PASS Sinners of the System Case.3 恩讐の彼方に＿＿",
    year: "2019", short: "SS 3",
  ),
  psycho-pass-first-inspector: (
    ..psycho, title: "心灵测量者 3：第一监视者",
    original: "PSYCHO-PASS サイコパス 3 FIRST INSPECTOR",
    year: "2020", short: "第一监视者",
  ),
  psycho-pass-providence: (
    ..psycho, title: "心灵测量者：天意", original: "劇場版 PSYCHO-PASS サイコパス PROVIDENCE",
    year: "2023", short: "天意",
  ),
  made-in-abyss-journey: (
    ..abyss, title: "来自深渊：启程的黎明",
    original: "劇場版総集編 メイドインアビス 前編 旅立ちの夜明け",
    year: "2019", short: "启程的黎明", format: "总集篇·前篇",
  ),
  made-in-abyss-twilight: (
    ..abyss, title: "来自深渊：流浪的黄昏",
    original: "劇場版総集編 メイドインアビス 後編 放浪する黄昏",
    year: "2019", short: "流浪的黄昏", format: "总集篇·后篇",
  ),
  made-in-abyss-dawn: (
    ..abyss, title: "来自深渊：深魂的黎明", original: "劇場版メイドインアビス 深き魂の黎明",
    year: "2020", short: "深魂的黎明",
  ),
  made-in-abyss-awakening: (
    ..abyss, title: "来自深渊：觉醒的神秘", original: "メイドインアビス 目覚める神秘",
    year: "2026", short: "觉醒的神秘",
  ),
  kuroko-winter-1: (
    ..kuroko, title: "黑子的篮球 冬季杯总集篇：影与光",
    original: "黒子のバスケ ウインターカップ総集編 ～影と光～",
    year: "2016", short: "影与光", format: "总集篇·第一部",
  ),
  kuroko-winter-2: (
    ..kuroko, title: "黑子的篮球 冬季杯总集篇：泪水的前方",
    original: "黒子のバスケ ウインターカップ総集編 ～涙の先へ～",
    year: "2016", short: "泪水的前方", format: "总集篇·第二部",
  ),
  kuroko-winter-3: (
    ..kuroko, title: "黑子的篮球 冬季杯总集篇：门的另一侧",
    original: "黒子のバスケ ウインターカップ総集編 ～扉の向こう～",
    year: "2016", short: "门的另一侧", format: "总集篇·第三部",
  ),
  kuroko-last-game: (
    ..kuroko, title: "黑子的篮球：终极一战", original: "劇場版 黒子のバスケ LAST GAME",
    year: "2017", short: "终极一战",
  ),
)

// 电影和电视动画各写一页，用同一组链接切换，避免重复收录。
#let film-links(tv) = {
  let related = movies.pairs().filter(pair => pair.last().tv == tv)
  if related.len() == 0 { return () }
  (("anime/" + tv, "电视动画"),) + related.map(((slug, film)) => ("movies/" + slug, film.short))
}

#let movie(key, body) = {
  let info = movies.at(key)
  screen-page(key, info, body, section: "movies", related: film-links(info.tv))
}

#show: category.with("movies")

#shelf(movies, "电影手记")
