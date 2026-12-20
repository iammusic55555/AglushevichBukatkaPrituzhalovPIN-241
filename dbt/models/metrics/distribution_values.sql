SELECT district, room_type, valid_price_eur AS price_eur
FROM {{ ref('analysis_base') }}
WHERE valid_price_eur IS NOT NULL
