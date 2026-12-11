select * exclude (
    listing_id, district, room_type_normalized, price_text, parsed_price, price_format_ok,
        available_days, days_format_ok, calendar_flag, key_frequency,
        id_integrity_violation, district_present_violation, room_type_valid_violation,
        price_present_violation, price_valid_violation, availability_valid_violation,
        calendar_flag_valid_violation, calendar_consistency_violation
)
from {{ ref('checked_listings') }}
where quality_rule_ids <> ''
order by source_row_number
