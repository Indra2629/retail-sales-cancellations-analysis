-- Power BI and PostgreSQL KPI Reconciliation
-- Project: Retail Sales & Cancellations Analysis
-- Currency: INR

SELECT
    COUNT(*) AS total_lines,

    COUNT(DISTINCT inv)
        FILTER (WHERE kind = 'SALE') AS total_orders,

    ROUND(SUM(gross) / 10000000, 2)
        AS gross_sales_cr,

    ROUND(SUM(cancelled) / 10000000, 2)
        AS credit_value_cr,

    ROUND(SUM(net) / 10000000, 2)
        AS net_sales_cr,

    ROUND(
        100.0 * SUM(cancelled)
        / NULLIF(SUM(gross), 0), 2
    ) AS credit_ratio_pct,

    ROUND(
        SUM(gross) - SUM(cancelled) - SUM(net), 2
    ) AS balance_check

FROM retail_inr.fact;