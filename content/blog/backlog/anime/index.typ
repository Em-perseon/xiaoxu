#import "../_journal.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still
#import "../movies/index.typ": film-links, movies

// The episode title and still are separate from the author's review.
#let anime = (
  takopi: (
    title: "章鱼哔的原罪", original: "タコピーの原罪",
    creator: "タイザン5", cast: "间宫胡桃、上田丽奈",
    genre: "日本动画 / 科幻 / 剧情",
    seasons: ((
      year: "2025", count: 6,
      scenes: (
        (title: "给 2016 年的你", path: "takopi/1", alt: "小静和爱犬恰比、章鱼哔依偎在一起"),
        (title: "章鱼哔的救赎", path: "takopi/2", alt: "小静低头看书，章鱼哔靠在她的肩上"),
        (title: "章鱼哔的告解", path: "takopi/3", alt: "戴着眼镜的东同学站在树林里"),
        (title: "东同学的救赎", path: "takopi/4", alt: "东同学抬头望着伸向他的两只手"),
        (title: "给 2022 年的你", path: "takopi/5", alt: "小静拿着纸条走在街上，章鱼哔趴在她肩头"),
        (title: "给 2016 年的你们", path: "takopi/6", alt: "雪中的公园和积雪的水泥管"),
      ),
    ),),
  ),
  chainsaw-man: (
    title: "电锯人", original: "チェンソーマン",
    creator: "藤本树", cast: "户谷菊之介、楠木灯、坂田将吾、菲鲁兹·蓝",
    genre: "日本动画 / 动作 / 奇幻",
    seasons: ((year: "2022", count: 12),),
  ),
  terror-in-resonance: (
    title: "东京残响", original: "残響のテロル",
    cast: "石川界人、齐藤壮马、种崎敦美", genre: "日本动画 / 悬疑 / 犯罪",
    seasons: ((year: "2014", count: 11),),
  ),
  psycho-pass: (
    title: "心灵测量者", original: "PSYCHO-PASS サイコパス",
    cast: "花泽香菜、关智一、梶裕贵、中村悠一", genre: "日本动画 / 科幻 / 犯罪",
    seasons: ((year: "2012", count: 22), (year: "2014", count: 11), (year: "2019", count: 8)),
  ),
  made-in-abyss: (
    title: "来自深渊", original: "メイドインアビス",
    creator: "土笔章人", cast: "富田美忧、伊濑茉莉也、井泽诗织",
    genre: "日本动画 / 奇幻 / 冒险",
    seasons: ((year: "2017", count: 13), (year: "2022", count: 12)),
  ),
  dandadan: (
    title: "胆大党", original: "ダンダダン",
    creator: "龙幸伸", cast: "若山诗音、花江夏树", genre: "日本动画 / 奇幻 / 喜剧",
    season-name: "第一季", seasons: ((year: "2024", count: 12),),
  ),
  fool-night: (
    title: "愚者之夜", original: "フールナイト / Fool Night",
    creator: "安田佳澄", genre: "科幻 / 悬疑", year: "2021", format: "漫画",
  ),
)

#let animation(key, body) = screen-page(
  key, anime.at(key), body, section: "anime", related: film-links(key),
)

#show: category.with("anime")

#shelf(anime, "动漫手记", films: movies)
