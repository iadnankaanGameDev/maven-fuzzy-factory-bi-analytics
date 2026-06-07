-- ============================================================
-- 03_growth_and_revenue_analysis.sql
-- Project: Maven Fuzzy Factory - E-commerce Analytics
-- Purpose:
-- Analyze business growth over time using sessions, orders,
-- revenue, conversion rate, average order value, COGS, and gross profit.
-- ============================================================


-- ============================================================
-- 1. Monthly growth overview
-- ============================================================

SELECT
    DATE_TRUNC('month', ws.created_at::timestamp)::date AS month,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(
        COUNT(DISTINCT o.order_id)::numeric 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,

    ROUND(SUM(o.price_usd::numeric), 2) AS revenue,
    ROUND(SUM(o.cogs_usd::numeric), 2) AS cogs,

    ROUND(
        SUM(o.price_usd::numeric) - SUM(o.cogs_usd::numeric),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd::numeric) 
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
-- ============================================================

WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', ws.created_at::timestamp)::date AS month,
        COUNT(DISTINCT ws.website_session_id) AS sessions,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(o.price_usd::numeric), 2) AS revenue,
        ROUND(
            SUM(o.price_usd::numeric) - SUM(o.cogs_usd::numeric),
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
        (revenue - LAG(revenue) OVER (ORDER BY month))::numeric
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),
        4
    ) AS revenue_growth_rate

FROM monthly_metrics
ORDER BY month;



-- ============================================================
-- 3. Monthly conversion and AOV trend
-- ============================================================

SELECT
    DATE_TRUNC('month', ws.created_at::timestamp)::date AS month,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(
        COUNT(DISTINCT o.order_id)::numeric 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,

    ROUND(
        SUM(o.price_usd::numeric) 
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value,

    ROUND(SUM(o.price_usd::numeric), 2) AS revenue

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 4. Yearly business summary
-- ============================================================

SELECT
    DATE_TRUNC('year', ws.created_at::timestamp)::date AS year,
    COUNT(DISTINCT ws.website_session_id) AS sessions,
    COUNT(DISTINCT o.order_id) AS orders,

    ROUND(
        COUNT(DISTINCT o.order_id)::numeric 
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        4
    ) AS conversion_rate,

    ROUND(SUM(o.price_usd::numeric), 2) AS revenue,
    ROUND(SUM(o.cogs_usd::numeric), 2) AS cogs,

    ROUND(
        SUM(o.price_usd::numeric) - SUM(o.cogs_usd::numeric),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd::numeric) 
        / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_order_value

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1
ORDER BY 1;



-- ============================================================
-- 5. Revenue and profit by product
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    COUNT(DISTINCT oi.order_item_id) AS items_sold,
    COUNT(DISTINCT oi.order_id) AS orders_with_product,

    ROUND(SUM(oi.price_usd::numeric), 2) AS revenue,
    ROUND(SUM(oi.cogs_usd::numeric), 2) AS cogs,

    ROUND(
        SUM(oi.price_usd::numeric) - SUM(oi.cogs_usd::numeric),
        2
    ) AS gross_profit,

    ROUND(
        (
            SUM(oi.price_usd::numeric) - SUM(oi.cogs_usd::numeric)
        )
        / NULLIF(SUM(oi.price_usd::numeric), 0),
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

    ROUND(SUM(o.price_usd::numeric), 2) AS revenue,
    ROUND(SUM(o.cogs_usd::numeric), 2) AS cogs,

    ROUND(
        SUM(o.price_usd::numeric) - SUM(o.cogs_usd::numeric),
        2
    ) AS gross_profit,

    ROUND(
        SUM(o.price_usd::numeric)
        / NULLIF(COUNT(DISTINCT ws.website_session_id), 0),
        2
    ) AS revenue_per_session

FROM website_sessions ws
LEFT JOIN orders o
    ON ws.website_session_id = o.website_session_id
GROUP BY 1, 2
ORDER BY revenue DESC NULLS LAST;