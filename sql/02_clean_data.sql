-- Clean the raw data so numeric columns can be used in queries
-- Run this ONCE, right after importing the CSV. To re-run it, drop and
-- re-import the table first (see 01_create_table.sql), because ADD COLUMN
-- below fails if main_category already exists.
USE amazon_sales;
SET SQL_SAFE_UPDATES = 0;

-- Keep only digits and the decimal point in prices (removes the rupee symbol and commas)
UPDATE amazon_data
SET discounted_price = REGEXP_REPLACE(discounted_price, '[^0-9.]', ''),
    actual_price     = REGEXP_REPLACE(actual_price, '[^0-9.]', '');

-- Convert "64%" to 0.64
UPDATE amazon_data
SET discount_percentage = REPLACE(discount_percentage, '%', '') / 100;

-- Remove commas from rating counts
UPDATE amazon_data
SET rating_count = REPLACE(rating_count, ',', '');

-- Fix the invalid rating value ('|') and empty rating counts
UPDATE amazon_data SET rating = NULL WHERE rating = '|';
UPDATE amazon_data SET rating_count = NULL WHERE rating_count = '';

-- Convert columns to proper numeric types
ALTER TABLE amazon_data
    MODIFY discounted_price     DECIMAL(10,2),
    MODIFY actual_price         DECIMAL(10,2),
    MODIFY discount_percentage  DECIMAL(4,2),
    MODIFY rating               DECIMAL(2,1),
    MODIFY rating_count         INT;

-- Add a main category (the text before the first '|')
ALTER TABLE amazon_data ADD COLUMN main_category VARCHAR(100);
UPDATE amazon_data SET main_category = SUBSTRING_INDEX(category, '|', 1);

SET SQL_SAFE_UPDATES = 1;
