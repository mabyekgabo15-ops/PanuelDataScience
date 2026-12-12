# Data ingestion and initial inspection
library(dplyr)
library(ggplot2)
library(readr)
library(lubridate)
library(knitr)
wfp_food_prices_zaf <- read.csv('wfp_food_prices_zaf.csv')
wfp_markets_zaf <- read.csv('wfp_markets_zaf.csv')
str(wfp_food_prices_zaf)
str(wfp_markets_zaf)
summary(wfp_food_prices_zaf[c('price','usdprice')])
head(wfp_food_prices_zaf)
head(wfp_markets_zaf)
sum(is.na(wfp_food_prices_zaf))
sum(is.na(wfp_markets_zaf))

# Data cleaning and relational merging
all(wfp_food_prices_zaf$market==wfp_markets_zaf$market)
all(wfp_food_prices_zaf$admin1==wfp_markets_zaf$admin1)
all(wfp_food_prices_zaf$admin2==wfp_markets_zaf$admin2)
all(wfp_food_prices_zaf$latitude==wfp_markets_zaf$latitude)
all(wfp_food_prices_zaf$longitude==wfp_markets_zaf$longitude)
wfp_markets_zaf_cut <- wfp_markets_zaf[c('market_id','countryiso3')]
food_prices_market <- left_join(wfp_food_prices_zaf,wfp_markets_zaf_cut, by='market_id')

nrow(food_prices_market)
ncol(food_prices_market)
str(food_prices_market)
food_prices_market$date <- ymd(food_prices_market$date)
food_prices_market$year <- format(food_prices_market$date, '%Y')
food_prices_market$month <- format(food_prices_market$date, '%m')
food_prices_market$commodity <- as.factor(food_prices_market$commodity)
food_prices_market$category <- as.factor(food_prices_market$category)
food_prices_market$market <- as.factor(food_prices_market$market)
food_prices_market$pricetype <- as.factor(food_prices_market$pricetype)

# Exploratory data analysis and aggregation
summary_list <- list(
mean_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), mean, na.rm=TRUE),
median_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), median, na.rm=TRUE),
sd_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), sd, na.rm=TRUE),
min_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), min, na.rm=TRUE),
max_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), max, na.rm=TRUE),
IQR_food_prices = tapply(food_prices_market$price, list(food_prices_market$commodity, food_prices_market$market), IQR, na.rm=TRUE))

summary_table <- as.data.frame(summary_list)
kable(summary_table, col.names = c('mean','median','sd','min','max','IQR'))
average_prices <- list(
                  annual_averages = tapply(food_prices_market$price, list(food_prices_market$year), mean, na.rm=TRUE),
                  monthly_averages = tapply(food_prices_market$price, list(food_prices_market$month), mean, na.rm=TRUE))
average_prices
max(average_prices[[1]])
max(average_prices[[2]])

# Visualising the data
maize_white_price <- food_prices_market[food_prices_market$commodity=='Maize (white)',]
maize_yellow_price <- food_prices_market[food_prices_market$commodity=='Maize (yellow)',]
wheat_price <- food_prices_market[food_prices_market$commodity=='Wheat',]

ggplot() + geom_line(data=maize_white_price, aes(x=date, y=price, color='Maize_white')) + 
  geom_line(data=maize_yellow_price, aes(x=date, y=price, color='Maize_yellow')) + 
  geom_line(data=wheat_price, aes(x=date, y=price, color='Wheat')) + 
  scale_colour_manual(
    name = "Variable",
    values = c(
      'Maize_white' = 'steelblue',
      'Maize_yellow' = 'green',
      'Wheat' = 'red'
    )
  ) +  labs (title = 'Long term price trajectory of selected commmodities', subtitle = 'Period covered: 2000-2022', x = 'Date', y = "Price") + theme_bw() + 
  theme(legend.position='bottom')
ggplot() + geom_boxplot(data=food_prices_market, aes(x=commodity, y=price, fill=commodity)) + geom_jitter(data=food_prices_market, aes(x=commodity, y=price, color=pricetype)) +
  labs(title = 'Comparing price distributions across commodities', x='Commodity', y='Price') + 
  theme_bw()
ggplot(data=food_prices_market, aes(x=commodity, y=price, fill=commodity)) + geom_boxplot() + facet_wrap(~market) +
  labs(title = 'Behaviour of pricing patterns across different markets', x='Commodity', y='Price') + 
  theme_bw()
