select *
from (
    select
        (select listings_count from {{ ref('overall_metrics') }}) as listings_count,
        (select price_count from {{ ref('overall_metrics') }}) as price_count,
        (select calendar_count from {{ ref('overall_metrics') }}) as calendar_count,
        (select sum(listings_count) from {{ ref('district_metrics') }}) as district_rows,
        (select sum(percent_of_listings) from {{ ref('district_metrics') }}) as district_percent,
        (select sum(listings_count) from {{ ref('segment_metrics') }}) as segment_rows,
        (select sum(price_count) from {{ ref('segment_metrics') }}) as segment_prices,
        (select sum(calendar_count) from {{ ref('segment_metrics') }}) as segment_calendars,
        (select count(*) from {{ ref('distribution_values') }}) as distribution_rows
)
where listings_count = 0
   or district_rows is distinct from listings_count
   or segment_rows is distinct from listings_count
   or segment_prices is distinct from price_count
   or segment_calendars is distinct from calendar_count
   or distribution_rows is distinct from price_count
   or abs(district_percent - 100) >= 1e-8
