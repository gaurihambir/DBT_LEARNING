-- ============================================================
-- SQL FUNCTIONS INTERVIEW PRACTICE SET — 5 YEARS EXPERIENCE
-- ============================================================

-- SETUP: Sample data
CREATE OR REPLACE TEMPORARY TABLE emp_sales(
    emp_id INT, emp_name VARCHAR, department VARCHAR,
    salary INT, hire_date DATE, manager_id INT, sales_amount DECIMAL(10,2)
);
INSERT INTO emp_sales VALUES
(1,'Amit','Engineering',80000,'2019-03-15',NULL,15000),
(2,'Neha','Engineering',95000,'2020-07-01',1,22000),
(3,'Rahul','Sales',70000,'2018-01-10',1,45000),
(4,'Sneha','Sales',72000,'2021-06-20',3,38000),
(5,'Priya','HR',65000,'2019-11-05',1,NULL),
(6,'Vikas','Engineering',90000,'2022-02-14',2,18000),
(7,'Deepa','Sales',71000,'2020-09-30',3,52000),
(8,'Karan','HR',68000,'2023-04-01',5,NULL),
(9,'Meera','Engineering',85000,'2021-08-18',2,20000),
(10,'Arjun','Sales',75000,'2017-12-01',3,60000);

-- ============================================================
-- Q1: RANK vs DENSE_RANK vs ROW_NUMBER
-- Find top 2 salaries per department. Show difference between all three.
-- Expected: RANK skips, DENSE_RANK doesn't, ROW_NUMBER is unique
-- ============================================================
SELECT department, emp_name, salary,
    RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS rnk,
    DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS dense_rnk,
    ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn
FROM emp_sales;

--or top 2 salary per department
select e.*
from emp_sales e where(select distinct(count(e1.salary)) from emp_sales e1 where e1.salary>e.salary and e1.department=e.department) < 2 
order by e.salary desc;

with cte as (
select salary,department,dense_rank() over (partition by department order by salary desc) as rn from emp_sales )
select salary,department from cte where rn <=2;


-- ============================================================
-- Q2: Running total + moving average (WINDOW FRAMES)
-- Calculate running total and 3-row moving avg of sales by department
-- ============================================================
SELECT department, emp_name, sales_amount,
    SUM(sales_amount) OVER (PARTITION BY department ORDER BY sales_amount
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,
    AVG(sales_amount) OVER (PARTITION BY department ORDER BY sales_amount
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_3
FROM emp_sales
WHERE sales_amount IS NOT NULL;

-- ============================================================
-- Q3: LAG/LEAD — Compare each employee's salary with prev and next in dept
-- ============================================================



SELECT department, emp_name, salary,
    LAG(salary, 1) OVER (PARTITION BY department ORDER BY salary) AS prev_salary,
    LEAD(salary, 1) OVER (PARTITION BY department ORDER BY salary) AS next_salary,
    salary - LAG(salary, 1) OVER (PARTITION BY department ORDER BY salary) AS diff_from_prev
FROM emp_sales;

-- ============================================================
-- Q4: FIRST_VALUE / LAST_VALUE — Highest and lowest salary per dept
-- TRAP: LAST_VALUE needs proper frame, default is RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
-- ============================================================
SELECT department, emp_name, salary,
    FIRST_VALUE(emp_name) OVER (PARTITION BY department ORDER BY salary DESC) AS highest_earner,
    LAST_VALUE(emp_name) OVER (PARTITION BY department ORDER BY salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS lowest_earner
FROM emp_sales;

-- ============================================================
-- Q5: NTH_VALUE + NTILE — Median salary and quartile bucketing
-- ============================================================
SELECT department, emp_name, salary,
    NTILE(4) OVER (ORDER BY salary) AS salary_quartile,
    PERCENT_RANK() OVER (PARTITION BY department ORDER BY salary) AS pct_rank
FROM emp_sales;

-- ============================================================
-- Q6: AGGREGATE + GROUP BY — Dept stats with HAVING filter
-- Departments where avg salary > 70000
-- ============================================================
SELECT department,
    COUNT(*) AS emp_count,
    AVG(salary) AS avg_salary,
    MIN(salary) AS min_salary,
    MAX(salary) AS max_salary,
    SUM(sales_amount) AS total_sales,
    COUNT(sales_amount) AS non_null_sales,
    COUNT(*) - COUNT(sales_amount) AS null_sales_count
FROM emp_sales
GROUP BY department
HAVING AVG(salary) > 70000;

-- ============================================================
-- Q7: LISTAGG — Concatenate employee names per department
-- ============================================================
SELECT department,
    LISTAGG(emp_name, ', ') WITHIN GROUP (ORDER BY emp_name) AS all_employees
FROM emp_sales
GROUP BY department;

-- ============================================================
-- Q8: STRING FUNCTIONS — Parse email-style data
-- ============================================================
SELECT emp_name,
    UPPER(emp_name) AS upper_name,
    LOWER(department) AS lower_dept,
    LENGTH(emp_name) AS name_len,
    LEFT(emp_name, 3) AS first_3,
    RIGHT(emp_name, 2) AS last_2,
    REPLACE(department, 'Engineering', 'Eng') AS short_dept,
    LPAD(CAST(emp_id AS VARCHAR), 5, '0') AS padded_id,
    CONCAT(emp_name, ' - ', department) AS full_label
FROM emp_sales;

-- ============================================================
-- Q9: DATE FUNCTIONS — Tenure calculation, date parts, formatting
-- ============================================================
SELECT emp_name, hire_date,
    DATEDIFF('year', hire_date, CURRENT_DATE()) AS years_tenure,
    DATEDIFF('month', hire_date, CURRENT_DATE()) AS months_tenure,
    DATEADD('year', 1, hire_date) AS first_anniversary,
    YEAR(hire_date) AS hire_year,
    MONTH(hire_date) AS hire_month,
    DAYOFWEEK(hire_date) AS hire_dow,
    LAST_DAY(hire_date) AS month_end,
    DATE_TRUNC('month', hire_date) AS month_start,
    TO_CHAR(hire_date, 'DD-MON-YYYY') AS formatted_date
FROM emp_sales;

-- ============================================================
-- Q10: CONDITIONAL — CASE, IFF, COALESCE, NVL, NULLIF, DECODE
-- ============================================================
SELECT emp_name, salary, sales_amount,
    CASE
        WHEN salary >= 90000 THEN 'Senior'
        WHEN salary >= 75000 THEN 'Mid'
        ELSE 'Junior'
    END AS level,
    IFF(sales_amount IS NULL, 'No Sales Role', 'Sales Role') AS role_type,
    COALESCE(sales_amount, 0) AS sales_clean,
    NVL(sales_amount, 0) AS sales_nvl,
    NVL2(sales_amount, 'Has Sales', 'No Sales') AS sales_flag,
    NULLIF(department, 'HR') AS nullif_hr,
    DECODE(department, 'Engineering','ENG', 'Sales','SAL', 'HR','HR', 'OTHER') AS dept_code,
    ZEROIFNULL(sales_amount) AS zero_if_null
FROM emp_sales;

-- ============================================================
-- Q11: TRICKY — Find employees earning more than their department avg
-- (Combines window + subquery concept)
-- ============================================================
SELECT emp_name, department, salary, dept_avg
FROM (
    SELECT *, AVG(salary) OVER (PARTITION BY department) AS dept_avg
    FROM emp_sales
)
WHERE salary > dept_avg;

-- ============================================================
-- Q12: TRICKY — Find 2nd highest salary per department (no ties)
-- ============================================================
SELECT department, emp_name, salary
FROM emp_sales
QUALIFY ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) = 2;

-- ============================================================
-- Q13: TRICKY — Consecutive hire months detection using LAG
-- Find employees hired within 3 months of previous hire in same dept
-- ============================================================
SELECT department, emp_name, hire_date, prev_hire,
    DATEDIFF('month', prev_hire, hire_date) AS months_gap
FROM (
    SELECT *,
        LAG(hire_date) OVER (PARTITION BY department ORDER BY hire_date) AS prev_hire
    FROM emp_sales
)
WHERE prev_hire IS NOT NULL AND DATEDIFF('month', prev_hire, hire_date) <= 3;

-- ============================================================
-- Q14: TRICKY — Pivoting with conditional aggregation
-- Department-wise salary stats in columns
-- ============================================================
SELECT
    MAX(IFF(department='Engineering', avg_sal, NULL)) AS eng_avg,
    MAX(IFF(department='Sales', avg_sal, NULL)) AS sales_avg,
    MAX(IFF(department='HR', avg_sal, NULL)) AS hr_avg
FROM (
    SELECT department, AVG(salary) AS avg_sal
    FROM emp_sales GROUP BY department
);

-- ============================================================
-- Q15: TRICKY — Cumulative distribution + top earner % per dept
-- What % of total dept salary does each employee contribute?
-- ============================================================
SELECT department, emp_name, salary,
    SUM(salary) OVER (PARTITION BY department) AS dept_total,
    ROUND(salary * 100.0 / SUM(salary) OVER (PARTITION BY department), 2) AS pct_of_dept,
    CUME_DIST() OVER (PARTITION BY department ORDER BY salary) AS cume_dist
FROM emp_sales;
