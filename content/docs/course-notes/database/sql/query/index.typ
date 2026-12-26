#import "../../_course.typ": note, diagram

#show: note.with("3.3 数据查询", sql: true)

== 3.3.1 概述

#diagram("sql-11", "SELECT 查询语句的组成", 736)

+ select子句：指定要显示的属性列，后面的all和ditstinct区分在于distinct会选择不重复的记录
+ from子句：指定查询对象（基本表或视图）
+ where子句：指定查询条件
+ group by子句：对查询结果按指定列的值分组，该属性列值相等的元组为一个组，通常会在每组中作用集函数
  + group by与index区别：group by只作用于显示，不改变数据的原有的物理存储路径，而index后台具有指针，会对数据的物理地址的存储进行改变
+ having短语：筛选出只有满足指定条件的组
  + 只有group by后才会有having短语
+ order by子句：对查询结果表按指定列值的升序或降序排序

== 3.3.2 单表查询

查询仅涉及一个表，是一种最简单的查询操作\
一、选择表中的若干列\
二、选择表中的若干元组\
三、对查询结果排序\
四、使用集函数\
五、对查询结果分组

=== 一、选择表中的若干列

+ 查询指定列
  + 查询全体学生的学号与姓名

    ```sql
    select Sno,Sname
    from Student
    ```
  + 查询全体学生的姓名、学号、所在系

    ```sql
    select Sname,Sno,Sdept
    from Student;
    ```
+ 查询全部列
  + 查询全体学生的详细记录

    ```sql
    select *
    from Student;
    ```
+ 查询经过计算的值
  + SELECT子句的\<目标列表达式\>为表达式\
    算术表达式\
    字符串常量\
    函数\
    列别名\
    等等
  + 查询全体学生的姓名及其出生年份

    ```sql
    select Sname,2023 - Sage
    from Student;
    ```
  + 查询全体学生的姓名、出生年份和所有系，要求用小写字母表示所有系名

    ```sql
    select Sname,'Year of Birth:',2023 - Sage,islower(Sdept)
    from Student;
    ```

    其中’Year of Birth:’表示字符常量，输出的结果就是这个东西
  + 使用列别名改变查询结果的列标题

    ```sql
    select Sname Name ,2023 - Sage birthday,islower(Sdept) department
    from Student;
    ```

=== 二、选择表中的若干元组

=== 消除取值重复的行

+ 在select子句中使用distinct短语

#diagram("sql-12", "学生选课表 SC 的样例数据", 501)

+ 查询选修了课程的学生学号

  ```sql
  select Sno from SC; # 默认all
  select all Sno from SC;
  ```

  #diagram("sql-13", "未去重的学号查询结果", 237)

```sql
select distinct Sno # 就是将不重复的Sno展示出来
from SC;
```

#diagram("sql-14", "去重后的学号查询结果", 210)

注意distinct短语的作用范围时所有目标列

例：查询选修课程的各种成绩

错误的写法：

```sql
select distinct Cno,distinct Grade
from SC;
```

正确的写法：

```sql
select distinct Cno,Grade
from SC;
```

=== 三、查询满足条件的元组

#diagram("sql-15", "常用查询条件与谓词", 704)

+ 比较大小
  + 在where子句的\<比较条件\>中使用比较运算符
    + #[]=,\>,\<,\> =,\< =,! =,\<\>,!\>,!\<
    + 逻辑运算符not + 比较运算符
  + 查询所有年龄在20岁以下的学生姓名及其年龄

    ```sql
    select Sname,Sage
    from Student
    where age < 20;

    select Sname,Sage
    from Student
    where not Sage >= 20;
    ```
+ 确定范围
  + 使用谓词between … and … 或者 not between … and …
  + 查询年龄在20\~30岁（包括20岁和23岁）之间的学生的姓名、系别和年龄

  ```sql
  select Sname,Sdept,Sage
  from Student
  where Sage between 20 and 30;
  ```

  c. 查询年龄不在20\~23岁之间的学生姓名、系别和年龄

  ```sql
  select Snmae,Sdept,Sage
  from Student
  where age not between 20 and 23;
  ```
+ 确定集合
  + 使用谓词 in \<值表\> ,not in \<值表\>
    + \<值表\>:用逗号分隔的一组取值
  + 查询信息系（IS）、数学系（MA）和计算机科学系（CS）学生的姓名和性别

    ```sql
    select Sname,Ssex
    from Student
    where Sdept in ('IS','MA','CS');
    ```
+ 字符串匹配

  #diagram("sql-16", "LIKE 的匹配形式", 666)
  + \<匹配串\>:指定匹配模板
  + 匹配模板：固定字符串或含通配符的字符串
  + 当前匹配模板为固定字符串时，可以用 = 运算符取代like谓词，用！=或\<\>运算符取代not like谓词
  + 通配符
    + %（百分号）代表任意长度（长度可以为0）的#strong[字符串]
      + 例：a%b表示以a开头，以b几位的任意长度的字符串。如acb,addgb,ab等都满足该匹配串
    + \_（下横线）代表任意#strong[单个字符]
      + 例：a\_b表示以a开头，以b结尾的长度为3的任意字符串。如acb,afb等都满足该匹配串
  + escape短语
    + 当用户要查询的字符串本身就含有%或\_时，要使用escape‘\<换码字符\>’短语对通配符进行转义。
  + 例题
    + 匹配模板为固定字符串
      + 查询学号为95001的学生的详细情况

      ```sql
      select *
      from Student
      where Sno like '95001';

      select *
      from Student
      where Sno  '95001';
      ```
    + 匹配模板为含通配符的字符串

      注意：数据库字符集为ASCII时一个汉字需要两个\_；当字符集为GBK时只需要一个\_。
      + 查询素有姓刘学生的姓名、学号和性别

        ```sql
        select Sname,Sno,Ssex
        from Student
        where Sname like '刘%';
        ```
      + 查询姓”欧阳“且全名为四个汉字的学生姓名

        ```sql
        select Sname
        from Student
        where Sname like '欧阳__';
        ```
      + 查询名字中第2个字为’阳’字的学生的姓名和学号

        ```sql
        select Sname,Sno
        from Student
        where Sname like '__阳%';
        ```
      + 查询所有不姓刘的学生姓名

        ```sql
        select Sname,Sno,Ssex
        from Student
        where Sname not like '刘%';
        ```
    + 使用换码字符将通配符转义为普通字符

      注：escape的作用是将匹配串中的\_或者是%还原成其原来应该有的意思，而不是作为通配符
      + 查询DB\_Design课程的课程号和学分

        ```sql
        select Cno,Ccredit
        from Course
        where Cname like 'DB\_Design'
        escape '\';
        ```
      + 查询以’DB\_‘为开头，且倒数第3个字符为i的课程的详细情况

        ```sql
        select *
        from Course
        where Cname like 'DB\_%i__';
        escape'\';
        ```
    + 涉及空值的查询
      + 使用谓词is null或 is not null
      + 注意：is null 不能用 “ = null”替代
      + 某些学生选修课程后没有参加考试，所以有选课记录，但没有考试成绩。查询缺少成绩的学生的学号和相应的课程号。

        ```sql
        select Sno,Cno
        from SC
        where Grade is null;
        ```
      + 查所有有成绩的学生学号和课程号

        ```sql
        select Sno,Cno
        from SC
        where Grade is not null;
        ```
    + 多重条件查询
      + 用逻辑运算符and和or来联结多个查询条件
        + and的优先级高于or
        + 可以用括号改变优先级
      + 可用来实现多种其他谓词
        + \[not\] in
        + \[not\] between … and …
      + 查询计算机系年龄在20岁以下的学生姓名

        ```sql
        select Sname
        from Student
        where Sage < 20 and Sdept = 'CS';
        ```
      + 查询信息系（IS）、数学系（MA）和计算机科学系（CS）学生的姓名和性别。

        ```sql
        select Sname,Ssex
        from Student
        where Sdept= ' IS ' OR Sdept= ' MA' OR Sdept= ' CS ';
        ```
      + 查询年龄在20\~23岁（包括20岁和23岁）之间的学生的姓名、系别和年龄。

        ```sql
        select Sname,Sdept,Sage
        from Student
        where Sage between 20 and 23

        select Sname,Sdept,Sage
        from Student
        where Sage >=20 and Sage <= 23;
        ```

=== 四、对查询结果排序

+ 使用order by子句
  + 可以按一个或多个属性列排序
  + 升序:ACS，降序:DESC，缺省值为升序
+ 当排序列含空值时，就是当前列中有的属性列的值为空的情况，将空值的值视作为无穷大
  + ASC:排序列为空值的元组最后显示
  + DESC:排序列为空值的元组最先显示
+ 查询选修了3号课程的学生的学号及其成绩，查询结果按分数降序排列。

  ```sql
  select Sno,Grade
  from SC
  where Cno = '3'
  order by Grade DESC
  ```
+ 查询全体学生情况，查询结果按所在系的系号升序排列，同一系中的学生按年龄降序排列。

  ```sql
  select *
  from Student
  order by Sdept,Sage desc;
  ```

=== 五、使用集函数

+ 5类主要集函数

  1、计数\
  COUNT（\[DISTINCT|ALL\] \*）\
  COUNT（\[DISTINCT|ALL\] \<列名\>）\#注意这边count(列名)表示只要有值就算入count当中\
  2、计算总和\
  SUM（\[DISTINCT|ALL\] \<列名\>）\
  3、计算平均值\
  AVG（\[DISTINCT|ALL\] \<列名\>）

  4、求最大值\
  MAX（\[DISTINCT|ALL\] \<列名\>）\
  5、求最小值\
  MIN（\[DISTINCT|ALL\] \<列名\>）\
  DISTINCT短语：在计算时要取消指定列中的重复值\
  ALL短语：不取消重复值\
  ALL为缺省值
  + 查询学生总人数。

    ```sql
    select count(*) from Student;
    ```
  + 查询选修了课程的学生人数

    ```sql
    select count(distinct Sno) from SC;
    ```

    思考？select count(Cno) from SC可以吗？不可以，因为一个学生可选择三门课程，那么最后统计出来的结果就是多的，distinct也不行，因为多个学生对于一门课程这样最后会少统计学生人数

    注：用distinct可以避免重复计算学生人数
  + 计算1号课程的学生平均成绩。

    ```sql
    select AVG(Grade)
    from SC
    where Cno = '1';
    ```
  + 查询选修1号课程的学生最高分数。

    ```sql
    select MAX(Grade)
    from SC
    where Cno = '1';
    ```

=== 六、对查询结果分组

使用group by子句分组

细化集函数的作用对象

+ 未对查询结果分组，集函数将作用于整个查询结果
+ 对查询结果分组后，集函数将分别作用于每个组
+ 求各个课程号及相应的选课人数。

  ```sql
  select Cno,count(Sno)
  from SC
  group by Cno;
  ```

  #diagram("sql-17", "按课程号分组统计选课人数", 624)

  注：
  + GROUP BY子句的作用对象是查询的中间结果表
  + 分组方法：按指定的一列或多列值分组，值相等的为一组
  + 使用GROUP BY子句后，SELECT子句的列名中只能出现分组属性和集函数
+ 查询选修了3门以上课程的学生学号

  ```sql
  select Sno
  from SC
  group by Sno
  having count(*) > 3;
  ```
+ 查询有3门以上课程是90分以上的学生的学号及（90分以上的）课程数

  ```sql
  select Sno,count(*)
  from SC
  where grade >= 90
  group by Sno
  having count(*) >= 3;
  ```

注:

+ 使用HAVING短语筛选最终输出结果
  + 只有满足HAVING短语指定条件的组才输出
  + HAVING短语与WHERE子句的区别：作用对象不同
    + WHERE子句作用于基表或视图，从中选择满足条件的元组
    + HAVING短语作用于组，从中选择满足条件的组

== 3.3.3 连接查询

同时涉及多个表的查询称为连接查询

用来连接两个表的条件称为连接条件或连接谓词

#diagram("sql-18", "连接条件中的比较运算符", 736, caption: [什么时候加表名？当两个列的名字相同的时候，需要加表名来进行区分])

#diagram("sql-19", "使用 BETWEEN 指定连接条件", 736)

连接字段

+ 连接谓词中的列名称为连接字段
+ 连接条件中的各连接字段类型必须是可比的，但不必是相同的
  + 即连接字段相当于要来自相同的域，属性名可以不同，只需要类型相同

=== 连接操作的执行过程

+ #strong[嵌套循环法]
  + 首先在表1中找到第一个元组，然后从头开始扫描表2，逐一查找满足连接条件的元组，找到后就将表1中的第一个元组与该元组拼接起来，形成结果表中一个元组
  + 表2全部查找完后，再找表1中第二个元组，然后再从头开始扫描表2，逐一查找满足连接条件的元组，找到后就将表1中的第二个元组与该元组拼接起来，形成结果表中一个元组
  + 重复上述操作，直到表1中的全部元组都处理完毕
+ #strong[排序合并法]
  + 常用于等值连接
  + 首先按连接属性对表1和表2排序
  + 对表1的第一个元组，从头开始扫描表2，顺序查找满足连接条件的元组，找到后就将表1中的第一个元组与该元组拼接起来，形成结果表中一个元组。当遇到表2中第一条大于表1连接字段值的元组时，对表2的查询不再继续
  + 找到表1的第二条元组，然后从刚才的中断点处继续顺序扫描表2，查找满足连接条件的元组，找到后就将表1中的第二条元组与该元组拼接起来，形成结果表中一个元组。直接遇到表2中大于表1连接字段值的元组时，对表2的查询不再继续
  + 重复上述操作，直到表1或表2中的全部元组都处理完毕为止
+ #strong[索引连接]
  + 对表2按连接字段建立索引
  + 对表1中的每个元组，依次根据其连接字段值查询表2的索引，从中找到满足条件的元组，找到后就将表1中的第一个元组与该元组拼接起来，形成结果表中一个元组

SQL中连接查询的主要类型

+ #strong[广义笛卡尔积]
  + 不带连接谓词的连接
  + 很少使用

  ```sql
  # Student.*和SC.*就表示选择全部进行展示
  select Student.*,SC.*
  # 这边就是表示连接
  from Student,SC
  ```
+ #strong[等值连接(含自然连接)]

  连接运算符为 = 的连接操作

  #diagram("sql-20", "等值连接条件", 726)

  任何子句中引用表1和表2中同名属性时，都必须加表名前缀。引用唯一属性名时可以加也可以省略表名前缀。

  ```sql
  # Student.*和SC.*就表示选择全部进行展示
  select Student.*,SC.*
  # 这边是表示连接
  from Student,SC
  where Student.Sno = SC.Sno;
  ```

  自然连接——等值连接的一种特殊情况，把目标列中重复的属性列去掉

  ```sql
  # 只选择Student中的Sno，不选择SC中的Sno，以此来得到自然连接的效果
  select Student.Sno,Sname,Ssex,Sage,Sdept,Cno,Grade
  from Student,SC
  where Student.Sno = SC.Sno;
  ```
+ #strong[非等值连接查询]

  连接运算不是 = 的连接操作

  #diagram("sql-21", "比较与范围连接条件", 736)
+ #strong[自身连接查询]
  + 一个表与其自己进行连接，称为表的自身连接
  + 需要#strong[给表起别名]以示区别
  + 由于所有属性名都是同名属性，因此必须使用别名前缀

  ```sql
  select FIRST.Cno,SECOND.Cpon
  from Course FIRST,Course SECOND
  where FIRST.Cpon = SECOND.Cno;# 注意这边是间接先修课的形式
  ```

  #diagram("sql-22", "课程表的第一个副本 FIRST", 480)

  #diagram("sql-23", "课程表的第二个副本 SECOND", 480)

  #diagram("sql-24", "先修课程查询结果", 336)
+ #strong[外连接查询]
  + 外连接与普通连接的区别
    + 普通连接操作只输出满足连接条件的元组
    + 外连接操作以指定表为连接主体，将主体表中#strong[不满足连接条件的元组一并输出]
    + 本案例中就是没有选课的同学最后也能展现出来

      ```sql
      select Student.Sno,Sname,Ssex,Sage,Sdept,Cno,Grade
      from Student left outer join SC on (Student.Sno = SC.Sno)
      ```

  #diagram("sql-25", "学生信息与选课记录的连接结果", 528)

  注意：
  + 在表名后面加外连接操作符(\*)或(+)指定非主体表
  + 非主体表有一“万能”的虚行，该行全部由空值组成
  + 虚行可以和主体表中所有不满足连接条件的元组进行连接
  + 由于虚行各列全部是空值，因此与虚行连接的结果中，来自非主体表的属性值全部是空值
+ #strong[复合条件连接查询]
  + where子句当中含有多个连接条件时，称为符合条件连接
  + 查询选修2号课程且成绩在90分以上的所有学生的\
    学号、姓名

    ```sql
    select Student.Sno,Student.Sname
    from Student.SC
    where Student.Sno = SC.Sno and /*连接谓词*/
                SC.Cno = '2' and /*其他条件*/
                SC,Gradee > 90; /*其他条件*/
    ```
  + 多表连接

    查询每个学生的学号、姓名、选修的课程名及成绩

    ```sql
    select Student.Sno,Sname,Cname,Grade
    from Student,SC,Course
    where Student.Sno = SC.Sno
                and SC.Cno = Course.Cno;
    ```

== 3.3.4 嵌套查询

（其中不加order by,因为order by停留于表面）

=== 嵌套查询概述

+ 一个select-from-where语句称为一个查询块
+ 将一个查询块嵌套在另一个查询块的where子句或having短语的条件中的查询称为嵌套查询
+ 查询选修了2号课程的学生姓名

  ```sql
  select Sname
  from Student
  where Sno in
              (select Sno
              from SC
              where Cno = '2');
  ```
+ 子查询的限制
  + 不能使用order by子句
+ 层层嵌套方式反映了SQL语言的结构化
+ 有些嵌套查询可以用连接运算代替

=== 嵌套查询分类

+ 不想关子查询
  + 子查询的查询条件不依赖于父查询
  + 就是子查询中没有出现父查询当中的属性列
+ 相关子查询
  + 子查询的查询条件依赖于父查询
  + 子查询中用到了父查询当中的属性列

=== 嵌套查询求解方法

+ 不相关子查询
  + 是由里向外逐层处理。即每个子查询在上一级查询处理之前求解，子查询的结果用于建立其父查询的查找条件。
+ 相关子查询
  + 首先取外层查询中表的第一个元组，根据它与内层查询相关的属性值处理内层查询相关的属性值处理内层查询,若where子句返回值为真，则取此元组放入结果表;
  + 然后再取外层表的下一个元组;
  + 重复这一过程，直到外层表全部检查完为止

=== 引出子查询的谓词

+ 带有in谓词的子查询
  + 查询与“刘晨”在同一个系学习的学生。此查询要求可以分步来完成

    ```sql
    select Sdept
    from Student
    where Sname = '刘晨';
    ```
  + 查找所有在IS系学习的学生

    ```sql
    select Sno,Sname,Sdept
    from Student
    where Sdept = 'IS';
    ```
  + 将第一步查询嵌入到第二步查询的条件中

    ```sql
    select Sno,Sname,Sdept
    from Student
    where Sdept in
                (select Sdept
                from Student
                where Sname = '刘晨');
    ```
  + 或者用自身连接完成本查询的要求

    ```sql
    # 自身连接需要进行取别名
    select S1.Sno,S1.Sname,S1.Sdept
    from Student S1 ,Student S2
    where S1.Sdept = S2.dept
    and S2.Sname = '刘晨';
    ```
  + 父查询和子查询中的表均可以定义别名

    ```sql
    select Sno,Sname,Sdept
    from Student S1
    where S1.Sdept in
    (
        select Sdept
        from Student S2
        where S2.Sname = '刘晨');
    ```
  + 查询选修了课程名为“信息系统”的学生学号和姓名

    ```sql
    select Sno,Sname # 3、最后在Student关系中取出Sno和Sname
    from SC
    where Sno in
    (
        select Sno # 2、然后在SC关系中找出选修了该课程的学生学号
        from SC
        where Cno in
        (
            select Cno # 1、首先在Course关系中找出“信息系统”的课程好，结果为3号
            from C
            where Cname = '信息系统')
    );
    ```
  + 用连接查询

    ```sql
    select Student.Sno,Sname #Sno因为在多个表中有出现，因此需要通过表名+属性来进行区分
    from Student,SC,Course # 三个表进行自然连接
    where Student.Sno = SC.Sno and
                SC.Cno = Course.Cno and
                Course.Cname = '信息系统';
    ```

+ 带有比较运算符的子查询

  当能确切知道内层查询返回#strong[单值(就是有确定的唯一值）]时，可以用比较运算符号

  与any或all谓词配合使用

  注: any?? all?? 复习

  复习个棒棒锤，后面才学的，复习的应该是谓词的概念以及什么是基本关系，王老师上课又提了
  + 假设一个学生只可能在一个系学习，并且必须属于一个系，则在\[例37\]可以用 = 代替IN

    ```sql
    select Sno,Sname,Sdept
    from Student
    where Sdept =
            select Sdept
            from Student
            where Sname = '刘晨'
    ```

    注：子查询一定要跟在比较符之后

    ```sql
    # 错误示范
    SELECT  Sno，Sname，Sdept
            FROM Student
            WHERE(
            SELECT Sdept
            FROM Student
            WHERE Sname= ‘ 刘晨 ’ ) = Sdept；# 不可以将Sdept放到后面去
    ```
+ 带有any或all谓词的子查询
  + 谓词语义
    + any:某值
    + all:所有值
    + 注：集函数（max，min，avg等等）针对的是属性列，而any,all针对的是集合
  + 需要配合使用比较运算符（注：any表示的某一个值，并不是代表任一，而all表示全部，由任一的感觉
    + \> ANY 大于子查询结果中的某个值
    + \> ALL 大于子查询结果中的所有值
    + \< ANY 小于子查询结果中的某个值
    + \< ALL 小于子查询结果中的所有值
    + \>= ANY 大于等于子查询结果中的某个值
    + \>= ALL 大于等于子查询结果中的所有值
    + \<= ANY 小于等于子查询结果中的某个值
    + \<= ALL 小于等于子查询结果中的所有值
    + #[]= ANY 等于子查询结果中的某个值
    + #[]=ALL 等于子查询结果中的所有值（通常没有实际意义）
    + !=（或\<\>）ANY 不等于子查询结果中的某个值
    + !=（或\<\>）ALL 不等于子查询结果中的任何一个值
  + 带有ANY或ALL谓词的子查询
    + 查询其他系中比信息系任意一个(#strong[其中某一个])学生年龄小的学生姓名和年龄

      ```sql
      select Sname,Sage
      from Student
      where Sage<any (Select Sage
                                      from Student
                                      where Sdept = 'IS';
                          and Sdept <> 'IS';dao
      ```
    + 执行过程
      + DBMS执行此查询时，首先处理子查询，找出IS系中所有学生的年龄，构成一个集合(19，18)
      + 处理父查询，找所有不是IS系且年龄小于19 或 18的学生

    #diagram("sql-26", "ANY、ALL 与聚合函数的关系", 736)

    用集函数实现子查询通常比直接用any或all查询效率要高，因为前者通常能够减少比较次数

    例子：用集函数实现

    ```sql
    select Sname,Sage
    from Student
    where Sage<
                # 注意这边max的作用位置是在Sage这一属性列上
                # 而之前的all，any作用的都是在集合上
                (select MAX(Sage)
                from Student
                where Sdeot = 'IS')
            and Sdept <> 'IS';
    ```
+ #strong[带有exists谓词的子查询（有点难理解）（只关心存不存在）]
  + exists谓词（可以看作是除操作的SQL语句表达形式）
    + 存在量词$exists$
    + d带有exists谓词的子查询不返回任何数据，只产生逻辑真值”true”或逻辑假值”false”
      + 若内层查询结果非空，则返回真值
      + 若内层查询结果为空，则返回假值
    + 由exists引出子查询，其目标列表达式通常都用\*，因为带exists的子查询只返回真值或假值，给出列名无实际意义
    + 除操作的使用场景，全部、所有、至少等等
  + not exists谓词
    + 查询所有选修了1号课程的学生姓名。用嵌套查询

      ```sql
      select Sname
      from Student
      where exists
      (select *
      from SC
      # 当且仅当SC的Sno和Student的Sno相同且Cno = '1'的时候满足exists的true条件
      where Sno = Student.Sno and
      # 这边用到了Student.Sno，这是属于外层的父查询里的东西，因此这个查询是相关查询
      Cno = '1');
      ```
    + 用连接运算

      ```sql
      select Sname
      from Student,SC
      where Student.Sno = SC.Sno and
      SC.Cno = '1';
      ```
    + 查询没有选修1号课程的学生姓名

      ```sql
      select Sname
      from Studet
      where not exists
                  (select *
                      from SC
                      where Sno = Student.Sno
                          and Cno = '1');
      ```
  + 不同形式的查询间的替换
    + 一些带exists或not exists谓词的子查询不能被其他形式的子查询等价替换
    + 所有带in谓词、比较运算符、any和all谓词的子查询都能用exists谓词的子查询等价换掉
    + 查询与“刘晨”在同一个系学习的学生。可以用带EXISTS谓词的子查询替换

      ```sql
      select Sno,Sname,Sdept
      # 在表的后面直接加别名，或者使用as进行取别名
      from Student S1
      where exists
                  select *
                  from Student S2
                  where S2.Sdept = S1.dept and
                  S2.Sname = '刘晨';
      ```
    + 用EXISTS/NOT EXISTS实现全称量词(难点)(可以根据离散数学的公式去写关系式）
      + SQL中没有全称量词$forall$
      + 可以把带有全称两次的谓词转化为等价的带有存在量词的谓词：

        $( forall x) P = not ( exists x( not P))$

        （对于任何一门课程）该学生都学过 = 不存在某个课程（该同学没学过）
      + 查询选修了全部课程的学生姓名。
        + 观看技巧，从最里面的子查询开始看，里面的若是一直有满足条件的记录，才会让not exist结果为false，然后再经过一层not exist就变成true了，就是出现相应的Sname。但如果是里面没有选某门课，那么导致最里面就会是false，经过not exists就会是true，再经过一层not exists就会是false，那么最后就不会得到任何的学生姓名

        ```sql
        select Sname
        from Student
        where not exists
            (select *
            from Course
            where not exists
                        (select *
                         from SC
                            where Sno = Student.Sno
                            and Cno = Course.Cno))
        ```
      + 用EXISTS/NOT EXISTS实现逻辑蕴函(难点)
        + SQL语言中没有蕴函(Implication)逻辑运算
        + 可以利用谓词演算将逻辑蕴函谓词等价转换为：

          $p arrow.r q = not p or q$
        + 询至少选修了学生95002选修的全部课程的学生号码。
          + 解题思路：

            用逻辑蕴函表达：查询学号为x的学生，对所有的课程y，只要95002学生选修了课程y，则x也选修了y。、

            形式化表示：\
            用P表示谓词 “学生95002选修了课程y”\
            用q表示谓词 “学生x选修了课程y”\
            则上述查询为: $( forall ) p arrow.r q$

          #diagram("sql-27", "全称量词与存在量词的转换", 710)
        + 询#strong[至少]选修了学生95002选修的#strong[全部课程]的学生号码。

        ```sql
        # 使用了三次SC表，运用了三个别名操作
        select distinct Sno
        from SC SCX
        where not exists
        # and前面这部分表示p
            (select *
            from SC SCY
            where SCY.Sno = '95002' and
        # and后面这部分表示非q
            not exists
                    (select *
                     from SC SCZ
                     where SCZ.Sno = SCX.Sno and
                                 SCZ.Cno = SCY.Cno);
        ```

== 3.3.5 集合查询

一般商用数据库支持的集合操作种类

+ 并操作（UNION)

  #diagram("sql-28", "并操作与 UNION 语句", 736)

  查询计算机科学系的学生及年龄不大于19岁的学生。
  + 方法一

    ```sql
    select *
    from Student
    where Sdept = 'CS'
    union
    select *
    from Student
    where Sage <= 19
    ```
  + 方法二

    ```sql
    select distinct *
    from Student
    where Sdept = 'CS' or Sage <= 19;
    ```

  查询选修了课程1或者选修了课程2的学生。
  + 方法一

    ```sql
    select Sno
    from SC
    where Cno = '1'
    union
    select Sno
    from SC
    where Cno = '2';
    ```
  + 方法二

    ```sql
    select distinct Sno
    from SC
    where Cno = '1' or Cno = '2'
    ```

  设数据库中有一教师表Teacher(Tno, Tname,...)。查询学校中所有师生的姓名。

  ```sql
  select Sname
  from Student
  union
  select Tname
  from Teacher;
  ```
+ 交操作（INTERSECT）
  + 查询计算机科学系的学生与年龄不大于19岁的学生的交集
  + 本例实际上就是查询计算机科学系中年龄不大于19岁的学生

    ```sql
    select *
    from Student
    where Sdept = 'CS'
    and
    Sage <= 19;

    # 在DB2中可以描述为
    select *
    from Student
    where Sdept = 'CS'
    intersect
    select *
    from Student
    where Sage <= 19;
    ```
  + 查询选修课程1的学生集合与选修课程2的学生集合的交集本例实际上是查询既选修了课程1又选修了课程2的学生

    ```sql
    select Sno
    from SC
    where Cno = '1' and Sno in
    (
        select Sno
        from SC
        where Cno = '2'
    );

    # 交操作
    select Sno
    from SC
    where Cno = '1'
    intersect
    select Sno
    from SC
    where Cno = '2';
    ```
  + 查询学生姓名与教师姓名的交集本例实际上是查询学校中与教师同名的学生姓名

    ```sql
    select distinct Sname
    from Student
    where Sname in
    (
        select Tname
        from Teacher
    );

    # 交操作
    select distinct Sname
    from Student
    where Sname
    intersect
    select distinct Tname
    from Teacher
    ```
+ 差操作（MINUS）
  + 查询计算机科学系的学生与年龄不大于19岁的学生的差集。
  + 本例实际上是查询计算机科学系中年龄大于19岁的学生

    ```sql
    select *
    from Student
    where Sdept = 'CS' and Sage > 19;

    # 差操作
    select *
    from Student
    where Sdept = 'CS'
    except
    from Student
    where Sage <= 19;
    ```
  + 查询学生姓名与教师姓名的差集，本例实际上是查询学校中未与教师同名的学生姓名

    ```sql
    select distinct Sname
    from Student
    where Sname not in
    (
        select Tname
        from Teacher
    );

    # 差操作
    select distinct Sname
    from Student
    where Sname
    except
    select Tname
    from Teacher;
    ```
+ 对集合操作结果的排序
  + order by子句只能用于对最终查询结果排序，不能对中间结果排序
  + 任何情况下，order by子句只能出现在最后
  + 对集合操作结果排序时，order by子句中用数字制定排序属性
  + 错误写法

    ```sql
    # 错误点1：order by没有出现在最后，就不是对整个最后的数据进行一个排序
    # 错误点2：order by没有用数字制定排序属性
    select *
    from Student
    where Sdept = 'CS'
    order by Sno
    union
    select *
    from Student
    where Sage <= 19
    order by Sno;
    ```
  + 正确写法

    ```sql
    select *
    from Student
    where Sdept = 'CS'
    union
    select *
    from Student
    where Sage <= 19
    order by 1;
    ```
+ 基于派生表的查询
  + 子查询不仅可以出现在Where子句中，还可以出现在from子句中，这时子查询生成临时派生表成为主查询的查询对象

    找出每个学生超过他自己选修课程平均成绩的课号

    ```sql
    select Sno,Cno
    from SC,(select Sno,avg(Grade) from sc group by Sno)
    as Avg_sc(avg_sno,avg_grade)
    where SC.Sno = Avg_sc.avg_grade
    ```
  + 如果子查询中没有集函数，派生表可以不指定属性列，子查询select子句后的列名为其默认属性

    查询所有选修了1号课程的学生姓名

    ```sql
    select Sname
    from Student,(select Sno from SC where Cno = '1') as SC1
    # 注意这边的from都要起别名，否则后面where条件中就无法调用
    where Student.Sno = SC1.Sno;
    ```
