#import "../../_course.typ": note, diagram

#show: note.with("3.2 数据定义", sql: true)

一个关系数据库管理系统的实例（instance）中可以建立多个数据库，一个#strong[数据库中可以建立多个模式，一个模式下通常包括多个表、视图和所有等数据库对象]

#diagram("sql-02", "数据定义语句与操作对象", 736)

== 3.2.1 定义语句格式

+ 定义模式

#diagram("sql-03", "创建模式的语法", 736)

如果省略\<模式名\>,那么模式名就默认为用户名

```sql
create schema "S-T" autohorization wang;
# 后面的模式名就默认为wang
create schema authorizaion wang;
# 在创建模式的同时在这个模式定义中进一步创建基本表、视图，定义授权
create schema test authorization wang;
```

+ 删除模式

#diagram("sql-04", "删除模式的两种方式", 736)

cascade级联表示在删除模式的同时把该模式中的#strong[所有的数据库对象全部删除]

restrict限制表示如果该模式中#strong[已经定义了下属的数据库对象]（如表、视图），则#strong[拒绝]该删除语句的执行。

也就是说只有该模式下没有任何下属对象时才能执行drop schema语句

```sql
drop schema zhang cascade;
# drop schema zhang restrict;
```

== 3.2.2 基本表的定义、删除与修改

=== 定义基本表

#diagram("sql-05", "基本表定义的语法", 736)

+ 建立一个学生表student

  ```sql
  create table student
  (
      Sno char(9) primary key, # 列级完整性约束条件，Sno是主码
      Sname char(20) unique, # Sname取值唯一
      Ssex char(2),
      Sage smallint,
      Sdept char(20)
  );
  ```

  最后末尾结束的时候不要加”,”了
+ 创立一个课程表Course

  ```sql
  create table Course
  (
      Cno char(4) primary key, # 列级完整性约束条件，Cno是主码
      Cname char(40) not null, # 列级完整性约束，Cname不能取空值
      Cpon char(4),
      Ccredit smallint,
      foreign key (Cpon) references Course(Cno)
   # 表级完整性约束条件，Cpon是外码，被参照表是Course,被参照列是Cno
  );
  ```

  说明参照表和被参照表可以是同一个表
+ 建立学生选课表SC

  ```sql
  create table sc
  (
      Sno char(9),
      Cno char(4),
      Grade smallint,
      primary key(Sno,Cno), # 主码由两个属性构成，必须作为表级完整性进行约束
      foreign key (Sno) references Student(Sno),
      foreign key (Cno) references Course (Cno)
  );
  ```

说明：

+ 常用完整性约束
  + 主码约束：primary key
  + 唯一性约束：unique
  + 非空值约束：not null
  + 参照完整性约束
  + primary key = unique + not null 主键不能为空，每个字段都不重复，unique可以为空，非空字段不重复

#diagram("sql-06", "模式与表的关系", 432)

=== 删除基本表

#diagram("sql-07", "删除基本表的语法", 480)

注意：

基本表删除会导致数据、表上的索引都删除，表上的#strong[视图往往仍然保留]，但无法引用

删除基本表时，系统会从数据字典中删取有关该基本表及其索引的描述

+ 删除学生student表

  ```sql
  drop table student;
  ```

=== 修改基本表

#diagram("sql-08", "修改基本表的语法", 736)

+ 向student表增加“入学时间”列，其数据类型为日期型

  ```sql
  alter table Student add Scome date;
  ```

  #strong[不论基本表中原来是否已有数据，新增加的列一律为空值]
+ 删除属性列
  + 直接/间接删除
    + 把表中要保留的列及其内容复制到一个新表中
    + 删除原表
    + 再将新表重命名为原表名

  ```sql
  alter table Student drop Scome;
  ```
+ #strong[将年龄的数据类型改为变半字长整数]

  ```sql
  alter table Student modify Sage smallint;
  ```

  注：修改原有的列定义有可能会破坏已有数据
+ 删除学生姓名必须取唯一值的约束，删除约束值的方法，同样对于primary key

  ```sql
  alter table Student
  drop constraint Sname;
  ```
+ 删除C表Cname唯一性完整性约束

  ```sql
  alter table C2834
  drop constraint Cname;
  ```
+ #strong[增加学生表S出生年月非空完整性约束]
  + ALTER TABLE \<数据表名\>

    CHANGE COLUMN \<字段名\>

    \<字段名\> \<数据类型\> NOT NULL;

    注：删除的时候就将NOT NULL变成NULL

  ```sql
  alter table s2834
  change Birth # 这边这个有点奇怪，用的是change
  Birth char(10) not null;
  ```
+ 针对SC表增加参照完整性

  ```sql
  alter table sc2834
  add constraint SC_S #SC_S是约束的名字
  foreign key (Sno)
  references s2834(Cno);
  ```
+ 增加SC表主码

  ```sql
  alter table sc2834
  add primary key(Sno,Cno)
  ```
+ 删除SC的外码

  ```sql
  alter table SC2834
  drop foreign key 'SC_S';# SC_S是之前定义的外键名字
  ```

== 3.2.3 建立与删除索引

+ 建立索引是加快查询的有效手段
+ 建立索引
  + DBA或表的属主（即建立表的人）根据需要建立
  + 有些DBMS自东建立以下列上的索引
    + primary key
    + unique
+ 维护索引
  + DBMS自动完成
+ 使用索引
  + DBMS自动选择是否使用索引以及使用哪些索引

=== 一、建立索引

#diagram("sql-09", "创建索引的语法", 736)

+ 表名指定要建索引的基本表的名字
+ 索引可以建立在该表的一列或多列上，各列名之间用逗号分隔
+ 用次序指定索引值的排列次序，升序ASC，降序DESC。缺省值：ASC
+ unique表明此索引的每一个索引值只对应唯一的数据记录
+ cluster表示要建立的索引是聚簇索引
  + 聚簇索引就是将这一列数据或者多列数据在内存中以连续的物理空间存储在一起，这个概念和顺序表是一样的
+ 索引对应的都是基本表的概念，因为具有数据
+ 为学生-课程数据库中的Studnt,Course,SC三个表建立索引。其中Student表按学号升序建唯一索引，Course表按课程号升序建唯一索引，SC表按学号升序和课程号降序建唯一索引

  ```sql
  create unique index Stusno on Student(Sno);
  create unique index Coucno on Course(Cno);
  create unique index SCno on SC(Sno asc,Cno desc);
  ```
+ 唯一索引（unique）
  + 对于已含重复值的属性列不能建unique索引
  + 对于某个列建立unique索引后，插入新纪录时DBMS会自动检查新记录在该列上是否取了重复值。这相当于增加了一个unique约束
+ 聚簇索引（cluster）
  + 建立聚簇索引后，基本表中的数据也需要按指定的聚簇属性值的升序或降序存放。也即聚簇索引的索引项顺序与表中记录的物理顺序一致。
  + 聚簇索引只能使用一次，因为列的存储位置已经固定了，不能通过聚簇索引再次改变其位置
  + 聚簇索引的使用范围：（这和对于顺序表的操作是一样的）
    + 很少对基本表进行增删操作
    + 很少对其中的边长列进行修改操作

=== 二、删除索引

注：删除索引时，系统会从数据字典中删去有关该索引的描述

删除Student表的Stusname索引

#diagram("sql-10", "删除索引的语法", 528)

```sql
drop index Stusname;
```
