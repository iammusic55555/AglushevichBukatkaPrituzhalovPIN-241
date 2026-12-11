WITH grouped AS (
    SELECT district, room_type,
       count(DISTINCT id) AS listings_count,
       count(valid_price_eur) AS price_count,
       count(valid_available_days) AS calendar_count,
       median(CAST(valid_price_eur AS DECIMAL(15,3))) AS median_price_eur,
       median(valid_available_days) AS median_available_days
    FROM {{ ref('analysis_base') }}
    GROUP BY district, room_type
)
SELECT *,
       100.0 * (listings_count - price_count) / nullif(listings_count, 0) AS unusable_price_percent,
       price_count < {{ var('min_observations') }} AS small_price_group,
       calendar_count < {{ var('min_observations') }} AS small_calendar_group
FROM grouped
