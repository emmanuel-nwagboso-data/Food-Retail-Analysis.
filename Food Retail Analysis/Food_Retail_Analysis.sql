select version();

CREATE DATABASE food_retail;
USE food_retail;

Create TABLE grocery_raw(
	transaction_id INT auto_increment primary KEY,
    customer_id INT,
    store_name varchar(50),
    transaction_date DATE,
    aisle varchar(50),
    product_name varchar(50),
    quantity decimal(4,1),
    unit_price DECIMAL (8,2),
    total_amount DECIMAL(10,2),
    discount_amount decimal(10,2),
    final_amount decimal(10,2),
    loyalty_points int
  );
  
  describe grocery_raw;
  
  select count(*) as total_rows from grocery_raw;
  
  select count(*) from grocery_raw;
  select * from grocery_raw LIMIT 10;
  
  SELECT COUNT(*) AS blank_stores
  from grocery_raw
  where store_name is null or trim(store_name)='';
  
  -- list the stores:
  select distinct store_name from grocery_raw order by store_name;
  
  -- LIST AISLES AND PRODUCTS:
  select distinct aisle from grocery_raw order by aisle;
  select distinct product_name from grocery_raw order by product_name;
  
  -- CHECK THE DATE RANGE:
  Select min(transaction_date) as first_date,
	 max(transaction_date) as last_date
  from grocery_raw; 
  
  -- GET THE HEADLINE NUMBERS:
  Select count(*)	as transactions,
	count(distinct customer_id) as customers,
    sum(final_amount) 	as revenue,
    avg(final_amount)	as average_transaction
    from grocery_raw;
   
   -- FIND THE SMALLEST AND LARGEST VALUES:
   select min(final_amount) as lowest_final,
		  max(final_amount) as highest_final,
          min(unit_price) as lowest_price,
          max(unit_price) as highest_price
		from grocery_raw;
        
	-- LOOK AT THE NEGATIVE AMOUNTS 
    select*from grocery_raw
    where final_amount < 0
    order by final_amount;
    
-- COUNT HOW MANY AISLES EACH PRODUCT APPEARS IN.
select product_name,
	count(distinct aisle) as aisles_used
    from grocery_raw
    group by product_name
    order by product_name;
    
-- CHECK FOR DUPLICATE ROWS
select customer_id, store_name, transaction_date, product_name,
	quantity, unit_price, COUNT(*) as times
from grocery_raw
group by customer_id, store_name, transaction_date, product_name,
	quantity, unit_price
Having Count(*)>1;

-- CREATE THE CLEAN TABLE

CREATE TABLE grocery_clean as
select transaction_id,
	customer_id,
    coalesce(nullif(trim(store_name),''),'unknown') as store_name,
    transaction_date,
    aisle,
    product_name,
    CAST(quantity as unsigned) as quantity,
    unit_price,
    total_amount,
    discount_amount,
    final_amount,
    loyalty_points,
    case when discount_amount>total_amount then 1 else 0 end
		as discount_error_flag
	from grocery_raw;
    
    

-- ADD A PRIMARY KEY:
alter table grocery_clean add primary key(transaction_id);


-- LET US VERIFY THE CLEANING
select count(*) as total_rows,
	sum(store_name='unknown')	as unknown_stores,
    sum(discount_error_flag)	as flagged_rows
from grocery_clean;


-- LET US BUILD THE TABLES

-- CREATE THE STORE TABLE:

create table dim_store(
	store_id int auto_increment primary key,
    store_name varchar(50) not null
);
insert into dim_store(store_name)
select distinct product_name from grocery_clean order by product_name;

 select distinct store_name from grocery_clean order by store_name;
 
 -- CREATE THE PRODUCT TABLE:
 create table dim_product (
	product_id INT auto_increment PRIMARY KEY, 
    product_name varchar(50) not null
);
insert into dim_product (product_name)
select distinct product_name from grocery_clean order by product_name;

select distinct product_name from grocery_clean order by product_name;

-- CREATE THE AISLE TABLE
create table dim_aisle(
	aisle_id int auto_increment primary key,
    aisle_name varchar(50) NOT NULL
);

SELECT * FROM food_retail.grocery_clean;


-- CREATE THE SALES(FACT) TABLE WITH JOINS:
create table fact_sales as 
select g.transaction_id,
	g.customer_id,
    s.store_id,
    p.product_id,
    a.aisle_id,
    g.transaction_date,
    g.quantity,
    g.unit_price,
    g.total_amount,
    g.discount_amount,
    g.final_amount,
    g.loyalty_points,
    g.discount_error_flag
from grocery_clean g
join dim_store s on g.store_name = s.store_name
join dim_product p on g.product_name = p.product_name
join dim_aisle a on g.aisle = a.aisle_name;

alter table fact_sales add primary key (transaction_id);


-- CHECK NOTHING WAS LOST
select count(*) from fact_sales;
select count(*) from dim_store;
select count(*) from dim_product;
select count(*) from dim_aisle;

-- REMOVE THE BROKEN TABLES
use food_retail;
drop view if exists vw_sales_detail;
drop view if exists fact_sales;
drop view if exists dim_store;
drop view if exists dim_aisle;

-- CHECK GROCERY_CLEAN IS HEALTHY BEFORE REBUILDING:
select count(*) as total_rows,
		count(distinct store_name) as stores,
        count(distinct product_name) as products,
        count(distinct aisle) as aisles
from grocery_clean;

-- RECREATE THE STORE TABLE
create table dim_store (
	store_id int auto_increment primary key,
    store_name varchar(50) not null
);
insert into dim_store(store_name)
select distinct store_name from grocery_clean order by store_name;


select count(*) from dim_store;

use food_retail;
drop view if exists vw_sales_detail;
drop view if exists fact_sales;
drop view if exists dim_store;
drop view if exists dim_aisle;

select count(*) as total_rows,
		count(distinct store_name) as stores,
        count(distinct product_name) as products,
        count(distinct aisle) as aisles
from grocery_clean;

create table dim_store (
	store_id int auto_increment primary key,
    store_name varchar(50) not null
);

use food_retail;
drop view if exists vw_sales_detail;
drop view if exists fact_sales;
drop view if exists dim_store;
drop view if exists dim_aisle;

show tables;

drop table if exists fact_sales;
drop table if exists dim_store;
drop table if exists dim_product;
drop table if exists dim_aisle;

show tables;

create table dim_store (
	store_id int auto_increment primary key,
    store_name varchar(50) not null
);
insert into dim_store(store_name)
select distinct store_name from grocery_clean order by store_name;

select count(*) from dim_store;

show tables;

 -- CREATE THE PRODUCT TABLE:
 create table dim_product (
	product_id INT auto_increment PRIMARY KEY, 
    product_name varchar(50) not null
);
insert into dim_product (product_name)
select distinct product_name from grocery_clean order by product_name;

select count(*) from dim_product;

show tables;

-- CREATE THE AISLE TABLE
create table dim_aisle(
	aisle_id int auto_increment primary key,
    aisle_name varchar(50) NOT NULL
);
insert into dim_aisle (aisle_name)
select distinct aisle from grocery_clean order by aisle;

select count(*) from dim_aisle;


-- CREATE THE SALES(FACT) TABLE WITH JOINS:
create table fact_sales as 
select g.transaction_id,
	g.customer_id,
    s.store_id,
    p.product_id,
    a.aisle_id,
    g.transaction_date,
    g.quantity,
    g.unit_price,
    g.total_amount,
    g.discount_amount,
    g.final_amount,
    g.loyalty_points,
    g.discount_error_flag
from grocery_clean g
join dim_store s on g.store_name = s.store_name
join dim_product p on g.product_name = p.product_name
join dim_aisle a on g.aisle = a.aisle_name;

alter table fact_sales add primary key (transaction_id);

select count(*) from fact_sales;

show tables;


-- CREATE THE SALES(FACT) TABLE WITH JOINS:
create view vw_sales_detail as 
select f.transaction_id,
	f.customer_id,
    s.store_name,
    p.product_name,
    a.aisle_name,
    f.transaction_date,
    f.quantity,
    f.unit_price,
    f.total_amount,
    f.discount_amount,
    f.final_amount,
    f.loyalty_points,
    f.discount_error_flag
from fact_sales f
join dim_store s on f.store_id = s.store_id
join dim_product p on f.product_id = p.product_id
join dim_aisle a on f.aisle_id = a.aisle_id;

select*from vw_sales_detail;

show tables;



drop view if exists vw_sales_deatil;

show tables;

select*from vw_sales_detail;


select count(*) from vw_sales_detail;


show tables;

SELECT * FROM vw_sales_detail;

-- BUSINESS QUESTION


-- 1. WHAT ARE THE HEADLINE NUMBER?
select count(*) 		as transactios,
	count(distinct customer_id) as customers,
    round(sum(final_amount),2) as revenue,
    round(avg(final_amount),2) as avg_transaction_value,
    round(sum(discount_amount),2) as total_discounts,
    sum(loyalty_points) as total_loyalty_points
from vw_sales_detail
where discount_error_flag=0;

-- 2. WHICH STORE EARN THE MOST ?

select store_name,
	count(*) 	as transactions,
    round(sum(final_amount),2) as revenue,
    round(avg(final_amount),2) as avg_trandaction_value
from vw_sales_detail
where discount_error_flag=0
group by store_name
order by revenue desc;

-- 3. Which products earn the most , and which sells the most units?

select product_name,
	sum(quantity) as units_sold,
    round(sum(final_amount),2) as revenue
from vw_sales_detail
where discount_error_flag=0
group by product_name
order by revenue desc;

-- 4. WHICH AISLES EARN THE MOST?
select aisle_name,
	round(sum(final_amount),2) as revenue,
    count(*) as transactions
from vw_sales_detail
where discount_error_flag=0
group by aisle_name
order by revenue desc;

-- 5 HOW DOES REVENUE CHNAGE BY MONTH?
select date_format(transaction_date, '%Y-%m') as month,
	round(sum(final_amount),2) 	as revenue,
    count(*) 	as transactions
from vw_sales_detail
where discount_error_flag=0
group by month
order by month limit 10;

-- 6. WHICH STORES GIVE THE BIGGEST DISCOUNTS( AS A PERCENTAGE OF SALES)? CONDITIONS AND SEGMENTS

select store_name,
	round(sum(discount_amount),2) as discount_given,
    round(sum(discount_amount) / sum(total_amount)*100,2)
		as discount_rate_pct
from vw_sales_detail
where discount_error_flag=0
group by store_name
order by discount_rate_pct desc;

-- 7. WHICH DAY OF THE WEAK IS BUSIEST?
select dayname(transaction_date) as weekday,
	count(*) as transactions,
    round(Sum(final_amount),2) as revenue
from vw_sales_detail
where discount_error_flag=0
group by weekday, dayofweek(transaction_date)
order by dayofweek(transaction_date);

-- 8 HOW DO DISCOUNT LEVELS AFFECT THE SIZE OF A TRANSACTION?
select case 
			when discount_amount =0 then '1. No discount'
            when discount_amount / total_amount < 0.10 then '2. under 10%'
            when discount_amount/ total_amount < 0.25 then '3. 10% to 25%'
            else '4. over 25%'
		end as discount_band,
        count(*)					as transactions,
        round(avg(total_amount),2) as avg_basket_before_discount
	from vw_sales_detail
    where discount_error_flag=0
    group by discount_band
    order by discount_band;
    
    -- 9. WHO ARE THE TOP 10 CUSTOMERS BY SPEND?
    select customer_id,
			count(*)		as visits,
            round(sum(final_amount),2) as total_spent,
            sum(loyalty_points)		as loyalty_points
	from vw_sales_detail
    where discount_error_flag =0
    group by customer_id
    order by total_spent desc
    limit 10;
    
    -- 10. HOW MANY CUSTOMERS ARE ONE TIME AND HOW MANY ARE REPEAT?
    select case when visits = 1 then 'one-time' else 'repeat' end
				as customer_type,
                count(*) as customers
		from (select customer_id, count(*) as visits
				from vw_sales_detail
                where discount_error_flag =0
                group by customer_id) as t
		group by customer_type;
	
    -- 11. WHAT IS THE MONTH_ON_MONTH REVENUE GROWTH?
    With monthly as (
			select date_format(transaction_date, '%Y-%m') as month,
					sum(final_amount) as revenue
				from vw_sales_detail
                where discount_error_flag=0
                group by month
			)
            select month,
					round(revenue,2) as revenue,
                    round(lag(revenue) over (order by month),2) as previous_month,
                    round((revenue-lag(revenue) over (order by month))
							/lag(revenue) over (order by month) * 100, 1)
                            as growth_pct
					from monthly
                    order by month;
                    
-- 12. WHAT ARE THE TOP 3 PRODUCTS IN EACH STORE?
		with ranked as (
			select store_name,
					product_name,
                    round(sum(final_amount),2) as revenue,
                    rank() over (partition by store_name
								order by sum(final_amount) desc) as rnk
		from vw_sales_detail
        where discount_error_flag=0
        group by store_name, product_name
	)
    select store_name, product_name, revenue, rnk
    from ranked
    where rnk <= 3
    order by store_name, rnk;
    
    -- 13. WHAT IS THE RUNNING(CUMULATIVE) REVENUE BY MONTH?
    with monthly as (
			select date_format(transaction_date, '%Y-%M') AS MONTH,
				sum(final_amount) as revenue
			from vw_sales_detail
            where discount_error_flag = 0
            group by month
		)
        select month,
				round(revenue,2) as revenue,
                round(sum(revenue) over (order by month),2) as running_total
			from monthly
            order by month;
            
-- 14. HOW MUCH DID THE 13 FLAGGED ROWS DISTORT THE PICTURE?
		select discount_error_flag,
			count(*)					as rows_count,
            round(sum(final_amount),2) as final_amount_sum
		from vw_sales_detail
        group by discount_error_flag;
        
        show databases;