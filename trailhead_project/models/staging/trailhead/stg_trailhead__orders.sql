with source AS (
    SELECT * FROM {{ source('trailhead', 'orders') }}
),

cleaned AS (
    SELECT
        order_id,
        customer_id::integer AS customer_id,
        order_ts::timestamp_ntz AS ordered_at,
        UPPER(TRIM(status)) AS status,
        shipping_cents::integer AS shipping_cents,
        {{ cents_to_dollars('shipping_cents') }} AS shipping_amount,
        promo_code,
        updated_at::timestamp_ntz AS updated_at,
        _loaded_at
    FROM source
    QUALIFY ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY updated_at DESC, _loaded_at DESC) = 1

)

SELECT * FROM cleaned