-- ============================================================================
-- CURSOR IN SNOWFLAKE - COMPLETE EXAMPLE FROM SCRATCH
-- ============================================================================

-- ============================================================================
-- STEP 1: CREATE SAMPLE TABLE
-- ============================================================================

CREATE OR REPLACE DATABASE cursor_demo;
USE DATABASE cursor_demo;
USE SCHEMA public;

CREATE OR REPLACE TABLE employees (
    emp_id      INT,
    emp_name    STRING,
    department  STRING,
    salary      NUMBER(10,2),
    bonus_pct   NUMBER(5,2) DEFAULT 0
);

INSERT INTO employees VALUES
(1, 'Alice',   'Engineering', 90000,  0),
(2, 'Bob',     'Sales',       60000,  0),
(3, 'Charlie', 'Engineering', 85000,  0),
(4, 'Diana',   'HR',          70000,  0),
(5, 'Eve',     'Sales',       55000,  0),
(6, 'Frank',   'Engineering', 95000,  0),
(7, 'Grace',   'HR',          65000,  0);

CREATE OR REPLACE TABLE bonus_log (
    emp_id      INT,
    emp_name    STRING,
    department  STRING,
    old_bonus   NUMBER(5,2),
    new_bonus   NUMBER(5,2),
    updated_at  TIMESTAMP
);

SELECT * FROM employees;


-- ============================================================================
-- STEP 2: THE PROBLEM
-- ============================================================================
-- We want to assign DIFFERENT bonus percentages based on department:
--   Engineering → 15%
--   Sales       → 20%
--   HR          → 10%
-- AND log every change into bonus_log table.
--
-- This requires ROW-BY-ROW logic → perfect use case for a CURSOR.


-- ============================================================================
-- STEP 3: STORED PROCEDURE WITH CURSOR
-- ============================================================================

CREATE OR REPLACE PROCEDURE assign_bonuses()
  RETURNS STRING
  LANGUAGE SQL
AS
$$
DECLARE
    row_id      INT;
    row_name    STRING;
    row_dept    STRING;
    row_salary  NUMBER(10,2);
    old_bonus   NUMBER(5,2);
    new_bonus   NUMBER(5,2);
    row_count   INT DEFAULT 0;

    emp_cursor CURSOR FOR
        SELECT emp_id, emp_name, department, salary, bonus_pct
        FROM employees
        ORDER BY emp_id;
BEGIN
    OPEN emp_cursor;

    FOR record IN emp_cursor DO
        row_id     := record.emp_id;
        row_name   := record.emp_name;
        row_dept   := record.department;
        row_salary := record.salary;
        old_bonus  := record.bonus_pct;

        IF (row_dept = 'Engineering') THEN
            new_bonus := 15.00;
        ELSEIF (row_dept = 'Sales') THEN
            new_bonus := 20.00;
        ELSEIF (row_dept = 'HR') THEN
            new_bonus := 10.00;
        ELSE
            new_bonus := 5.00;
        END IF;

        UPDATE employees
        SET bonus_pct = :new_bonus
        WHERE emp_id = :row_id;

        INSERT INTO bonus_log (emp_id, emp_name, department, old_bonus, new_bonus, updated_at)
        VALUES (:row_id, :row_name, :row_dept, :old_bonus, :new_bonus, CURRENT_TIMESTAMP());

        row_count := row_count + 1;
    END FOR;

    CLOSE emp_cursor;

    RETURN 'Done. Updated ' || :row_count || ' employees.';
END;
$$;


-- ============================================================================
-- STEP 4: RUN THE PROCEDURE
-- ============================================================================

CALL assign_bonuses();


-- ============================================================================
-- STEP 5: VERIFY RESULTS
-- ============================================================================

SELECT * FROM employees;
-- Expected:
-- emp_id | emp_name | department  | salary | bonus_pct
-- 1      | Alice    | Engineering | 90000  | 15.00
-- 2      | Bob      | Sales       | 60000  | 20.00
-- 3      | Charlie  | Engineering | 85000  | 15.00
-- 4      | Diana    | HR          | 70000  | 10.00
-- 5      | Eve      | Sales       | 55000  | 20.00
-- 6      | Frank    | Engineering | 95000  | 15.00
-- 7      | Grace    | HR          | 65000  | 10.00

SELECT * FROM bonus_log;
-- Shows every change with old_bonus=0 and new_bonus based on department


-- ============================================================================
-- HOW THE CURSOR WORKS (Step by Step)
-- ============================================================================
/*
  1. DECLARE cursor    → Define the SELECT query
  2. OPEN cursor       → Execute the query, create result set
  3. FOR record IN     → Fetch one row at a time into 'record'
  4. Process row       → Apply logic (IF/ELSE), do UPDATE/INSERT
  5. Loop back         → Fetch next row
  6. CLOSE cursor      → Release resources when all rows processed

  Flow:
  ┌──────────────────────────────────────────────────┐
  │  OPEN emp_cursor                                 │
  │       │                                          │
  │       ▼                                          │
  │  ┌─────────┐    ┌──────────────────────────┐     │
  │  │ Row 1   │───►│ Alice, Engineering       │     │
  │  │ Fetch   │    │ bonus = 15%, UPDATE, LOG │     │
  │  └────┬────┘    └──────────────────────────┘     │
  │       ▼                                          │
  │  ┌─────────┐    ┌──────────────────────────┐     │
  │  │ Row 2   │───►│ Bob, Sales               │     │
  │  │ Fetch   │    │ bonus = 20%, UPDATE, LOG │     │
  │  └────┬────┘    └──────────────────────────┘     │
  │       ▼                                          │
  │     ... (continues for each row)                 │
  │       ▼                                          │
  │  ┌─────────┐    ┌──────────────────────────┐     │
  │  │ Row 7   │───►│ Grace, HR                │     │
  │  │ Fetch   │    │ bonus = 10%, UPDATE, LOG │     │
  │  └────┬────┘    └──────────────────────────┘     │
  │       ▼                                          │
  │  No more rows → EXIT loop                       │
  │       │                                          │
  │       ▼                                          │
  │  CLOSE emp_cursor                                │
  └──────────────────────────────────────────────────┘
*/


-- ============================================================================
-- IMPORTANT: WHEN TO USE vs NOT USE CURSORS
-- ============================================================================
/*
  USE cursor when:
    ✅ Different logic per row (like our bonus example)
    ✅ Dynamic SQL per row
    ✅ Row-by-row error handling needed
    ✅ Complex multi-step processing per record

  DO NOT use cursor when:
    ❌ Same operation on all rows → use UPDATE with CASE
    ❌ Simple aggregations → use GROUP BY
    ❌ High volume data → cursors are SLOW

  The SAME result WITHOUT a cursor (faster, preferred):
*/

UPDATE employees
SET bonus_pct = CASE
    WHEN department = 'Engineering' THEN 15.00
    WHEN department = 'Sales'       THEN 20.00
    WHEN department = 'HR'          THEN 10.00
    ELSE 5.00
END;

-- Set-based is ALWAYS faster. Use cursors ONLY when row-by-row logic
-- cannot be expressed in a single SQL statement.


-- ============================================================================
-- CLEANUP
-- ============================================================================
-- DROP DATABASE cursor_demo;
