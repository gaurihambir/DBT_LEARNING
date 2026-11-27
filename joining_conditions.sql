CREATE TABLE employees (
    emp_id INT,
    emp_name STRING,
    dept_id INT
);

INSERT INTO employees VALUES
(1, 'Amit', 10),
(2, 'Neha', 20),
(3, 'Rahul', NULL),
(4, 'Sneha', 30);

--update employees set dept_id = null where dept_id =70;

CREATE TABLE departments (
    dept_id INT,
    dept_name STRING
);

INSERT INTO departments VALUES
(10, 'IT'),
(20, 'HR'),
(40, 'Finance');

select e.* from employees e
inner join departments d on e.dept_id=d.dept_id; -- two rows 

select e.* from employees e
right join departments d on e.dept_id=d.dept_id; -- three rows 

select e.* from employees e
left join departments d on e.dept_id=d.dept_id; -- 4 rows

select e.* from employees e
full outer join  departments d on e.dept_id=d.dept_id; --5 rows return

select e.* from employees e
cross join  departments ; -- 12 rows 


-- with single column and multiple values with null
CREATE TABLE table_a (
    value INT
);

INSERT INTO table_a VALUES
(1),
(2),
(NULL),
(4);

CREATE TABLE table_b (
    value INT
);

INSERT INTO table_b VALUES
(2),
(NULL),
(3),
(4);

select a.* from table_a a
inner join table_b b on b.value=a.value ; -- two rows return

select a.* from table_a a
left join table_b b on b.value=a.value ;--4 rows

select a.* from table_a a
right join table_b b on b.value=a.value ; -- 4 rows

select a.* from table_a a
full outer join table_b b on b.value=a.value ;-- 6 rows

--- new example
insert into sample_table values (1),(1),(2),(3),(4),(null),(null),(null);
select * from sample_table;
create table sample_table2(id number);
insert into sample_table2 values (1),(1),(2),(2),(null),(null)


create  or replace table sample_table(id number);
insert into sample_table values (1),(1),(2),(3),(4),(null),(null),(null);
select * from sample_table;
create table sample_table2(id number);
insert into sample_table2 values (1),(1),(2),(2),(null),(null);

select s.* from sample_table s
inner join sample_table2 s1 on s1.id=s.id ;-- 6 rows

select s.* from sample_table s
left join sample_table2 s1 on s1.id=s.id; --11 rows

select s.* from sample_table s
right join sample_table2 s1 on s1.id=s.id; -- 8 rows

select s.* from sample_table s
full outer join sample_table2 s1 on s1.id=s.id ; -- 13 rows

select s.* from sample_table s
cross  join sample_table2 s1 ; --48

---
INSERT INTO temp1 VALUES
(1, 'Amit', 10),
(2, 'Neha', 20),
(3, 'Rahul', NULL),
(4, 'Sneha', 30),
(5,'gh',null);

INSERT INTO temp2 VALUES
(10, 'IT'),
(null, 'IT2'),
(null, 'IT3'),
(10, 'IT1'),
(20, 'HR'),
(40, 'Finance');

delete from temp2;

select t.* from temp1 t 
inner join  temp2 t1 on t1.dept_id=t.DEPT_ID; -- 3 rows

select t.* from temp1 t 
left join  temp2 t1 on t1.dept_id=t.DEPT_ID; -- 6 rows

select t.* from temp1 t 
right join  temp2 t1 on t1.dept_id=t.DEPT_ID; --6

select t.* from temp1 t 
full outer  join  temp2 t1 on t1.dept_id=t.DEPT_ID; --9

---
-- JOIN ROW COUNT EXAMPLE
-- ============================================================
-- DUPLICATES + NULLS IN BOTH TABLES — ROW COUNT ANALYSIS
-- ============================================================

CREATE OR REPLACE TEMPORARY TABLE employees(emp_id INT, emp_name VARCHAR, dept_id INT);
INSERT INTO employees VALUES
(1,'Amit',10),
(2,'Neha',10),      -- dept_id 10 appears 2x
(3,'Rahul',20),
(4,'Sneha',NULL),
(5,'Priya',NULL),   -- NULL appears 2x
(6,'Vikas',NULL);   -- NULL appears 3x total

CREATE OR REPLACE TEMPORARY TABLE departments(dept_id INT, dept_name VARCHAR);
INSERT INTO departments VALUES
(10,'Sales'),
(10,'Marketing'),   -- dept_id 10 appears 2x
(20,'HR'),
(NULL,'Unknown'),
(NULL,'TBD'),       -- NULL appears 2x
(30,'Finance');

-- employees  dept_id: 10, 10, 20, NULL, NULL, NULL  (6 rows)
-- departments dept_id: 10, 10, 20, NULL, NULL, 30   (6 rows)

-- ============================================================
-- INNER JOIN: only where keys match (NULL never matches)
-- dept_id=10: 2 emp x 2 dept = 4 rows
-- dept_id=20: 1 emp x 1 dept = 1 row
-- dept_id=NULL: NEVER matches (0 rows)
-- dept_id=30: no emp = 0 rows
-- TOTAL = 4 + 1 = 5 rows
-- ============================================================
SELECT 'INNER' AS join_type, e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e INNER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.dept_id, e.emp_name;

-- ============================================================
-- LEFT JOIN: all 6 left rows kept
-- dept_id=10: 2x2 = 4 rows (Amit & Neha each get Sales & Marketing)
-- dept_id=20: 1x1 = 1 row
-- dept_id=NULL: 3 emp, no match → 3 rows with NULL dept_name
-- TOTAL = 4 + 1 + 3 = 8 rows
-- ============================================================
SELECT 'LEFT' AS join_type, e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e LEFT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY e.dept_id NULLS LAST, e.emp_name;

-- ============================================================
-- RIGHT JOIN: all 6 right rows kept
-- dept_id=10: 2x2 = 4 rows
-- dept_id=20: 1x1 = 1 row
-- dept_id=NULL: 2 dept, no match → 2 rows with NULL emp_name
-- dept_id=30: no match → 1 row with NULL emp_name
-- TOTAL = 4 + 1 + 2 + 1 = 8 rows
-- ============================================================
SELECT 'RIGHT' AS join_type, e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e RIGHT JOIN departments d ON e.dept_id = d.dept_id
ORDER BY d.dept_id NULLS LAST, d.dept_name;

-- ============================================================
-- FULL OUTER JOIN: all unmatched from BOTH sides kept
-- Matched:   dept_id=10 → 2x2=4, dept_id=20 → 1x1=1
-- Left only: 3 emp with NULL dept_id → 3 rows
-- Right only: 2 dept with NULL dept_id → 2 rows, Finance(30) → 1 row
-- NULLs from left and right still DON'T match each other!
-- TOTAL = 4 + 1 + 3 + 2 + 1 = 11 rows
-- ============================================================
SELECT 'FULL OUTER' AS join_type, e.emp_name, e.dept_id AS emp_dept, d.dept_id AS dept_dept, d.dept_name
FROM employees e FULL OUTER JOIN departments d ON e.dept_id = d.dept_id
ORDER BY COALESCE(e.dept_id, d.dept_id) NULLS LAST;


