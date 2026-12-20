# Data dictionary

D. Chen (2012), [Online Retail II](https://doi.org/10.24432/C5CG6D), UCI Machine Learning Repository, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adapted through source-line numbering, currency conversion, overlap handling, classification and aggregation. Dates and markets describe the original UK retailer.

## PostgreSQL source

The retail_inr.raw_lines table holds 1,067,371 rows in the adapted extract. Each row represents one invoice line. The import expects the following fields in order.

| Column | PostgreSQL type | Meaning |
|---|---|---|
| id | bigint | Unique source line ID. Values below 2000000 identify the first sheet. |
| inv | text | Invoice identifier, including any prefix |
| sku | text | Case-sensitive stock or service code |
| label | text | Description recorded on the line |
| qty | integer | Signed quantity |
| ts | timestamp without time zone | Invoice date and time |
| price | numeric(18,6) | Unit price already converted to INR |
| customer | text | Buyer identifier when supplied |
| country | text | Reported market |

The staging view adds sold_on (date), kind (text) and amount (decimal). See the [classification rules](data_model.md).

## Fact · one retained invoice line

| Power BI field | Model type | Definition |
|---|---|---|
| ID | Whole number | Unique line key |
| INV | Text | Repeats across lines on the same invoice |
| SKU | Text | Product relationship key after Power Query processing |
| sold_on | Date | Calendar relationship key |
| customer_id | Text | Buyer ID or Unknown |
| market | Text | Country or Unknown |
| kind | Text | SALE or CANCEL |
| QTY | Whole number | Positive sale units or negative credited units |
| gross | Fixed decimal | Sale amount in INR, zero for credits |
| cancelled | Fixed decimal | Positive credit amount in INR, zero for sales |
| net | Fixed decimal | Gross less credited amount in INR |

## DimProduct · one row per retained code

| Field | Type | Definition |
|---|---|---|
| SKU | Text | Unique product or service key |
| product | Text | Label on the latest retained line, with higher ID breaking timestamp ties |
| Product Type | Text | Known service / adjustment for DOT, POST, M, AMAZONFEE and BANK CHARGES. Other codes otherwise. |

## Calendar · one row per day

| Field | Type | Definition |
|---|---|---|
| Date | Date | Unique day from 1 January 2009 through 31 December 2011 |
| YearMonth | Text | Year and month in yyyy-MM format |
| Year | Whole number | Calendar year |
| Month Label | Text | Short month and year displayed on charts |
| Month Sort | Whole number | Year multiplied by 100 plus month |
| Month Status | Text | Outside before December 2009, Partial in December 2011, Complete otherwise |

## Published CSVs

| File | Row definition |
|---|---|
| Audit.csv | One classification and its line count |
| Monthly.csv | One transaction month, including partial December 2011 |
| Markets.csv | One market |
| Products.csv | One stock or service code |
| Totals.csv | Full-period totals |

Amounts are in rupees. Divide by 1,00,00,000 for crore display. Orders and credits count distinct invoices within each group. A single invoice may appear under multiple SKUs.
