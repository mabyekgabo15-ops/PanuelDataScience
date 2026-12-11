/* Food Prices Analysis Using SAS */

/* Create library */
%let path = /home/your-user/food;  /* change to your folder */
LIBNAME Food "&path";
run;

/* Import food price dataset */
proc import datafile="&path/Food Prices.csv"
out=Food.Food_price
dbms=csv
replace;
getnames=yes;
guessingrows=max;
run;

/* Check dataset structure */
proc contents data=Food.Food_price;
run;

/* View dataset */
proc print data=Food.Food_price;
run;

/* Check missing values */
proc means data=Food.Food_price n nmiss;
run;

/* Clean dataset */
data Food.Food_price_clean;
set Food.Food_price;
rename 'Country'n = Country
'Year'n = Year
'Month'n = Month
'Food Item'n = Food_Item
'Unit of Measurement'n = Unit_Measurement
'Average Price'n = Average_Price
'Currency'n = Currency
'Price in USD'n = Price_USD
'Availability'n = Availability
'Quality'n = Quality;

/* Create date variable */
Date = mdy(Month, 5, Year);
format Date monyy7.;
run;

/* Check cleaned dataset structure */
proc contents data=Food.Food_price_clean;
run;

/* Check missing values after cleaning */
proc means data=Food.Food_price_clean n nmiss;
run;

/* View cleaned dataset */
proc print data=Food.Food_price_clean;
run;

/* Frequency analysis for categorical variables */
proc freq data=Food.Food_price_clean;
tables Country Food_Item Currency Availability Quality;
run;

/* Calculate exchange rate */
data Food.Food_price_exchange;
set Food.Food_price_clean;
Exchange_Rate = Average_Price / Price_USD;
format Exchange_Rate 8.2;
run;

/* View exchange rate dataset */
proc print data=Food.Food_price_exchange;
run;

/* Export clean dataset for Power BI */
proc export data=Food.Food_price_exchange
outfile="&path/Food_Prices_clean.csv"
dbms=csv
replace;
run;
