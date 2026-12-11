select *
from (
    select
        (select count(*) from {{ source('raw', 'airbnb_amsterdam_listings') }}) as raw_rows,
        (select count(*) from {{ ref('staging') }}) as staging_rows,
        (select count(*) from {{ ref('quarantine') }}) as quarantine_rows
)
where raw_rows <> staging_rows + quarantine_rows
