/*
===============================================================================
Quality Checks: Gold Layer
===============================================================================
Run after creating the Gold views (ddl_gold.sql).
Expectation: every check returns NO ROWS, unless a comment says otherwise.
===============================================================================
*/

-- ============================================================================
-- 1. gold.dim_customers
-- ============================================================================

-- Duplicate customers (a join to the ERP tables may have multiplied rows)
SELECT customer_id, COUNT(*) AS cnt
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

-- Surrogate key must be unique
SELECT customer_key, COUNT(*) AS cnt
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1;

-- Row count must equal silver.crm_cust_info (both numbers should match)
SELECT
    (SELECT COUNT(*) FROM gold.dim_customers)     AS gold_rows,
    (SELECT COUNT(*) FROM silver.crm_cust_info)   AS silver_rows;

-- Standardisation: should only see Male / Female / n/a
SELECT DISTINCT gender FROM gold.dim_customers;


-- ============================================================================
-- 2. gold.dim_products
-- ============================================================================

-- Duplicate products (each product should have only one current version)
SELECT product_number, COUNT(*) AS cnt
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1;

-- Surrogate key must be unique
SELECT product_key, COUNT(*) AS cnt
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1;

-- Products with no matching category (a few may be expected; review them)
SELECT product_number, category_id
FROM gold.dim_products
WHERE category IS NULL;


-- ============================================================================
-- 3. gold.fact_sales
-- ============================================================================

-- Row count must equal silver.crm_sales_details (both numbers should match)
SELECT
    (SELECT COUNT(*) FROM gold.fact_sales)             AS gold_rows,
    (SELECT COUNT(*) FROM silver.crm_sales_details)    AS silver_rows;

-- Foreign key integrity: every sale should match a customer and a product
SELECT *
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON c.customer_key = f.customer_key
LEFT JOIN gold.dim_products  p ON p.product_key  = f.product_key
WHERE p.product_key IS NULL OR c.customer_key IS NULL;

-- Sales amount should equal quantity * price
SELECT *
FROM gold.fact_sales
WHERE sales_amount != quantity * price;

-- Order date should not come after shipping or due date
SELECT *
FROM gold.fact_sales
WHERE order_date > shipping_date
   OR order_date > due_date;
