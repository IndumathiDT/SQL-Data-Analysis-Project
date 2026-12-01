-- Create the table for the raw Amazon sales data
CREATE DATABASE
IF NOT EXISTS amazon_sales;
USE amazon_sales;

CREATE TABLE amazon_data
(
    product_id VARCHAR(20),
    product_name TEXT,
    category TEXT,
    discounted_price VARCHAR(20),
    actual_price VARCHAR(20),
    discount_percentage VARCHAR(10),
    rating VARCHAR(10),
    rating_count VARCHAR(20),
    about_product TEXT,
    user_id TEXT,
    user_name TEXT,
    review_id TEXT,
    review_title TEXT,
    review_content TEXT,
    img_link TEXT,
    product_link TEXT
);

-- Then import data/amazon.csv into this table
-- (e.g. MySQL Workbench: right-click table > Table Data Import Wizard)