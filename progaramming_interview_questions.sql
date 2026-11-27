--1. find non repeded characters in given stringy

SELECT f.value::STRING AS char
FROM TABLE(FLATTEN(INPUT => REGEXP_EXTRACT_ALL('abababc', '.'))) f
GROUP BY char
HAVING COUNT(*) = 1;

--2. extract name from domain from email:-rahul.sharma@gmail.com

select split_part('rahul.sharma@gmail.com','@',-1) as username; --gmail.com

select split_part('rahul.sharma@gmail.com','@',1) as username; --rahul.sharma

--3. remove special characters from phone number

select regexp_replace('123-234-2348','[^[:digit:]]','') as cleanPhoneNumber;
