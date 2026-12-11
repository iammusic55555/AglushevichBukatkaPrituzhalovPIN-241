SELECT source_row_number, listing_id AS id, district AS neighbourhood_cleansed,
       room_type_normalized AS room_type,
       CASE WHEN NOT price_present_violation AND NOT price_valid_violation
            THEN parsed_price END AS price_eur,
       available_days AS availability_365,
       CASE WHEN calendar_flag = 't' THEN true
            WHEN calendar_flag = 'f' THEN false END AS has_availability,
       id AS id_source, neighbourhood_cleansed AS neighbourhood_source,
       room_type AS room_type_source, price AS price_source,
       availability_365 AS availability_365_source,
       has_availability AS has_availability_source,
       last_scraped, calendar_last_scraped,
       price_present_violation AS flag_price_missing,
       price_valid_violation AS flag_price_invalid,
       calendar_flag_valid_violation AS flag_calendar_unknown,
       calendar_consistency_violation AS flag_calendar_inconsistent
FROM {{ ref('checked_listings') }} WHERE quality_rule_ids = '' ORDER BY source_row_number
