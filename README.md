# South African Food Prices (WFP Market Data)

**Tool:** R (dplyr, ggplot2, lubridate, knitr)

**Question:** How have maize and wheat prices changed in South Africa since 2000?

**Data:** World Food Programme price data for one market, Randfontein (Gauteng): 810 wholesale records for white maize, yellow maize and wheat, in rand per kg (not included).

**Method:** Checked for missing values, merged the price and market tables, converted dates, summarised prices by commodity, and compared annual and monthly averages.

## Findings
- The average price across the three commodities rose from R0.71/kg in 2000 to R5.10/kg in 2022, its highest year.
- Wheat was consistently more expensive and more volatile than maize (median about R3.09 against R1.83–1.88).
- White and yellow maize followed very similar trends.
- Wheat rose sharply to about R8/kg by 2022.
- Monthly averages differ very little, with January (R2.374) and December (R2.373) almost identical.

These are nominal prices and are not adjusted for inflation. The data covers one market only.

![Price trend](images/price_trend_2000_2022.png)
![Price distribution](images/price_distribution_by_commodity.png)

**Report:** [food_price_market_analysis.html](food_price_market_analysis.html) (download and open in a browser)  
**Code:** [food_price_market_analysis.R](food_price_market_analysis.R)
