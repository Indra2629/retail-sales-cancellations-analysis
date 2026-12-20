-- Run in a fresh retail_analytics database.
CREATE SCHEMA IF NOT EXISTS retail_inr;
CREATE TABLE IF NOT EXISTS retail_inr.raw_lines (
 id bigint PRIMARY KEY, inv text, sku text COLLATE "C", label text,
 qty integer, ts timestamp without time zone, price numeric(18,6),
 customer text, country text
);
SELECT current_database() AS database_name, count(*) AS already_loaded
FROM retail_inr.raw_lines;
