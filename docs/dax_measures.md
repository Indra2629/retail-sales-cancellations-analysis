# DAX measure catalogue

The Fact table contains 68 measures, including display conversions, ranking helpers and formatting rules. The first 27 are the core analytical measures. Each code block is an individual model definition.

For the [business findings](business_insights.md), clear all slicers. Average Order Value uses gross sales. Net per Order includes credits. Adjustment Share uses M and AMAZONFEE only. One crore equals 10,000,000 rupees.

## Sales, units and buyers

### 1. Gross Sales

```dax
Gross Sales = SUM(Fact[gross])
```

### 2. Cancellation Value

```dax
Cancellation Value = SUM(Fact[cancelled])
```

### 3. Net Sales

```dax
Net Sales = SUM(Fact[net])
```

### 4. Orders

```dax
Orders = CALCULATE(DISTINCTCOUNT(Fact[INV]), Fact[kind]="SALE")
```

### 5. Credit Invoices

```dax
Credit Invoices = CALCULATE(DISTINCTCOUNT(Fact[INV]), Fact[kind]="CANCEL")
```

### 6. Credit Value Ratio

```dax
Credit Value Ratio = DIVIDE([Cancellation Value],[Gross Sales])
```

### 7. Average Order Value

```dax
Average Order Value = DIVIDE([Gross Sales],[Orders])
```

### 8. Units Sold

```dax
Units Sold = CALCULATE(SUM(Fact[QTY]),Fact[kind]="SALE")
```

### 9. Units Cancelled

```dax
Units Cancelled = -CALCULATE(SUM(Fact[QTY]),Fact[kind]="CANCEL")
```

### 10. Units per Order

```dax
Units per Order = DIVIDE([Units Sold],[Orders])
```

### 11. Unit Credit Ratio

```dax
Unit Credit Ratio = DIVIDE([Units Cancelled],[Units Sold])
```

### 12. Buyers

```dax
Buyers = CALCULATE(DISTINCTCOUNT(Fact[customer_id]),Fact[kind]="SALE",KEEPFILTERS(Fact[customer_id]<>"Unknown"))
```

### 13. Repeat Buyers

```dax
Repeat Buyers = IF([Buyers]>0,COALESCE(COUNTROWS(FILTER(VALUES(Fact[customer_id]),Fact[customer_id]<>"Unknown" && [Orders]>1)),0))
```

### 14. Repeat Share

```dax
Repeat Share = DIVIDE([Repeat Buyers],[Buyers])
```

### 15. Markets

```dax
Markets = DISTINCTCOUNT(Fact[market])
```

### 16. Products Sold

```dax
Products Sold = CALCULATE(DISTINCTCOUNT(Fact[SKU]),Fact[kind]="SALE")
```

## Time comparisons

### 17. Previous Month

```dax
Previous Month = VAR d = MAX('Calendar'[Date]) VAR a = EOMONTH(d,-2)+1 VAR b = EOMONTH(d,-1) RETURN IF(HASONEVALUE('Calendar'[YearMonth]) && NOT ISBLANK([Net Sales]),CALCULATE([Net Sales],REMOVEFILTERS('Calendar'),'Calendar'[Date]>=a,'Calendar'[Date]<=b))
```

### 18. MoM Growth

```dax
MoM Growth = IF(HASONEVALUE('Calendar'[YearMonth]) && SELECTEDVALUE('Calendar'[Month Status])="Complete" && NOT ISBLANK([Net Sales]),DIVIDE([Net Sales]-[Previous Month],[Previous Month]))
```

### 19. Prior Year

```dax
Prior Year = VAR d = MAX('Calendar'[Date]) VAR a = EOMONTH(d,-13)+1 VAR b = EOMONTH(d,-12) RETURN IF(HASONEVALUE('Calendar'[YearMonth]) && NOT ISBLANK([Net Sales]),CALCULATE([Net Sales],REMOVEFILTERS('Calendar'),'Calendar'[Date]>=a,'Calendar'[Date]<=b))
```

### 20. YoY Growth

```dax
YoY Growth = IF(HASONEVALUE('Calendar'[YearMonth]) && SELECTEDVALUE('Calendar'[Month Status])="Complete" && NOT ISBLANK([Net Sales]),DIVIDE([Net Sales]-[Prior Year],[Prior Year]))
```

### 21. Net YTD

```dax
Net YTD = VAR d = MAX(Fact[sold_on]) RETURN IF(NOT ISBLANK(d),CALCULATE([Net Sales],REMOVEFILTERS('Calendar'),DATESBETWEEN('Calendar'[Date],DATE(YEAR(d),1,1),d)))
```

### 22. Rolling 90 Days

```dax
Rolling 90 Days = VAR d = MAX(Fact[sold_on]) RETURN IF(NOT ISBLANK(d),CALCULATE([Net Sales],REMOVEFILTERS('Calendar'),DATESINPERIOD('Calendar'[Date],d,-90,DAY)))
```

## Market metrics and controls

### 23. Credit Share

```dax
Credit Share = DIVIDE([Cancellation Value],CALCULATE([Cancellation Value],ALLSELECTED(Fact[market])))
```

### 24. Market Share

```dax
Market Share = DIVIDE([Net Sales],CALCULATE([Net Sales],ALLSELECTED(Fact[market])))
```

### 25. Market Rank

```dax
Market Rank = IF(ISINSCOPE(Fact[market]),RANKX(ALLSELECTED(Fact[market]),[Net Sales],,DESC,Dense))
```

### 26. Line Count

```dax
Line Count = COUNTROWS(Fact)
```

### 27. Balance Check

```dax
Balance Check = ROUND([Gross Sales]-[Cancellation Value]-[Net Sales],2)
```

## Credit mix, customer value and concentration

### 28. Adjustment Credits

```dax
Adjustment Credits = CALCULATE([Cancellation Value],KEEPFILTERS(Fact[SKU] IN {"M","AMAZONFEE"}))
```

### 29. Adjustment Share

```dax
Adjustment Share = DIVIDE([Adjustment Credits],[Cancellation Value])
```

### 30. Other Credits

```dax
Other Credits = [Cancellation Value]-[Adjustment Credits]
```

### 31. Credit Gap pp

```dax
Credit Gap pp = 100*([Credit Share]-[Market Share])
```

### 32. Net per Order

```dax
Net per Order = DIVIDE([Net Sales],[Orders])
```

### 33. Identified Sales

```dax
Identified Sales = CALCULATE([Gross Sales],KEEPFILTERS(Fact[customer_id]<>"Unknown"))
```

### 34. Buyer Coverage

```dax
Buyer Coverage = DIVIDE([Identified Sales],[Gross Sales])
```

### 35. Sales per Buyer

```dax
Sales per Buyer = DIVIDE([Identified Sales],[Buyers])
```

### 36. Single Order Buyers

```dax
Single Order Buyers = [Buyers]-[Repeat Buyers]
```

### 37. Net Units

```dax
Net Units = [Units Sold]-[Units Cancelled]
```

### 38. Credit per Invoice

```dax
Credit per Invoice = DIVIDE([Cancellation Value],[Credit Invoices])
```

### 39. Top 10 SKU Share

```dax
Top 10 SKU Share = VAR pool = ALLSELECTED(DimProduct) VAR leaders = TOPN(10,pool,[Net Sales],DESC,DimProduct[SKU],ASC) RETURN DIVIDE(CALCULATE([Net Sales],leaders),CALCULATE([Net Sales],pool))
```

## Data quality tests

### 40. Duplicate IDs

```dax
Duplicate IDs = IF([Line Count]>0,[Line Count]-DISTINCTCOUNT(Fact[ID]))
```

### 41. Missing Products

```dax
Missing Products = IF([Line Count]>0,COALESCE(COUNTROWS(FILTER(Fact,ISBLANK(RELATED(DimProduct[SKU])))),0))
```

### 42. Unbalanced Lines

```dax
Unbalanced Lines = IF([Line Count]>0,COALESCE(COUNTROWS(FILTER(Fact,ROUND(Fact[gross]-Fact[cancelled]-Fact[net],2)<>0)),0))
```

### 43. Unknown Buyer Lines

```dax
Unknown Buyer Lines = IF([Line Count]>0,COALESCE(CALCULATE([Line Count],KEEPFILTERS(Fact[customer_id]="Unknown")),0))
```

### 44. Unknown Buyer Share

```dax
Unknown Buyer Share = DIVIDE([Unknown Buyer Lines],[Line Count])
```

### 45. Baseline Exceptions

```dax
Baseline Exceptions = VAR failures = CALCULATE(INT([Line Count]<>1038817)+INT([Gross Sales]<>2052267984.00)+INT([Cancellation Value]<>146567723.00)+INT([Net Sales]<>1905700261.00)+INT([Orders]<>40076)+INT([Credit Invoices]<>8291),REMOVEFILTERS()) RETURN failures
```

## Crore display and contribution measures

### 46. Gross Sales Cr

```dax
Gross Sales Cr = DIVIDE([Gross Sales],10000000)
```

### 47. Net Sales Cr

```dax
Net Sales Cr = DIVIDE([Net Sales],10000000)
```

### 48. Cancellation Value Cr

```dax
Cancellation Value Cr = DIVIDE([Cancellation Value],10000000)
```

### 49. Previous Month Cr

```dax
Previous Month Cr = DIVIDE([Previous Month],10000000)
```

### 50. Adjustment Credits Cr

```dax
Adjustment Credits Cr = DIVIDE([Adjustment Credits],10000000)
```

### 51. Other Credits Cr

```dax
Other Credits Cr = DIVIDE([Other Credits],10000000)
```

### 52. International Net Sales Cr

```dax
International Net Sales Cr = CALCULATE([Net Sales Cr],KEEPFILTERS(Fact[market]<>"United Kingdom"))
```

### 53. Product Contribution %

```dax
Product Contribution % = DIVIDE([Net Sales],CALCULATE([Net Sales],ALLSELECTED(DimProduct)))
```

### 54. Orders per Buyer

```dax
Orders per Buyer = DIVIDE(CALCULATE([Orders],KEEPFILTERS(Fact[customer_id]<>"Unknown")),[Buyers])
```

### 55. UK Revenue Share

```dax
UK Revenue Share = DIVIDE(CALCULATE([Net Sales],REMOVEFILTERS(Fact[market]),Fact[market]="United Kingdom"),CALCULATE([Net Sales],REMOVEFILTERS(Fact[market])))
```

### 56. International Revenue Share

```dax
International Revenue Share = IF(NOT ISBLANK([UK Revenue Share]),1-[UK Revenue Share])
```

## Coverage and status

### 57. Identified Line Share

```dax
Identified Line Share = DIVIDE([Line Count]-[Unknown Buyer Lines],[Line Count])
```

### 58. Quality Status

```dax
Quality Status = SWITCH(TRUE(),ISBLANK([Line Count]),"NO DATA",[Duplicate IDs]+[Missing Products]+[Unbalanced Lines]+[Baseline Exceptions]>0,"CHECK","PASS")
```

### 59. Quality Status Colour

```dax
Quality Status Colour = SWITCH([Quality Status],"PASS","#15803D","CHECK","#C2413B","#64748B")
```

### 60. Credit Review Status

```dax
Credit Review Status = IF(ISINSCOPE(DimProduct[SKU]) && [Cancellation Value]>0,SWITCH(TRUE(),[Gross Sales]=0,"Credit only",[Credit Value Ratio]>=0.2,"High",[Credit Value Ratio]>=0.1,"Moderate","Low"))
```

## Conditional formatting

### 61. MoM Colour

```dax
MoM Colour = SWITCH(TRUE(),[MoM Growth]>0,"#15803D",[MoM Growth]<0,"#C2413B","#64748B")
```

### 62. YoY Colour

```dax
YoY Colour = SWITCH(TRUE(),[YoY Growth]>0,"#15803D",[YoY Growth]<0,"#C2413B","#64748B")
```

### 63. Gap Colour

```dax
Gap Colour = SWITCH(TRUE(),[Credit Gap pp]>0,"#C2413B",[Credit Gap pp]<0,"#15803D","#64748B")
```

### 64. Review Colour

```dax
Review Colour = SWITCH([Credit Review Status],"High","#C2413B","Credit only","#C2413B","Moderate","#A75406","Low","#15803D","#64748B")
```

## Ranked visuals

### 65. Leading SKUs

```dax
Leading SKUs = VAR pool = FILTER(ALLSELECTED(DimProduct[SKU]),NOT ISBLANK([Net Sales Cr])) VAR leaders = TOPN(10,pool,[Net Sales Cr],DESC,DimProduct[SKU],ASC) RETURN IF(CONTAINS(leaders,DimProduct[SKU],SELECTEDVALUE(DimProduct[SKU])),[Net Sales Cr])
```

### 66. International Leaders

```dax
International Leaders = VAR pool = FILTER(ALLSELECTED(Fact[market]),NOT ISBLANK([International Net Sales Cr])) VAR leaders = TOPN(10,pool,[International Net Sales Cr],DESC,Fact[market],ASC) RETURN IF(CONTAINS(leaders,Fact[market],SELECTEDVALUE(Fact[market])),[International Net Sales Cr])
```

### 67. Credit Leaders

```dax
Credit Leaders = VAR pool = FILTER(ALLSELECTED(Fact[market]),NOT ISBLANK([Cancellation Value Cr])) VAR leaders = TOPN(10,pool,[Cancellation Value Cr],DESC,Fact[market],ASC) RETURN IF(CONTAINS(leaders,Fact[market],SELECTEDVALUE(Fact[market])),[Cancellation Value Cr])
```

### 68. Major Market Repeat Share

```dax
Major Market Repeat Share = VAR pool = FILTER(ALLSELECTED(Fact[market]),[Buyers]>0) VAR leaders = TOPN(10,pool,[Buyers],DESC,Fact[market],ASC) RETURN IF(CONTAINS(leaders,Fact[market],SELECTEDVALUE(Fact[market])),[Repeat Share])
```
