
-- ============================================================
-- 03_growth_and_revenue_analysis.sql
-- Project: Maven Fuzzy Factory - E-commerce Analytics
-- Purpose:
-- Analyze business growth over time using sessions, orders,
-- revenue, conversion rate, average order value, COGS, and gross profit.
--
-- Data preparation note:
-- Before running this script, created_at columns were converted to timestamp
-- and monetary columns were converted to numeric(10,2).
-- Therefore, extra type casting is no longer needed in this script.
-- ============================================================


-- ============================================================
-- 1. Monthly growth overview
-- Purpose:
-- Create a monthly executive overview with core business KPIs.
-- This query can be used as a base for Power BI visuals.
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

    ROUND(SUM(o.price_usd), 2) AS revenue,
    ROUND(SUM(o.cogs_usd), 2) AS cogs,

    ROUND(
        SUM(o.price_usd) - SUM(o.cogs_usd),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 2. Monthly growth with month-over-month changes
-- Purpose:
-- Compare each month with the previous month.
-- Useful for identifying growth acceleration or slowdown.
-- ============================================================

WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', ws.created_at)::date AS month,
        COUNT(DISTINCT ws.website_session_id) AS sessions,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(o.price_usd), 2) AS revenue,
        ROUND(
            SUM(o.price_usd) - SUM(o.cogs_usd),
            2
        ) AS gross_profit
    FROM website_sessions ws
    LEFT JOIN orders o
        ON ws.website_session_id = o.website_session_id
    GROUP BY 1
)

SELECT
    month,
    sessions,
    orders,
    revenue,
    gross_profit,

    sessions - LAG(sessions) OVER (ORDER BY month) AS session_change,
    orders - LAG(orders) OVER (ORDER BY month) AS order_change,
    revenue - LAG(revenue) OVER (ORDER BY month) AS revenue_change,
    gross_profit - LAG(gross_profit) OVER (ORDER BY month) AS gross_profit_change,

    ROUND(
        (sessions - LAG(sessions) OVER (ORDER BY month))::numeric
        / NULLIF(LAG(sessions) OVER (ORDER BY month), 0),
        4
    ) AS session_growth_rate,

    ROUND(
        (orders - LAG(orders) OVER (ORDER BY month))::numeric
        / NULLIF(LAG(orders) OVER (ORDER BY month), 0),
        4
    ) AS order_growth_rate,

    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        4
    ) AS revenue_growth_rate,

    ROUND(
        (gross_profit - LAG(gross_profit) OVER (ORDER BY month))
        / NULLIF(LAG(gross_profit) OVER (ORDER BY month), 0),
        4
    ) AS gross_profit_growth_rate

FROM monthly_metrics
ORDER BY month;



-- ============================================================
-- 3. Monthly conversion and AOV trend
-- Purpose:
-- Analyze whether traffic quality and average order value are improving.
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

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value,

    ROUND(SUM(o.price_usd), 2) AS revenue

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 4. Yearly business summary
-- Purpose:
-- Summarize high-level performance by year.
--
-- Important interpretation note:
-- The dataset starts in March 2012 and ends in March 2015.
-- Therefore, 2012 and 2015 are partial years.
-- Full-year comparison is most reliable for 2013 and 2014.
-- ============================================================

SELECT
    DATE_TRUNC('year', ws.created_at)::date AS year,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(
        COUNT(DISTINCT o.order_id)::numeric
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,

    ROUND(SUM(o.price_usd), 2) AS revenue,
    ROUND(SUM(o.cogs_usd), 2) AS cogs,

    ROUND(
        SUM(o.price_usd) - SUM(o.cogs_usd),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value,

    CASE
        WHEN DATE_TRUNC('year', ws.created_at)::date IN ('2012-01-01', '2015-01-01')
            THEN 'partial_year'
        ELSE 'full_year'
    END AS year_completeness

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 5. Revenue and profit by product
-- Purpose:
-- Identify which products contribute most to revenue and gross profit.
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    COUNT(DISTINCT oi.order_item_id) AS items_sold,
    COUNT(DISTINCT oi.order_id) AS orders_with_product,

    ROUND(SUM(oi.price_usd), 2) AS revenue,
    ROUND(SUM(oi.cogs_usd), 2) AS cogs,

    ROUND(
        SUM(oi.price_usd) - SUM(oi.cogs_usd),
        2
    ) AS gross_profit,

    ROUND(
        (SUM(oi.price_usd) - SUM(oi.cogs_usd))
        / NULLIF(SUM(oi.price_usd), 0),
        4
    ) AS gross_margin

FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
GROUP BY 
    p.product_id,
    p.product_name
ORDER BY revenue DESC;



-- ============================================================
-- 6. Revenue by traffic source and campaign
-- Purpose:
-- Understand which marketing sources and campaigns drive revenue.
-- This query supports marketing channel dashboard visuals.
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

    ROUND(SUM(o.price_usd), 2) AS revenue,
    ROUND(SUM(o.cogs_usd), 2) AS cogs,

    ROUND(
        SUM(o.price_usd) - SUM(o.cogs_usd),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        2
    ) AS revenue_per_session,

    ROUND(
        SUM(o.price_usd)
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1, 2
ORDER BY revenue DESC NULLS LAST;



-- ============================================================
-- 7. Dataset date range check
-- Purpose:
-- Confirm which years are complete or partial.
-- This helps avoid misleading yearly comparisons.
-- ============================================================

SELECT 
    'orders' AS table_name,
    MIN(created_at)::date AS min_date,
    MAX(created_at)::date AS max_date
FROM orders

UNION ALL

SELECT 
    'order_items',
    MIN(created_at)::date,
    MAX(created_at)::date
FROM order_items

UNION ALL

SELECT 
    'order_item_refunds',
    MIN(created_at)::date,
    MAX(created_at)::date
FROM order_item_refunds

UNION ALL

SELECT 
    'products',
    MIN(created_at)::date,
    MAX(created_at)::date
FROM products

UNION ALL

SELECT 
    'website_sessions',
    MIN(created_at)::date,
    MAX(created_at)::date
FROM website_sessions

UNION ALL

SELECT 
    'website_pageviews',
    MIN(created_at)::date,
    MAX(created_at)::date
FROM website_pageviews

ORDER BY table_name;



-- ============================================================
-- 8. 2015 monthly check
-- Purpose:
-- Confirm that 2015 is only a partial year in this dataset.
-- ============================================================

SELECT
    DATE_TRUNC('month', ws.created_at)::date AS month,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,
    ROUND(SUM(o.price_usd), 2) AS revenue
FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
WHERE ws.created_at >= '2015-01-01'
  AND ws.created_at < '2016-01-01'
GROUP BY 1
ORDER BY 1;
