USE amazon_sales;

-- 1. Top 5 most discounted products in each main category
WITH
    ProductDiscounts
    AS
    (
        SELECT product_id, main_category, discount_percentage,
            RANK() OVER (PARTITION BY main_category
                        ORDER BY discount_percentage DESC) AS discount_rank
        FROM amazon_data
    )
SELECT product_id, main_category, discount_percentage
FROM ProductDiscounts
WHERE discount_rank <= 5
ORDER BY main_category, discount_percentage DESC;

-- 2. Share of highly rated products (rating >= 4.5) per main category
SELECT main_category,
    COUNT(*) AS total_products,
    SUM(CASE WHEN rating >= 4.5 THEN 1 ELSE 0 END) AS highly_rated,
    ROUND(SUM(CASE WHEN rating >= 4.5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS highly_rated_pct
FROM amazon_data
GROUP BY main_category
ORDER BY highly_rated_pct DESC;

-- 3. Each product's share of its category's total listed price
WITH
    CategoryTotals
    AS
    (
        SELECT main_category, SUM(discounted_price) AS category_total
        FROM amazon_data
        GROUP BY main_category
    )
SELECT a.product_id, a.main_category, a.discounted_price,
    ROUND(a.discounted_price * 100.0 / c.category_total, 2) AS price_share_pct
FROM amazon_data a
    JOIN CategoryTotals c ON a.main_category = c.main_category
ORDER BY a.main_category, price_share_pct DESC;