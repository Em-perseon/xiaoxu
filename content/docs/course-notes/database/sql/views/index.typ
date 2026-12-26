#import "../../_course.typ": note, diagram

#show: note.with("3.5 视图", sql: true)

+ 视图的特点
  + 虚表，是从一个或几个基本表（或视图）导出的表
  + 只存放视图的定义，不会出现数据的冗余
  + 基表中对的数据发生变化，从视图中查询出的数据也随之改变
+ 基于视图的操作
  + 查询
  + 删除
  + 受限更新
  + 定义基于该视图的新视图

== 3.5.1 定义视图

=== 1、建立视图

#diagram("sql-33", "创建视图的语法", 736)

+ DBMS执行create view语句时只是把视图定义存入数据字典，#strong[并不执行其中的select语句]
+ 在对视图查询时，按视图的定义从基本表中将数据查出
+ 组成视图的属性列名可以
  + 全部省略
    + 由子查询中select目标列中的诸字段组成
  + 全部指定（明确指明组成视图的所有列名）
    + 某个目标列是集函数或列表达式（无法通过名字进行调用）
    + 目标列为\*
    + 多表连时选出几个同名列作为视图的字段
    + 需要在视图中为某个列启用新的更合适的名字
+ 建立信息系学生的视图

  ```sql
  create view IS_Student
  as
  select Sno,Sname,Sage
  from Student
  where Sdept = 'IS';
  ```

  行列子集视图的定义
  + 从#strong[单个基本表]导出
  + 只是#strong[去掉了]基本表的#strong[某些行]和#strong[某些列]
  + #strong[保留了主码]
+ with check option
  + 透过视图进行增删改操作时，不得破坏视图定义中的#strong[谓词条件]，也就是每次在对基本表的操作时都会带上这个约束条件，然后那么映射出视图也会带有这个约束条件
  + 建立信息系学生的视图，并要求透过该视图进行的更新操作#strong[只涉及信息系学生]

    ```sql
    create view IS_Student
    as
    select Sno,Sname,Sage
    from Student
    where Sdept = 'IS'
    with check option;
    ```
  + 对IS\_Student视图的更新操作
    + 修改操作：DBMS自动加上Sdept= 'IS'的条件
    + 删除操作：DBMS自动加上Sdept= 'IS'的条件
    + 插入操作：DBMS自动检查Sdept属性值是否为'IS’
      + 如果不是，则拒绝该插入操作
      + 如果没有提供Sdept属性值，则自动定义Sdept为'IS’
+ 基于多个基表的视图
  + 建立信息系选修了1号课程的学生视图

    ```sql
    create view IS_S1(Sno,Sname,Grade)
    as
    select Student.Sno,Sname,Grade//进行一个自然连接
    where Sdept = 'IS' and
                Student.Sno = SC.Sno and
                SC.Cno = '1';
    ```
  + 建立信息系选修了1号课程且成绩在90分以上的学生的视图

    ```sql
    create view IS_S2
    as
    select Sno,Sname,Grade
    from IS_S1
    where Grade >= 90;
    ```
  + 定义一个反映学生出生年份的视图

    ```sql
    create view BT_S(Sno,Sname,Sbirth)
    as
    select Sno,Sname,2008 - Sage
    from Student
    ```

    #strong[设置一些派生属性列, 也称为虚拟列--Sbirth（因为2008 - Sage是一个表达式，无法直接进行调用）]

    带表达式的视图必须明确定义组成视图的各个属性列名
  + 将学生的学号及他的平均成绩定义为一个视图假设SC表中“成绩”列Grade为数字型

    ```sql
    create view S_g(Sno,Gavg)
    as
    select Sno,AVG(Grade)
    from SC
    group by Sno;
    ```
+ 一类不易扩充的视图
  + 以 #strong[SELECT \* 方式创建的视图可扩充性差]，应尽可能避免
  + 将Student表中所有女生记录定义为一个视图

    ```sql
    create view F_Student(stdnum,name,sex,age,dept)
    as select *
    from Student
    where Ssex = '女';
    ```

    缺点：#strong[可扩充性差的原因]：#strong[修改基本表]Student的结构后，Student表与F\_Student1#strong[视图的映像关系被破坏]，导致该视图#strong[不能正确工作]，比如添加一列属性
  + 修改方法（就是设定属性列就不会具有可扩充性差的缺点）

    ```sql
    create view F_Student2(stdnum,name,sex,age,dept)
    as
    select Sno,Sname,Ssex,Sage,Sdept
    from Stundent
    where Ssex = '女';
    ```

    为基本表Student增加属性列不会破坏Student表与D\_Student2视图的映像关系

=== 2、删除视图

#diagram("sql-34", "删除视图的语法", 543)

+ 该语句从数字字典中删除指定的视图定义
+ 由该视图导出的其他视图定义仍在数据字典中，但已不能使用，必须显示删除
+ 删除基本表时，由该基本表导出的所有视图定义都必须显示删除
+ 删除视图IS\_S1

  ```sql
  drop view IS_S1;
  ```

== 3.5.2 查询视图

+ 从用户角度：查询视图与查询基本表相同
+ #strong[DBMS实现视图查询的方法（还是有点不太理解两者的区别），就是一个先对基本表进行选择操作，另一个是同时进行]
  + #strong[实体化视图]（view materializaion）
    + 有效性检查：检查所查询的视图是否存在
    + 执行视图定义，将视图临时实体化，生成临时表
    + 查询视图转换为查询临时表
    + 查询完毕删除被实体化的视图（临时表）
  + #strong[视图消解法]（View Resolution）
    + 进行有效性检查，检查查询的表、视图等是否存在。如果存在，则从数据字典中取出视图的定义
    + 把视图定义中的子查询与用户的查询结合起来，转化成等价的对基本表的查询
    + 执行修正后的查询
    + 局限性：有些情况下，视图消解法不能生成正确查询。采用视图消解法的DBMS会限制这类查询
  + 在信息系学生的视图中找出年龄小于20岁的学生

    ```sql
    # 实体化视图
    select Sno,Sage
    from IS_Stundent
    where Sage < 20;

    # IS_Student视图的定义
    create view IS_Student
    as
    select Sno,Sname,Sage
    from Student
    where Sdept = 'IS';
    ```
  + 视图消解法

    ```sql
    select Sno,Sage
    from Student
    where Sdept = 'IS' and Sage < 20;
    ```
  + 查询信息系选修了1号课程的学生

    ```sql
    select Sno,Sname
    from IS_Student,SC
    where IS_Student.Sno = SC.Sno and
    SC.Cno = '1';
    ```
  + 在S\_G视图中查询平均成绩在90分以上的学生学号和平均成绩

    ```sql
    select *
    from S_G
    where Gavg >= 90;

    #S_G视图定义
    create view S_G(Sno,Gavg)
    as
    select Sno,avg（Grade)
    from SC
    group by Sno;
    ```
  + 查询转换（转换到基本表上）

    ```sql
    # 错误,where 子句中是不能用聚集函数作为条件表达式子的
    select Sno,avg(Grade)
    from SC
    where avg(Grade) >= 90
    group by Sno

    # 正确
    select Sno,avg(Grade)
    from SC
    group by Sno
    having avg(Grade) >= 90;
    ```

== 3.5.3 更新视图

+ 用户角度：更新视图与更新基本表相同
+ DBMS实现视图更新的方法
  + 视图实体化法
  + 视图消解法
+ 指定with check option子句后DBMS在更新时会进行检查，防止用户通过视图对不属于视图范围内的基本表数据进行更新
+ 将信息系学生视图IS\_Student中学号95002的学生姓名改为“刘辰”

  ```sql
  update IS_Student
  set Sname = '刘晨'
  where Sno = '95002';

  # 转化后的语句
  update Student
  set Sname = '刘晨'
  where Sno = '95002' and Sdept = 'IS';
  ```
+ 向信息系学生视图IS\_S中插入一个新的学生记录：95029，赵新，20岁

  ```sql
  insert
  into IS_Student
  values('95029','赵新',20);

  # 转化为对基本表的更新
  insert
  into Student(Sno,Sname,Sage,Sdept)
  values('95029','赵新',20,'IS');
  ```
+ 删除视图CS\_S中学号为95029的记录

  ```sql
  delete
  from IS_Student
  where Sno = '95029';

  # 转化为对基本表的更新
  delete
  from Student
  where Sno = '95029' and Sdept = 'IS';
  ```
+ 更新视图的限制
  + 一些视图是不可更新的，因为对这些视图的更新不能唯一地有意义地转换成相对应基本表的更新
  + 视图S\_G为不可更新视图

    ```sql
    create view S_G(Sno,Gavg)
    as
    select Sno,avg(Grade)
    from SC
    group by Sno;
    ```
  + 对于如下更新语句:

    ```sql
    update S_G
    set Gavg = 90 # 无法单单直接将平均成绩进行更新，这要涉及到许多成绩的变化
    where Sno = '95001';
    ```
  + 上课习题问题

    ```sql
    create view GOOD_SC
    as
    select Sno,Cno,Grade
    from SC
    where Grade >
    (select AVG(Grade)
    from SC);
    ```

  这个是可以更新的，因为视图GOOD\_SC的属性列只有Sno,Cno,Grade，这些都是#strong[单个属性列]，并#strong[不是聚集函数得到的属性列]，因此可以进行单独的更新行为
+ 视图的可更新性质
  + 理论上可更新
    + 允许更新
    + 不允许更新
  + 理论上不可更新
    + 不允许更新
  + 允许对行列子集视图进行更新
  + 对其他类型视图的更新不同系统有不同限制

== 3.5.4 视图的作用

+ #strong[视图能够简化用户操作]
  + 当视图中数据不是直接来自基本表时，定义视图能够简化用户的操作
  + 基于多张表连接形成的视图
  + 基于复杂嵌套查询的视图
  + 含导出属性的视图
+ #strong[视图使用户能以多种角度看待同一数据]
  + 视图机制能使不同用户以不同方式看待同一数据，适应数据库共享的需求
+ #strong[视图对重构数据库提供了一定程度的逻辑独立性]
  + 数据的逻辑独立性是指当数据库重构造时，如增加新的关系或对原有的关系增加新的字段，用户的应用程序不会受影响。
  + 举个例子，比如将学生关系Student拆分为两个表后，通过视图还是可以重新建立一个Student表，这使得用户的应用程序通过视图任然能够查找到数据
  + 但视图只能在一定程度上提供数据的逻辑独立性
    + 由于对视图的更新是有条件的，因此应用程序中修改数据的语句仍会因基本表结构的改变而改变
+ #strong[视图能够对机密数据提供安全保护]
  + 对不同用户定义不同视图，使每个用户只能看到他有权看到的数据
  + 通过with check option对关键数据定义操作时间限制，就是只有在这一段时间内，用户才能对数据库进行操作
  + 建立1号课程的选课视图，并要求透过该视图进行的更新操作只涉及1号课程，同时对该视图的任何操作只能在工作时间进行。

    ```sql
    create view IS_SC
    as
    select Sno,Cno,Grade
    from SC
    where Cno = '1'
    and to_char(sysdata,'HH24') between 9 and 17
    with check option;
    ```
