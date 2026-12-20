SELECT
    id,
    neighbourhood_cleansed AS district,
    room_type,
    price_eur,
    availability_365,
    has_availability,
    CAST(last_scraped AS DATE) AS last_scraped,
    CAST(calendar_last_scraped AS DATE) AS calendar_last_scraped,
    flag_price_missing,
    flag_price_invalid,
    flag_calendar_unknown,
    flag_calendar_inconsistent
FROM {{ ref('staging') }}
