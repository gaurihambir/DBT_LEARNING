-- ============================================================
-- SNOWFLAKE JSON FUNCTIONS - COMPLETE DEMO
-- ============================================================

-- 1. CREATE TEMP TABLE & INSERT JSON DATA
-- ============================================================
CREATE OR REPLACE TEMPORARY TABLE temp_json_demo (
    id INT,
    raw_json VARIANT
);

INSERT INTO temp_json_demo (id, raw_json)
SELECT column1, PARSE_JSON(column2)
FROM VALUES
(1, '{
    "name": "Rahul Sharma",
    "age": 32,
    "email": "rahul@example.com",
    "is_active": true,
    "department": "Engineering",
    "salary": 95000.50,
    "skills": ["Python", "SQL", "Snowflake", "AWS"],
    "address": {
        "street": "123 MG Road",
        "city": "Mumbai",
        "state": "Maharashtra",
        "zip": "400001"
    },
    "projects": [
        {"name": "Data Pipeline", "status": "completed", "budget": 50000},
        {"name": "ML Model", "status": "in_progress", "budget": 75000}
    ]
}'),
(2, '{
    "name": "Priya Patel",
    "age": 28,
    "email": "priya@example.com",
    "is_active": false,
    "department": "Analytics",
    "salary": 85000.00,
    "skills": ["R", "Tableau", "SQL"],
    "address": {
        "street": "456 Park Street",
        "city": "Delhi",
        "state": "Delhi",
        "zip": "110001"
    },
    "projects": [
        {"name": "Dashboard", "status": "completed", "budget": 30000},
        {"name": "Report Automation", "status": "completed", "budget": 20000},
        {"name": "Data Warehouse", "status": "in_progress", "budget": 100000}
    ]
}'),
(3, '{
    "name": "Amit Kumar",
    "age": 45,
    "email": null,
    "is_active": true,
    "department": "Engineering",
    "salary": 120000.75,
    "skills": ["Java", "Spark", "Kafka", "Snowflake", "Docker"],
    "address": {
        "street": "789 Lake View",
        "city": "Bangalore",
        "state": "Karnataka",
        "zip": "560001"
    },
    "projects": [
        {"name": "Streaming ETL", "status": "in_progress", "budget": 150000}
    ]
}') AS t(column1, column2);

SELECT * FROM temp_json_demo;


-- ============================================================
-- 2. BASIC TRAVERSAL - Dot Notation & Bracket Notation
-- ============================================================
SELECT
    id,
    raw_json:name::VARCHAR           AS name,
    raw_json:age::INT                AS age,
    raw_json:salary::FLOAT           AS salary,
    raw_json:is_active::BOOLEAN      AS is_active,
    raw_json:department::VARCHAR     AS department
FROM temp_json_demo;

-- Bracket notation (same result)
SELECT
    id,
    raw_json['name']::VARCHAR        AS name,
    raw_json['age']::INT             AS age
FROM temp_json_demo;


-- ============================================================
-- 3. NESTED OBJECT ACCESS
-- ============================================================
SELECT
    id,
    raw_json:name::VARCHAR                AS name,
    raw_json:address.street::VARCHAR      AS street,
    raw_json:address.city::VARCHAR        AS city,
    raw_json:address.state::VARCHAR       AS state,
    raw_json:address.zip::VARCHAR         AS zip
FROM temp_json_demo;


-- ============================================================
-- 4. ARRAY ACCESS BY INDEX
-- ============================================================
SELECT
    id,
    raw_json:name::VARCHAR           AS name,
    raw_json:skills[0]::VARCHAR      AS first_skill,
    raw_json:skills[1]::VARCHAR      AS second_skill,
    ARRAY_SIZE(raw_json:skills)      AS total_skills
FROM temp_json_demo;


-- ============================================================
-- 5. GET & GET_PATH
-- ============================================================
SELECT
    id,
    GET(raw_json, 'name')::VARCHAR                    AS using_get,
    GET_PATH(raw_json, 'address.city')::VARCHAR       AS using_get_path,
    GET_PATH(raw_json, 'projects[0].name')::VARCHAR   AS first_project
FROM temp_json_demo;


-- ============================================================
-- 6. FLATTEN - Explode Arrays into Rows
-- ============================================================

-- 6a. Flatten skills array
SELECT
    t.id,
    t.raw_json:name::VARCHAR   AS name,
    f.index                    AS skill_index,
    f.value::VARCHAR           AS skill
FROM temp_json_demo t,
     LATERAL FLATTEN(input => t.raw_json:skills) f
ORDER BY t.id, f.index;

-- 6b. Flatten projects array (objects inside array)
SELECT
    t.id,
    t.raw_json:name::VARCHAR          AS employee_name,
    f.value:name::VARCHAR             AS project_name,
    f.value:status::VARCHAR           AS project_status,
    f.value:budget::NUMBER            AS project_budget
FROM temp_json_demo t,
     LATERAL FLATTEN(input => t.raw_json:projects) f
ORDER BY t.id;

-- 6c. Filter flattened data
SELECT
    t.raw_json:name::VARCHAR          AS employee_name,
    f.value:name::VARCHAR             AS project_name,
    f.value:budget::NUMBER            AS budget
FROM temp_json_demo t,
     LATERAL FLATTEN(input => t.raw_json:projects) f
WHERE f.value:status::VARCHAR = 'in_progress';


-- ============================================================
-- 7. FLATTEN with RECURSIVE - Discover all keys & paths
-- ============================================================
SELECT DISTINCT
    f.key,
    f.path,
    TYPEOF(f.value) AS data_type
FROM temp_json_demo t,
     LATERAL FLATTEN(input => t.raw_json, RECURSIVE => TRUE) f
WHERE TYPEOF(f.value) NOT IN ('OBJECT', 'ARRAY')
ORDER BY f.path;


-- ============================================================
-- 8. OBJECT_CONSTRUCT - Build JSON objects
-- ============================================================
SELECT OBJECT_CONSTRUCT(
    'employee', raw_json:name,
    'city',     raw_json:address.city,
    'skills',   raw_json:skills
) AS custom_json
FROM temp_json_demo;

-- From all columns using *
SELECT OBJECT_CONSTRUCT(*) AS row_as_json
FROM temp_json_demo;


-- ============================================================
-- 9. OBJECT_INSERT / OBJECT_DELETE / OBJECT_PICK
-- ============================================================

-- Add a new key
SELECT
    raw_json:name::VARCHAR AS name,
    OBJECT_INSERT(raw_json, 'country', 'India') AS with_country
FROM temp_json_demo
WHERE id = 1;

-- Delete a key
SELECT
    OBJECT_DELETE(raw_json, 'salary') AS without_salary
FROM temp_json_demo
WHERE id = 1;

-- Pick only specific keys
SELECT
    OBJECT_PICK(raw_json, 'name', 'age', 'department') AS picked_fields
FROM temp_json_demo;


-- ============================================================
-- 10. OBJECT_KEYS - List all top-level keys
-- ============================================================
SELECT
    id,
    OBJECT_KEYS(raw_json) AS all_keys
FROM temp_json_demo;


-- ============================================================
-- 11. ARRAY Functions
-- ============================================================
SELECT
    raw_json:name::VARCHAR                              AS name,
    ARRAY_SIZE(raw_json:skills)                         AS skill_count,
    ARRAY_CONTAINS('SQL'::VARIANT, raw_json:skills)     AS knows_sql,
    ARRAY_CONTAINS('Python'::VARIANT, raw_json:skills)  AS knows_python,
    ARRAY_APPEND(raw_json:skills, 'Git')                AS skills_plus_git,
    ARRAY_SLICE(raw_json:skills, 0, 2)                  AS first_two_skills
FROM temp_json_demo;


-- ============================================================
-- 12. ARRAY_AGG - Aggregate values into a JSON array
-- ============================================================
SELECT
    raw_json:department::VARCHAR AS department,
    ARRAY_AGG(raw_json:name)    AS employees_in_dept
FROM temp_json_demo
GROUP BY 1;


-- ============================================================
-- 13. OBJECT_AGG - Aggregate into a JSON object
-- ============================================================
SELECT
    OBJECT_AGG(raw_json:name::VARCHAR, raw_json:salary) AS name_salary_map
FROM temp_json_demo;


-- ============================================================
-- 14. CHECK_JSON - Validate JSON strings
-- ============================================================
SELECT
    CHECK_JSON('{"valid": true}')       AS valid_json,    -- NULL = valid
    CHECK_JSON('not valid json')        AS invalid_json;  -- returns error msg


-- ============================================================
-- 15. TO_JSON / TO_VARIANT / TYPEOF
-- ============================================================
SELECT
    TO_JSON(raw_json:address)                AS address_as_string,
    TYPEOF(raw_json:name)                    AS name_type,
    TYPEOF(raw_json:age)                     AS age_type,
    TYPEOF(raw_json:is_active)               AS bool_type,
    TYPEOF(raw_json:skills)                  AS skills_type,
    TYPEOF(raw_json:address)                 AS address_type
FROM temp_json_demo
WHERE id = 1;


-- ============================================================
-- 16. IS_* Type Checking
-- ============================================================
SELECT
    id,
    IS_VARCHAR(raw_json:name)        AS name_is_varchar,
    IS_INTEGER(raw_json:age)         AS age_is_int,
    IS_BOOLEAN(raw_json:is_active)   AS active_is_bool,
    IS_ARRAY(raw_json:skills)        AS skills_is_array,
    IS_OBJECT(raw_json:address)      AS addr_is_object,
    IS_NULL_VALUE(raw_json:email)    AS email_is_json_null
FROM temp_json_demo;


-- ============================================================
-- 17. STRIP_NULL_VALUE - Handle JSON nulls
-- ============================================================
SELECT
    id,
    raw_json:name::VARCHAR                       AS name,
    raw_json:email                               AS email_raw,
    STRIP_NULL_VALUE(raw_json:email)             AS email_stripped,
    STRIP_NULL_VALUE(raw_json:email)::VARCHAR    AS email_as_varchar
FROM temp_json_demo;


-- ============================================================
-- 18. JSON_EXTRACT_PATH_TEXT - Direct text extraction
-- ============================================================
SELECT
    JSON_EXTRACT_PATH_TEXT(TO_JSON(raw_json), 'name')       AS name,
    JSON_EXTRACT_PATH_TEXT(TO_JSON(raw_json), 'address', 'city') AS city
FROM temp_json_demo;


-- ============================================================
-- 19. HIGHER-ORDER FUNCTIONS (FILTER, TRANSFORM, REDUCE)
-- ============================================================

-- FILTER: keep only skills starting with 'S'
SELECT
    raw_json:name::VARCHAR AS name,
    FILTER(raw_json:skills, s -> s::VARCHAR LIKE 'S%') AS s_skills
FROM temp_json_demo;

-- TRANSFORM: uppercase all skills
SELECT
    raw_json:name::VARCHAR AS name,
    TRANSFORM(raw_json:skills, s -> UPPER(s::VARCHAR)) AS upper_skills
FROM temp_json_demo;

-- REDUCE: sum all project budgets per person
SELECT
    raw_json:name::VARCHAR AS name,
    REDUCE(raw_json:projects, 0::VARIANT,
           (acc, p) -> (acc::NUMBER + p:budget::NUMBER)::VARIANT
    )::NUMBER AS total_budget
FROM temp_json_demo;


-- ============================================================
-- 20. PRACTICAL: Flatten JSON into a relational table
-- ============================================================
CREATE OR REPLACE TEMPORARY TABLE temp_employees_flat AS
SELECT
    t.id,
    t.raw_json:name::VARCHAR                 AS name,
    t.raw_json:age::INT                      AS age,
    t.raw_json:email::VARCHAR                AS email,
    t.raw_json:department::VARCHAR           AS department,
    t.raw_json:salary::FLOAT                 AS salary,
    t.raw_json:is_active::BOOLEAN            AS is_active,
    t.raw_json:address.city::VARCHAR         AS city,
    t.raw_json:address.state::VARCHAR        AS state,
    ARRAY_SIZE(t.raw_json:skills)            AS skill_count,
    ARRAY_TO_STRING(t.raw_json:skills, ', ') AS skills_csv,
    COUNT(p.value)                           AS project_count,
    SUM(p.value:budget::NUMBER)              AS total_project_budget
FROM temp_json_demo t,
     LATERAL FLATTEN(input => t.raw_json:projects) p
GROUP BY 1,2,3,4,5,6,7,8,9,10,11;

SELECT * FROM temp_employees_flat;


-- ============================================================
-- CLEANUP
-- ============================================================
-- DROP TABLE IF EXISTS temp_json_demo;
-- DROP TABLE IF EXISTS temp_employees_flat;
