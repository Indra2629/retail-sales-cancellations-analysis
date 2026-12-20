-- Select one statement at a time.
WITH m AS (
 SELECT date_trunc('month',sold_on)::date AS month_start,sum(net) sales,
 count(DISTINCT inv) FILTER(WHERE kind='SALE') orders
 FROM retail_inr.fact WHERE sold_on<DATE '2011-12-01' GROUP BY 1
), p AS (SELECT *,lag(sales) OVER(ORDER BY month_start) prior FROM m)
SELECT *,round(100*(sales-prior)/nullif(prior,0),2) growth_pct FROM p ORDER BY month_start;

SELECT sku,sum(net) AS net_inr,round(100*sum(net)/nullif(sum(sum(net)) OVER(),0),2) AS share_pct
FROM retail_inr.fact GROUP BY sku ORDER BY net_inr DESC LIMIT 10;

SELECT market,sum(net) net_inr,sum(cancelled) credits_inr,
 round(100*sum(cancelled)/nullif(sum(gross),0),2) credit_ratio_pct
FROM retail_inr.fact GROUP BY market ORDER BY net_inr DESC;

WITH b AS (SELECT customer_id,MAX(sold_on) last_purchase,count(DISTINCT inv) frequency,sum(gross) monetary
 FROM retail_inr.fact WHERE kind='SALE' AND customer_id<>'Unknown' GROUP BY customer_id)
SELECT *,DATE '2011-12-09'-last_purchase recency_days,
 ntile(5) OVER(ORDER BY last_purchase,customer_id) r,ntile(5) OVER(ORDER BY frequency,customer_id) f,
 ntile(5) OVER(ORDER BY monetary,customer_id) m FROM b;
