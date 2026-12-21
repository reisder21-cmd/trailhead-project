# Trailhead Outfitters raw data

A made-up online outdoor-gear shop. These are its raw exports, for you to load
into Snowflake and model with dbt. There is no code here on purpose.

- `data/batch_01/` is the first export (Jan 2025 to Nov 2026).
- `data/batch_02/` arrives two weeks later (Dec 1 to 15, 2026). It has new rows
  AND changed versions of old rows. Don't load it until you're told to.

## Files and columns

| File | One row per | Columns |
|---|---|---|
| customers.csv | customer per export | customer_id, first_name, last_name, email, state, signup_date, acquisition_channel, is_subscribed_marketing, updated_at |
| products.csv | product per export | product_id, sku, product_name, category, price_cents, cost_cents, is_active, updated_at |
| orders.csv | order per export | order_id, customer_id, order_ts, status, shipping_cents, promo_code, updated_at |
| order_items.csv | product in an order | order_item_id, order_id, product_id, quantity, unit_price_cents, discount_pct |
| payments.csv | payment attempt | payment_id, order_id, payment_method, amount_cents, status, created_at |
| web_events.json | website event | one JSON object per line: event_id, event_type, event_ts, anonymous_id, customer_id, context {...}, properties {...} |

CSV files have a header row. Money is in cents.

## Row counts (to check your load)

| Table | batch_01 | batch_02 |
|---|---:|---:|
| customers | 2,015 | 270 |
| products | 42 | 11 |
| orders | 5,713 | 1,134 |
| order_items | 11,425 | 1,832 |
| payments | 6,861 | 1,080 |
| web_events | 35,137 | 3,988 |

## Warning: the data is messy on purpose

Like real exports, it has duplicates, inconsistent formats and a few records
that don't line up. Finding them is part of the work.
