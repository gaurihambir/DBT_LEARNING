CREATE TABLE orders (
    order_id INT,
    order_ts TIMESTAMP,
    delivery_date DATE
);

INSERT INTO orders VALUES
(1, '2024-01-01 10:15:30', '2024-01-03'),
(2, '2024-01-02 23:45:00', '2024-01-05'),
(3, '2024-02-01 08:00:00', '2024-02-04');

SELECT CURRENT_DATE;

SELECT CURRENT_TIMESTAMP;

SELECT CURRENT_TIME;

SELECT
    order_id,
    EXTRACT(YEAR FROM order_ts)  AS year,
    EXTRACT(MONTH FROM order_ts) AS month,
    EXTRACT(DAY FROM order_ts)   AS day
FROM orders;

SELECT
    YEAR(order_ts)  AS year,
    MONTH(order_ts) AS month,
    DAY(order_ts)   AS day
FROM orders;

SELECT
    order_id,
    order_ts,
    DATEADD(year, 7, order_ts) AS plus_7_days
FROM orders;

SELECT
    order_id,
    order_ts,
    delivery_date,
    DATEDIFF(day, order_ts, delivery_date) AS delivery_days
FROM orders;

SELECT
    order_id,
    order_ts,
    DATE_TRUNC(month, order_ts) AS order_month
FROM orders;

select to_date('2024-01-01');
select to_timestamp('2024-01-01 14:00:00');

SELECT
    order_id,
    order_ts,
    LAST_DAY(order_ts) AS month_end,-- saying month ens
    next_DAY(order_ts,'sunday') AS weekday -- saying next weekday
FROM orders;


SELECT
    TO_VARCHAR(order_ts, 'YYYY-MM-DD HH24:MI:SS') AS formatted_ts
FROM orders;

SELECT
    order_ts,
    CONVERT_TIMEZONE('UTC', 'Asia/Kolkata', current_timestamp()) AS ist_time
FROM orders;

SELECT TO_TIMESTAMP_NTZ('2024-01-01 10:00:00');

ALTER SESSION SET TIMEZONE = 'Asia/Kolkata';

SELECT CURRENT_TIMESTAMP;
