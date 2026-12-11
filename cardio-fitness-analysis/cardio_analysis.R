
# Install packages once only
# install.packages("readr")
# install.packages("dplyr")
# install.packages("tidyr")
# install.packages("skimr")
# install.packages("ggplot2")
# install.packages("GGally")

# Load libraries
library(readr)
library(dplyr)
library(tidyr)
library(skimr)
library(ggplot2)
library(GGally)

# Import dataset
library(readr)
CardioGoodFitness <- read_csv("CardioGoodFitness.csv")

# View dataset
View(CardioGoodFitness)

# Check missing values
sapply(CardioGoodFitness, function(x) sum(is.na(x)))

# Remove missing values
CardioGoodFitness <- na.omit(CardioGoodFitness)

# Remove duplicate values
CardioGoodFitness <- distinct(CardioGoodFitness)

# Inspect dataset
head(CardioGoodFitness)
tail(CardioGoodFitness)
str(CardioGoodFitness)
names(CardioGoodFitness)
skim(CardioGoodFitness)

# Convert categorical variables to factors
CardioGoodFitness$Product <- as.factor(CardioGoodFitness$Product)
CardioGoodFitness$Gender <- as.factor(CardioGoodFitness$Gender)
CardioGoodFitness$MaritalStatus <- as.factor(CardioGoodFitness$MaritalStatus)

# Summary statistics
summary_stats <- data.frame(
Variable = c("Income", "Age", "Miles"),
Mean = c(mean(CardioGoodFitness$Income),
mean(CardioGoodFitness$Age),
mean(CardioGoodFitness$Miles)),
Median = c(median(CardioGoodFitness$Income),
median(CardioGoodFitness$Age),
median(CardioGoodFitness$Miles)),
Std_Dev = c(sd(CardioGoodFitness$Income),
sd(CardioGoodFitness$Age),
sd(CardioGoodFitness$Miles))
)
summary_stats

# Product frequency
product_freq <- table(CardioGoodFitness$Product)
product_freq
sort(product_freq, decreasing = TRUE)

# Gender and product cross-tabulation
gender_product_tab <- table(CardioGoodFitness$Gender,
CardioGoodFitness$Product)
gender_product_tab

# Histograms
hist(CardioGoodFitness$Income,
main = "Income Distribution",
xlab = "Income",
col = "skyblue",
border = "white")
hist(CardioGoodFitness$Age,
main = "Age Distribution",
xlab = "Age",
col = "lightgreen",
border = "white")
hist(CardioGoodFitness$Miles,
main = "Miles Distribution",
xlab = "Miles",
col = "orange",
border = "white")

# Boxplots
boxplot(CardioGoodFitness$Income,
main = "Boxplot of Income",
col = "skyblue",
horizontal = TRUE)
boxplot(CardioGoodFitness$Age,
main = "Boxplot of Age",
col = "lightgreen",
horizontal = TRUE)
boxplot(CardioGoodFitness$Miles,
main = "Boxplot of Miles",
col = "orange",
horizontal = TRUE)

# Bar plots
barplot(table(CardioGoodFitness$Product),
main = "Product Distribution",
col = c("tomato", "gold", "steelblue"),
xlab = "Product",
ylab = "Count")
barplot(table(CardioGoodFitness$Gender),
main = "Gender Distribution",
col = c("pink", "lightblue"),
xlab = "Gender",
ylab = "Count")

# Income by product
boxplot(Income ~ Product,
data = CardioGoodFitness,
main = "Income by Product",
xlab = "Product",
ylab = "Income",
col = c("tomato", "gold", "steelblue"))

# Miles by product
boxplot(Miles ~ Product,
data = CardioGoodFitness,
main = "Miles by Product",
xlab = "Product",
ylab = "Miles",
col = c("tomato", "gold", "steelblue"))

# Scatter plot: Income vs Miles
plot(CardioGoodFitness$Income,
CardioGoodFitness$Miles,
main = "Income vs Miles",
xlab = "Income",
ylab = "Miles",
pch = 19,
col = "blue")

# Correlation: Income and Miles
cor(CardioGoodFitness$Income, CardioGoodFitness$Miles)

# Scatter plot by product
plot(CardioGoodFitness$Income,
CardioGoodFitness$Miles,
col = CardioGoodFitness$Product,
pch = 19,
main = "Income vs Miles by Product",
xlab = "Income",
ylab = "Miles")
legend("topright",
legend = levels(CardioGoodFitness$Product),
col = 1:length(levels(CardioGoodFitness$Product)),
pch = 19)

# Customer profile by product
customer_profile <- CardioGoodFitness %>%
group_by(Product) %>%
summarise(
Avg_Age = mean(Age, na.rm = TRUE),
Avg_Income = mean(Income, na.rm = TRUE),
Avg_Fitness = mean(Fitness, na.rm = TRUE),
Avg_Usage = mean(Usage, na.rm = TRUE),
Count = n(),
.groups = "drop"
)
customer_profile

# Pair plot
ggpairs(CardioGoodFitness,
columns = c("Age", "Income", "Fitness", "Usage"),
mapping = aes(color = Product))

# Correlation between Fitness and Income
cor(CardioGoodFitness$Fitness,
CardioGoodFitness$Income,
use = "complete.obs")

# Grouped summary by gender
fitness_income_gender <- CardioGoodFitness %>%
group_by(Gender) %>%
summarise(
Correlation = cor(Fitness, Income, use = "complete.obs"),
Avg_Fitness = mean(Fitness, na.rm = TRUE),
Avg_Income = mean(Income, na.rm = TRUE),
.groups = "drop"
)
fitness_income_gender

# Create fitness level
CardioGoodFitness <- CardioGoodFitness %>%
mutate(FitnessLevel = cut(Fitness,
breaks = c(-Inf, 2, 3, Inf),  # Fitness is rated 1-5
labels = c("Low", "Medium", "High")))

# Income by fitness level and gender
ggplot(CardioGoodFitness,
aes(x = FitnessLevel, y = Income, fill = Gender)) +
geom_boxplot() +
labs(title = "Income by Fitness Level and Gender",
x = "Fitness Level",
y = "Income") +
theme_minimal()

# Product summary
product_summary <- CardioGoodFitness %>%
group_by(Product) %>%
summarise(
Average_Age = mean(Age, na.rm = TRUE),
Average_Income = mean(Income, na.rm = TRUE),
Average_Fitness = mean(Fitness, na.rm = TRUE),
Average_Usage = mean(Usage, na.rm = TRUE),
.groups = "drop"
)
product_summary

# Hypothesis test:

# Question: Is the average income of TM798 customers significantly higher than
# TM195 customers?
income_TM798 <- CardioGoodFitness$Income[CardioGoodFitness$Product ==
"TM798"]
income_TM195 <- CardioGoodFitness$Income[CardioGoodFitness$Product ==
"TM195"]
t_test_result <- t.test(income_TM798,
income_TM195,
alternative = "greater",
var.equal = FALSE)
t_test_result
