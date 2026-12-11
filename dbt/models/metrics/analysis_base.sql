{{ config(materialized='ephemeral') }}

SELECT id, district, room_type, last_scraped, calendar_last_scraped,
       CASE WHEN price_eur > 0
                 AND flag_price_missing IS FALSE
                 AND flag_price_invalid IS FALSE
            THEN price_eur END AS valid_price_eur,
       CASE WHEN has_availability IS TRUE AND availability_365 BETWEEN 0 AND 365
            THEN availability_365 END AS valid_available_days
FROM {{ ref('listings') }}
