#import "../_journal.typ": category, spoiler
#import "../_screen.typ": screen-page, shelf, still

#let knight = (hollow-knight: "空洞骑士", silksong: "丝之歌")
#let spire = (slay-the-spire: "杀戮尖塔", slay-the-spire-2: "杀戮尖塔 2")

#let games = (
  hollow-knight: (
    title: "空洞骑士", original: "Hollow Knight", editions: knight,
    year: "2017", format: "游戏", genre: "动作冒险 / 类银河战士恶魔城", developer: "Team Cherry",
  ),
  silksong: (
    title: "空洞骑士：丝之歌", original: "Hollow Knight: Silksong", editions: knight,
    year: "2025", format: "游戏", genre: "动作冒险 / 类银河战士恶魔城", developer: "Team Cherry",
  ),
  slay-the-spire: (
    title: "杀戮尖塔", original: "Slay the Spire", editions: spire,
    year: "2019", format: "游戏", genre: "卡牌构筑 / Roguelike", developer: "Mega Crit",
  ),
  slay-the-spire-2: (
    title: "杀戮尖塔 2", original: "Slay the Spire 2", editions: spire,
    year: "2026", format: "抢先体验", genre: "卡牌构筑 / Roguelike", developer: "Mega Crit",
  ),
  isaac-rebirth: (
    title: "以撒的结合：重生", original: "The Binding of Isaac: Rebirth",
    year: "2014", format: "游戏", genre: "动作射击 / Roguelike", developer: "Nicalis",
    creator: "Edmund McMillen", dlc: "Afterbirth、Afterbirth+、Repentance（忏悔）、Repentance+",
  ),
)

#let game(key, body) = screen-page(key, games.at(key), body, section: "games")

#show: category.with("games")

#shelf(games, "游戏手记")
