
-- ============================================================
-- 02_data_quality_checks.sql
-- Project: Maven Fuzzy Factory - E-commerce Analytics
-- Purpose:
-- Perform basic data quality checks after importing CSV files
-- into PostgreSQL and creating primary/foreign key constraints.
--
-- Notes:
-- - Raw CSV files were imported into PostgreSQL using DBeaver.
-- - Primary key and foreign key constraints were added separately.
-- - These checks help validate row counts, date ranges, and table relationships.
-- - Avoid Turkish characters in SQL comments if DBeaver gives encoding errors.
-- ============================================================


-- ============================================================
-- 1. Row counts by table
-- Purpose:
-- Check how many rows exist in each imported table.
-- This gives a quick overview of dataset size.
-- ============================================================

SELECT 'orders' AS table_name, COUNT(*) AS row_count FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'order_item_refunds', COUNT(*) FROM order_item_refunds
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'website_sessions', COUNT(*) FROM website_sessions
UNION ALL
SELECT 'website_pageviews', COUNT(*) FROM website_pageviews
ORDER BY table_name;



-- ============================================================
-- 2. Date ranges by table
-- Purpose:
-- Understand the time coverage of each table.
-- This helps define the analysis period for the project.
-- ============================================================

SELECT 
    'orders' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM orders

UNION ALL

SELECT 
    'order_items' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM order_items

UNION ALL

SELECT 
    'order_item_refunds' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM order_item_refunds

UNION ALL

SELECT 
    'products' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM products

UNION ALL

SELECT 
    'website_sessions' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM website_sessions

UNION ALL

SELECT 
    'website_pageviews' AS table_name,
    MIN(created_at) AS min_date,
    MAX(created_at) AS max_date
FROM website_pageviews

ORDER BY table_name;



-- ============================================================
-- 3. Constraint overview
-- Purpose:
-- Verify all primary key and foreign key constraints.
-- This confirms that the relational model was created correctly.
-- ============================================================

SELECT 
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    kcu.column_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
   AND tc.table_schema = kcu.table_schema
WHERE tc.table_schema = 'public'
  AND tc.table_name IN (
      'orders',
      'order_items',
      'order_item_refunds',
      'products',
      'website_sessions',
      'website_pageviews'
  )
ORDER BY 
    tc.table_name,
    tc.constraint_type,
    tc.constraint_name;



-- ============================================================
-- 4. Duplicate primary key checks
-- Purpose:
-- Make sure each primary key column contains unique values.
-- Expected result:
-- Each query should return zero rows.
-- ============================================================

SELECT order_id, COUNT(*) AS duplicate_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_item_id, COUNT(*) AS duplicate_count
FROM order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;

SELECT order_item_refund_id, COUNT(*) AS duplicate_count
FROM order_item_refunds
GROUP BY order_item_refund_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*) AS duplicate_count
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT website_session_id, COUNT(*) AS duplicate_count
FROM website_sessions
GROUP BY website_session_id
HAVING COUNT(*) > 1;

SELECT website_pageview_id, COUNT(*) AS duplicate_count
FROM website_pageviews
GROUP BY website_pageview_id
HAVING COUNT(*) > 1;



-- ============================================================
-- 5. Null primary key checks
-- Purpose:
-- Make sure primary key columns do not contain null values.
-- Expected result:
-- Each query should return 0.
-- ============================================================

SELECT 'orders.order_id' AS checked_column, COUNT(*) AS null_count
FROM orders
WHERE order_id IS NULL

UNION ALL

SELECT 'order_items.order_item_id', COUNT(*)
FROM order_items
WHERE order_item_id IS NULL

UNION ALL

SELECT 'order_item_refunds.order_item_refund_id', COUNT(*)
FROM order_item_refunds
WHERE order_item_refund_id IS NULL

UNION ALL

SELECT 'products.product_id', COUNT(*)
FROM products
WHERE product_id IS NULL

UNION ALL

SELECT 'website_sessions.website_session_id', COUNT(*)
FROM website_sessions
WHERE website_session_id IS NULL

UNION ALL

SELECT 'website_pageviews.website_pageview_id', COUNT(*)
FROM website_pageviews
WHERE website_pageview_id IS NULL;



-- ============================================================
-- 6. Foreign key relationship checks
-- Purpose:
-- Check whether child table records have matching parent records.
-- Expected result:
-- Each query should return 0 unmatched records.
-- ============================================================

-- orders.website_session_id -> website_sessions.website_session_id
SELECT COUNT(*) AS unmatched_orders_sessions
FROM orders o
LEFT JOIN website_sessions ws
    ON o.website_session_id = ws.website_session_id
WHERE ws.website_session_id IS NULL;


-- website_pageviews.website_session_id -> website_sessions.website_session_id
SELECT COUNT(*) AS unmatched_pageviews_sessions
FROM website_pageviews wp
LEFT JOIN website_sessions ws
    ON wp.website_session_id = ws.website_session_id
WHERE ws.website_session_id IS NULL;


-- orders.primary_product_id -> products.product_id
SELECT COUNT(*) AS unmatched_primary_products
FROM orders o
LEFT JOIN products p
    ON o.primary_product_id = p.product_id
WHERE o.primary_product_id IS NOT NULL
  AND p.product_id IS NULL;


-- order_items.order_id -> orders.order_id
SELECT COUNT(*) AS unmatched_order_items_orders
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;


-- order_items.product_id -> products.product_id
SELECT COUNT(*) AS unmatched_order_items_products
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;


-- order_item_refunds.order_item_id -> order_items.order_item_id
SELECT COUNT(*) AS unmatched_refunds_order_items
FROM order_item_refunds r
LEFT JOIN order_items oi
    ON r.order_item_id = oi.order_item_id
WHERE oi.order_item_id IS NULL;


-- order_item_refunds.order_id -> orders.order_id
SELECT COUNT(*) AS unmatched_refunds_orders
FROM order_item_refunds r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_id IS NULL;



-- ============================================================
-- 7. Basic business overview
-- Purpose:
-- Create a quick first business summary before deeper analysis.
-- This is useful before moving into revenue, funnel, and product analysis.
-- ============================================================

SELECT
    COUNT(DISTINCT ws.website_session_id) AS total_sessions,
    COUNT(DISTINCT wp.website_pageview_id) AS total_pageviews,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT oi.order_item_id) AS total_order_items,
    COUNT(DISTINCT r.order_item_refund_id) AS total_refunds,
    COUNT(DISTINCT p.product_id) AS total_products,
    ROUND(SUM(o.price_usd)::numeric, 2) AS total_revenue,
    ROUND(SUM(o.cogs_usd)::numeric, 2) AS total_cogs,
    ROUND((SUM(o.price_usd) - SUM(o.cogs_usd))::numeric, 2) AS gross_profit
FROM website_sessions ws
LEFT JOIN website_pageviews wp
    ON ws.website_session_id = wp.website_session_id
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
LEFT JOIN order_item_refunds r
    ON oi.order_item_id = r.order_item_id
LEFT JOIN products p
    ON oi.product_id = p.product_id;



-- ============================================================
-- 8. Monthly session, order, revenue, and conversion overview
-- Purpose:
-- Start building the foundation for the Executive Overview dashboard.
-- Key metrics:
-- - sessions
-- - orders
-- - conversion rate
-- - revenue
-- - average order value
-- ============================================================

SELECT
    DATE_TRUNC('month', ws.created_at)::date AS month,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(
        COUNT(DISTINCT o.order_id)::numeric 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,
    ROUND(SUM(o.price_usd)::numeric, 2) AS revenue,
    ROUND(
        SUM(o.price_usd)::numeric 
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 9. Traffic source overview
-- Purpose:
-- Check which traffic sources generate sessions, orders, and revenue.
-- This will later support marketing channel analysis.
-- ============================================================

SELECT
    COALESCE(ws.utm_source, 'direct_or_unknown') AS utm_source,
    COALESCE(ws.utm_campaign, 'none_or_unknown') AS utm_campaign,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(
        COUNT(DISTINCT o.order_id)::numeric 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,
    ROUND(SUM(o.price_usd)::numeric, 2) AS revenue
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1, 2
ORDER BY revenue DESC NULLS LAST;



-- ============================================================
-- 10. Product performance overview
-- Purpose:
-- Check product-level sales, revenue, and refund counts.
-- This will later support product and refund analysis.
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    COUNT(DISTINCT oi.order_item_id) AS items_sold,
    COUNT(DISTINCT oi.order_id) AS orders_with_product,
    ROUND(SUM(oi.price_usd)::numeric, 2) AS product_revenue,
    ROUND(SUM(oi.cogs_usd)::numeric, 2) AS product_cogs,
    ROUND((SUM(oi.price_usd) - SUM(oi.cogs_usd))::numeric, 2) AS product_gross_profit,
    COUNT(DISTINCT r.order_item_refund_id) AS refund_count,
    ROUND(
        COUNT(DISTINCT r.order_item_refund_id)::numeric 
        / NULLIF(COUNT(DISTINCT oi.order_item_id), 0),
        4
    ) AS refund_rate
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN order_item_refunds r
    ON oi.order_item_id = r.order_item_id
GROUP BY 
    p.product_id,
    p.product_name
ORDER BY product_revenue DESC;