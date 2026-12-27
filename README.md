# [Xiaoxu](https://em-perseon.github.io/xiaoxu/)

这里是我的个人网站源码。上课和自学的笔记放在 Docs，生活、研究和看剧时想到的事写在 Blog。想看最近更新了什么，可以从 Timeline 逛起。

[Docs](https://em-perseon.github.io/xiaoxu/docs/) · [Blog](https://em-perseon.github.io/xiaoxu/blog/) · [Travel](https://em-perseon.github.io/xiaoxu/travel/) · [Timeline](https://em-perseon.github.io/xiaoxu/timeline/) · [CV](https://em-perseon.github.io/xiaoxu/cv/)

## 去哪里写

| 想改的内容 | 打开这里 |
| --- | --- |
| 首页自我介绍、个人简历 | [首页](content/index.typ) 里的 `intro` 段落 · [CV](content/cv/index.typ) |
| 漫游指南、课程笔记 | [指南目录](content/docs/technical-docs/) · [课程目录](content/docs/course-notes/) · [Typst 写作示例](content/docs/writing-example/index.typ) |
| 课程介绍和章节链接 | 每门课的 `index.typ`，例如 [《数据库概论》](content/docs/course-notes/database/index.typ) |
| 指南和课程在 Docs 上的一行简介 | [共享目录](content/_components.typ) 里的 `guide-topics` 和 `courses` |
| 生活随笔、研究随笔、瞎折腾 | [文章目录](content/blog/) · [Blog 分类列表](content/blog/_posts.typ) |
| 补坑手记 | [电视剧](content/blog/backlog/series/) · [动漫](content/blog/backlog/anime/) · [电影](content/blog/backlog/movies/) · [游戏](content/blog/backlog/games/) 下每部作品的 `index.typ` |
| 地图上的旅行记忆 | [Travel 手记](content/travel/index.typ) · [照片目录](assets/travel/) |
| 时间线和首页「最近写下」 | [更新记录](content/timeline/_entries.typ) |

## 发一篇随笔

以一篇生活随笔《散步》为例。**Blog 分类和 Timeline 分开维护，首页「最近写下」跟着 Timeline 更新。**

**1. 写正文。** 新建 `content/blog/walk/index.typ`。

```typst
#import "../../../config.typ": template
#show: template.with(title: "散步")

= 散步

在这里写正文。
```

**2. 放进 Blog。** 在 [`_posts.typ`](content/blog/_posts.typ) 的 `life` 分组里，往 `articles` 中加一行。

```typst
("walk", "散步", "2026-12-26"),
```

Blog 的三个随笔分组各显示最近三篇。生活随笔（`life`）和研究随笔（`research`）会自动按年归档。写「瞎折腾」时，把文章放进 `content/blog/tinkering/`，在 `tinkering` 分组填 `tinkering/文章目录名`，并在[专题页](content/blog/tinkering/index.typ)补上链接。

**3. 记到 Timeline。** 在 [`_entries.typ`](content/timeline/_entries.typ) 的 `entries` 最前面加一条。

```typst
entry("2026-12-26", "blog/walk", "散步")[
  在这里写一句摘要。
],
```

路径去掉开头的 `content/` 和末尾的 `/index.typ`。例如，《数据库概论》填 `docs/course-notes/database`。

Timeline 按文件里的顺序展示全部记录。首页取前五条有链接的记录，跳过标了 `home: false` 的条目。只想在时间线上记一次改版，就在标题后加上 `home: false`。

## 写剧评和旅行手记

**补坑手记**按系列展示，每个系列只有一张卡。点进去可以选季，也可以切换到特别篇、剧场版或游戏续作。勾选「只看有手记的作品」后，点卡片会直接打开写过的那一篇。

打开作品的 `index.typ`，在 `= 总体评价` 下写正文。例如[《章鱼哔的原罪》](content/blog/backlog/anime/takopi/index.typ)和漫画[《愚者之夜》](content/blog/backlog/anime/fool-night/index.typ)。只留标题或注释的作品会留在列表里，写了正文才会进入 Blog 的「补坑手记」。

想单聊某一集就另起一行写 `= 第 3 集`。多季剧用 `= 第 2 季 第 3 集`，例如[《信号》](content/blog/backlog/series/signal/index.typ)。

**电影、特别篇和游戏**各自有独立的作品页，直接在 `= 总体评价` 下写。比如[《电锯人：蕾塞篇》](content/blog/backlog/movies/chainsaw-man-reze/index.typ)和[《空洞骑士》](content/blog/backlog/games/hollow-knight/index.typ)。想分段时可以用 `==` 写小标题。

**旅行足迹和手记**都写在 [Travel](content/travel/index.typ) 里。只想点亮地图，就在 `visits` 里加地名。国内城市放在 `CN` 下，景点可以写成 `("湖州", "南浔古镇")`。海外城市按地区代码整理，例如 `GB: ("伦敦", "剑桥")`。

想写游记时，再加一段 `#memory("武汉", "手记标题")[正文]`。海外城市可以写成 `#memory("GB", "手记标题", city: "伦敦")[正文]`，这样选剑桥时就不会显示伦敦的手记。

- 写城市会同时点亮省份，也可以只填省名。其他国家或地区可从世界地图选中后复制网址里的 `region` 代码。
- 关联上面的随笔用 `post: "walk"`。配图放进 [`assets/travel/`](assets/travel/)，用 `photo` 填文件名、`alt` 写图片说明。

## 本地预览

网站用 [Typst](https://typst.app/) 和 [Tufted](https://typst.app/universe/package/tufted) 构建。准备好 Typst 0.14.x、Make 和 Python 3，在仓库根目录运行下方命令。

```sh
make preview
```

打开 [本地首页](http://127.0.0.1:8080/xiaoxu/)。保存正文、图片或样式后，浏览器会自动刷新。按 `Ctrl+C` 停止，换端口用 `make preview PREVIEW_PORT=9000`。本地和线上都保留 `/xiaoxu/` 前缀。

导航和页面模板在 [`config.typ`](config.typ)，字体和版式在 [`assets/theme/`](assets/theme/)。生成的网页在 `_site/`，直接改源码即可。

## 发布到 GitHub Pages

推送到 `main` 后，[GitHub Actions](.github/workflows/deploy.yml) 会自动构建并发布。

**只提交准备公开的文件。** 文章即使没列在 Blog 或 Timeline 里，也可能通过网址打开。构建时会编译 `content/` 下的所有 `.typ` 文件（跳过以 `_` 开头的文件和目录），并复制整个 `assets/`。

以上面的随笔为例，先构建并检查待提交的文件。

```sh
make html
git add -- content/blog/walk/index.typ content/blog/_posts.typ content/timeline/_entries.typ
git diff --cached --stat
```

确认列表无误后再提交并推送。

```sh
git commit -m "写下随笔《散步》"
git push origin main
```
