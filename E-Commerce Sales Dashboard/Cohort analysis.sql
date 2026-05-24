CREATE DATABASE ecommerce_dashboard;
USE ecommerce_dashboard;
CREATE TABLE amazon_sales (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_category VARCHAR(255),
    product_description TEXT,
    price_dollar DECIMAL(10,2),
    number_of_reviews INT,
    shipment VARCHAR(100),
    order_date DATE
);
SELECT * FROM amazon_sales;
DROP TABLE amazon_sales;
DROP TABLE amazon_combined_data;
DROP TABLE amazon_combined_data;
CREATE TABLE amazon_combined_data (
    product_category TEXT,
    product_description TEXT,
    price_dollar DOUBLE,
    number_of_reviews INT,
    shipment TEXT,
    order_date TEXT
);
SET GLOBAL local_infile = 1;
SHOW GLOBAL VARIABLES LIKE 'local_infile';

LOAD DATA LOCAL INFILE 'C:/Users/vsand/Downloads/Amazon_Combined_Data.csv'
INTO TABLE amazon_combined_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(product_category,
 product_description,
 price_dollar,
 number_of_reviews,
 shipment,
 order_date);
 SELECT COUNT(*) FROM amazon_combined_data;
 SELECT * 
FROM amazon_combined_data
LIMIT 10;

ALTER TABLE amazon_combined_data
ADD COLUMN formatted_date DATE;
SET SQL_SAFE_UPDATES = 0;
UPDATE amazon_combined_data
SET formatted_date =
STR_TO_DATE(order_date, '%d-%m-%Y');

ALTER TABLE amazon_combined_data
ADD COLUMN order_month VARCHAR(7);
UPDATE amazon_combined_data
SET order_month =
DATE_FORMAT(formatted_date, '%Y-%m');

SELECT formatted_date, order_month
FROM amazon_combined_data
LIMIT 10;

CREATE TABLE cohort_analysis AS
SELECT
    product_category,
    order_month,

    MIN(order_month)
    OVER(PARTITION BY product_category)
    AS cohort_month,

    price_dollar,
    number_of_reviews

FROM amazon_combined_data;

SELECT * 
FROM cohort_analysis
LIMIT 20;
ALTER TABLE cohort_analysis
ADD COLUMN cohort_index INT;

UPDATE cohort_analysis
SET cohort_index =
TIMESTAMPDIFF(
    MONTH,
    STR_TO_DATE(CONCAT(cohort_month, '-01'), '%Y-%m-%d'),
    STR_TO_DATE(CONCAT(order_month, '-01'), '%Y-%m-%d')
);

SELECT
product_category,
cohort_month,
order_month,
cohort_index
FROM cohort_analysis
LIMIT 20;

SELECT
    cohort_month,
    cohort_index,
    SUM(price_dollar) AS total_sales,
    SUM(number_of_reviews) AS total_reviews
FROM cohort_analysis
GROUP BY cohort_month, cohort_index
ORDER BY cohort_month, cohort_index;