with source AS (
    SELECT * FROM {{ source('trailhead', 'products') }}
),

cleaned AS (
    SELECT
        product_id,
        sku,
        product_name,
        category,
        price_cents::integer AS price_cents,
        {{ cents_to_dollars('price_cents') }} AS price,
        cost_cents::integer AS cost_cents,
        {{ cents_to_dollars('cost_cents') }} AS cost,
        is_active::boolean AS is_active,
        updated_at::timestamp_ntz AS updated_at,
        _loaded_at::timestamp_ntz AS _loaded_at
    FROM source
    QUALIFY ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY updated_at DESC, _loaded_at DESC) = 1

)

SElECT * FROM cleaned