CREATE OR REPLACE TABLE SAMPLE_TEMP.PUBLIC.emp_dept (
    emp_id INT,
    department_id INT
);

INSERT INTO SAMPLE_TEMP.PUBLIC.emp_dept VALUES
(1, 10),
(2, 10),
(3, 20),
(4, 20),
(5, 30),
(6, 30),
(7, 10),
(8, 20);

CREATE OR REPLACE TABLE SAMPLE_TEMP.PUBLIC.salary (
    emp_id INT,
    salary INT
);

INSERT INTO SAMPLE_TEMP.PUBLIC.salary VALUES
(1, 60000),
(2, 80000),
(3, 55000),
(4, 90000),
(5, 45000),
(6, 70000),
(7, 75000),
(8, 65000);


--department wise salary
select e.department_id ,max(s.salary) from emp_dept e left join salary s on  e.emp_id = s.emp_id  group by e.department_id;

-- departmebt wise salary order by salry desc
select e.department_id ,s.salary from emp_dept e left join salary s on  e.emp_id = s.emp_id where s.salary =(select max(s1.salary) from salary s1 left join emp_dept e2 on e2.emp_id= s1.emp_id where e.department_id=e2.department_id) order by s.salary desc;


-- emp_id,department_id,salary all three column how to find maximum salary

with cte as 
(select e.emp_id, e.department_id, s.salary from emp_dept e left join salary s on e.emp_id = s.emp_id),
maxsalary as (select e.emp_id, e.department_id, e.salary from cte e where e.salary = (select max(e2.salary) from cte e2 where e2.department_id = e.department_id))
select * from maxsalary;

or

select e.emp_id, e.department_id, s.salary from emp_dept e left join salary s on e.emp_id = s.emp_id 
where s.salary =(select max(s1.salary) from salary s1 left join emp_dept d2 on d2.emp_id=s1.emp_id where d2.department_id=e.department_id ) order by s.salary desc;


-- window function 
with cte as (
select e.department_id as department_id ,e.emp_id as emp_id ,s.salary as salary ,row_number() over(partition by e.department_id order by s.salary desc)  as rn
from emp_dept e
left join salary s on  e.emp_id = s.emp_id
qualify rn=1),
tcol as (select emp_id ,department_id,salary from cte)
select * from tcol order by salary desc;


or
select e.department_id as department_id ,e.emp_id as emp_id ,s.salary as salary 
from emp_dept e
left join salary s on  e.emp_id = s.emp_id
qualify row_number() over (partition by department_id order by salary desc) = 1 order by salary desc;

-- department wise second highest salary
select e.department_id as department_id, e.emp_id as empid, s.salary as secondHigh,
dense_rank() over(partition by e.department_id order by s.salary desc) as rn
from emp_dept e
left join salary s on e.emp_id = s.emp_id
qualify rn = 2;

-- overall second highest salary
select e.emp_id, e.department_id, s.salary
from emp_dept e
join salary s on e.emp_id = s.emp_id
qualify dense_rank() over (order by s.salary desc) = 2;


---
with cte as (
select 1 as num 
union
select 2 as num 
union 
select 3 as num 
union 
select 4 as num ) select 
case when num%2 !=0 then lead(num) over(order by num) 
else lag(num) over(order by num)  end as num from cte;

--output should be 2,1,4,3

-- Delete Duplicate Emails
CREATE OR REPLACE TABLE person (
    id INT,
    email VARCHAR(100)
);

INSERT INTO person VALUES
(1, 'john@example.com'),
(2, 'bob@example.com'),
(3, 'john@example.com');

--delete duplicate emails using row_number
delete from person where id in(select id from( select id,row_number() over (partition by email order by id desc) as rn  from person ) where rn >1)

or 

delete from person where id not in(select min(id) from person group by email);

select * from person


--Product Table
prod_id	      Description	   Category	      Price	     Load Date
p_100	      TV	           A	          30000	     07-Feb-26
p_102	      Washin Machine   B	          43000	     07-Feb-26
p_100	      Fridge	       C	          40000	     08-Feb-26	 	 	
p_103	      Laptop	       D	          55000	     08-Feb-25

-- want to pick latest data

select prod_id,Description,Category,Price 
from product 
qualify row_number() over(partition by prod_id order by load_date desc) =1