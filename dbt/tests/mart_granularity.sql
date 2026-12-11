select *
from (
    select
        (select count(*) from {{ ref('staging') }}) as staging_rows,
        (select count(*) from {{ ref('listings') }}) as mart_rows
)
where staging_rows <> mart_rows
