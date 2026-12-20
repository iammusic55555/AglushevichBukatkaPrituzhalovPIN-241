{{ config(materialized='ephemeral') }}

with prepared as (
    SELECT *, row_number() OVER () AS source_row_number,
           nullif(trim(id), '') AS listing_id,
           nullif(trim(neighbourhood_cleansed), '') AS district,
           nullif(trim(room_type), '') AS room_type_normalized,
           nullif(trim(price), '') AS price_text,
           try_cast(regexp_replace(trim(price), '[$€,]', '', 'g')
                    AS DECIMAL(14,2)) AS parsed_price,
           coalesce(regexp_full_match(trim(price),
               '[$€]?([0-9]+|[0-9]{1,3}(,[0-9]{3})+)(\.[0-9]{1,2})?'), false)
               AS price_format_ok,
           try_cast(availability_365 AS INTEGER) AS available_days,
           coalesce(regexp_full_match(trim(availability_365), '[0-9]+'), false)
               AS days_format_ok,
           nullif(lower(trim(has_availability)), '') AS calendar_flag,
           count(*) OVER (PARTITION BY nullif(trim(id), '')) AS key_frequency
    from {{ source('raw', 'airbnb_amsterdam_listings') }}
), checked as (
    select *,
        listing_id is null or key_frequency > 1 as id_integrity_violation,
        district is null as district_present_violation,
        room_type_normalized is null or room_type_normalized not in (
            'Entire home/apt', 'Private room', 'Shared room', 'Hotel room'
        ) as room_type_valid_violation,
        price_text is null as price_present_violation,
        price_text is not null and (
            not price_format_ok or parsed_price is null or parsed_price <= 0
        ) as price_valid_violation,
        not days_format_ok or available_days is null
            or available_days not between 0 and 365 as availability_valid_violation,
        calendar_flag is null or calendar_flag not in ('t', 'f') as calendar_flag_valid_violation,
        coalesce(calendar_flag = 'f' and days_format_ok
            and available_days between 1 and 365, false) as calendar_consistency_violation
    from prepared
)

SELECT *, concat_ws(';',
    CASE WHEN id_integrity_violation THEN 'id_integrity' END,
    CASE WHEN district_present_violation THEN 'district_present' END,
    CASE WHEN room_type_valid_violation THEN 'room_type_valid' END,
    CASE WHEN availability_valid_violation THEN 'availability_valid' END
) AS quality_rule_ids,
concat_ws('; ',
    CASE WHEN id_integrity_violation THEN 'Пустой или повторяющийся id' END,
    CASE WHEN district_present_violation THEN 'Не указан район' END,
    CASE WHEN room_type_valid_violation THEN 'Неизвестный или пустой тип жилья' END,
    CASE WHEN availability_valid_violation THEN 'Некорректное число дней' END
) AS quarantine_reason FROM checked
