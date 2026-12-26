# Xiaoxu

This is the source code for my personal website:

https://em-perseon.github.io/xiaoxu/

The site is built with [Typst](https://typst.app/) and the [Tufted](https://typst.app/universe/package/tufted) template.

## Structure

```text
content/index.typ                  Home
content/docs/index.typ             Docs
content/docs/technical-docs/       Technical documentation
content/docs/course-notes/         Course notes
content/blog/index.typ             Blog index
content/blog/_posts.typ            Blog entries and yearly archives
content/travel/index.typ           Travel memories and links to posts
content/cv/index.typ               CV
config.typ                         Site navigation and shared config
assets/                            CSS and static assets
```

## Writing

Add new publications at the top of `content/timeline/_entries.typ`. Timeline
shows every entry. Home shows the first five linked entries unless marked
`home: false`, which is useful for site announcements.

Add an entry to `content/blog/_posts.typ` to list it in the Blog. The overview
shows the latest three posts in each section. For a screen review, write in
the existing work's `index.typ` under `content/blog/backlog/series/` or
`content/blog/backlog/anime/`. A heading alone leaves the work on the shelf
without listing it as a written review.

Add a `#memory` block in `content/travel/index.typ`, e.g.
`#memory("武汉", "手记标题")[正文]`. Chinese city names also mark their province.
For a whole province, use its name instead. For other locations, select a
place on the world map and copy the `region` code from the URL.
Photos go in `assets/travel/`. The optional `post` field is the directory
relative to `content/blog/`. A region is marked only once it has an entry.

## Local Preview

```shell
make preview
```

Then open:

```text
http://127.0.0.1:8080/xiaoxu/
```

The preview command uses the same `/xiaoxu/` path prefix as GitHub Pages. It watches Typst files, images, and CSS; saving a file automatically rebuilds the site and refreshes the browser. Press `Ctrl+C` to stop the server. To use another port, run `make preview PREVIEW_PORT=9000`.

## Deploy

The site is deployed with GitHub Pages through GitHub Actions.

After editing content:

```shell
make html
git add .
git commit -m "Update site"
git push
```
