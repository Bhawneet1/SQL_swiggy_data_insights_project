-- Data Validation & Cleaning
-- NULL check table

select
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS null_state,
	SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS null_city,
	SUM(CASE WHEN order_date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
	SUM(CASE WHEN restaurant_name IS NULL THEN 1 ELSE 0 END) AS null_restaurant_name,
	SUM(CASE WHEN location IS NULL THEN 1 ELSE 0 END) AS null_location,
	SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS null_category,
	SUM(CASE WHEN dish_name IS NULL THEN 1 ELSE 0 END) AS null_dish_name,
	SUM(CASE WHEN price_inr IS NULL THEN 1 ELSE 0 END) AS null_price_inr,
	SUM(CASE WHEN rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
	SUM(CASE WHEN rating_count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;

-- No null value as all 0

select * from swiggy_data;
-- Blank or Empty String
select
	*
from 
	swiggy_data
where 
	state='' OR city='' OR restaurant_name='' OR location ='' OR category = '' OR dish_name='';
    
-- no record therefore all entries are filled

-- duplicate detection
SELECT
    state,
    city,
    order_date,
    restaurant_name,
    location,
    category,
    dish_name,
    price_inr,
    rating,
    rating_count,
    COUNT(*) AS cnt
FROM swiggy_data
GROUP BY
    state,
    city,
    order_date,
    restaurant_name,
    location,
    category,
    dish_name,
    price_inr,
    rating,
    rating_count
HAVING COUNT(*) > 1;

-- delete the duplications
WITH cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY state, city, order_date, restaurant_name,
                            location, category, dish_name, price_inr,
                            rating, rating_count
               ORDER BY state
           ) AS rn
    FROM swiggy_data
)
DELETE s
FROM swiggy_data s
JOIN cte c
  ON s.state <=> c.state
 AND s.city <=> c.city
 AND s.order_date <=> c.order_date
 AND s.restaurant_name <=> c.restaurant_name
 AND s.location <=> c.location
 AND s.category <=> c.category
 AND s.dish_name <=> c.dish_name
 AND s.price_inr <=> c.price_inr
 AND s.rating <=> c.rating
 AND s.rating_count <=> c.rating_count
WHERE c.rn > 1;
-- delete from cte where rn>1; not allowed in mysql
 
-- Remove the redundancy from the table 
-- dimensional reduction using star schema fact in center and dimensions at the edges 
-- dimension tables
create table dim_date(
	date_id INT auto_increment PRIMARY KEY,-- first 1 and increment by 1
    FULL_Date Date,
    YEAR INT,
    MONTH INT,
    MONTH_Name varchar(20),
    Quarter INT,
    Day INT,
    Week INT
)

select * from dim_date;

CREATE TABLE dim_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    state VARCHAR(100),
    city VARCHAR(100),
    location VARCHAR(200)
);

CREATE TABLE dim_restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(200)
);

CREATE TABLE dim_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category VARCHAR(200)
);

CREATE TABLE dim_dish (
    dish_id INT AUTO_INCREMENT PRIMARY KEY,
    dish_name VARCHAR(200)
);

CREATE TABLE fact_swiggy_orders (
	-- primary key for fact
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    
	-- all the numerical columns
    date_id INT,
    price_inr DECIMAL(10,2),
    rating DECIMAL(4,2),
    rating_count INT,
    
	-- all the foreign keys
    location_id INT,
    restaurant_id INT,
    category_id INT,
    dish_id INT,

    FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
    FOREIGN KEY (restaurant_id) REFERENCES dim_restaurant(restaurant_id),
    FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
    FOREIGN KEY (dish_id) REFERENCES dim_dish(dish_id)
);

select * from fact_swiggy_orders;

-- insert data in tables

INSERT INTO dim_date
(Full_Date, Year, Month, Month_Name, Quarter, Day, Week)
SELECT DISTINCT
    order_date,
    YEAR(order_date),
    MONTH(order_date),
    MONTHNAME(order_date),
    QUARTER(order_date),
    DAY(order_date),
    WEEK(order_date)
FROM swiggy_data
WHERE order_date IS NOT NULL;

select * from dim_date;

INSERT INTO dim_location (state,city,location)
select distinct
	state,
    city,
    location
from swiggy_data;

select * from dim_location;

INSERT INTO dim_restaurant (restaurant_name)
SELECT DISTINCT restaurant_name
FROM swiggy_data
WHERE restaurant_name IS NOT NULL;

SELECT * FROM dim_restaurant;

INSERT INTO dim_category (category)
SELECT DISTINCT category
FROM swiggy_data
WHERE category IS NOT NULL;

SELECT * FROM dim_category;


INSERT INTO dim_dish (dish_name)
SELECT DISTINCT dish_name
FROM swiggy_data
WHERE dish_name IS NOT NULL;

SELECT * FROM dim_dish;

INSERT INTO fact_swiggy_orders
(
    date_id,
    price_inr,
    rating,
    rating_count,
    location_id,
    restaurant_id,
    category_id,
    dish_id
)
SELECT
    d.date_id,
    s.price_inr,
    s.rating,
    s.rating_count,
    l.location_id,
    r.restaurant_id,
    c.category_id,
    di.dish_id
FROM swiggy_data s

JOIN dim_date d
    ON s.order_date = d.full_date

JOIN dim_location l
    ON s.state = l.state
   AND s.city = l.city
   AND s.location = l.location

JOIN dim_restaurant r
    ON s.restaurant_name = r.restaurant_name

JOIN dim_category c
    ON s.category = c.category

JOIN dim_dish di
    ON s.dish_name = di.dish_name;


select * from fact_swiggy_orders f
JOIN dim_date d on f.date_id = d.date_id
JOIN dim_location l on f.location_id = l.location_id
JOIN dim_restaurant r on f.restaurant_id = r.restaurant_id
JOIN dim_category c on f.category_id = c.category_id
JOIN dim_dish di on f.dish_id = di.dish_id; 


-- KPIs
-- Total orders
select count(*) as total_orders
from fact_swiggy_orders;


select * from fact_swiggy_orders;


-- Total Revenue (INT Million)
select format(sum(cast(price_inr,float))) as total_revenue
from fact_swiggy_orders;

SELECT
CONCAT(
    FORMAT(SUM(price_inr)/1000000, 2),
    ' INR Million'
) AS total_revenue
FROM fact_swiggy_orders;


-- Average dish price
SELECT
CONCAT(
    FORMAT(AVG(price_inr), 2),
    ' INR'
) AS Average_revenue
FROM fact_swiggy_orders;

-- Average Rating
select
avg(rating) as Average_rating
from fact_swiggy_orders;

-- Deep Dive Analysis
-- Monthly Order Trends
select 
	d.year,
    d.month,
    d.month_name,
    count(*) as total_orders
from
	fact_swiggy_orders f
join 
	dim_date d
ON f.date_id = d.date_id
Group by
d.year,
d.MONTH,
d.MONTH_Name
order by count(*) desc;

-- Total Revenue trend per month
select 
	d.year,
    d.month,
    d.month_name,
    sum(price_inr) as total_revenue_per_month
from fact_swiggy_orders f
join dim_date d 
on f.date_id = d.date_id
group by 
	d.year,
    d.month,
    d.month_name
order by 
	sum(price_inr) desc;
    
    
-- Quaterly trend
select 
	d.year,
    d.Quarter,
    count(*) as total_orders
from fact_swiggy_orders f
join dim_date d
on f.date_id = d.date_id
group by d.year, d.Quarter
order by count(*) desc;


-- yearly trend
select 
	d.year,
    count(*) as total_orders
from fact_swiggy_orders f
join dim_date d
on f.date_id = d.date_id
group by d.year
order by count(*) desc;

-- orders by day of week
SELECT
    DAYNAME(d.full_date) AS day_name,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders f
JOIN dim_date d
    ON f.date_id = d.date_id
GROUP BY
    DAYOFWEEK(d.full_date),
    DAYNAME(d.full_date)
ORDER BY
    DAYOFWEEK(d.full_date);
    
-- top 10 cities by order volume

SELECT
    l.city,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders f
JOIN dim_location l
    ON f.location_id = l.location_id
GROUP BY
    l.city
ORDER BY
    total_orders DESC
LIMIT 10;

SELECT
    l.city,
    COUNT(*) AS total_orders,
    SUM(f.price_inr) AS total_revenue
FROM fact_swiggy_orders f
JOIN dim_location l
    ON f.location_id = l.location_id
GROUP BY
    l.city
ORDER BY
    total_orders DESC
LIMIT 10;

-- revenue contribution by state
select 
	l.state,
    sum(price_inr) as total
from fact_swiggy_orders f
join dim_location l
on f.location_id = l.location_id
group by l.state;


-- top 10 restaurants by order
select
	r.restaurant_name,
    count(*) as total_orders
from fact_swiggy_orders f
join dim_restaurant r
on f.restaurant_id = r.restaurant_id
group by r.restaurant_name
order by count(*) desc
limit 10;

-- top 10 categories by order volume
select 
	c.category,
    count(*) as total_orders
from 
	fact_swiggy_orders f
join 
	dim_category c
on 
	f.category_id = c.category
group by
	c.category
order by 
	count(*) desc
limit 10;

-- most ordered dishes
select
	d.dish_name,
    count(*) as total_orders
from fact_swiggy_orders f
join dim_dish d
on f.dish_id = d.dish_id
group by d.dish_name
order by count(*) desc;

-- cuisine performance(order + avg rating)
select
	c.category,
    count(*) as total_orders,
    avg(f.rating) as avg_rating
from fact_swiggy_orders f
join dim_category c
on f.category_id = c.category_id
group by c.category
order by total_orders desc;
    
    
-- total orders in price range
SELECT
    CASE
        WHEN price_inr < 100 THEN 'Under 100'
        WHEN price_inr BETWEEN 100 AND 199 THEN '100 - 199'
        WHEN price_inr BETWEEN 200 AND 299 THEN '200 - 299'
        WHEN price_inr BETWEEN 300 AND 499 THEN '300 - 499'
        ELSE '500+'
    END AS price_range,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders
GROUP BY price_range
ORDER BY total_orders DESC;

-- Rating count distribution (1-5)
select
	rating,
    count(*) as total_rating_count
from fact_swiggy_orders
group by rating
order by rating desc;