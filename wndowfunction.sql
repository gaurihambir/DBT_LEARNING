CREATE TABLE employees (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(50),
    department VARCHAR(30),
    salary INT,
    joining_date DATE
);

INSERT INTO employees VALUES
(1, 'Amit',  'IT', 60000, '2020-01-10'),
(2, 'Rahul', 'IT', 80000, '2019-03-15'),
(3, 'Neha',  'IT', 80000, '2021-07-01'),
(4, 'Priya', 'HR', 50000, '2018-05-20'),
(5, 'Ankit', 'HR', 70000, '2019-08-12'),
(6, 'Sneha', 'HR', 90000, '2022-02-01');

with cte as (
select * , dense_rank() over (partition by department order by salary desc ) as DeptRankSalary,
lag(salary) over(partition by department order by salary ) as previoussal,
salary-lag(salary) over(partition by department order by salary ) as previousSalarydiff,
avg(salary) over(partition by department order by salary ) as avgs
from  employees;
)
-----------------FIRST_VALUE() and LAST_VALUE()

with cte as (
select * ,first_value(salary) over (partition by department order by salary  rows between unbounded preceding and unbounded following) as min_salary,
last_value(salary) over (partition by department order by salary  rows between unbounded preceding and unbounded following) as max_salary,
from employees
)

-----------NTILE(NUMBER)
select * from cte;

with cte as (
select * ,NTILE(2) OVER ( ORDER BY SALARY) AS NTILE FROM EMPLOYEES
)
select * from cte;


-------------RANK FUNCTIONS
with cte as (
SELECT emp_id,DEPARTMENT ,SALARY,DENSE_RANK() OVER (ORDER BY salary DESC) AS DENSERANK,
RANK() OVER (ORDER BY salary DESC) AS RANKC,
ROW_NUMBER() OVER (ORDER BY salary DESC) AS ROWNUMBER
from employees
RANK()
)
select * from cte ;

---delete duplicates using row_number
delete from employees where emp_id in(
select emp_id from(select emp_id,row_number() over (partition by emp_id order by salary ) as rn from employees) where rn>1
);

--- i have a input 1,2,3,4,5,6 and wanted op like 2,1,4,3,6,5
with cte as(
select 1 union 
select 2 union 
select 3 union 
select 4 union 
select 5 union 
select 6  
),
withorder as(select row_number() over(order by 1) as rn from cte),
swapnum as(select rn,case when rn%2=0 then lag(rn) over (order by rn)
else lead(rn) over (order by rn) end as swapnuma from withorder)
select * from swapnum

--wanted op as secondhighestsalary as null
INSERT INTO EMPLOYEE VALUES (1 ,1000)
select max(salary) as secondhighestsalary from employee where salary < (select max(salary) from employee);



