-- ============================================================
-- 02_data_type_cleanup.sql
-- Project: Maven Fuzzy Factory - E-commerce Analytics
-- Purpose:
-- Clean imported column data types before creating analytical views.
--
-- Notes:
-- - created_at columns were imported as character varying.
-- - monetary columns were imported as real.
-- - For cleaner SQL views and Power BI modeling, created_at is converted
--   to timestamp and monetary fields are converted to numeric(10,2).
-- ============================================================


-- ============================================================
-- 1. Check current column data types
-- ============================================================

SELECT 
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'orders',
      'order_items',
      'order_item_refunds',
      'products',
      'website_sessions',
      'website_pageviews'
  )
ORDER BY table_name, ordinal_position;



-- ============================================================
-- 2. Convert created_at columns to timestamp
-- ============================================================

ALTER TABLE orders
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;

ALTER TABLE order_items
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;

ALTER TABLE order_item_refunds
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;

ALTER TABLE products
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;

ALTER TABLE website_sessions
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;

ALTER TABLE website_pageviews
ALTER COLUMN created_at TYPE timestamp
USING created_at::timestamp;



-- ============================================================
-- 3. Convert monetary columns to numeric
-- ============================================================

ALTER TABLE orders
ALTER COLUMN price_usd TYPE numeric(10,2)
USING price_usd::numeric(10,2);

ALTER TABLE orders
ALTER COLUMN cogs_usd TYPE numeric(10,2)
USING cogs_usd::numeric(10,2);

ALTER TABLE order_items
ALTER COLUMN price_usd TYPE numeric(10,2)
USING price_usd::numeric(10,2);

ALTER TABLE order_items
ALTER COLUMN cogs_usd TYPE numeric(10,2)
USING cogs_usd::numeric(10,2);

ALTER TABLE order_item_refunds
ALTER COLUMN refund_amount_usd TYPE numeric(10,2)
USING refund_amount_usd::numeric(10,2);



-- ============================================================
-- 4. Check final column data types
-- ============================================================

SELECT 
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name IN (
      'orders',
      'order_items',
      'order_item_refunds',
      'products',
      'website_sessions',
      'website_pageviews'
  )
ORDER BY table_name, ordinal_position;