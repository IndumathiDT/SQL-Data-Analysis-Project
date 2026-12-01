USE amazon_sales;

-- 1. View all data
SELECT *
FROM amazon_data;

-- 2. Products with discounted price below 500
SELECT *
FROM amazon_data
WHERE discounted_price < 500;

-- 3. Products with discount of 50% or more
SELECT *
FROM amazon_data
WHERE discount_percentage >= 0.5;

-- 4. Products with "Cable" in the name
SELECT *
FROM amazon_data
WHERE product_name LIKE '%Cable%';

-- 5. Price difference (actual - discounted) per product
SELECT product_id, product_name,
    actual_price - discounted_price AS price_difference
FROM amazon_data
ORDER BY price_difference DESC;

-- 6. Reviews mentioning "fast charging"
SELECT product_name, review_content
FROM amazon_data
WHERE review_content LIKE '%fast charging%';

-- 7. Discount between 20% and 40%
SELECT *
FROM amazon_data
WHERE discount_percentage BETWEEN 0.2 AND 0.4;

-- 8. Actual price above 1000 with rating 4 or above
SELECT *
FROM amazon_data
WHERE actual_price > 1000 AND rating >= 4;

-- 9. Discounted price ending in 9
SELECT *
FROM amazon_data
WHERE discounted_price % 10 = 9;

-- 10. Reviews with negative wording
SELECT product_name, review_content
FROM amazon_data
WHERE review_content LIKE '%worst%'
    OR review_content LIKE '%waste%'
    OR review_content LIKE '%poor%'
    OR review_content LIKE '%not good%';

-- 11. Products in the Accessories category
SELECT *
FROM amazon_data
WHERE category LIKE '%Accessories%';