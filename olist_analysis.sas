%let path = /home/your-user/Olist_Project;  /* change to your folder */

/*Create a permanent library*/
libname  Olist "&path";

/*Verify library*/
proc contents data = Olist._all_;
run; 

/*Data Ingestion*/
proc import datafile = "&path/olist_orders_dataset.csv"
out = olist.orders
dbms = csv replace;
getnames = yes;
run;

proc import datafile = "&path/olist_order_items_dataset.csv"
out = olist.order_items
dbms = csv replace;
getnames = yes;
run;

proc import datafile = "&path/olist_products_dataset.csv"
out = olist.products
dbms = csv replace;
getnames = yes;
run;

proc import datafile = "&path/olist_customers_dataset.csv"
out = olist.customers
dbms = csv replace;
getnames = yes;
run;

proc import datafile = "&path/product_category_name_translation.csv"
out = olist.product_category_translation
dbms = csv replace;
getnames = yes;
run;

proc import datafile = "&path/olist_order_payments_dataset.csv"
out = olist.payments
dbms = csv replace;
getnames = yes;
run;


/*Data Cleaning and Standardization*/
data olist.customers_clean;
    set olist.customers;

    customer_city  = propcase(strip(customer_city));
    customer_state = upcase(strip(customer_state));
run;

data olist.orders_clean;
    set olist.orders;
     order_purchase_date = datepart(order_purchase_timestamp);
     
     delivered_date = datepart(order_delivered_customer_date);
     
     estimated_date = datepart(order_estimated_delivery_date);
     
     order_year = year (order_purchase_date);

    format order_purchase_date delivered_date estimated_date date9.;
    
run;

proc format;
    value $order_status_fmt
        'delivered' = 'Delivered'
        'shipped'   = 'Shipped'
        'canceled'  = 'Cancelled'
        'processing'= 'Processing';
run;

data olist.orders_clean;
    set olist.orders_clean;
    format order_status $order_status_fmt.;
run;

/*Order Items*/
data  olist.order_items_clean;
set olist.order_items;
format price 12.2;
run;

data olist.products_clean;
 set olist.products;
 run;

/*Create delivery performance metrics using date
differences.*/
data olist.delivery_performance;
    set olist.orders_clean;

    /* Actual delivery duration */
    delivery_days = delivered_date 
                    - order_purchase_date;

    /* Delivery delay vs estimate */
    delivery_delay_days = delivered_date 
                          - estimated_date;

    /* Delivery performance classification */
    length status $15;
    
if delivery_delay_days = . then status = "No Result";
else if delivery_delay_days = 0 then status = "On Time";
else if delivery_delay_days > 0 then status = "Late";
else status = "Early";
run;

/*Data Integration*/
proc sort data = olist.orders_clean; 
by customer_id;
run;


proc sort data = olist.customers_clean;
by customer_id;
run; 

proc sort data = olist.order_items_clean;
by order_id;
run;

proc sort data = olist.delivery_performance;
by order_id;
run; 

data olist.orders_customers;
    merge
        olist.orders_clean    (in=a)
        olist.customers_clean (in=b);
    by customer_id;

    if a;
run;

proc sort data = olist.orders_customers; 
by order_id;
run;



data olist.golden_dataset;
    merge
        olist.orders_customers (in=a)
        olist.order_items_clean (in=b);
    by order_id;

    if a and b;
run;


data olist.golden_dataset_final;
merge olist.golden_dataset(in=a)
olist.delivery_performance(in=b);
by order_id;
if a and b;
run;

/*Advanced calculations and Automation*/
/* Calculate product volume using SAS arrays.*/

data olist.products_volume;
    set olist.products_clean;

    /* Define array for product dimensions */
    array dims{3} product_length_cm 
                  product_height_cm 
                  product_width_cm;

    /* Initialise volume */
    product_volume_cm3 = 1;

    /* Calculate volume using array */
    do i = 1 to 3;
        product_volume_cm3 = product_volume_cm3 * dims{i};
    end;

    drop i;
run;


/* macro */
%macro sales_report;
proc sql;
create  table olist.sales_summary as 
select customer_unique_id,
sum(price) as total_sales format=comma12.2,
count (distinct order_id) as total_orders
from olist.golden_dataset
group by customer_unique_id;
quit;

%mend;

%sales_report;

/*Yearly Summary */
proc sql;
create table olist.yearly_summary as
select 
      order_year,
      count (distinct order_id) as Total_Orders,
      sum (price) as Total_Revenue,
      sum (freight_value) as Total_Freight,
      mean (delivery_days) as Avg_Delivery_Days
      from olist.golden_dataset_final
      where order_year is not null
      group by order_year
      order by order_year;
      quit;
 run;






proc sort data=olist.yearly_summary;
    by order_year;
run;


 /*Year Over Year Growth*/
data olist.yearly_yoy;
    set olist.yearly_summary;
    prev_revenue = lag(Total_Revenue);
    if prev_revenue > 0 then revenue_growth = (Total_Revenue - prev_revenue) / prev_revenue;
    format revenue_growth percent8.1;
run;

/*HTML Executive Dashboard*/
ods html5 path = "&path"
file ="executive_dashboard.html"
style =statistical;
title "executive_dashboard";



title "Olist Executive Dashboard";
proc means data = olist.golden_dataset_final n sum mean;
var price freight_value delivery_days;
run; 

/*Delivery Performance*/
proc sgplot data = olist.delivery_performance;
vbar status/stat = percent datalabel;
title "Delivery Performance (%)";
run; 

/*Revenue Trend*/
proc sgplot data = olist.yearly_summary;
series x = order_year y = Total_Revenue; 
title "Revenue Trend by Year";
run; 

/*YoY Table*/
title "Year Over Year Performance";
proc print data = olist.yearly_yoy;
run;

ods html5 close;

/*Excel Operational Report*/
ods excel file = "&path/Operational_Metrics.xlsx";
title "Operational Metrics Report";


/*Delivery Lead Time*/
proc means data = olist.golden_dataset_final n mean min max;
var delivery_days;
where delivery_days ne .;
run; 

/*Delivery Status*/
proc freq data = olist.delivery_performance; 
tables status/ nocum;
run; 

/*Logistical Cost*/
proc means data= olist.golden_dataset_final mean sum; 
var freight_value price;
run;

/*Regional Performance*/
proc means data =olist.golden_dataset_final mean;
class customer_state;
var delivery_days;
where delivery_days ne .;
run; 

/*Year Over Year*/
title "Year over Year Performance";
proc print data = olist.yearly_yoy;
run;

ods excel close; 

/*PDF Report*/
ods pdf file= "&path/operational_metrics.pdf";

title "Delivery Lead Time Analysis";
proc means data = olist.golden_dataset_final n mean min max;
var delivery_days;
where delivery_days ne .;
run;

title "Delivery Status Performance";
proc freq data = olist.delivery_performance;
tables status/nocum;
run;

title "Logistic Cost Performance";
proc means data= olist.golden_dataset_final mean sum;
var freight_value price;
run; 

title "Regional Delivery Performance";
proc means data = olist.golden_dataset_final mean;
class customer_state;
var delivery_days;
where delivery_days ne .;
run;

title "Year Over Year Performance";
proc print data = olist.yearly_yoy;
run;

ods pdf close;