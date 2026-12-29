with source as (
    select * from {{ source('trailhead', 'customers') }}
),

cleaned as (
    select 
        customer_id::integer as customer_id,
        TRIM(first_name) AS first_name,
        TRIM(last_name) AS last_name,
        LOWER(TRIM(email)) AS email,
        state,
        COALESCE(
            TRY_TO_DATE(signup_date, 'YYYY-MM-DD'),
            TRY_TO_DATE(signup_date, 'MM/DD/YYYY')
        ) AS signup_date,
        acquisition_channel,
        is_subscribed_marketing,
        updated_at::timestamp_ntz AS updated_at,
        _loaded_at
    FROM source
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY customer_id
        ORDER BY updated_at DESC, _loaded_at DESC
    ) = 1
)

SELECT * from cleaned
