# Retail Sales & Cancellations Analysis

**Indrajeet Chavan** · PostgreSQL · Power BI · Power Query · DAX

How much of the retailer’s credit value should the merchandising team investigate? Of ₹14.66 crore in credits, **45.37% came from two adjustment codes**. Reviewing those entries with finance first would help the team focus its product investigation on merchandise.

![Overview of sales, credits, order volume and international markets](screenshots/01_overview.png)

[Products](screenshots/02_products.png) · [Credits](screenshots/03_credits.png) · [Customers](screenshots/04_customers.png) · [Markets](screenshots/05_markets.png) · [Quality](screenshots/06_quality.png)

## Commercial results

December 2009 through 9 December 2011 · All markets · Illustrative conversion of ₹100 per British pound

| Gross sales | Credits | Net sales | Sales invoices | Credits / gross sales |
|---:|---:|---:|---:|---:|
| ₹205.23 Cr | ₹14.66 Cr | ₹190.57 Cr | 40,076 | 7.14% |

The 7.14% ratio measures the share of gross sales value credited. Fees and adjustments are included, and the data cannot reliably link every credit to its original order. An order cancellation rate would require that link.

## What to investigate
C:\Users\Indra\Desktop\Data Analyst Projects\Project 3 - Retail Sales & Cancellations Analysis\retail-sales-cancellations-analysis
| Finding | Recommended action |
|---|---|
| M and AMAZONFEE account for approximately ₹6.65 crore in credits. DOT, a postage code, ranks second by net sales. | Review adjustments with finance. Exclude known service codes before ranking products for replenishment. |
| The UK accounts for 84.93% of net sales and 86.58% of credits. | Break down the 1.65 percentage point gap by month and product mix before attributing it to customer behaviour. |
| 4,255 of 5,878 identified buyers ordered at least twice. Only 77.92% of lines contain a buyer ID. | Report the 72.39% repeat share alongside ID coverage. Compare cohorts over equal observation windows. |

[Full analysis and limitations](docs/business_insights.md) · [Monthly results](data/Monthly.csv) · [Market results](data/Markets.csv) · [Product results](data/Products.csv)

## How the numbers were checked

1. **Classify source lines.** PostgreSQL window functions match overlapping workbook rows by occurrence. Of 1,067,371 lines, the [classification summary](data/Audit.csv) excludes 22,523 overlaps, 6,029 invalid rows and two rows requiring review.
2. **Count at the correct level.** The model retains 1,019,653 sale lines and 19,164 credit lines. Distinct sale invoice IDs give the order count, so a multi-item invoice counts once.
3. **Compare equivalent periods.** Cards include the final nine days of December 2011. Complete-month growth excludes that partial month.
4. **Reconcile with Power BI.** The [PostgreSQL query](sql/05_powerbi_reconciliation.sql) matched all seven dashboard values at displayed precision, including 1,038,817 lines and a ₹0.00 balance. Inspect the [comparison output](validation/powerbi_reconciliation.csv) and [ten baseline checks](validation/sql_validation_results.csv).

## Explore the project

The screenshots and aggregate CSVs can be reviewed directly on GitHub. A full refresh requires PostgreSQL and the adapted nine-column transaction extract, which is excluded from this repository. The original workbook needs preprocessing before import.

1. Follow the [model and setup guide](docs/data_model.md) and [data dictionary](docs/data_dictionary.md) to prepare the database.
2. Run the [validation script](sql/03_validate.sql) and inspect the [analysis queries](sql/04_analysis.sql) for monthly trends, product contribution, market performance and customer scoring.
3. Open [Retail.pbip](powerbi/Retail.pbip) in Power BI Desktop with Retail.Report and Retail.SemanticModel alongside it. Configure local credentials, refresh and clear the slicers before comparing totals.

The [68-measure DAX catalogue](docs/dax_measures.md) includes the 27 core measures plus supporting calculations, quality tests and display rules.

## Data attribution

D. Chen (2012), [Online Retail II](https://doi.org/10.24432/C5CG6D), UCI Machine Learning Repository, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Adaptations include line numbering, overlap matching, classification, INR conversion and aggregation. The original UK retail geography is preserved. The fixed conversion is illustrative and does not track historical exchange rates.
