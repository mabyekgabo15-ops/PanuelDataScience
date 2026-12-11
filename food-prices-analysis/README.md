# Food Prices Analysis

**Tools:** SAS OnDemand, Power BI

**Question:** How do food prices differ across countries and years?

**Method:** Imported and cleaned the data in SAS, derived a date and an exchange rate, exported to CSV and built a Power BI dashboard.

## Findings
1,200 records: four food items in five countries, monthly, 2018–2022.

- The average price in USD rose from $1.65 (2018) to $2.00 (2022), about 21%.
- Canada had the highest average ($2.39) and South Africa the lowest ($1.04).
- Eggs were the most expensive item on average ($2.38) and milk the cheapest ($1.27), each in its own unit.

**Dashboard:** [food_prices_dashboard.pbix](food_prices_dashboard.pbix) (open in Power BI Desktop)

**Code:** [food_prices.sas](food_prices.sas) (expects `Food Prices.csv`, not included)
