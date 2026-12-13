#import "../index.typ": category, journal-link

// 在 show 后直接写短评。长文可复制上一级的 review.typ.example 到作品子目录，
// 命名为 index.typ，在 show 后添加对应入口。
// #journal-link("work-slug/", "作品名", summary: [一句话感想])
#show: category.with("movies")
