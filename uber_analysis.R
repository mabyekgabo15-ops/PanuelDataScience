# Uber Pickups Demand Analysis Using R

# Install packages once only
# install.packages("readr")
# install.packages("dplyr")
# install.packages("tidyr")
# install.packages("ggplot2")
# install.packages("skimr")

# Load libraries
library(readr)
library(dplyr)
library(tidyr)
library(ggplot2)
library(skimr)

# Import dataset
Uber_data <- read_csv("Uber.csv")

# View dataset
View(Uber_data)

# Inspect data
head(Uber_data)
tail(Uber_data)
str(Uber_data)
names(Uber_data)
skim(Uber_data)

# Check missing values
sapply(Uber_data, function(x) sum(is.na(x)))

# Remove missing values
Uber_data <- na.omit(Uber_data)

# Remove duplicate records
Uber_data <- distinct(Uber_data)

# Convert pickup date-time
Uber_data$pickup_dt <- as.POSIXct(Uber_data$pickup_dt,
format = "%Y-%m-%d %H:%M:%S")

# Create time features
Uber_data$hour <- format(Uber_data$pickup_dt, "%H")
Uber_data$day_of_week <- weekdays(Uber_data$pickup_dt)
Uber_data$month <- format(Uber_data$pickup_dt, "%m")

# Convert holiday column to factor
Uber_data$hday <- as.factor(Uber_data$hday)

# 1. Distribution of Pickups
ggplot(Uber_data, aes(x = pickups)) +
geom_histogram(binwidth = 50, fill = "steelblue", color = "white") +
labs(
title = "Distribution of Pickups",
x = "Number of Pickups",
y = "Frequency"
)

# 2. Average Pickups by Hour
pickups_by_hour <- Uber_data %>%
group_by(hour) %>%
summarise(avg_pickups = mean(pickups), .groups = "drop")
ggplot(pickups_by_hour, aes(x = hour, y = avg_pickups, group = 1)) +
geom_line(color = "red") +
geom_point(color = "red", size = 2) +
labs(
title = "Average Pickups by Hour of Day",
x = "Hour of Day",
y = "Average Pickups"
)

# 3. Total Pickups by Borough
pickups_by_borough <- Uber_data %>%
group_by(borough) %>%
summarise(total_pickups = sum(pickups), .groups = "drop")
ggplot(pickups_by_borough,
aes(x = reorder(borough, total_pickups), y = total_pickups)) +
geom_bar(stat = "identity", fill = "skyblue") +
labs(
title = "Total Pickups by Borough",
x = "Borough",
y = "Total Pickups"
)+
coord_flip()

# 4. Pickups vs Temperature
ggplot(Uber_data, aes(x = temp, y = pickups)) +
geom_point(alpha = 0.5, color = "darkgreen") +
geom_smooth(method = "loess", color = "red") +
labs(
title = "Pickups vs Temperature",
x = "Temperature",
y = "Pickups"
)

# 5. Pickups on Dry vs Rainy Hours
ggplot(Uber_data, aes(x = as.factor(pcp01 > 0), y = pickups)) +
geom_boxplot(fill = c("lightgrey", "lightblue")) +
labs(
title = "Pickups on Dry vs Rainy Hours",
x = "Rain Status",
y = "Pickups"
)+
scale_x_discrete(labels = c("No Rain", "Rain"))

# 6. Pickups on Holidays vs Non-Holidays
ggplot(Uber_data, aes(x = hday, y = pickups)) +
geom_boxplot(fill = c("orange", "lightgreen")) +
labs(
title = "Pickups: Holiday vs Non-Holiday",
x = "Holiday Status",
y = "Pickups"
)

# 7. Holiday vs Non-Holiday Frequency
table(Uber_data$hday)
barplot(
table(Uber_data$hday),
main = "Holiday vs Non-Holiday Trips",
xlab = "Holiday Status",
ylab = "Frequency",
col = c("red", "blue")
)
