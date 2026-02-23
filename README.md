# SQL Swiggy Data Insights Project

## Overview
This project aims to provide insights into Swiggy's data using SQL analytics techniques. The primary goal is to analyze food delivery data to understand trends, user behavior, and operational efficiencies.

## Data Schema
The database contains several tables, including but not limited to:
- **Users**: Information about customers including user_id, name, email, and phone number.
- **Orders**: Records of all orders placed, with fields such as order_id, user_id, restaurant_id, order_status, and order_date.
- **Restaurants**: Details about various restaurants, including restaurant_id, name, location, and cuisine_type.
- **Payments**: Data regarding payment transactions, capturing payment_id, order_id, payment_method, amount, and payment_status.

## Features
- Data analysis on user trends.
- Insights generation about restaurant performance.
- Reporting on payment methods and success rates.
- Visualization of delivery times across different regions.

## Setup Instructions
To set up this project locally, follow these steps:
1. Clone the repository:
   ```bash
   git clone https://github.com/Bhawneet1/SQL_swiggy_data_insights_project.git
   ```
2. Navigate to the project directory:
   ```bash
   cd SQL_swiggy_data_insights_project
   ```
3. Prepare your SQL environment (e.g., MySQL, PostgreSQL) and set up the database using the provided schema.
4. Import the data files into your database.
5. Run the SQL queries available in the `queries` directory to start generating insights.

## SQL Analytics Queries
The project includes various SQL queries such as:
- **Top 10 Restaurants by Order Count**:
   ```sql
   SELECT restaurant_id, COUNT(order_id) as order_count
   FROM Orders
   GROUP BY restaurant_id
   ORDER BY order_count DESC
   LIMIT 10;
   ```
- **Monthly Revenue Overview**:
   ```sql
   SELECT DATE_FORMAT(order_date, '%Y-%m') as month, SUM(amount) as revenue
   FROM Orders
   JOIN Payments ON Orders.order_id = Payments.order_id
   WHERE Payments.payment_status = 'Successful'
   GROUP BY month
   ORDER BY month;
   ```

Feel free to explore different queries and modify them to fit your analysis needs.
