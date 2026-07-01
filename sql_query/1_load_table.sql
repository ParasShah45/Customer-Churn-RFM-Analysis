
-- STEP 1: Create Database + load Data

CREATE DATABASE IF NOT EXISTS ecommerce_churn;
USE ecommerce_churn;

-- check
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT CustomerID) AS total_customers
FROM ecommerce_churn;

