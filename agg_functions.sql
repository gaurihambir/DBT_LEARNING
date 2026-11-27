CREATE TABLE sales (
    order_id INT,
    customer_id INT,
    product VARCHAR(50),
    amount DECIMAL(10,2),
    order_date DATE
);

INSERT INTO sales VALUES
(1, 101, 'Laptop', 50000, '2024-01-01'),
(2, 102, 'Laptop', 55000, '2024-01-02'),
(3, 101, 'Mouse', 2000,  '2024-01-02'),
(4, 103, 'Keyboard', 3000, '2024-01-03'),
(5, 102, 'Mouse', 2500, '2024-01-04'),
(6, 104, 'Laptop', 52000, '2024-01-05');

SELECT
    customer_id,
    LISTAGG(product, ', ') WITHIN GROUP (ORDER BY product) AS products
FROM sales
GROUP BY customer_id;

output:-/

CUSTOMER_ID	PRODUCTS
101	Laptop, Mouse
104	Laptop
102	Laptop, Mouse
103	Keyboard

SELECT
    COUNT(*)                       AS total_orders,
    COUNT(DISTINCT customer_id)    AS unique_customers,
    SUM(amount)                    AS total_sales,
    AVG(amount)                    AS avg_sales,-- allval/2
    MIN(amount)                    AS min_sales,
    MAX(amount)                    AS max_sales,
    MEDIAN(amount)                 AS median_sales, --1,2,3,4,5 ,6 =3+4/2=
    STDDEV(amount)                 AS sales_stddev,--bhighval-lowval/2
    LISTAGG(amount, ', ') 
        WITHIN GROUP (ORDER BY amount) AS all_amounts
FROM sales;