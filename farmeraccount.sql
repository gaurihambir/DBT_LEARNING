CREATE OR REPLACE TABLE SAMPLE_TEMP.PUBLIC.product (
    prod_id VARCHAR(10),
    description VARCHAR(50),
    category VARCHAR(5),
    price INT,
    load_date DATE
);
INSERT INTO SAMPLE_TEMP.PUBLIC.product VALUES
('p_100', 'TV',              'A', 30000, '2026-02-07'),
('p_102', 'Washing Machine', 'B', 43000, '2026-02-07'),
('p_100', 'Fridge',          'C', 40000, '2026-02-08'),
('p_103', 'Laptop',          'D', 55000, '2025-02-08');

select prod_id,Description,Category,Price 
from product 
qualify row_number() over(partition by prod_id order by load_date desc) =1

-- ============================================================
-- S1: Find duplicate prod_id values
-- ============================================================
-- Expected: p_100 | cnt=2
SELECT prod_id, COUNT(*) AS cnt
FROM product
GROUP BY prod_id
HAVING COUNT(*) > 1;

-- ============================================================
-- S2: Get latest record per prod_id (by load_date)
-- ============================================================
-- Expected: p_100/Fridge/40000, p_102/Washing Machine/43000, p_103/Laptop/55000
SELECT prod_id, description, category, price, load_date
FROM product
QUALIFY ROW_NUMBER() OVER (PARTITION BY prod_id ORDER BY load_date DESC) = 1;

-- ============================================================
-- S3: Delete duplicates — keep only latest record per prod_id
-- (Run after re-inserting data since this modifies the table)
-- ============================================================
-- Expected: Deletes p_100/TV row, keeps p_100/Fridge
DELETE FROM product WHERE (prod_id, load_date) NOT IN (
    SELECT prod_id, MAX(load_date) FROM product GROUP BY prod_id
);

-- ============================================================
-- S4: Category-wise MAX, MIN, AVG price
-- ============================================================
-- Expected: A=30000, B=43000, C=40000, D=55000 (one per category)
SELECT category,
    MAX(price) AS max_price,
    MIN(price) AS min_price,
    ROUND(AVG(price), 2) AS avg_price
FROM product
GROUP BY category
ORDER BY category;

-- ============================================================
-- S5: Products priced above overall average
-- ============================================================
-- avg = (30000+43000+40000+55000)/4 = 42000
-- Expected: Washing Machine(43000), Laptop(55000)
SELECT prod_id, description, price
FROM product
WHERE price > (SELECT AVG(price) FROM product);

-- ============================================================
-- S6: Rank products by price (RANK vs DENSE_RANK vs ROW_NUMBER)
-- ============================================================
-- Expected:
-- Laptop    55000  rnk=1  dense_rnk=1  row_num=1
-- Washing   43000  rnk=2  dense_rnk=2  row_num=2
-- Fridge    40000  rnk=3  dense_rnk=3  row_num=3
-- TV        30000  rnk=4  dense_rnk=4  row_num=4
SELECT prod_id, description, price,
    RANK() OVER (ORDER BY price DESC) AS rnk,
    DENSE_RANK() OVER (ORDER BY price DESC) AS dense_rnk,
    ROW_NUMBER() OVER (ORDER BY price DESC) AS row_num
FROM product;

-- ============================================================
-- S7: Running total of price ordered by load_date
-- ============================================================
-- Expected:
-- p_103/Laptop /55000/2025-02-08 -> running_total=55000
-- p_100/TV     /30000/2026-02-07 -> running_total=85000
-- p_102/Washing/43000/2026-02-07 -> running_total=128000
-- p_100/Fridge /40000/2026-02-08 -> running_total=168000
SELECT prod_id, description, price, load_date,
    SUM(price) OVER (ORDER BY load_date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total
FROM product;

-- ============================================================
-- S8: Find products loaded same month as another product (Self Join)
-- ============================================================
-- Expected: Products loaded in Feb 2026 paired together
SELECT a.prod_id AS prod1, a.description AS desc1,
       b.prod_id AS prod2, b.description AS desc2,
       a.load_date
FROM product a
JOIN product b
    ON DATE_TRUNC('month', a.load_date) = DATE_TRUNC('month', b.load_date)
    AND a.prod_id < b.prod_id;

-- ============================================================
-- S9: PIVOT — show category as columns with price
-- ============================================================
-- Expected: Categories A,B,C,D as columns with their price values
SELECT * FROM product
PIVOT (MAX(price) FOR category IN ('A', 'B', 'C', 'D')) AS p;

-- ============================================================
-- S10: Year-over-year price comparison (LAG)
-- ============================================================
-- Expected: p_100 has prev_price(TV=30000), price_change=10000
SELECT prod_id, description, price, load_date,
    LAG(price) OVER (PARTITION BY prod_id ORDER BY load_date) AS prev_price,
    price - LAG(price) OVER (PARTITION BY prod_id ORDER BY load_date) AS price_change
FROM product;

-- ============================================================
-- S11: Find the Nth most expensive product (e.g. 2nd)
-- ============================================================
-- Expected: Washing Machine at 43000
SELECT * FROM (
    SELECT *, DENSE_RANK() OVER (ORDER BY price DESC) AS rnk
    FROM product
) WHERE rnk = 2;

-- ============================================================
-- S12: Cumulative count of products by load_date
-- ============================================================
-- Expected:
-- 2025-02-08 -> daily=1, cumulative=1
-- 2026-02-07 -> daily=2, cumulative=3
-- 2026-02-08 -> daily=1, cumulative=4
SELECT load_date,
    COUNT(*) AS daily_count,
    SUM(COUNT(*)) OVER (ORDER BY load_date) AS cumulative_count
FROM product
GROUP BY load_date
ORDER BY load_date;

-- ============================================================
-- S13: Find products where price is above category average
-- ============================================================
-- Each category has 1 product so no rows returned (price = avg)
-- Works when categories have multiple products
SELECT prod_id, description, category, price,
    AVG(price) OVER (PARTITION BY category) AS cat_avg
FROM product
QUALIFY price > AVG(price) OVER (PARTITION BY category);

-- ============================================================
-- S14: CASE-based price classification
-- ============================================================
-- Expected:
-- TV=Budget, Washing Machine=Mid-Range, Fridge=Mid-Range, Laptop=Premium
SELECT prod_id, description, price,
    CASE
        WHEN price >= 50000 THEN 'Premium'
        WHEN price >= 35000 THEN 'Mid-Range'
        ELSE 'Budget'
    END AS price_tier
FROM product;

-- ============================================================
-- S15: SCD Type 2 — track changes using LEAD
-- ============================================================
-- Expected: p_100 TV valid_from=2026-02-07, valid_to=2026-02-07, is_current=FALSE
--           p_100 Fridge valid_from=2026-02-08, valid_to=9999-12-31, is_current=TRUE
SELECT prod_id, description, price,
    load_date AS valid_from,
    COALESCE(LEAD(load_date) OVER (PARTITION BY prod_id ORDER BY load_date) - 1, '9999-12-31') AS valid_to,
    CASE WHEN LEAD(load_date) OVER (PARTITION BY prod_id ORDER BY load_date) IS NULL
        THEN TRUE ELSE FALSE
    END AS is_current
FROM product;