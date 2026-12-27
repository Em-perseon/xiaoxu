#import "../_journal.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still
#import "../movies/index.typ": film-links, movies

#let danganronpa = (
  series-title: "弹丸论破", creator: "Spike Chunsoft", studio: "Lerche",
  genre: "日本动画 / 悬疑 / 推理",
  editions: (
    danganronpa: "初代", danganronpa-future: "3 · 未来篇", danganronpa-despair: "3 · 绝望篇",
    danganronpa-hope: "3 · 希望篇", danganronpa-25: "2.5 · OVA",
  ),
)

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
  kuroko: (
    title: "黑子的篮球", original: "黒子のバスケ",
    creator: "藤卷忠俊", cast: "小野贤章、小野友树", genre: "日本动画 / 运动 / 校园",
    seasons: ((year: "2012", count: 25), (year: "2013", count: 25), (year: "2015", count: 25)),
  ),
  run-with-the-wind: (
    title: "强风吹拂", original: "風が強く吹いている",
    creator: "三浦紫苑", cast: "大塚刚央、丰永利行", genre: "日本动画 / 运动 / 青春",
    seasons: ((year: "2018", count: 23),),
  ),
  back-street-girls: (
    title: "后街女孩", original: "Back Street Girls －ゴクドルズ－",
    creator: "ジャスミン・ギュ", cast: "贯井柚佳、前田佳织里、赤尾光",
    genre: "日本动画 / 喜剧 / 偶像",
    seasons: ((year: "2018", count: 10),),
  ),
  sakamoto: (
    title: "在下坂本，有何贵干？", original: "坂本ですが？",
    creator: "佐野菜见", cast: "绿川光、游佐浩二、杉田智和", genre: "日本动画 / 喜剧 / 校园",
    seasons: ((year: "2016", count: 12),),
  ),
  kabaneri: (
    title: "甲铁城的卡巴内瑞", original: "甲鉄城のカバネリ",
    studio: "WIT STUDIO", cast: "畠中祐、千本木彩花", genre: "日本动画 / 动作 / 奇幻",
    seasons: ((year: "2016", count: 12),),
  ),
  tokyo-ghoul: (
    title: "东京喰种", original: "東京喰種トーキョーグール",
    creator: "石田翠", cast: "花江夏树、雨宫天", genre: "日本动画 / 奇幻 / 悬疑",
    seasons: (
      (year: "2014", count: 12), (year: "2015", count: 12, name: "√A"),
      (year: "2018", count: 12, name: ":re Ⅰ"), (year: "2018", count: 12, name: ":re Ⅱ"),
    ),
  ),
  guilty-crown: (
    title: "罪恶王冠", original: "ギルティクラウン",
    studio: "Production I.G", cast: "梶裕贵、茅野爱衣、中村悠一",
    genre: "日本动画 / 科幻 / 动作",
    seasons: ((year: "2011", count: 22),),
  ),
  re-zero: (
    title: "Re:从零开始的异世界生活", original: "Re:ゼロから始める異世界生活",
    creator: "长月达平", cast: "小林裕介、高桥李依、水濑祈", genre: "日本动画 / 奇幻 / 冒险",
    season-name: "第一季", seasons: ((year: "2016", count: 25),),
  ),
  nichijou: (
    title: "日常", original: "Nichijou",
    creator: "新井圭一", cast: "本多真梨子、相泽舞、富樫美铃", genre: "日本动画 / 喜剧 / 校园",
    seasons: ((year: "2011", count: 26),),
  ),
  danganronpa: (
    ..danganronpa, title: "弹丸论破", original: "ダンガンロンパ 希望の学園と絶望の高校生 THE ANIMATION",
    shelf-label: "37 集 · 1 部 OVA", seasons: ((year: "2013", count: 13),),
  ),
  danganronpa-future: (
    ..danganronpa, title: "弹丸论破 3：未来篇", original: "ダンガンロンパ3 -The End of 希望ヶ峰学園- 未来編",
    seasons: ((year: "2016", count: 12),),
  ),
  danganronpa-despair: (
    ..danganronpa, title: "弹丸论破 3：绝望篇", original: "ダンガンロンパ3 -The End of 希望ヶ峰学園- 絶望編",
    seasons: ((year: "2016", count: 11),),
  ),
  danganronpa-hope: (
    ..danganronpa, title: "弹丸论破 3：希望篇", original: "ダンガンロンパ3 -The End of 希望ヶ峰学園- 希望編",
    year: "2016", format: "完结篇",
  ),
  danganronpa-25: (
    ..danganronpa, title: "超级弹丸论破 2.5：狛枝凪斗与世界的破坏者",
    original: "スーパーダンガンロンパ2.5 狛枝凪斗と世界の破壊者",
    year: "2017", format: "OVA",
  ),
  kekkai-sensen: (
    title: "血界战线", original: "血界戦線 / 幻界战线",
    creator: "内藤泰弘", cast: "阪口大助、小山力也、中井和哉", genre: "日本动画 / 奇幻 / 动作",
    seasons: ((year: "2015", count: 12), (year: "2017", count: 12)),
  ),
  noragami: (
    title: "野良神", original: "ノラガミ",
    creator: "安达渡嘉", cast: "神谷浩史、内田真礼、梶裕贵", genre: "日本动画 / 奇幻 / 动作",
    seasons: ((year: "2014", count: 12), (year: "2015", count: 13)),
  ),
  erased: (
    title: "只有我不存在的城市", original: "僕だけがいない街",
    creator: "三部敬", cast: "满岛真之介、土屋太凤、悠木碧", genre: "日本动画 / 悬疑 / 科幻",
    seasons: ((year: "2016", count: 12),),
  ),
)

#let animation(key, body) = screen-page(
  key, anime.at(key), body, section: "anime", related: film-links(key),
)

#show: category.with("anime")

#shelf(anime, "动漫手记", films: movies)
