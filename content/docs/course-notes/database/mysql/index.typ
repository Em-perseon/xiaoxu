#import "../_course.typ": note, diagram

#show: note.with("MySQL 数据库")

== 基础 SQL 与 DDL

+ SQL通用语法
  + SQL语句可以单行或多行书写，以分号结尾
  + SQL语句可以使用空格/缩进来增强语句的可读性
  + MySql数据库的SQL语句不区分大小写，关键字建议使用大写
  + 注释：
    + 单行注释: - -注释内容或 \# 注释内容
    + 多行注释：/\* 注释内容 \*/
+ SQL分类

  #diagram("mysql-01", "SQL 语句的分类", 736)
+ DDL(操作可大写可小写）
  + 查询
    + 查询所有数据库

      `show databases;`
    + 查询当前数据库

      `select database();`
    + 创建

      `create database [if not exists] 数据库名 [default charset 字符集][collate 排序规则];`

      \[default charset 字符集\]指定数据库的字符集。指定字符集的目的是为了避免在数据库中存储的数据出现乱码的情况。如果在创建数据库时不指定字符集，那么就使用系统的默认字符集。

      \[collate 排序规则\] 指定字符集的默认校对规则
    + 删除

      `drop database [if exists] 数据库名;`
    + 使用

      `use 数据库名;`
    + 查询当前所有表

      `show tables;`
    + 查询表结构

      `desc 表名;`
    + 查询指定表的建表语句

      `show create table 表名`
  + DDL-表操作-创建

  #diagram("mysql-02", "建表语句的组成", 558, caption: [#strong[注意每个字段的最后都有一个 “,” 但是除了最后一个字段没有，]])
  + 数据类型以及案例

  #diagram("mysql-03", "MySQL 数值类型与取值范围", 720, caption: [#strong[精度指的是整个数的长度，123.45的精度是5，标度是小数位数的长度，就是2]])
  + #strong[age int unsigned] 表示的是（0，255）无符号整型，让其内存刚好够用
    + 注意：unsigned的使用方法
  + score double(4,1) 前面的4表示整个数字的精度是4，因为最大就100.0，后面的1表示最大的标度，也就是分数最多只有一位小数

  #diagram("mysql-04", "MySQL 字符串类型", 736)
  + char(10)表示其会占10个空间，无论储存的内容是一个字节还是两个字节，char(10)都会占10个空间，性能好
  + varchar(10)其会根据内容去计算所要占用的空间，因此性能较差

  #diagram("mysql-05", "MySQL 日期时间类型", 736)
  + birthday date

=== 表的修改

`alter table 表名 add 字段名 类型(长度) [comment 注释][约束];`

例子：`alter table emp add nickname varchar(20) comment '昵称';`

`alter table 表名 modify 字段名 新数据类型(长度);`

`alter table 表名 change 旧字段名 类型(长度) [comment 注释][约束]`

例子：`alter table emp change nickname username varchar(30) comment '用户名';`

删除字段

`alter table 表名 drop 字段名;`

例子：`alter table emp drop username;`

修改表名

`alter table 表名 rename to 新表名;`

例子: `alter table emp rename to employee;`

删除表

`drop table [if exists] 表名;`

删除指定表,并重新创建该表

`truncate table 表名;`

注意：在删除表时，表中的数据也会被删除

=== DDL 小结

+ DDL-数据库操作
  + `show databases;`
  + `create database 数据库名;`
  + `use 数据库名;`
  + `select database();`
  + `drop database 数据库名;`
+ DDL-表操作
  + `show tables;`
  + `create table 表名(字段 字段类型，字段 字段类型);`
  + `desc 表名`
  + `show create table 表名;`
  + `alter table 表名 add/modify/change/drop/rename to…;`
  + `drop table 表名;`

== DML · 数据操作

#diagram("mysql-06", "DML 数据操作概览", 736)

+ DML-添加数据
  + 给指定字段添加数据

    `insert into 表名(字段1，字段2，…）values (值1，值2，…）;`

    注意:

    值1对应字段1

    值2对应字段2
  + 给全部字段添加数据

    `insert into 表名 values(值1,值2,…);`

    注意：默认

    值1就是表中字段1的值

    值2就是表中字段2的值
  + 批量添加数据

    `insert into 表名(字段1,字段2,…) values(值1,值2,…),(值1,值2,…);`

    `insert into 表名 values (值1,值2,…),(值1,值2,…);`

  注意:
  + 插入数据时，指定的字段顺序需要与值的顺序是一一对应的
  + 字符串和日期数据应该包含在引号内
  + 插入的数据大小，应该在字段的规定范围内
+ DML-修改数据
  + `update 表名 set 字段名1 = 值1,字段名2 = 值2,…[where 条件];`
  + 注意：
    + 修改语句的条件可以有，也可以没有，如果没有条件，则会修改整张表的所有数据
+ DML-删除数据
  + `delete from 表名 [where 条件];`
  + 注意
    + delete语句的条件可以有，也可以没有，如果没有条件，则会删除整张表的所有数据
    + delete语句不能删除某一个字段的值(可以使用update)

=== DML 小结

+ 添加元素
  + `insert into 表名(字段1，字段2，…）values（值1，值2，….）[,(值1，值2，….)….];`
+ 修改元素
  + `updata 表名 set 字段1 = 值 1，字段2 = 值 2[where 条件];`
+ 删除数据
  + `delete from表名[where 条件];`

== DQL · 数据查询

#diagram("mysql-07", "DQL 数据查询概览", 736)

=== DQL 语法

```sql
`select 字段列表`
from 表名列表
where 条件列表
group by 分组字段列表
having 分组后条件列表
order by 排序字段列表
limit 分页参数
```

#diagram("mysql-08", "查询子句的组成", 387)

=== 基本查询

+ 查询多个字段
  + `select 字段1,字段2,字段3,…，from 表名;`
  + `select * from 表名;`
+ 设置别名
  + `select 字段1[A5 别名1]，字段2[A5 别名2],…frim 表名;`
+ 去除重复记录
  + `select distinct 字段列表 from 表名;`

=== 条件查询

+ `select 字段列表 from 表名 where 条件列表;`
+ 条件

  #diagram("mysql-09", "查询条件中的比较与逻辑运算符", 672)

=== 聚合函数

#diagram("mysql-10", "聚合函数", 736)

=== 分组查询

#diagram("mysql-11", "分组查询及 HAVING 子句", 736)

=== 排序查询

#diagram("mysql-12", "按字段排序", 736)

=== 分页查询

#diagram("mysql-13", "分页查询", 540)

== DCL · 用户与权限

#diagram("mysql-14", "用户与数据库权限的关系", 727)

=== 管理用户

#diagram("mysql-15", "管理用户的 SQL 语法", 636)

=== 权限控制

#diagram("mysql-16", "常用权限与含义", 736)

#diagram("mysql-17", "查看、授予和撤销权限", 736)

== 约束

#diagram("mysql-18", "表约束的类型与关键字", 736)

#diagram("mysql-19", "创建带约束的表", 736)

#diagram("mysql-20", "通过外键建立两张表之间的联系", 736)

```sql
# constraint 表示约束 fk_emp_id表示约束的名字
# 再后面就是进行约束的具体操作
alter table emp add constraint fk_emp_id foreign key (dept_id) references dept(id);
```
