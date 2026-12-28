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
    STRIP_OUTER_ARRAY = TRUE
    STRIP_NULL_VALUES = FALSE
    IGNORE_UTF8_ERRORS = TRUE;

-- STAGE to load raw data files --
CREATE OR REPLACE STAGE TRAILHEAD_RAW.TRAILHEAD.landing_stage;

-- Tables in RAW to load files from stage into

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

-- Copy the customers.csv from stage into the customers tables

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