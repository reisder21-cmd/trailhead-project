USE ROLE SYSADMIN;
USE WAREHOUSE TR_COMPUTE;
USE SCHEMA TRAILHEAD_RAW.TRAILHEAD;

-- CSV format --
CREATE OR REPLACE FILE FORMAT csv_format
    TYPE = 'CSV'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('NULL', 'null', '')
    EMPTY_FIELD_AS_NULL = TRUE;

-- JSON format --
CREATE OR REPLACE FILE FORMAT json_format
    TYPE = 'JSON'
    STRIP_NULL_VALUES = FALSE;

-- STAGE to load raw data files --
CREATE STAGE IF NOT EXISTS TRAILHEAD_RAW.TRAILHEAD.landing_stage;

--------------------------------------------------
-- Tables in RAW to load files from stage into --
--------------------------------------------------
CREATE TABLE IF NOT EXISTS customers (
    customer_id VARCHAR,
    first_name VARCHAR,
    last_name VARCHAR,
    email VARCHAR,
    state VARCHAR,
    signup_date VARCHAR,
    acquisition_channel VARCHAR,
    is_subscribed_marketing VARCHAR,
    updated_at VARCHAR,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id VARCHAR,
    order_id VARCHAR,
    product_id VARCHAR,
    quantity VARCHAR,
    unit_price_cents VARCHAR,
    discount_pct VARCHAR,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR,
    customer_id VARCHAR,
    order_ts VARCHAR,
    status VARCHAR,
    shipping_cents VARCHAR,
    promo_code VARCHAR,
    updated_at VARCHAR,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS payments (
    payment_id VARCHAR,
    order_id VARCHAR,
    payment_method VARCHAR,
    amount_cents VARCHAR,
    status VARCHAR,
    created_at VARCHAR,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS products (
    product_id VARCHAR,
    sku VARCHAR,
    product_name VARCHAR,
    category VARCHAR,
    price_cents VARCHAR,
    cost_cents VARCHAR,
    is_active VARCHAR,
    updated_at VARCHAR,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ
);

CREATE TABLE IF NOT EXISTS web_events (
    payload VARIANT,
    _source_file VARCHAR,
    _loaded_at TIMESTAMP_LTZ

);

----------------------------------------------------------
-- Copy the csv and json files into pre-created tables --
----------------------------------------------------------

COPY INTO customers
FROM (
    SELECT $1,
           $2,
           $3,
           $4,
           $5,
           $6,
           $7,
           $8,
           $9,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*customers[.]csv.*'
FILE_FORMAT = (FORMAT_NAME = csv_format);

COPY INTO order_items
FROM (
    SELECT $1,
           $2,
           $3,
           $4,
           $5,
           $6,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*order_items[.]csv.*'
FILE_FORMAT = (FORMAT_NAME = csv_format);

COPY INTO orders
FROM (
    SELECT $1,
           $2,
           $3,
           $4,
           $5,
           $6,
           $7,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*orders[.]csv.*'
FILE_FORMAT = (FORMAT_NAME = csv_format);

COPY INTO payments
FROM (
    SELECT $1,
           $2,
           $3,
           $4,
           $5,
           $6,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*payments[.]csv.*'
FILE_FORMAT = (FORMAT_NAME = csv_format);

COPY INTO products
FROM (
    SELECT $1,
           $2,
           $3,
           $4,
           $5,
           $6,
           $7,
           $8,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*products[.]csv.*'
FILE_FORMAT = (FORMAT_NAME = csv_format);

COPY INTO web_events
FROM (
    SELECT $1,
           METADATA$FILENAME,
           CURRENT_TIMESTAMP()
    FROM @landing_stage
)
PATTERN = '.*web_events[.]json.*'
FILE_FORMAT = (FORMAT_NAME = json_format);