create table sales_record
(
transaction_id	varchar (15),
customer_id	varchar (15),
customer_name varchar (30),
customer_age INT,	
gender	varchar (15),
product_id	varchar (15),
product_name varchar (15),
product_category varchar (15),
quantity INT,
price float,
payment_mode varchar (15),	
purchase_date date,
time_of_purchase time,
status varchar (15)
);
--Table created
select * from sales_record --Table created


--data inported using bulk method used set date format as well
set dateformat dmy 
bulk insert sales_record
from 'D:\data analytics\sales_sql.csv ' 
with
( 
firstrow=2, fieldterminator =',', rowterminator ='\n'
);

--making a data copy in case of data loss
select * into sales_report from sales_record


--ensuring no repeat data
select transaction_id from sales_report
group by transaction_id
having count (transaction_id)>1  


--checking correct datatype is alloted 
select COLUMN_NAME, DATA_TYPE
from INFORMATION_SCHEMA.columns
where TABLE_NAME='sales_report'


--Check for Null_Values
DECLARE @SQL NVARCHAR(MAX) = '';

SELECT @SQL = STRING_AGG(
    'SELECT ''' + COLUMN_NAME + ''' AS ColumnName,
            COUNT(*) AS NullCount
     FROM ' + QUOTENAME(TABLE_SCHEMA) + '.sales_report
     WHERE ' + QUOTENAME(COLUMN_NAME) + ' IS NULL',
    ' UNION ALL '
)
WITHIN GROUP (ORDER BY COLUMN_NAME)
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'sales_report';

-- Execute the dynamic SQL
EXEC sp_executesql @SQL;

--Treating NULL
select * from sales_report 
where  transaction_id  is null 
or
customer_id is null 
or 
customer_name is null
or 
customer_age is null
or
gender is null
or
product_id is null


--Deleting completely unwanted data
delete from sales_report 
where transaction_id is null


--treating customer_id which are null
select * from sales_report where customer_name= 'ehsaan ram'
update sales_report 
set customer_id='CUST9494'
where customer_name='Ehsaan Ram'

select * from sales_report where customer_name= 'Damini Raju'
update sales_report 
set customer_id='CUST1401'
where customer_name='Damini Raju'

select * from sales_Report where customer_id = 'CUST1003'

update sales_report
set customer_name='Mahika Saini', customer_age=35, gender='Male'
where customer_id='CUST1003'

--DATA Cleaning 
select * from sales_report
select distinct gender from sales_report

--updated Male to M
update sales_report
set gender='M'
where gender='Male'

--updated Female to F
update sales_report
set gender='F'
where gender='Female'

--updated CC to Credit card
select distinct payment_mode from sales_report
update sales_report
set payment_mode ='Credit Card'
where payment_mode='CC'

--Solving the Business Insights using Data Analysis

--1. Top 5 Selling products by quantity ?
select * from sales_report

select top 5 product_name, sum(quantity) as TOP_Products
from sales_report
where status = 'delivered'
group by product_name
order by TOP_Products desc

--FINDINGS:-
--Business Problem Solved: seller was not aware which product is in demand 
--Business Impact: Helps identify the product which is most in demand and get stock of the product and target sales for that products

--2 Which products are most frequently cancelled.
select * from sales_report

select Top 5 product_name, count(*) as Total_Cancelled from sales_report
where status = 'cancelled'
group by product_name
order by Total_Cancelled desc

-- FINDINGS:-
-- Business Problem Solved: Seller was not aware which product had the highest cancellation rate 
-- Business Impact  : Helps identify the most cancelled product, so seller can analyze root cause 
--                    (quality issues, delivery delays, wrong description) and take corrective 
--                    actions to reduce cancellations, improve customer satisfaction, and 
--                    minimize revenue loss.


--3. What time of the day has the highest 
select * from sales_report

select 
 case 
  when datepart(hour,time_of_purchase) between 0 and 5 then 'night'
  when datepart(hour,time_of_purchase) between 6 and 11 then 'Morning'
  when datepart(hour,time_of_purchase) between 12 and 17 then 'Afternoon'
  when datepart(hour,time_of_purchase) between 18 and 23 then 'Evening'
  END as Time_of_day,
  count (*)as Total_orders_in_day
  from sales_report

  group by 
  case 
   when datepart(hour,time_of_purchase) between 0 and 5 then 'night'
   when datepart(hour,time_of_purchase) between 6 and 11 then 'Morning'
   when datepart(hour,time_of_purchase) between 12 and 17 then 'Afternoon'
   when datepart(hour,time_of_purchase) between 18 and 23 then 'Evening'
   END
   order by Total_orders_in_day desc

-- FINDINGS:-
-- Business Problem Solved: Find peak order time during the day
-- Business Impact  : Identifying the peak order time helps allocate resources efficiently 
--                    (delivery staff, customer support, inventory handling), plan targeted promotions during high-traffic hours,and improve overall customer experience.


--4. TOP 5 Highest spending customer
select * from sales_report

select top 5 customer_name, format(sum(quantity*price), 'C0', 'en-in') as Total_purchase_amount from sales_report
group by customer_name
order by sum(quantity*price)  desc

--Findings:-
-- Business Problem : Seller was not aware who the top revenue-generating customers are
-- Business Impact  : Identifying top 5 highest spending customers helps the business focus on 
--                    customer retention strategies, provide loyalty rewards, upsell premium 
--                    products, and ensure personalized engagement to maximize long-term revenue.

--5. Which product Category generates the highest revenue
select * from sales_report

select product_category, format(sum(quantity*price), 'C0', 'en-in') as Revenue_generated from sales_report
group by product_category
order by Revenue_generated 

-- FINDINGS:-
-- Business Problem : Seller was not aware which product category contributes the most to revenue
-- Business Impact  : Identifying the highest revenue-generating category helps the business 
--                    focus marketing efforts, allocate inventory efficiently, and design, category-specific promotions to maximize overall sales and profitability.

--6. What is the return/cancellation rate per product category
select * from sales_report

--Cancellation
select product_category, 
format (count(case when status='cancelled' then 1 end)*100.0/count(*), 'n2')+ ' %' as cancelled_percentage
from sales_report
group by product_category
order by cancelled_percentage desc

--Return
select product_category, 
format (count(case when status='returned' then 1 end)*100.0/count(*), 'n2')+ ' %' as Returned_percentage
from sales_report
group by product_category
order by Returned_percentage desc

-- FINDINGS:-
-- Business Problem : Seller was not aware of the return/cancellation rate across product categories
-- Business Impact  : Tracking return/cancellation rate per category helps the business identify problematic categories.
-- This insight allows corrective actions such as improving product descriptions,quality checks, or logistics, ultimately reducing cancellations, saving costs 
--and improving customer trust.


--7. What is the most preferred payment mode
select * from sales_report

select payment_mode, count (*)  as No_Of_Transaction
from sales_report
group by payment_mode
order by No_Of_Transaction desc

-- FINDINGS:-
-- Business Problem : Seller was not aware of the most preferred payment mode by customers
-- Business Impact  : Knowing the most used payment mode helps the business optimize checkout 
--                    experience, strengthen partnerships with payment providers, reduce 
--                    transaction failures, and design offers/discounts on the preferred mode 
--                    to boost sales conversion.


--8) Which Age group purchases the most orders?    
    select 
     case 
      when customer_age between 18 and 25 then '18 to 25'
      when customer_age between 26 and 35 then '26 to 35'
      when customer_age between 36 and 45 then '36 to 45'
      when customer_age between 46 and 61 then '46 to 60'
      END as Customer_age,
      count (*)as No_OF_Orders
      from sales_report

      group by 
      case 
       when customer_age between 18 and 25 then '18 to 25'
      when customer_age between 26 and 35 then '26 to 35'
      when customer_age between 36 and 45 then '36 to 45'
      when customer_age between 46 and 61 then '46 to 60'
       END
       order by No_OF_Orders desc

-- FINDINGS:-
-- Business Problem : Seller was not aware of customers age group who are placing most orders 
-- Business Impact  : Identifying the age group with the highest orders helps the business 
--                    understand target demographics, create personalized marketing campaigns, 
--                    launch age-specific product bundles, and allocate ad spend more effectively 
--                    to maximize sales.


--9) How does age group affects the purchase?    

select 
     case 
      when customer_age between 18 and 25 then '18 to 25'
      when customer_age between 26 and 35 then '26 to 35'
      when customer_age between 36 and 45 then '36 to 45'
      when customer_age between 46 and 61 then '46 to 60'
      END as Customer_age,
      format (sum (quantity*price), 'C0', 'en-in')as Total_Order_amount
      from sales_report
      group by case 
       when customer_age between 18 and 25 then '18 to 25'
      when customer_age between 26 and 35 then '26 to 35'
      when customer_age between 36 and 45 then '36 to 45'
      when customer_age between 46 and 61 then '46 to 60'
       END
      order by Total_Order_amount desc

-- FINDINGS:-
-- Business Problem : Seller was not aware which age groups is contributing the most to sales in terms of amount  
-- Business Impact  : Identifying the highest revenue-contributing age group helps the business 
--                    focus on its most valuable customer segment, design personalized offers, 
--                    improve product recommendations, and maximize revenue through targeted marketing.


--9) What is the monthly sales trend ?
select * from sales_report

select 
 year (purchase_date) as years, 
 month(purchase_date) as months,
 format(sum(price*quantity), 'c0', 'en-in') as month_sales,
 sum(quantity) as total_quantity_sold
 from sales_report
 group by year (purchase_date), month(purchase_date)
 order by month(purchase_date)

-- FINDINGS:-
-- Business Problem :Sales fluctuation was unnoticed 
-- Business Impact  : Tracking sales trends over time helps the business detect seasonality, 
--                    identify sudden drops or spikes, adjust inventory levels, plan marketing 
--                    campaigns, and make data-driven decisions to stabilize and grow revenue.

--10) Are certain gender buying more specific product categories ?
select * from sales_report

--Way1
select gender, product_category, count (product_category) as Total_purchase 
from sales_report
group by gender, product_category 
order by gender

--Way2 

select * from 
(
select gender, product_category
from sales_record
) as sales_table

pivot 
(
count (gender) 
for gender in  ([M], [F])
)
as pivot_table
order by product_category

-- FINDINGS:-
-- Business Problem :Gender based product preference
-- Business Impact  : Identifying gender-based product preferences helps the business 
--                    create targeted marketing campaigns, design gender-specific offers, 
--                    optimize inventory, and improve customer engagement and sales.