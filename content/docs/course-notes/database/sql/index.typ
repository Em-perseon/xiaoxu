#import "../_course.typ": note, diagram

#show: note.with("第三章 关系数据库标准语言 SQL", toc: false)

== 3.1 SQL 概述

+ SQL的特点：
  + 综合统一
  + 高度非过程化
  + 面向集合的操作方式
  + 以同一种语法结构提供两种使用方法
  + 语言简洁，易学易用

#diagram("sql-01", "SQL 的功能与常用动词", 659)

== 本章笔记

#html.nav(class: "section-index", aria-label: "SQL 笔记")[
  #html.a(href: "definition/")[#html.span[3.2 数据定义] #html.b[→]]
  #html.a(href: "query/")[#html.span[3.3 数据查询] #html.b[→]]
  #html.a(href: "update/")[#html.span[3.4 数据更新] #html.b[→]]
  #html.a(href: "views/")[#html.span[3.5 视图] #html.b[→]]
  #html.a(href: "control/")[#html.span[3.6 数据控制] #html.b[→]]
  #html.a(href: "embedded/")[#html.span[3.7 嵌入式 SQL] #html.b[→]]
]
