# PostgreSQL and Power BI model

[Data dictionary](data_dictionary.md) · [DAX catalogue](dax_measures.md) · [Findings](business_insights.md)

## From source lines to the report

PostgreSQL materializes three views in the retail_inr schema. Power BI imports fact and dim_product. Power Query generates the calendar locally. The public aggregate CSVs support review without a database.

| Dimension key | Fact key | Filter direction |
|---|---|---|
| Calendar[Date] | Fact[sold_on] | One day to many lines |
| DimProduct[SKU] | Fact[SKU] | One code to many lines |

Both filters flow from dimension to fact. Buyer and market remain on the transaction rows. An invoice containing three items contributes three lines but only one distinct order to the report total.

## Classification and reconciliation

The [build script](../sql/02_build.sql) numbers identical occurrences within each sheet using invoice, SKU, label, quantity, timestamp, price, buyer and country. It then matches each occurrence across sheets and keeps the earliest ID. Two identical lines on one sheet and one matching line on the other leave two retained occurrences.

| Classification in evaluation order | Lines | Rule |
|---|---:|---|
| OVERLAP | 22,523 | Later copy of a matched occurrence |
| INVALID | 6,029 | Missing or nonpositive price, or missing invoice, SKU or timestamp |
| CANCEL | 19,164 | Invoice begins with C ignoring case and quantity is negative |
| SALE | 1,019,653 | Invoice starts with a digit and quantity is positive |
| REVIEW | 2 | Remaining combinations |

**1,067,371 source lines − 28,554 exclusions = 1,038,817 reporting lines.** Only SALE and CANCEL enter the fact view. The product view covers both, so its 4,931 codes can exceed the 4,916 codes sold.

The adapted extract uses an illustrative ₹100 per British pound. SQL rounds the absolute quantity × INR unit price to a whole rupee at line level. Sales add to net value and credits subtract from it. Applying the conversion again would overstate revenue by a factor of 100.

Power Query applies the same key rule in both imports. Clean uppercase SKUs remain unchanged. Other SKUs receive a hexadecimal suffix derived from the original text to distinguish case and whitespace variants.

## Reproduction

1. A full build requires the adapted nine-column extract described in the [dictionary](data_dictionary.md). The original UCI workbook and the published summary CSVs cannot be imported directly into this schema. The transaction extract is excluded from the public repository.
2. In a fresh retail_analytics database, run [01_setup.sql](../sql/01_setup.sql). Import the adapted CSV once with UTF-8, header enabled and the nine fields in order. Verify 1,067,371 distinct IDs.
3. Run [02_build.sql](../sql/02_build.sql) once. On an existing installation with changed source rows, refresh the materialized views in order of stg_lines, fact and dim_product. The fixed checks apply to the original snapshot.
4. Run [03_validate.sql](../sql/03_validate.sql). Check all ten differences against zero. Use [04_analysis.sql](../sql/04_analysis.sql) for monthly growth, product contribution, market comparisons and customer scoring.
5. Open [Retail.pbip](../powerbi/Retail.pbip) with both sibling folders intact. The local connection uses localhost port 5432. Adjust both query sources if needed and supply credentials locally. Refresh the model and clear slicers.
6. Run [05_powerbi_reconciliation.sql](../sql/05_powerbi_reconciliation.sql). Compare [the output](../validation/powerbi_reconciliation.csv) with Overview and Quality. Use [exact checks](../validation/sql_validation_results.csv) before comparing rounded cards.

The displayed comparison covers seven metrics, including 40,076 orders, ₹190.57 crore net sales and a ₹0.00 balance. A zero balance tests arithmetic. It does not establish complete customer identification or the reason for any credit.
