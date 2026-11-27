-- find consecutive three days employess at office.
SELECT employee_id,employee_name, attendance_date
FROM attendance
WHERE employee_id IN (
    SELECT employee_id
    FROM (
        SELECT employee_id, attendance_date,
               LEAD(attendance_date, 1) OVER (PARTITION BY employee_id ORDER BY attendance_date) AS next_day,
               LEAD(attendance_date, 2) OVER (PARTITION BY employee_id ORDER BY attendance_date) AS day_after_next
        FROM attendance
    ) AS subquery
    WHERE DATEDIFF(next_day, attendance_date) = 1 AND DATEDIFF(day_after_next, next_day) = 1
)