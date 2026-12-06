/*
===============================================================================
Quality Checks: Silver Layer
===============================================================================
Run after EXEC silver.load_silver;
Expectation: every check returns NO ROWS, unless a comment says otherwise.
===============================================================================
*/

-- ============================================================================
-- 1. silver.crm_cust_info
-- ============================================================================

-- Nulls or duplicates in primary key
SELECT cst_id, COUNT(*) AS cnt
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Unwanted spaces
SELECT cst_key       FROM silver.crm_cust_info WHERE cst_key       != TRIM(cst_key);
SELECT cst_firstname FROM silver.crm_cust_info WHERE cst_firstname != TRIM(cst_firstname);
SELECT cst_lastname  FROM silver.crm_cust_info WHERE cst_lastname  != TRIM(cst_lastname);

-- Standardisation: should only see Single / Married / n/a and Male / Female / n/a
SELECT DISTINCT cst_marital_status FROM silver.crm_cust_info;
SELECT DISTINCT cst_gndr           FROM silver.crm_cust_info;


-- ============================================================================
-- 2. silver.crm_prd_info
-- ============================================================================

-- Nulls or duplicates in primary key
SELECT prd_id, COUNT(*) AS cnt
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Unwanted spaces
SELECT prd_nm FROM silver.crm_prd_info WHERE prd_nm != TRIM(prd_nm);

-- Null or negative cost
SELECT prd_cost FROM silver.crm_prd_info WHERE prd_cost < 0 OR prd_cost IS NULL;

-- Standardisation: should only see Road / Mountain / Touring / Other Sales / n/a
SELECT DISTINCT prd_line FROM silver.crm_prd_info;

-- End date earlier than start date
SELECT * FROM silver.crm_prd_info WHERE prd_end_dt < prd_start_dt;


-- ============================================================================
-- 3. silver.crm_sales_details
-- ============================================================================

-- Invalid date order (order date must come first)
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

-- Sales must equal quantity * price, with no nulls, zeros or negatives
SELECT DISTINCT sls_sales, sls_quantity, sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price
   OR sls_sales    IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
   OR sls_sales    <= 0    OR sls_quantity <= 0    OR sls_price <= 0
ORDER BY sls_sales, sls_quantity, sls_price;

-- Missing order dates (some NULLs may be expected from bad source dates; review the count)
SELECT COUNT(*) AS null_order_dates
FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL;


-- ============================================================================
-- 4. silver.erp_cust_az12
-- ============================================================================

-- Birthdates out of range (before 1924 or in the future)
SELECT DISTINCT bdate
FROM silver.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > GETDATE();

-- Standardisation: should only see Male / Female / n/a
SELECT DISTINCT gen FROM silver.erp_cust_az12;

-- Duplicate customer IDs
SELECT cid, COUNT(*) AS cnt
FROM silver.erp_cust_az12
GROUP BY cid
HAVING COUNT(*) > 1;


-- ============================================================================
-- 5. silver.erp_loc_a101
-- ============================================================================

-- Standardisation: review the list, expect full country names and n/a
SELECT DISTINCT cntry FROM silver.erp_loc_a101 ORDER BY cntry;

-- Duplicate customer IDs
SELECT cid, COUNT(*) AS cnt
FROM silver.erp_loc_a101
GROUP BY cid
HAVING COUNT(*) > 1;

-- Dashes should be gone from IDs
SELECT cid FROM silver.erp_loc_a101 WHERE cid LIKE '%-%';


-- ============================================================================
-- 6. silver.erp_px_cat_g1v2
-- ============================================================================

-- Unwanted spaces
SELECT *
FROM silver.erp_px_cat_g1v2
WHERE cat         != TRIM(cat)
   OR subcat      != TRIM(subcat)
   OR maintenance != TRIM(maintenance);

-- Standardisation: review the lists
SELECT DISTINCT cat         FROM silver.erp_px_cat_g1v2;
SELECT DISTINCT subcat      FROM silver.erp_px_cat_g1v2;
SELECT DISTINCT maintenance FROM silver.erp_px_cat_g1v2;


-- ============================================================================
-- 7. Cross-table integrity (do the tables join?)
-- ============================================================================

-- Sales rows with no matching customer
SELECT DISTINCT s.sls_cust_id
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_cust_info c ON s.sls_cust_id = c.cst_id
WHERE c.cst_id IS NULL;

-- Sales rows with no matching product
SELECT DISTINCT s.sls_prd_key
FROM silver.crm_sales_details s
LEFT JOIN silver.crm_prd_info p ON s.sls_prd_key = p.prd_key
WHERE p.prd_key IS NULL;

-- ERP customer IDs with no CRM match
SELECT DISTINCT a.cid
FROM silver.erp_cust_az12 a
LEFT JOIN silver.crm_cust_info c ON a.cid = c.cst_key
WHERE c.cst_key IS NULL;

-- Product category IDs with no ERP category match
-- (a few may be expected, for example products with no category; review them)
SELECT DISTINCT p.cat_id
FROM silver.crm_prd_info p
LEFT JOIN silver.erp_px_cat_g1v2 x ON p.cat_id = x.id
WHERE x.id IS NULL;
