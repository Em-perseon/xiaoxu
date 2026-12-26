#import "../../_course.typ": note, diagram

#show: note.with("3.6 数据控制", sql: true)

+ 概述
  + 数据控制亦称数据保护，包括数据的：
    + #strong[安全性控制]
      + 防止非法用户
    + #strong[完整性控制]
      + 帮助用户使用数据库
    + #strong[并发控制]
      + 多个用户使用的时候，关系到事务
    + #strong[恢复]
      + 通过日志文件将数据库恢复到一定状态的功能
  + SQL语言的数据控制功能
    + SQL语言提供了数据控制功能，能够在一定程度上保证数据库中数据的完全性、完整性，并提供了一定的并发控制及恢复能力。
    + 完整性
      + 数据库的完整性是指数据库中数据的正确性与相容性
      + SQL语言定义完整性约束条件\
        CREATE TABLE语句\
        ALTER TABLE语句

        码\
        取值唯一的列\
        参照完整性\
        其他约束条件
    + 并发控制
      + 并发控制: 当多个用户并发地对数据库进行操作时，对他们加以控制、协调，以保证并发操作正确执行，保持数据库的一致性。
      + SQL语言并发控制能力:提供事务、事务开始、事务结束、提交等概念
    + 恢复
      + 恢复: 当发生各种类型的故障导致数据库处于不一致状态时，将数据库恢复到一致状态的功能。
      + SQL语言恢复功能：提供事务回滚、重做等概念（UNDO、REDO）
    + 安全性
      + 安全性：保护数据库，防止不合法的使用所造成的数据泄露和破坏。
      + 保证数据安全性的主要措施→存取控制：控制用户只能存取他有权存取的数据，规定不同用户对于不同数据对象所允许执行的操作
      + DBMS实现数据安全性保护的过程
        + 用户或DBA把授权决定告知系统
        + SQL的GRANT和REVOKE
        + DBMS把授权的结果存入数据字典
        + 当用户提出操作请求时，DBMS根据授权定义进行检查，以决定是否执行操作请求
      + 谁定义？
        + DBA和表的建立者（即表的属主）
      + 如何定义？
        + grant和revoke

== 3.6.1 授权

#diagram("sql-35", "GRANT 授权语句", 736)

+ 谁定义？
  + DBA和表的建立者（即表的属主）
+ grant功能
  + 将对指定操作对象的指定操作权限授予指定的用户
  + 操作权限

    #diagram("sql-36", "不同数据库对象允许的权限", 736)
  + 用户的权限
    + 建表（CREATETAB）的权限:属于DBA
    + DBA授予--\>普通用户
    + 基本表或视图的属主拥有对该表或视图的一切操作权限，接受权限的用户:
      + 一个或多个具体用户
      + PUBLIC（全体用户）
  + WITH GRANT OPTION子句
    + 指定了WITH GRANT OPTION子句:
      + 获得某种权限的用户还可以把这种权限再授予别的用户。
    + 没有指定WITH GRANT OPTION子句:
      + 获得某种权限的用户只能使用该权限，不能传播该权限
    + 把查询Student表权限授给用户U1

      ```sql
      grant select
      on table Student
      to u1;
      ```
    + 把对Student表和Course表的全部权限授予用户U2和U3

      ```sql
      grant all priviliges
      on table Student,Course
      to U2,U3;
      ```
    + 把对表SC的查询权限授予所有用户

      ```sql
      grant select
      on table SC
      to public;
      ```
    + 把查询Student表和修改学生学号的权限授给用户U4

      ```sql
      grant update(Sno),select
      on table Student
      to U4;
      ```
    + 把对表SC的INSERT权限授予U5用户，并允许他再将此权限授予其他用户

      ```sql
      grant insert
      on table SC
      to U5
      with grant option;
      ```

      注：执行例5后，U5不仅拥有了对表SC的INSERT权限，还可以传播此权限：

      ```sql
      grant insert
      on table SC
      to U6
      with grant option;
      ```

      同样，U6还可以将此权限授予U7：

      ```sql
      grant insert
      on tables SC
      to U7;
      # 但U7就不能再传下去了
      # 因为没有with grant option
      ```
    + DBA把在数据库S\_C中建立表的权限授予用户U8

      ```sql
      # 注意这边createtab的权限的写法，不是createtable
      grant createtab
      on database S_C
      to U8;
      ```

== 3.6.2 收回权限

#diagram("sql-37", "REVOKE 收回权限", 736)

+ 把用户U4修改学生学号的权限收回

  ```sql
  revoke update(Sno)
  on table Student
  from U4;
  ```
+ 收回所有用户对表SC的查询权限

  ```sql
  revoke select
  on table SC
  from public;
  ```
+ 把用户U5对SC表的INSERT权限收回

  ```sql
  revoke insert
  on table SC
  from U5;
  ```
+ 权限的级联回收

  系统将收回直接或间接从U5处获得的对SC表的INSERT权限:--\>U5--\> U6--\> U7\
  收回U5、U6、U7获得的对SC表的INSERT权限:\<--U5\<-- U6\<-- U7

  注：

  默认的就是cascade级联式地回收权限，就是从U5分出去的权限全部收回来
