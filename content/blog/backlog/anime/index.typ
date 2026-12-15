#import "../index.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still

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
)

#let animation(key, ..options) = screen-page(key, anime.at(key), section: "anime", ..options)

#show: category.with("anime")

== 动画

#shelf(anime, "动画手记")
