-- remove duplicates

with dups_email as(
    select id,email, row_number() over (partition by email order by id) as rn
    from person
)
 delete from person where id in(select id from dups_email where rn>1)

 --solution 2
 delete from person Where id in(
select id from (
    select id ,row_number() over (partition by email order by id) as rn from person
) p where rn >1

);