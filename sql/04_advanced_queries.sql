USE amazon_sales;

-- The raw file has 1,465 rows but only 1,351 unique product_ids: the same
-- product appears once per reviewer. Queries 1 and 3 first collapse the data
-- to one row per product so a product is never listed or counted twice.
-- (A few product_ids have slightly different prices across their rows, so
-- MAX() is used to pick one value.)

-- 1. Top 5 most discounted products in each main category
--    ROW_NUMBER with a product_id tiebreaker gives exactly 5 rows per category
--    (RANK would return more than 5 when discounts tie).
WITH
    UniqueProducts
    AS
    (
        SELECT product_id, main_category,
            MAX(discount_percentage) AS discount_percentage
        FROM amazon_data
        GROUP BY product_id, main_category
    ),
    ProductDiscounts
    AS
    (
        SELECT product_id, main_category, discount_percentage,
            ROW_NUMBER() OVER (PARTITION BY main_category
                               ORDER BY discount_percentage DESC, product_id) AS discount_rank
        FROM UniqueProducts
    )
SELECT product_id, main_category, discount_percentage, discount_rank
FROM ProductDiscounts
WHERE discount_rank <= 5
ORDER BY main_category, discount_rank;

-- 2. Share of highly rated products (rating >= 4.5) per main category
--    Row level (matches the Key Findings tables in the README).
SELECT main_category,
    COUNT(*) AS total_products,
    SUM(CASE WHEN rating >= 4.5 THEN 1 ELSE 0 END) AS highly_rated,
    ROUND(SUM(CASE WHEN rating >= 4.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS highly_rated_pct
FROM amazon_data
GROUP BY main_category
ORDER BY highly_rated_pct DESC;

-- 3. Each product's share of its category's total listed (discounted) price
WITH
    UniqueProducts
    AS
    (
        SELECT product_id, main_category,
            MAX(discounted_price) AS discounted_price
        FROM amazon_data
        GROUP BY product_id, main_category
    ),
    CategoryTotals
    AS
    (
        SELECT main_category, SUM(discounted_price) AS category_total
        FROM UniqueProducts
        GROUP BY main_category
    )
SELECT u.product_id, u.main_category, u.discounted_price,
    ROUND(u.discounted_price * 100.0 / c.category_total, 2) AS price_share_pct
FROM UniqueProducts u
    JOIN CategoryTotals c ON u.main_category = c.main_category
ORDER BY u.main_category, price_share_pct DESC;
