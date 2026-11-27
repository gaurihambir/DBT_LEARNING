
SELECT
    full_name,
    UPPER(full_name)   AS upper_name,
    LOWER(email)       AS lower_email,
    city as city,
    INITCAP(city)      AS proper_city,
    length(city) as lengthfun,
    trim(city) as trimexam,
    substr('gaurih@amdocs.com',1,position('@' in 'gaurih@amdocs.com')-2),
    split_part('gaurih@amdocs.com','h@',1) as splitfun , 
    REPLACE('gaurih@amdocs.com', 'amdocs.com', 'company.com') AS updated_email,
    TRANSLATE('123-456-7890', '-','') AS TRANfunc,
    concat('GAURI', '_' ,'HAMBIR') as concatfun
FROM customers;

-- split function
1. split ()- split string into array based on delimiter
2. split_part() - split string into array based on delimiter and return specific part

select split('abc abc abc',','); --["abc abc abc"]
select split_part('abc ,abc1 ,abc2', ',', 2);--abc1

--LPAD(string, length, pad_string)
--RPAD(string, length, pad_string)
