#import "../../_course.typ": note, diagram

#show: note.with("3.4 数据更新", sql: true)

== 3.4.1 插入数据

+ 两种插入数据方式
  + 插入单个元组
  + 插入子查询结果
+ 插入单个元组

  #diagram("sql-29", "插入单个元组的语法", 736)

  功能：将新元组插入到指定表中
  + 将一个学生记录插入到Student表中

    ```sql
    insert
    into Student
    values('95020','陈冬','男','IS',18);
    ```
  + 插入一条选课记录

    ```sql
    insert
    into SC(Sno,Cno)
    values('95020','1');
    ```

    注意：在Grade上没有进行插值，那么新插入的记录在Grade列上取空值
    + into子句，就是into后面那部分的语法
      + 指定要插入数据的表名及属性列
      + 属性列的顺序可与表定义中的顺序不一致
      + 没有指定属性列：表示要插入的是一条完整的元组，且属性列属性与表定义中的顺序一致
      + 指定部分属性列：插入的元组在其余属性列上取空值
    + values子句，就是values后面那部分的语法
      + 提供的值必须与into子句匹配
        + 值的个数(不能超过前面into的属性列数)
        + 值的类型(要和前面的into属性列的类型相匹配)
+ 插入子查询结果

#diagram("sql-30", "插入子查询结果的语法", 384)

功能：将子查询结果插入到指定表中

+ 对每一个系，求学生的平均年龄，并把结果存入数据库

  ```sql
  create table Deptage
  (
      Sdept char(15),
      Avgage smallint
  );
  insert
  into Deptage(Sdept,Avgage)
  # 子查询
      select Sdept,AVG(Sage)
      from Student
      group by Sdept;
  ```
  + into子句（与插入单条元组类似）
    + 指定要插入数据的表名及属性列
    + 属性列的顺序可与表定义中的顺序不一致
    + 没有指定属性列：表示要插入的是一条完整的元组
    + 指定部分属性列：插入的元组在其余属性列上取空值
  + 子查询
    + select子句目标列必须与into子句匹配
      + 值的个数
      + 值的类型
  + DBMS在执行#strong[插入语句]时会检查所插元组是否破坏表上已定义的完整性规则(三条完整性都有考虑到)
    + 实体完整性
    + 参照完整性
    + 用户定义的完整性
      + 对于有NOT NULL约束的属性列是否提供了非空值
      + 对于有UNIQUE约束的属性列是否提供了非重复值
      + 对于有值域约束的属性列所提供的属性值是否在值域范围内

== 3.4.2 修改数据

#diagram("sql-31", "UPDATE 更新语句", 736)

功能：修改指定表中满足where子句条件的元组

三种修改方式

+ 修改某一个元组的值
  + 将学生95001的年龄改为22岁

    ```sql
    update Studenst
    set Sage = 22
    where Sno = '95001';
    ```
+ 修改多个元组的值
  + 将信息系所有学生的年龄增加1岁

    ```sql
    update Student
    set Sage = Sage + 1
    where Sdept = 'IS';
    ```
  + 将所有学生的年龄增加1岁

    ```sql
    update Student
    set Sage = Sage + 1
    ```
+ 带子查询的修改语句
  + 将计算机科学系全体学生的成绩置零

    ```sql
    update SC
    set grade = 0
    where 'CS' = (
        select Sdept
        from Student
        where Student.Sno = SC.Sno
    );
    ```

  注意：
  + set子句
    + 指定修改方式，要修改的列，修改后的值
  + where子句
    + 指定要修改的元组
    + 缺省表示要修改表中的所有元组
  + DBMS在执行#strong[修改语句]时会检查修改操作是否破坏表上已定义的完整性规则(就两个完整性)
    + 实体完整性
    + 主码不允许修改
    + 用户定义大的完整性
      + not null约束
      + unique约束
      + 值域约束

== 3.4.3 删除数据

#diagram("sql-32", "DELETE 删除语句", 438)

功能：删除指定表中满足where子句条件的元组

where子句:

+ 指定要删除的元组
+ 缺省表示要修改表中的所有元组

三种删除方式：

+ 删除某一个元组的值
  + 删除学号为95019的学生记录

    ```sql
    delete
    from Student
    where Sno = '95019';
    ```
+ 删除多个元组的值
  + 删除2号课程的所有选课记录

    ```sql
    delete
    from SC
    where Cno = '2;
    ```
  + 删除所有的学生的选课记录

    ```sql
    delete
    from SC;
    ```
+ 带子查询的删除语句
  + 删除计算机科学系所有学生的选课记录

    ```sql
    delete
    from SC
    where 'CS' =
    (
        select Sdept
        from Student
        where Student.Sno = SC.Sno
    );
    ```
+ DBMS在执行#strong[删除语句]时会检查所插元组是否破坏表上已定义的完整性规则
  + 参照完整性
    + 不允许删除
    + 级联删除
      + 注意复习数据定义里的cascade 和 restrict
      + #link("../definition/")[3.2 数据定义]
+ DBMS在执行插入、删除、更新语句时必须保证数据库的一致性
  + 必须有事物的概念和原子性
  + 完整性检查和保证
