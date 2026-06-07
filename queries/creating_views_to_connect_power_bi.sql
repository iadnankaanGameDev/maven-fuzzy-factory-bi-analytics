
-- ============================================================
-- 04_create_powerbi_views.sql
-- Project: Maven Fuzzy Factory - E-commerce Analytics
-- Purpose:
-- Create analytical PostgreSQL views for Power BI dashboard.
--
-- Data preparation note:
-- created_at columns are timestamp.
-- Monetary columns are numeric(10,2).
-- ============================================================


-- ============================================================
-- View 1: Monthly Growth Overview
-- Purpose:
-- Monthly executive KPIs for sessions, orders, revenue,
-- conversion rate, COGS, gross profit, and AOV.
-- ============================================================

CREATE OR REPLACE VIEW vw_monthly_growth_overview AS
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
GROUP BY 1;



-- ============================================================
-- View 2: Monthly Growth MoM
-- Purpose:
-- Monthly growth metrics with month-over-month changes.
-- Useful for trend analysis in Power BI.
-- ============================================================

CREATE OR REPLACE VIEW vw_monthly_growth_mom AS
WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', ws.created_at)::date AS month,
        COUNT(DISTINCT ws.website_session_id) AS sessions,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(SUM(o.price_usd), 2) AS revenue,
        ROUND(SUM(o.cogs_usd), 2) AS cogs,
        ROUND(SUM(o.price_usd) - SUM(o.cogs_usd), 2) AS gross_profit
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
    cogs,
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

FROM monthly_metrics;



-- ============================================================
-- View 3: Yearly Business Summary
-- Purpose:
-- High-level yearly business summary.
--
-- Note:
-- 2012 and 2015 are partial years.
-- Full-year comparison is most reliable for 2013 and 2014.
-- ============================================================

CREATE OR REPLACE VIEW vw_yearly_business_summary AS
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
GROUP BY 1;



-- ============================================================
-- View 4: Product Performance
-- Purpose:
-- Product-level sales, revenue, gross profit, margin,
-- refund count, and refund rate.
-- ============================================================

CREATE OR REPLACE VIEW vw_product_performance AS
SELECT
    p.product_id,
    p.product_name,
    p.created_at::date AS product_launch_date,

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
    ) AS gross_margin,

    COUNT(DISTINCT r.order_item_refund_id) AS refund_count,

    ROUND(
        COUNT(DISTINCT r.order_item_refund_id)::numeric
        / NULLIF(COUNT(DISTINCT oi.order_item_id), 0),
        4
    ) AS refund_rate,

    ROUND(
        SUM(COALESCE(r.refund_amount_usd, 0)),
        2
    ) AS refund_amount

FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN order_item_refunds r
    ON oi.order_item_id = r.order_item_id
GROUP BY 
    p.product_id,
    p.product_name,
    p.created_at;



-- ============================================================
-- View 5: Traffic Source and Campaign Performance
-- Purpose:
-- Marketing source and campaign-level performance.
-- Useful for channel analysis and budget allocation decisions.
-- ============================================================

CREATE OR REPLACE VIEW vw_traffic_source_campaign_performance AS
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
GROUP BY 1, 2;



-- ============================================================
-- View 6: Device Performance
-- Purpose:
-- Compare desktop and mobile performance by sessions,
-- orders, conversion rate, revenue, gross profit, and AOV.
-- ============================================================

CREATE OR REPLACE VIEW vw_device_performance AS
SELECT
    COALESCE(ws.device_type, 'unknown') AS device_type,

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
GROUP BY 1;



-- ============================================================
-- View Check
-- Purpose:
-- Confirm that the Power BI views were created.
-- ============================================================

SELECT 
    table_schema,
    table_name
FROM information_schema.views
WHERE table_schema = 'public'
  AND table_name IN (
      'vw_monthly_growth_overview',
      'vw_monthly_growth_mom',
      'vw_yearly_business_summary',
      'vw_product_performance',
      'vw_traffic_source_campaign_performance',
      'vw_device_performance'
  )
ORDER BY table_name;

