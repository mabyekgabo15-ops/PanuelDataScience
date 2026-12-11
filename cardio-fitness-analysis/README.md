# CardioGoodFitness Customer Analysis

**Tool:** R (dplyr, ggplot2, GGally)

**Question:** How do age, income, gender and fitness relate to treadmill model choice?

**Method:** Summary statistics, cross-tabulations, plots, correlations and a one-sided Welch t-test (TM798 vs TM195 income).

## Findings
- TM798 buyers have a much higher median income ($76,569) than TM195 ($46,617) or TM498 ($49,460) buyers.
- The sample has more male (104) than female (76) customers, 180 in total.

![Income by product](images/income_by_product.png)
![Gender distribution](images/gender_distribution.png)
![Miles](images/miles_boxplot.png)

**Code:** [cardio_analysis.R](cardio_analysis.R) 

**Data:** [CardioGoodFitness.csv](CardioGoodFitness.csv)
