Write a SQL Query to Denormalize the student data by converting rows into columns.

i/p:

CREATE TABLE student_marks (
    ID INT,
    Name VARCHAR(50),
    Subject VARCHAR(10),
    Marks INT
);

select id ,name,
MAX(case 
when 
subject ='M1' then marks end) as m1,
MAX(CASE WHEN 
subject ='M2' then marks end) as m2,
MAX(CASE when 
subject ='M3' then marks end )as m3 FROM student_marks GROUP BY 1,2 ORDER BY 1;


Table A  

1 
2 
1 
3 
null

Table B
1 
2 
2 
4 
null


A inner join B --4 rows
A left outer join B -6
A right outer join B -6
A full outer join B  -8

QQ>>
Q1- Write query for getting the output based on Input tables T

create table temp1 (num int);
create table temp2 (num int)
insert into temp1 values(1), (2), (1), (3) (null);
INSERT INTO temp2 VALUES (1), (2), (2), (4), (NULL);

select * from temp1 t
full outer join  temp2 t1 on t1.num=t.num;=>8
inner=4
left/right=6


CREATE TABLE table1 (
    T1 VARCHAR(10)
);

CREATE TABLE table2 (
    T2 VARCHAR(10)
);
``

INSERT INTO table1 (T1) VALUES
('A'), ('A'), ('A'),
('B'), ('B'),
('C');

INSERT INTO table2 (T2) VALUES
('A'), ('A'),
('B'),
('C');

output:-
T1, T2

A    A
A    A
A    NULL
B  B
B  NULL
C    C;

WITH cte AS (SELECT T1,ROW_NUMBER() OVER(PARTITION BY T1 ORDER BY T1) AS RN  FROM TABLE1),
cte2 AS (SELECT T2,ROW_NUMBER() OVER(PARTITION BY T2 ORDER BY T2) AS RN FROM TABLE2)
SELECT c1.T1,c2.T2,
FROM cte c1
LEFT JOIN cte2 c2 
    ON c2.T2 = c1.T1
   AND c1.RN = c2.RN
ORDER BY c1.T1;

-------------------

CREATE TABLE names_data (
    rank INT,
    name_list VARCHAR(100)
);

INSERT INTO names_data (rank, name_list) VALUES
(1, 'aman,raj,shiv'),
(2, 'pinki,karn');

SELECT * FROM names_data;

SELECT rank,trim(value) as name from names_data,
lateral split_to_table(name_list,',')


 