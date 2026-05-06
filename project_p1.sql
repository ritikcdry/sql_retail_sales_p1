-- create database sql_project_p1;
USE sql_project_p1;
-- Create Table
DROP TABLE IF EXISTS retail_sales;
CREATE TABLE retail_sales(
    transactions_id INT NOT NULL,
    sale_date DATE, 
    sale_time TIME,
    customer_id INT, 
    gender VARCHAR(20), 
    age INT, 
    category VARCHAR(35),
    quantity INT,
    price_per_unit FLOAT,
    cogs FLOAT,
    total_sale FLOAT
);

show variables like 'secure_file_priv';
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/data1.csv'
INTO TABLE retail_sales
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    @transactions_id,
    @sale_date, 
    @sale_time, 
    @customer_id,
    @gender, 
    @age, 
    @category, 
    @quantity, 
    @price_per_unit,
    @cogs, 
    @total_sale
)
SET
    transactions_id = NULLIF(@transactions_id, ''),
    sale_date 		= NULLIF(@sale_date, ''),
    sale_time 		= NULLIF(@sale_time, ''),
    customer_id 	= NULLIF(@customer_id, ''),
    gender 			= NULLIF(@gender, ''),
    age 			= NULLIF(@age, ''),
    category 		= NULLIF(@category, ''),
    quantity 		= NULLIF(@quantity, ''),
    price_per_unit 	= NULLIF(@price_per_unit, ''),
    cogs 			= NULLIF(@cogs, ''),
    total_sale      = NULLIF(@total_sale, '');

select count(*) from retail_sales;
--
select *
from retail_sales
where 
transactions_id is null
or
sale_date is null
or
sale_time is null
or
customer_id is null
or
gender is null
or
age is null
or
category is null
or
quantity is null
or
price_per_unit is null
or
cogs is null
or
total_sale is null;   
--
delete from retail_sales
where 
transactions_id is null
or
sale_date is null
or
sale_time is null
or
customer_id is null
or
gender is null
or
age is null
or
category is null
or
quantity is null
or
price_per_unit is null
or
cogs is null
or
total_sale is null;   

-- Data Exploration
-- How many sales we have?
select count(*) as total_sale from retail_sales;
-- How many unique customer we have?
select count(distinct customer_id) as total_customer from retail_sales;
select distinct category as total_category from retail_sales;

-- Data Analysis & Business Key Problems & Answers
-- My Analysis & Findings
-- Q.1 Write a sql query to retrieve all columns for sales made on '2022-11-05'
select *
from retail_sales 
where sale_date = '2022-11-05';
-- Q.2 Write a sql query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than and equal to 4 in the month of Nov-2022
select * 
from retail_sales
where category = 'Clothing'
and quantity >=4
and year(sale_date) = 2022
and month(sale_date) = 11;
-- Q.3 Write a sql query to calculate the total sales (total_sale) for each category. 
select category, 
sum(total_sale) as net_sale,
count(*) as total_orders
from retail_sales
group by 1;
-- Q.4 Write a sql query to find the average age of customers who purchased items from the 'Beauty' category. 
select category, round(avg(age),2) as avg_age
from retail_sales
where category = 'Beauty';
-- Q.5 Write a sql query to find all transactions where the total_sale is greater than 1000. 
select * 
from retail_sales
where total_sale > 1000;
-- Q.6 Write a sql query to find the total number of transactions (transaction_id) made by each gender in each category. 
select category, gender,
count(*) as total_transactions
from retail_sales
group by category,
gender
order by 1;
-- Important Question
-- Q.7 Write a sql query to calculate the average sale for each month. Find out best selling month in each year.
select 
year,
month,
avg_sale
from
(select 
year(sale_date) as year,
month(sale_date) as month,
avg(total_sale) as avg_sale,
rank() over(partition by year(sale_date) order by avg(total_sale) desc) as ranks
from retail_sales
group by 1,2
) as t1
where ranks = 1;
-- Q.8 Write a sql query to find the top 5 customers based on the highest total sales
select 
customer_id,
sum(total_sale) as total_sales
from retail_sales
group by 1
order by 2 desc
limit 5;
-- Q.9 Write a sql query to find the number of unique customers who purchsed items for each category. 
select
category, 
count(distinct customer_id) as customer
from retail_sales
group by 1;
-- Q.10 write a sql query to create each shift and number of orders (example Morning <=12, Afternoon Between 12 & 17, Evening >17). 
with hourly_sale
as
(
select *,
case
when hour(sale_time) <= 12 then 'Morning'
when hour(sale_time) between 12 and 17 then 'Afternoon'
else 'Evening'
end as shift
from retail_sales
)
select 
shift,
count(*) as total_orders
from hourly_sale
group by shift;
-- End of Project