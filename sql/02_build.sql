-- Run the entire file once after importing raw.csv. No existing objects are replaced.
BEGIN;
DO $$
BEGIN
 IF (SELECT count(*) FROM retail_inr.raw_lines) <> 1067371 THEN
  RAISE EXCEPTION 'Expected 1067371 raw rows. Check the CSV import.';
 END IF;
END $$;
CREATE MATERIALIZED VIEW retail_inr.stg_lines AS
WITH numbered AS (
 SELECT *, ROW_NUMBER() OVER (
   PARTITION BY CASE WHEN ID < 2000000 THEN 1 ELSE 2 END,
   INV, SKU, LABEL, QTY, TS, PRICE, CUSTOMER, COUNTRY ORDER BY ID
 ) AS occurrence_no
 FROM retail_inr.raw_lines
), matched AS (
 SELECT *, MIN(ID) OVER (
   PARTITION BY INV, SKU, LABEL, QTY, TS, PRICE, CUSTOMER, COUNTRY, occurrence_no
 ) AS first_id
 FROM numbered
)
SELECT ID, INV, SKU, LABEL, QTY, TS, PRICE, CUSTOMER, COUNTRY,
 CAST(TS AS DATE) AS sold_on,
 CASE WHEN first_id <> ID THEN 'OVERLAP'
      WHEN PRICE <= 0 OR PRICE IS NULL OR INV IS NULL OR SKU IS NULL OR TS IS NULL THEN 'INVALID'
      WHEN UPPER(INV) LIKE 'C%' AND QTY < 0 THEN 'CANCEL'
      WHEN SUBSTR(INV,1,1) BETWEEN '0' AND '9' AND QTY > 0 THEN 'SALE'
      ELSE 'REVIEW' END AS kind,
 CAST(ROUND(ABS(QTY * PRICE),0) AS DECIMAL(18,2)) AS amount
FROM matched
;
CREATE MATERIALIZED VIEW retail_inr.fact AS
SELECT ID, INV, SKU, sold_on, COALESCE(CUSTOMER,'Unknown') AS customer_id,
 COALESCE(COUNTRY,'Unknown') AS market, kind, QTY,
 CASE WHEN kind='SALE' THEN amount ELSE 0 END AS gross,
 CASE WHEN kind='CANCEL' THEN amount ELSE 0 END AS cancelled,
 CASE WHEN kind='SALE' THEN amount ELSE -amount END AS net
FROM retail_inr.stg_lines WHERE kind IN ('SALE','CANCEL')
;
CREATE UNIQUE INDEX fact_id_idx ON retail_inr.fact(id);
CREATE INDEX fact_date_idx ON retail_inr.fact(sold_on);
CREATE MATERIALIZED VIEW retail_inr.dim_product AS
SELECT DISTINCT ON (sku) sku,label AS product
FROM retail_inr.stg_lines WHERE kind IN ('SALE','CANCEL')
ORDER BY sku,ts DESC,id DESC;
CREATE UNIQUE INDEX product_sku_idx ON retail_inr.dim_product(sku);
COMMIT;
SELECT kind,count(*) AS lines FROM retail_inr.stg_lines GROUP BY kind ORDER BY kind;
