# Retail sales and credit exposure

**December 2009 to 9 December 2011** · All markets · INR at an illustrative ₹100 per British pound

The retailer recorded **₹190.57 crore in net sales** across 40,076 sales invoices. The first question for a credit review is how much of the ₹14.66 crore credited relates to products. Two adjustment codes alone account for 45.37% of credit value.

| Full-period measure | Result |
|---|---:|
| Gross sales | ₹2,05,22,67,984 |
| Less credits | ₹14,65,67,723 |
| Net sales | ₹1,90,57,00,261 |
| Credit value / gross sales | 7.14% |
| Credit invoices | 8,291 |

## 1. Review adjustments before escalating product issues

The Credits page groups M and AMAZONFEE as adjustments. Together they represent about ₹6.65 crore. The broader product filter also flags DOT, POST and BANK CHARGES. Using that filter to reproduce the adjustment card would change the definition.

**Action.** Ask finance to review M and AMAZONFEE by month. For merchandise, rank products by credit amount alongside the credit ratio and invoice count. A large ratio on one invoice warrants a different investigation from repeated credits across many invoices.

## 2. Separate postage from the product ranking

SKU 22423 (Regency Cakestand 3 Tier) contributed ₹3.15 crore in net sales. The second-ranked code, DOT, contributed ₹3.10 crore for postage. The top ten codes account for 8.99% of net sales including services.

**Action.** Exclude known service codes before using the rankings for replenishment. Review the remaining descriptions manually because the five-code list may omit other services.

## 3. Investigate UK credit exposure

The UK generated 84.93% of net sales and 86.58% of credits, a gap of **+1.65 percentage points**. The Netherlands generated 2.88% of net sales and 0.39% of credits.

**Action.** Compare markets again after excluding adjustments and matching the product mix. A gap alone cannot explain why customers received credits.

## 4. Plan for the November peak

Net sales rose from ₹10.71 crore in October 2011 to ₹14.62 crore in November, up 36.52% using unrounded totals. December covers nine days. Comparing it directly with November would exaggerate a decline.

**Action.** Review November order volumes alongside unit demand before setting fulfilment targets. Use like-for-like dates for December comparisons.

## 5. Qualify the repeat purchase finding

Of 5,878 identified buyers, 4,255 placed at least two orders in the full period (72.39%). Identified buyers account for 84.94% of gross sales and 77.92% of transaction lines. These percentages have different denominators.

**Action.** Track buyer ID coverage by market. Use acquisition cohorts with equal follow-up windows to assess retention. The observed repeat share only describes buyers with known IDs.

## Evidence

[Monthly totals](../data/Monthly.csv) · [Market totals](../data/Markets.csv) · [Product totals](../data/Products.csv) · [SQL comparison](../validation/powerbi_reconciliation.csv) · [Measure definitions](dax_measures.md)

Credits include adjustments and fees. The data does not reliably link every credit to an original order or record its cause. The 7.14% value ratio cannot establish an order cancellation rate.
