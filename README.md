# Amazon Sales Data Analysis using SQL

An end-to-end SQL project that cleans and analyses 1,465 rows of Amazon India product data (1,351 unique products). It covers pricing, discounts, ratings and customer reviews, using MySQL, CTEs and window functions.

## Table of Contents

- [Project Objective](#project-objective)
- [Dataset](#dataset)
- [Tools Used](#tools-used)
- [Project Structure](#project-structure)
- [How to Run](#how-to-run)
- [Data Cleaning](#data-cleaning)
- [Queries](#queries)
- [Key Findings](#key-findings)
- [Data Notes and Limitations](#data-notes-and-limitations)
- [SQL Skills Demonstrated](#sql-skills-demonstrated)
- [Author](#author)

## Project Objective

Use SQL to answer practical e-commerce questions:

- Which products and categories are discounted the most?
- How do prices, discounts and ratings relate?
- What do customer reviews say (for example, mentions of "fast charging" or negative wording)?
- How is the total listed price distributed within each category?

## Dataset

- **Source:** [Amazon Sales Dataset on Kaggle](https://www.kaggle.com/datasets/karkavelrajaj/amazon-sales-dataset) (data scraped from Amazon India)
- **File:** `data/amazon.csv`
- **Size:** 1,465 rows and 16 columns (1,351 unique `product_id` values; a product repeats once per reviewer)
- **Currency:** Indian rupees (₹)

| Column                                        | Description                        |
| --------------------------------------------- | ---------------------------------- |
| `product_id`                                  | Product identifier                 |
| `product_name`                                | Name of the product                |
| `category`                                    | Category path, separated by `\|`   |
| `discounted_price`                            | Price after discount (₹)           |
| `actual_price`                                | Original price before discount (₹) |
| `discount_percentage`                         | Discount applied                   |
| `rating`                                      | Average user rating of the product |
| `rating_count`                                | Number of ratings                  |
| `about_product`                               | Product description                |
| `user_id`, `user_name`                        | Reviewer identifiers               |
| `review_id`, `review_title`, `review_content` | Review details                     |
| `img_link`, `product_link`                    | Image and product page URLs        |

## Tools Used

- MySQL 8
- MySQL Workbench
- VS Code
- Git and GitHub

## Project Structure

```
SQL-Data-Analysis-Amazon/
├── README.md
├── data/
│   └── amazon.csv
└── sql/
    ├── 01_create_table.sql
    ├── 02_clean_data.sql
    ├── 03_basic_queries.sql
    └── 04_advanced_queries.sql
```

## How to Run

1. Install MySQL and MySQL Workbench.
2. Run `sql/01_create_table.sql` to create the `amazon_sales` database and the `amazon_data` table. All columns are text at this stage, because the raw file contains symbols such as `₹`, `,` and `%`.
3. Import `data/amazon.csv` into `amazon_data`: in Workbench, right-click the table, choose **Table Data Import Wizard**, select the CSV, and use the existing table. Check the import with:
   ```sql
   SELECT COUNT(*) FROM amazon_sales.amazon_data;  -- expected: 1465
   ```
4. Run `sql/02_clean_data.sql` **once**. It is not re-runnable, because `ADD COLUMN main_category` fails if the column already exists. To start over, drop the table and repeat steps 2 and 3.
5. Run `sql/03_basic_queries.sql` and `sql/04_advanced_queries.sql`.

> The `LIKE` queries rely on MySQL's default case-insensitive collation (so `'%cable%'` also matches `Cable`). The row counts below assume that default.

## Data Cleaning

The raw CSV stores every value as text, so `02_clean_data.sql` prepares it for analysis:

| Problem in the raw data                                                                  | Fix                                                                     |
| ---------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| Prices look like `₹1,099`                                                                | Keep only digits and the decimal point, then convert to `DECIMAL(10,2)` |
| Discount looks like `64%`                                                                | Remove `%`, divide by 100 (0.64), convert to `DECIMAL(4,2)`             |
| Rating count looks like `24,269`                                                         | Remove commas, convert to `INT`                                         |
| One rating contains `\|` instead of a number                                             | Set to `NULL`, convert `rating` to `DECIMAL(2,1)`                       |
| Empty rating counts                                                                      | Set to `NULL`                                                           |
| Category is a long path such as `Computers&Accessories\|Accessories&Peripherals\|Cables` | Add a `main_category` column holding the text before the first `\|`     |

## Queries

### Basic queries (`03_basic_queries.sql`)

| #   | Question                                                     | Technique                     | Rows returned |
| --- | ------------------------------------------------------------ | ----------------------------- | ------------- |
| 1   | View all data                                                | `SELECT`                      | 1,465         |
| 2   | Products with discounted price below ₹500                    | `WHERE`                       | 576           |
| 3   | Products with a discount of 50% or more                      | `WHERE`                       | 751           |
| 4   | Products with "Cable" in the name                            | `LIKE`                        | 304           |
| 5   | Price difference between actual and discounted price         | Calculated column, `ORDER BY` | 1,465         |
| 6   | Reviews mentioning "fast charging"                           | `LIKE`                        | 157           |
| 7   | Products with a discount between 20% and 40%                 | `BETWEEN`                     | 352           |
| 8   | Actual price above ₹1,000 with rating 4 or above             | Multiple conditions           | 709           |
| 9   | Discounted price ending in 9                                 | Modulo (`%`)                  | 1,052         |
| 10  | Reviews with negative wording (worst, waste, poor, not good) | `LIKE` with `OR`              | 293           |
| 11  | Products in an Accessories category                          | `LIKE`                        | 890           |

### Advanced queries (`04_advanced_queries.sql`)

1. **Top 5 most discounted products in each main category.** Uses CTEs, one row per unique product, and `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY discount DESC, product_id)`, so ties cannot return more than 5 rows. Returns 27 rows (5 each for the four large categories, fewer for the small ones).
2. **Share of highly rated products (rating of 4.5 or above) per main category.** Uses `CASE WHEN`, aggregation and `GROUP BY` (row level, as in the Key Findings tables).
3. **Each product's share of its category's total listed price.** Uses CTEs (one row per unique product, then category totals) and a `JOIN`; returns 1,351 rows.

## Key Findings

Average discount and rating by main category (row level; the three largest categories hold 1,427 of the 1,465 rows). Category names are shown with spaces for readability; in the data they appear as `Computers&Accessories`, `Home&Kitchen` and `OfficeProducts`.

| Main category           | Products | Avg discount | Avg rating |
| ----------------------- | -------- | ------------ | ---------- |
| Electronics             | 526      | 50.8%        | 4.08       |
| Computers & Accessories | 453      | 54.0%        | 4.15       |
| Home & Kitchen          | 448      | 40.1%        | 4.04       |
| Office Products         | 31       | 12.4%        | 4.31       |

Share of products rated 4.5 or higher:

| Main category           | Products | Rated 4.5 or higher |
| ----------------------- | -------- | ------------------- |
| Office Products         | 31       | 22.58%              |
| Computers & Accessories | 453      | 9.49%               |
| Home & Kitchen          | 448      | 6.47%               |
| Electronics             | 526      | 4.56%               |

- Computers & Accessories has the deepest average discount among the three large categories (54.0%), while Home & Kitchen has the lightest (40.1%).
- Highly rated products (4.5 or above) are rare in every large category. Electronics has the smallest share, at 4.56%.
- Discounted prices range from ₹39 to ₹77,990; actual (original) prices go up to ₹139,900.
- Five other categories have only 1 or 2 products each (7 rows in total: Musical Instruments 2, Home Improvement 2, Toys & Games 1, Car & Motorbike 1, Health & Personal Care 1). Their averages are not meaningful, so they are left out of the tables above.

## Data Notes and Limitations

- **Duplicate products:** 92 `product_id` values appear more than once (206 rows), because the same product is listed once per reviewer: 1,351 unique IDs across 1,465 rows. Advanced queries 1 and 3 collapse the data to one row per product (a few IDs have slightly different prices across rows, so `MAX()` picks one). The basic queries, advanced query 2 and the Key Findings tables are row level and still include the duplicates.
- **Missing values:** 1 product has no rating and 2 have no rating count. These are stored as `NULL`.
- **No sales volume:** the dataset has no quantity sold, so "sales" cannot be measured directly. Advanced query 3 measures each product's share of the category's total _listed price_, not revenue.
- **Ratings are averages:** each product has a single average rating, not individual star ratings per review. Query 2 therefore uses a threshold of 4.5 and above as "highly rated".
- **Keyword matching:** the review queries use simple `LIKE` keyword matching (for example, `'%poor%'` also matches "poorly"), and each `review_content` cell holds several reviews joined together. This is a rough guide to sentiment, not a real sentiment analysis.
- **Snapshot data:** the data is a one-time scrape, so prices and ratings are not current.
- **Dataset license:** check the license on the Kaggle page before redistributing `amazon.csv`; if unsure, link to Kaggle instead of including the file.

## SQL Skills Demonstrated

- Filtering and pattern matching: `WHERE`, `LIKE`, `BETWEEN`
- Data cleaning: `REGEXP_REPLACE`, `REPLACE`, `SUBSTRING_INDEX`, `UPDATE`, `ALTER TABLE ... MODIFY`
- Data type conversion and `NULL` handling
- Aggregation: `COUNT`, `SUM`, `AVG`, `GROUP BY`
- Common Table Expressions (CTEs)
- Window functions: `ROW_NUMBER() OVER (PARTITION BY ...)`
- Conditional logic: `CASE WHEN`
- Joins

## Author

**Indumathi**
GitHub: [IndumathiDT](https://github.com/IndumathiDT)

Dataset credit: [Karkavel Raja J](https://www.kaggle.com/datasets/karkavelrajaj/amazon-sales-dataset) on Kaggle.
