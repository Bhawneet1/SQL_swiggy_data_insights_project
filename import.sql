create database if not exists project;
use project;

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;

CREATE TABLE swiggy_data (
    state VARCHAR(50),
    city VARCHAR(50),
    order_date VARCHAR(20),
    restaurant_name VARCHAR(150),
    location VARCHAR(150),
    category VARCHAR(100),
    dish_name VARCHAR(150),
    price_inr DECIMAL(8,2),
    rating DECIMAL(3,2),
    rating_count INT
);

UPDATE swiggy_data
SET order_date = STR_TO_DATE(order_date, '%m/%d/%Y');

ALTER TABLE swiggy_data
MODIFY order_date DATE;

select 
	*
from 
	swiggy_data;