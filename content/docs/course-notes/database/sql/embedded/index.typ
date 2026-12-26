#import "../../_course.typ": note, diagram

#show: note.with("3.7 嵌入式 SQL", sql: true)

+ SQL语言提供了两种不同的使用方式：
  + #strong[交互式]
  + #strong[嵌入式]
+ 为什么要引入嵌入式SQL
  + SQL是非过程性语言
  + 事务处理应用需要高级语言
+ 这两种方式细节上有差别，在程序设计的环境下，SQL语句要做某些必要的扩充

== 3.7.1 嵌入式 SQL的一般形式

+ 为了区分SQL语句与主语言语句，需要
  + 前缀：#strong[EXEC SQL] ，这是C语言的开头话
  + 结束标志：随主语言的不同而不同
+ 以C为主语言的嵌入式SQL语句的一般形式
  + EXEC SQL\<SQL语句\>;

  ```sql
  exec SQL drop table Student;
  ```
+ 以COBOL作为主语言的嵌入式SQL语句的一般形式

  exec SQL \<SQL语句\> end-exec

  ```sql
  exec SQL drop table Student end-exec;
  ```
+ DBMS处理宿主型数据库语言SQL的方法
  + 预编译
    + 由DBMS的预处理程序对源程序进行扫描，识别出SQL语句
    + 把它们转换成主语言调用语句，以使主语言编译程序能识别它
    + 最后由主语言的编译程序将整个源程序编译成目标码。
  + 修改和扩充主语言，使之能处理SQL语句
+ 嵌入SQL语句
  + 说明性语句
  + 可执行语句
    + 数据定义
    + 数据控制
    + 数据操纵

  允许出现可执行的高级语言语句的地方，都可以写可执行SQL语句

  允许出现说明语句的地方，都可以写说明性SQL语句

== 3.7.2 嵌入式 SQL语句与主语言之间的通信

+ 将SQL嵌入到高级语言中混合编程，程序中会含有两种不同计算模型的语句
  + SQL语句
    + 描述性的面向集合的语句
    + 负责操纵数据库
  + 高级语言语句
    + 过程性的面向记录的语句
    + 负责控制程序的流程
+ 工作单元之间的通信方式
  + #strong[SQL通信区（SQLCA）]
    + 向主语言传递SQL语句的#strong[执行状态信息]
    + 主语言能够据此控制程序流程
  + 主变量（Host Variable）
    + #strong[主语言向SQL语句提供参数]
    + 将SQL语句查询数据库的结果交主语言进一步处理
  + 游标
    + #strong[解决集合性操作语言与过程性操作语言的不匹配]
+ SQL通信区——是一个数据结构
  + SQLCA的用途
    + SQL语句执行后，DBMS反馈给应用程序信息
      + 描述系统当前工作状态、描述运行环境，这些信息将送到SQL通信区SQLCA中
      + 应用程序从SQLCA中取出这些状态信息，据此决定接下来执行的语句
    + 与所执行的SQL语句有关
    + 与该SQL语句的执行情况有关
      + 例：在执行删除语句DELETE后，不同的执行情况，SQLCA中有不同的信息：
        + 违反数据保护规则，操作拒绝
        + 没有满足条件的行，一行也没有删除
        + 成功删除，并有删除的行数
        + 无条件删除警告信息
        + 由于各种原因，执行出错
    + 定义SQLCA
      + 用EXEC SQL INCLUDE SQLCA加以定义
    + 使用SQLCA
      + SQLCA中有一个存放每次执行SQL语句后#strong[返回代码的变量SQLCODE]
      + #strong[如果SQLCODE等于预定义的常量SUCCESS]，则表示SQL语句成功，否则表示出错
      + 应用程序每执行完一条SQL 语句之后都应该测试一下SQLCODE的值，以了解该SQL语句执行情况并做相应处理
+ 主变量
  + 什么是主变量
    + 嵌入式SQL语句中可以使#strong[用主语言的程序变量]来输入或输出数据
    + 在SQL语句中使用的主语言程序变量简称为主变量（Host Variable）
  + 主变量的类型
    + #strong[输入主变量]
      + 由应用程序对其赋值，SQL语句引用
    + #strong[输出主变量]
      + 由SQL语句赋值或设置状态信息，返回给应用程序
    + 一个主变量有可能既是输入主变量又是输出主变量
  + 主变量的用途
    + 输入主变量
      + 指定向数据库中插入的数据
      + 将数据库中的数据修改为指定值
      + 指定执行的操作
      + 指定WHERE子句或HAVING子句中的条件
    + 输出主变量
      + 获取SQL语句的结果数据
      + 获取SQL语句的执行状态
  + 指示变量
    + #strong[一个主变量可以附带一个指示变量]（Indicator Variable）
    + 什么是指示变量
      + 整型变量
      + #strong[用来“指示”所指主变量的值或条件]
    + 指示变量的用途
      + #strong[输入主变量可以利用指示变量赋空值]
      + #strong[输出主变量可以利用指示变量检测出是否空值，值是否被截断]
  + 在SQL语句中使用主变量和指示变量的方法
    + #strong[说明主变量和指示变量]

      BEGIN DECLARE SECTION

      ……….

      ………(说明主变量和指示变量)

      ………

      END DECLARE SECTION
    + 使用主变量
      + 说明之后的主变量可以在SQL语句中任何一个能够使用表达式的地方出现
      + 为了与数据库对象名（表名、视图名、列名等）区别，#strong[SQL语句中的主变量名前要加冒号（:）作为标志]
    + 使用指示变量
      + #strong[指示变量前也必须加冒号标志]
      + #strong[必须紧跟在所指主变量之后]
    + 在SQL语句之外(主语言语句中)使用主变量和指示变量的方法
      + 可以直接引用，不必加冒号
+ 游标（cursor）游标实际上是一种能从包括多条数据记录的结果集中每次提取一条记录的机制。
  + 为什么要使用游标
    + SQL语言与主语言具有不同数据处理方式
  + SQL语言是面向集合的，一条SQL语句原则上可以产生或处理多条记录
  + 主语言是面向记录的，一组主变量一次只能存放一条记录
    + 仅使用主变量并不能完全满足SQL语句向应用程序输出数据的要求
    + 嵌入式SQL引入了游标的概念，用来协调这两种不同的处理方式
  + 什么是游标
    + 游标是系统为用户开设的一个数据缓冲区，存放SQL语句的执行结果
    + 每个游标区都有一个名字
    + #strong[用户可以用SQL语句逐一从游标中获取记录，并赋给主变量，交由主语言进一步处理]
+ 小结
  + 在嵌入式SQL中，SQL语句与主语言语句分工非常明确
  + SQL语句：直接与数据库打交道
  + 主语言语句
    + 控制程序流程
    + 对SQL语句的执行结果做进一步加工处理
      + SQL语句用主变量从主语言中接收执行参数，操纵数据库
      + SQL语句的执行状态由DBMS送至SQLCA中
      + 主语言程序从SQLCA中取出状态信息，据此决定下一步操作
      + 如果SQL语句从数据库中成功地检索出数据，则通过主变量传给主语言做进一步处理
      + SQL语言和主语言的不同数据处理方式通过游标来协调
  + 带有嵌入式SQL的一小段C程序

    ```sql
    exec SQL include SQLCA;
    /*(1)定义SQL通信区*/
    exec SQL begin declare section;
    /*(2)说明主变量*/
        char title_id(7);
        char title(81);
        int royalty;
    exec sql end declare section; #结束声明区域
    main()
    {
        exec SQL declare C1 cursor for
            select tit_id,tit,roy from titles;
    /*(3)游标操作（定义游标）*/
    /*从title表中查询tit_id,tit,roy*/
        exec SQL open C1
    /*(4)游标操作(打开游标)*/
        for(;;)
        {
                # 这边是因为在SQL中引用了主变量，所以加上了":"，怎么确定的？
                exec SQL fetch C1 into :title_id,:title,:rotalty;
                /*(5)游标操作（将之前数据放入主变量并推进游标指针）*/
                if(sqlca.sqlcode<>success)
                    /*(6)利用SQLCA中的状态信息决定何时退出循环*/
                    break;
                printf("Title ID:%s,Royalty:%d",title_id,royalty);
                printf("Title:%s",title);
                /*打印查询结果*/
        }
        exec SQL close C1;
        /*游标操作（关闭游标）*/
    }

    ```

== 3.7.3 不用游标的 SQL 语句

不用游标的SQL语句的种类
+ 说明性语句
  + 说明性语句是专为在嵌入式SQL中说明主变量、SQLCA等而设置的
  + 说明主变量
    + EXEC SQL BEGIN DECLARE SECTION;
    + EXEC SQL END DECLARE SECTION;
    + 这两条语句必须配对出现，相当于一个括号，两条语句中间是主变量的说明
  + 说明SQLCA
    + EXEC SQL INCLUDE SQLCA
  + 建立一个“学生”表Student

    ```sql
    exec SQL create table Student
    (
        Sno char(5) NOT NULL UNIQUE,
        Sname char(20),
        Ssex char(1),
        Sage int,
        Sdept char(15)
    );
    ```
+ 数据定义语句
  + 数据定义语句中不允许使用主变量
    + 下列语句是错误的

      ```sql
      exec SQL drop
      table :table_name;
      ```
+ 数据控制语句
  + 把查询Student表权限授给用户U1

    ```sql
    exec SQL grant select on
    table Student to U1;
    ```
+ 查询结果为单记录的select语句

  #diagram("sql-38", "嵌入式 SQL 的 SELECT 语句", 736)
  + 对交互式select语句的扩充就是多了一个into子句
    + 把从数据库中找到的符合条件的记录，放到into子句指出的主变量中去
  + 使用注意事项
    + 使用主变量
      + into子句
      + where子句的条件表达式
      + having短语的条件表达式
    + 使用指示变量
      + 指示变量只能用于into子句中
      + 如果INTO子句中主变量后面跟有指示变量，则当查询得出的某个数据项为空值时，系统会自动将相应主变量后面的指示变量置为负值，但不向该主变量执行赋值操作，即主变量值仍保持执行SQL语句之前的值
      + 当发现指示变量值为负值时，不管主变量为何值，均应认为主变量值为NULL
    + 查询结果为空集
      + 如果数据库中没有满足条件的记录，即查询结果为空，则DBMS将SQLCODE的值置为100
    + 查询结果为多条记录
      + 程序出错，DBMS会在SQLCA中返回错误信息
    + 查询结果为单记录的select语句
      + 根据学生号码查询学生信息, 假设已将要查询的学生的学号赋给了主变量givensno

        ```sql
        exec SQL select Sno,Sname,Ssex,Sage,Sdept
        into :Hsno,:Hname,:Hsex,:Hage,:Hdept
        from Student
        where Sno = :givensno;
        ```

        Hsno, Hname, Hsex, Hage, Hdept和givensno均是主变量，并均已在前面的程序中说明过了。
      + 查询某个学生选修某门课程的成绩。假设已将要查询的学生的学号赋给了主变量givensno，将课程号赋给了主变量givencno。

        ```sql
        exec SQL select Sno,Cno,Grade
        into :Hsno.:Hcno,:Hgrade:Gradeid
        from sc
        where Sno = :givensno and
        Cno = :givencno;
        ```
  + 从提高应用程序的数据独立性角度考虑，SELECT语句在任何情况下都应该使用游标
    + 对于仅返回一行结果数据的SELECT语句虽然可以不使用游标，但如果以后数据库改变了，该SELECT语句可能会返回多行数据，这时该语句就会出错
+ 非current形式的update语句
  + 使用主变量
    + set子句
    + where子句
  + 使用指示变量
    + set子句
  + 非CURRENT形式的UPDATE语句可以操作多条元组
  + 将全体学生1号课程的考试成绩增加若干分。假设增加的分数已赋给主变量Raise

    ```sql
    exec SQL update sc
    set Grade = Grade + :Raise
    where Cno = '1';
    ```
  + 修改某个学生1号课程的成绩。假设该学生的学号已赋给主变量givensno，\
    修改后的成绩已赋给主变量newgrade。

    ```sql
    exec SQL update SC
    set Grade = :newgrade
    where Sno = :givensno;
    ```
  + 将计算机系全体学生年龄置NULL值

    ```sql
    Sageid = -1; # 指示变量值为-1的时候表示主变量为NULL值
    exec SQL update Student
    set Sage = :Raise :Sageid
    where Sdept = 'CS';
    ```

    将指示变量Sageid赋一个负值后，无论主变量Raise为何值，DBMS都会将CS系所有记录的年龄属性置空值。它等价于：

    ```sql
    EXEC SQL UPDATE Student
    SET Sage=NULL
    WHERE Sdept='CS';
    ```
+ 非current形式的delete语句
  + 非CURRENT形式的DELETE语句
    + 使用主变量
      + where子句
  + 非CURRENT形式的DELETE语句可以操作多条元组
  + 某个学生退学了，现要将有关他的所有选课记录删除掉

    ```sql
    exec SQL delete
    from sc
    where Sno =
    (
        select Sno
        from Student
        where Sname = :stdname
    );
    ```
+ insert语句
  + 非CURRENT形式的INSERT语句
    + 使用主变量
      + VALUES子句
    + 使用指示变量
      + VALUES子句
  + 非CURRENT形式的INSERT语句一次只能输入一条元组
  + 某个学生新选修了某门课程，将有关记录插入SC表\
    假设学生的学号已赋给主变量stdno，课程号已赋给主变量couno。

    ```sql
    gradeid = -1
    exec SQL insert
    into SC(Sno,Cno,Grade)
    values(:stdno,:couno,:gr:gradeid);
    ```

    由于该学生刚选修课程，尚未考试，因此成绩列为空。所以本例中用指示变量指示相应的主变量为空值。

== 3.7.4 使用游标的 SQL 语句

+ 必须使用游标的SQL语句
  + 查询结果为多条记录的SELECT语句
  + CURRENT形式的UPDATE语句
  + CURRENT形式的DELETE语句

=== 使用游标的步骤

+ 说明游标
  + 使用declare语句
  + 语句格式

    #diagram("sql-39", "声明游标", 631)
  + 功能
    + 是一条说明性语句，这时DBMS并不执行select指定的查询操作
+ 打开游标
  + 使用open语句
  + 语句格式

    #diagram("sql-40", "打开游标", 469)
  + 功能
    + 打开游标实际上是执行相应的select语句，把所有满足查询条件的记录从指定表取到缓冲区中
    + 这时游标处于活动状态，指针指向查询结果集中第一条记录之前
+ 移动游标指针，然后取当前记录
  + 使用fetch语句
  + 语句格式

    #diagram("sql-41", "读取游标指向的行", 689)
  + 例题

    ```sql
    exec SQL end declare section;
    .....
    .....
    exec SQL declare SX cursor for
        select Sno,Sname,Ssex,Sage
        from Student
        where Sdept = :deptname;/*说明游标*/
    ```
  + 功能
    + 指定方向推动游标指针，然后将缓冲区中的当前记录取出来送至主变量供主语言进一步处理。
    + NEXT|PRIOR|FIRST|LAST：指定推动游标指针的方式。
      + NEXT：向前推进一条记录
      + PRIOR：向回退一条记录
      + FIRST：推向第一条记录
      + LAST：推向最后一条记录
      + 缺省值为NEXT
  + 说明
    + 主变量必须与SELECT语句中的目标列表达式具有一一对应关系
    + FETCH语句通常用在一个循环结构中，通过循环执行FETCH语句逐条取出结果集中的行进行处理
    + 为进一步方便用户处理数据，现在一些关系数据库管理系统对FETCH语句做了扩充，允许用户向任意方向以任意步长移动游标指针
+ 关闭游标
  + 使用close语句
  + 语句格式

    #diagram("sql-42", "关闭游标", 385)
  + 功能
    + 关闭游标，释放结果集占用的缓冲区及其他资源
  + 说明
    + 游标被关闭后，就不再和原来的查询结果集相联系
    + 被关闭的游标可以再次被打开，与新的查询结果相联系
  + 例题
    + 查询某个系全体学生的信息（学号、姓名、性别和年龄）。要查询的系名由用户在程序运行过程中指定，放在主变量deptname中

      ```sql
      .....
      .....
      exec SQL include SQLCA;
      exec SQL begin declare section;
      .....
      /*说明主变量
      deptname,HSno,HSname,HSex,HSage等*/
      exec SQL end declare section;
      ....
      ....
      gets(deptname); /*为主变量deptname赋值*/
      ....
      exec SQL declare SX cursor for
          select Sno,Sname,Ssexx,Sage
          from Student
          where SDept = :deptname;/*说明游标*/
      exec SQL open SX /*打开游标*/
      while(1) /*用循环结构逐条处理结果集中的记录*/
      {
          exec SQL fetch SC
          into :HSno,:HSname,:HSsex,:HSage;
          /*将游标指针向前推进一行，然后从结果集中取当前行，
          送相应主变量*/
          if(sqlca.sqlcode<>success)
                  break;
          /*若所有查询结果均已处理完或出现SQL语句错误，则退出循环*/
          /*由自主语言语句进行进一步处理*/
          ....
          ....
      };
      exec SQL close SX; /*关闭游标*/
      .....
      .....
      ```
    + 查询某些系全体学生的信息

      ```sql
      ....
      ....
      exec SQL include SQLCA;
      exec SQL begin declare section;
      ....
      /*说明主变量deptname,HSno,HSname,HSsex,HSage等*/
      ....
      ....
      exec SQL end declare section;
      while(gets(deptname)!=NULL) /*接受主变量deptname的值*/
      {
          /*下面开始处理deptname指定系的学生信息，
          每次循环中deptname可具有不同的值*/
          exec SQL open SC /*打开游标*/
          while(1)
          {
              exec SQL fetch SX
              into :HSno,:HSname,:HSsex,:HSage;
              /* 将游标指针向前推进一行，然后从结果集中取当前行，
              送相应主变量*/
              if(sqlca.sqlcode <> success)
                      break;
                      /* 若所有查询结果均已处理完或出现SQL语句错误，
                          则退出循环 */

                      /* 由主语言语句进行进一步处理 */
                      ....
                      ....
              }; /* 内循环结束 */
          exec SQL close SX; /* 关闭游标 */
      };/* 外循环结束 */
      .....
      .....

      ```

=== CURRENT 形式的 UPDATE 语句和 DELETE 语句

+ 非CURRENT形式的UPDATE语句和DELETE语句
  + 面向集合的操作
  + 一次修改或删除#strong[所有]满足条件的记录
+ CURRENT形式的UPDATE语句和DELETE语句的用途
  + 只修改或删除其中#strong[某个]记录
    + 用带游标的SELECT语句查出所有满足条件的记录
    + 从中进一步找出要修改或删除的记录
    + 用CURRENT形式的UPDATE语句和DELETE语句修改或删除之
  + 步骤
    + DECLARE
      + 说明游标
    + OPEN
      + 打开游标，把所有满足查询条件的记录从指定表取至缓冲区
    + FETCH
      + 推进游标指针，并把当前记录从缓冲区中取出来送至主变量
    + 检查该记录是否是要修改或删除的记录，是则处理之
    + 重复第c和d步，用逐条取出结果集中的行进行判断和处理
    + CLOSE
      + 关闭游标，释放结果集占用的缓冲区和其他资源
+ 为UPDATE语句说明游标
  + 使用带FOR UPDATE OF \<列名\>短语的DECLARE语句
  + 语句格式

    #diagram("sql-43", "用于更新的游标", 676)
  + FOR UPDATE OF \<列名\>短语用于指明检索出的数据在指定列上是可修改的，以便DBMS进行并发控制
+ 为DELETE语句说明游标
  + 使用带FOR UPDATE短语的DECLARE语句
  + 语句格式

    #diagram("sql-44", "允许更新特定列的游标", 728)
  + FOR UPDATE短语提示DBMS进行并发控制
+ 修改或删除当前记录
  + 经检查缓冲区中记录是要修改或删除的记录，则用UPDATE语句或DELETE语句修改或删除该记录
  + 语句格式

    #diagram("sql-45", "利用游标更新和删除当前行", 628)
  + WHERE CURRENT OF \<游标名\>子句表示修改或删除的是该游标中最近一次取出的记录
  + 当游标定义中的SELECT语句带有UNION或ORDER BY子句时，或者该SELECT语句相当于定义了一个不可更新的视图时，不能使用CURRENT形式的UPDATE语句和DELETE语句
+ 对某个系的学生信息，根据用户的要求修改其中某些人的年龄字段。
  + 思路
    + 查询某个系全体学生的信息(要查询的系名由主变量deptname指定）
    + 然后根据用户的要求修改其中某些记录的年龄字段

  ```sql
  exec SQL inculde SQLCA;

  exec SQL include SQLCA;
  exec SQL begin declare section;
  ....
  /*说明主变量deptname,HSno,HSname,HSsex,HSage等*/
  ....
  ....
  exec SQL end declare section;
  ....
  ....
  gets(deptname); /*为主变量deptname赋值*/
  ....
  exec SQL declare SX cursor for
      select Sno,Sname,Ssex,Sage
      from Student
      where SDept = :deptname
      for update of Sage; /*说明游标*/
  exec SQL open SX /*打开游标*/
  while(1)
  {
          /*用循环结构逐条处理结果集中的记录*/
          exec SQL fetch SX into :HSno,:HSname,:HSsex,:HSage;
          /*将游标指针向前推进一行，然后从结果集中取当前行，送相应主变量*/
          if(sqlca.sqlcode <> success)
                  break;/*若所有查询结果均已处理完成或出现SQL语句错误，则退出循环*/
          printf("%s,%s,%s,%d",Sno,Sname,Ssex,Sage);
          printf("update age?"); /*问用户是否要重修改*/
          scanf("%c",&yn);
          if (yn='y' or yn='Y')        /* 需要修改 */
        {
                      printf("INPUT NEW AGE: ");
            scanf("%d",&NEWAge);   /* 输入新的年龄值 */
           EXEC SQL UPDATE Student
                           SET Sage=:NEWAge
                         WHERE CURRENT OF SX;
                 /* 修改当前记录的年龄字段 */
       };
  };

  exec SQL close SX; /*关闭游标*/
  ```
+ 对某个系的学生信息，根据用户的要求删除其中某些人的记录。

  ```sql
  exec SQL inculde SQLCA;

  exec SQL include SQLCA;
  exec SQL begin declare section;
  ....
  /*说明主变量deptname,HSno,HSname,HSsex,HSage等*/
  ....
  ....
  exec SQL end declare section;
  ....
  ....
  gets(deptname); /*为主变量deptname赋值*/
  ....
  EXEC SQL DECLARE SX CURSOR FOR
          SELECT Sno, Sname, Ssex, Sage
      FROM Student
        WHERE SDept=:deptname
          FOR UPDATE;        /* 说明游标 */
  EXEC SQL OPEN SX                /* 打开游标 */
  WHILE(1){
  /* 用循环结构逐条处理结果集中的记录 */
          EXEC SQL FETCH SX INTO :HSno, :HSname,:HSsex, :HSage;
       /* 将游标指针向前推进一行，然后从结果集中取当前行，送相应主变量*/
          if (sqlca.sqlcode <> SUCCESS)
            break;        　       /* 若所有查询结果均已处理完或
                                                            出现SQL语句错误，则退出循环 */
      printf("%s, %s, %s, %d", Sno, Sname, Ssex, Sage);/* 显示该记录 */
          printf("DELETE ? ");   /* 问用户是否要删除 */
      scanf("%c",&yn);
      if (yn='y' or yn='Y')        /* 需要删除 */
            EXEC SQL DELETE
                FROM Student
                  WHERE CURRENT OF SX; /* 删除当前记录 */
  };
  EXEC SQL CLOSE SX;
   /* 关闭游标 */
  ......
  ......
  ```

== 3.7.5 动态SQL简介

+ 静态嵌入式SQL
  + 用户可以在程序运行过程中根据实际需要输入WHERE子句或HAVING子句中某些变量的值。
  + 语句中主变量的个数与数据类型在预编译时都是确定的，只有是主变量的值是程序运行过程中动态输入的。
+ 动态嵌入式SQL
