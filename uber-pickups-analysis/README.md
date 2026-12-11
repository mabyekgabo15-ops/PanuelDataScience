# Uber Pickups Demand Analysis

**Tool:** R (readr, dplyr, tidyr, ggplot2, skimr)

**Question:** How does pickup demand vary by hour, borough, weather and holidays?

**Method:** Removed missing and duplicate rows, derived hour, weekday and month, then charted pickups against each factor.

## Findings
- Average pickups per record peak at about 19:00 (just over 800).
- Demand is lowest at 04:00–05:00 (about 150).
- There is a smaller morning peak at about 09:00 (about 490).

![Average pickups by hour](images/pickups_by_hour.png)
![Distribution of pickups](images/pickup_distribution.png)

**Code:** [uber_analysis.R](uber_analysis.R) (expects `Uber.csv`, not included)
