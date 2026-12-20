- PURPOSE: CONSOLIDATE TRANSACTIONS, STORES AND STOCKOUTS
--          WHILE PRESERVING ALL ORIGINAL TRANSACTION ROWS
-- ============================================================
--Step 1 Main SQL query

SELECT
    YEAR(t.transaction_date) AS sales_year,
    MONTH(t.transaction_date) AS sales_month,
    t.province,
    t.store_format,

    CASE
        WHEN t.loyalty_membership = 'Yes'
        THEN 'Loyalty Customer'
        ELSE 'Non-Loyalty Customer'
    END AS customer_type,

    COUNT(t.transaction_id) AS total_transactions,

    ROUND(
        AVG(t.basket_value_zar), 2
    ) AS average_basket_value,

    ROUND(
        SUM(t.basket_value_zar), 2
    ) AS sample_sales_value,

    ROUND(
        AVG(t.number_of_items), 2
    ) AS average_items_per_basket,

    CASE
        WHEN MONTH(t.transaction_date) <= 6
        THEN 'First Half'
        ELSE 'Second Half'
    END AS year_period

FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis t

WHERE
    t.transaction_date BETWEEN '2025-01-01'
    AND '2025-12-31'

    AND t.basket_value_zar >= 0
    AND t.number_of_items > 0
    AND t.loyalty_membership IN ('Yes', 'No')

GROUP BY
    YEAR(t.transaction_date),
    MONTH(t.transaction_date),
    t.province,
    t.store_format,
    t.loyalty_membership

ORDER BY
    sales_year,
    sales_month,
    t.province;

-- Step 2 SQL query: Stockout impact on customer spending

SELECT
    t.store_name,
    t.province,
    t.store_format,

    CASE
        WHEN t.stockout_recorded = 'Yes'
        THEN 'Stockout Day'
        ELSE 'Normal Day'
    END AS stock_availability,

    COUNT(t.transaction_id) AS total_transactions,

    ROUND(
        AVG(t.basket_value_zar), 2
    ) AS average_basket_value,

    ROUND(
        AVG(t.number_of_items), 2
    ) AS average_items

FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis t

WHERE
    t.basket_value_zar >= 0
    AND t.number_of_items > 0

GROUP BY
    t.store_name,
    t.province,
    t.store_format,
    stock_availability

ORDER BY
    t.province,
    t.store_name;

    -- Step 3 SQL query: Competitor impact

    SELECT
    t.store_name,
    t.province,
    t.store_format,
    t.competitor_opening_date,

    CASE
        WHEN t.transaction_date < t.competitor_opening_date
        THEN 'Before Competitor'

        WHEN t.transaction_date >= t.competitor_opening_date
        THEN 'After Competitor'
    END AS competitor_period,

    COUNT(t.transaction_id) AS transactions,

    ROUND(
        AVG(t.basket_value_zar), 2
    ) AS average_basket_value

FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis t

WHERE
    t.nearby_competitor = 'Yes'
    AND t.competitor_opening_date IS NOT NULL
    AND t.basket_value_zar >= 0

GROUP BY
    t.store_name,
    t.province,
    t.store_format,
    t.competitor_opening_date,
    CASE
        WHEN t.transaction_date < t.competitor_opening_date
        THEN 'Before Competitor'

        WHEN t.transaction_date >= t.competitor_opening_date
        THEN 'After Competitor'
    END

ORDER BY
    t.store_name,
    competitor_period;

    
-- ============================================================
-- SQL Query: FreshMart 2025 Complete Dataset

-- ============================================================
-- SECTION 01: ORIGINAL DATASET VALIDATION
-- PURPOSE: CONFIRM ORIGINAL RECORD COUNTS
-- ============================================================

SELECT
    'Transactions' AS dataset_name,
    COUNT(*) AS total_records
FROM `brighlearning`.`fresh_mart_dataset`.transactions

UNION ALL

SELECT
    'Stores' AS dataset_name,
    COUNT(*) AS total_records
FROM `brighlearning`.`fresh_mart_dataset`.stores

UNION ALL

SELECT
    'Stockouts' AS dataset_name,
    COUNT(*) AS total_records
FROM `brighlearning`.`fresh_mart_dataset`.stockouts;


-- ============================================================
-- SECTION 02: CREATE CONSOLIDATED FRESHMART DATASET
-- PURPOSE: RETAIN ALL TRANSACTIONS AND ADD STORE,
--          STOCKOUT AND REPORTING PERIOD INFORMATION
-- ============================================================

CREATE OR REPLACE TABLE brighlearning.fresh_mart_dataset.freshmart_2025_analysis AS

WITH

-- ------------------------------------------------------------
-- STEP 01: ORIGINAL TRANSACTIONS
-- Preserve all original transaction records
-- ------------------------------------------------------------


transaction_data AS (

    SELECT
        ROW_NUMBER() OVER (
            ORDER BY transaction_id, store_id, transaction_date
        ) AS source_row_number,

        transaction_id,
        store_id,
        transaction_date,
        day_of_week,
        customer_id,
        is_loyalty_member,
        num_items,
        basket_value_zar,
        payment_method

    FROM `brighlearning`.`fresh_mart_dataset`.transactions



),


-- ------------------------------------------------------------
-- STEP 02: STORE INFORMATION
-- One store record per store_id
-- ----------------------------------------------------------




store_data AS (

    SELECT
        store_id,
        store_name,
        province,
        store_format,
        floor_area_sqm,
        opened_year,
        region_manager,
        has_nearby_competitor,
        competitor_open_date

    FROM (

        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY store_id
                ORDER BY store_name
            ) AS store_row_number

        FROM `brighlearning`.`fresh_mart_dataset`.stores

    ) s

    WHERE store_row_number = 1


),


-- ------------------------------------------------------------
-- STEP 03: STOCKOUT INFORMATION
-- Aggregate stockout events by store and date
-- Prevent duplicate transaction records
-- ------------------------------------------------------------

stockout_data AS (

    SELECT
        store_id,
        TRY_CAST(`date` AS DATE) AS stockout_date,

        COUNT(*) AS total_stockout_events,

        COUNT(DISTINCT category)
            AS affected_product_categories,

        SUM(duration_hours)
            AS total_stockout_duration_hours,

        CONCAT_WS(
            ', ',
            SORT_ARRAY(COLLECT_SET(category))
        ) AS stockout_categories

    FROM `brighlearning`.`fresh_mart_dataset`.stockouts

    GROUP BY
        store_id,
        TRY_CAST(`date` AS DATE)

)


-- ============================================================
-- SECTION 03: FINAL CONSOLIDATED DATASET
-- ============================================================

SELECT

    -- --------------------------------------------------------
    -- A. ORIGINAL TRANSACTION INFORMATION
    -- --------------------------------------------------------

    t.source_row_number AS original_row_number,

    t.transaction_id AS transaction_id,

    t.store_id AS store_id,

    t.transaction_date AS transaction_date,

    t.day_of_week AS transaction_day,

    t.customer_id AS customer_id,

    t.is_loyalty_member AS loyalty_membership,

    t.num_items AS number_of_items,

    t.basket_value_zar AS basket_value_zar,

    t.payment_method AS payment_method,


    -- --------------------------------------------------------
    -- B. STORE INFORMATION
    -- --------------------------------------------------------

    s.store_name AS store_name,

    s.province AS province,

    s.store_format AS store_format,

    s.floor_area_sqm AS store_floor_area_sqm,

    s.opened_year AS store_opening_year,

    s.region_manager AS regional_manager,

    s.has_nearby_competitor AS nearby_competitor,

    s.competitor_open_date AS competitor_opening_date,


    -- --------------------------------------------------------
    -- C. STOCKOUT INFORMATION
    -- --------------------------------------------------------

    CASE
        WHEN so.total_stockout_events > 0
        THEN 'Yes'
        ELSE 'No'
    END AS stockout_recorded,

    COALESCE(
        so.total_stockout_events, 0
    ) AS number_of_stockout_events,

    COALESCE(
        so.affected_product_categories, 0
    ) AS affected_product_categories,

    COALESCE(
        so.total_stockout_duration_hours, 0
    ) AS stockout_duration_hours,

    so.stockout_categories AS stockout_categories,


    -- --------------------------------------------------------
    -- D. REPORTING PERIOD INFORMATION
    -- --------------------------------------------------------

    YEAR(
        TRY_CAST(t.transaction_date AS DATE)
    ) AS reporting_year,

    MONTH(
        TRY_CAST(t.transaction_date AS DATE)
    ) AS reporting_month,

    DATE_FORMAT(
        TRY_CAST(t.transaction_date AS DATE),
        'MMMM'
    ) AS reporting_month_name,

    QUARTER(
        TRY_CAST(t.transaction_date AS DATE)
    ) AS reporting_quarter,

    CASE
        WHEN MONTH(
            TRY_CAST(t.transaction_date AS DATE)
        ) BETWEEN 1 AND 6
        THEN 'First Half (H1)'

        WHEN MONTH(
            TRY_CAST(t.transaction_date AS DATE)
        ) BETWEEN 7 AND 12
        THEN 'Second Half (H2)'

        ELSE 'Unknown Period'

    END AS reporting_half_year,


    -- --------------------------------------------------------
    -- E. CUSTOMER SEGMENTATION
    -- --------------------------------------------------------

    CASE
        WHEN UPPER(TRIM(t.is_loyalty_member)) = 'YES'
        THEN 'Loyalty Customer'

        WHEN UPPER(TRIM(t.is_loyalty_member)) = 'NO'
        THEN 'Non-Loyalty Customer'

        ELSE 'Unknown Membership'

    END AS customer_segment,


    -- --------------------------------------------------------
    -- F. BASKET SIZE CLASSIFICATION
    -- --------------------------------------------------------

    CASE
        WHEN t.num_items BETWEEN 1 AND 5
        THEN 'Small Basket'

        WHEN t.num_items BETWEEN 6 AND 15
        THEN 'Medium Basket'

        WHEN t.num_items BETWEEN 16 AND 30
        THEN 'Large Basket'

        WHEN t.num_items > 30
        THEN 'Very Large Basket'

        ELSE 'Invalid Basket Size'

    END AS basket_size_category,


    -- --------------------------------------------------------
    -- G. COMPETITOR IMPACT CLASSIFICATION
    -- --------------------------------------------------------

    CASE
        WHEN s.competitor_open_date IS NULL
        THEN 'No Competitor Opening Recorded'

        WHEN TRY_CAST(t.transaction_date AS DATE)
             < TRY_CAST(s.competitor_open_date AS DATE)
        THEN 'Before Competitor Opening'

        ELSE 'On or After Competitor Opening'

    END AS competitor_period,


    -- --------------------------------------------------------
    -- H. DATA QUALITY CLASSIFICATION
    -- --------------------------------------------------------

    CASE
        WHEN t.transaction_id IS NULL
        THEN 'Missing Transaction ID'

        WHEN t.store_id IS NULL
        THEN 'Missing Store ID'

        WHEN TRY_CAST(t.transaction_date AS DATE) IS NULL
        THEN 'Invalid Transaction Date'

        WHEN t.num_items IS NULL OR t.num_items <= 0
        THEN 'Invalid Item Count'

        WHEN t.basket_value_zar IS NULL
             OR t.basket_value_zar < 0
        THEN 'Invalid Basket Value'

        WHEN s.store_id IS NULL
        THEN 'Store Not Found'

        WHEN UPPER(TRIM(t.is_loyalty_member)) = 'YES'
             AND NULLIF(TRIM(t.customer_id), '') IS NULL
        THEN 'Loyalty Customer ID Missing'

        ELSE 'Valid Record'

    END AS data_quality_status


FROM transaction_data t

LEFT JOIN store_data s
    ON t.store_id = s.store_id

LEFT JOIN stockout_data so
    ON t.store_id = so.store_id
    AND TRY_CAST(t.transaction_date AS DATE)
        = so.stockout_date;
        

-- ============================================================
-- SECTION 04: DISPLAY THE COMPLETE DATASET
-- ============================================================

SELECT *
FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis

ORDER BY original_row_number;


-- ============================================================
-- SECTION 05: VERIFY TRANSACTION ROWS ARE PRESERVED
-- ============================================================

SELECT
    (SELECT COUNT(*)
     FROM `brighlearning`.`fresh_mart_dataset`.transactions
    ) AS original_transaction_count,

    (SELECT COUNT(*)
     FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis
    ) AS consolidated_transaction_count;

    -- ============================================================
-- SECTION 06: TRANSACTION ROW COUNT VALIDATION
-- PURPOSE: CONFIRM NO TRANSACTIONS WERE LOST OR ADDED
-- ============================================================
 
WITH transaction_counts AS (
 
    SELECT
        (SELECT COUNT(*)
         FROM `brighlearning`.`fresh_mart_dataset`.transactions
        ) AS original_transactions,
 
        (SELECT COUNT(*)
         FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis
        ) AS consolidated_transactions
 
)
 
SELECT
    original_transactions,
    consolidated_transactions,
 
    consolidated_transactions - original_transactions
        AS transaction_count_difference,
 
    CASE
        WHEN original_transactions = consolidated_transactions
        THEN 'PASS - Transaction Counts Match'
        ELSE 'FAIL - Transaction Count Mismatch'
    END AS validation_status
 
FROM transaction_counts;


-- ============================================================
-- SECTION 07: DUPLICATE TRANSACTION VALIDATION
-- PURPOSE: IDENTIFY TRANSACTION IDS APPEARING MORE THAN ONCE
-- ============================================================
 
SELECT
    transaction_id,
    COUNT(*) AS occurrence_count
 
FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis
 
GROUP BY transaction_id
 
HAVING COUNT(*) > 1
 
ORDER BY occurrence_count DESC;

-- ============================================================
-- SECTION 08: SOURCE ROW PRESERVATION VALIDATION
-- PURPOSE: IDENTIFY MISSING OR DUPLICATED SOURCE ROWS
-- ============================================================

WITH original_count AS (

    SELECT
        COUNT(*) AS total_original_rows

    FROM `brighlearning`.`fresh_mart_dataset`.transactions

),

consolidated_rows AS (

    SELECT
        original_row_number,
        COUNT(*) AS row_occurrences

    FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis

    GROUP BY original_row_number

),

validation AS (

    SELECT
        COUNT(*) AS distinct_source_rows,

        COALESCE(
            SUM(
                CASE
                    WHEN row_occurrences > 1
                    THEN row_occurrences - 1
                    ELSE 0
                END
            ), 0
        ) AS duplicated_rows,

        COALESCE(
            SUM(row_occurrences), 0
        ) AS total_consolidated_rows

    FROM consolidated_rows

)

SELECT
    o.total_original_rows,

    v.total_consolidated_rows,

    v.distinct_source_rows,

    o.total_original_rows - v.distinct_source_rows
        AS missing_source_rows,

    v.duplicated_rows,

    CASE
        WHEN o.total_original_rows = v.total_consolidated_rows
         AND o.total_original_rows = v.distinct_source_rows
         AND v.duplicated_rows = 0
        THEN 'PASS - All Source Rows Preserved'

        ELSE 'FAIL - Investigate Missing or Duplicated Rows'
    END AS validation_status

FROM original_count o
CROSS JOIN validation v;

-- ============================================================
-- SECTION 09: STORE JOIN VALIDATION
-- PURPOSE: IDENTIFY TRANSACTIONS WITHOUT MATCHING STORES
-- ============================================================

SELECT
    store_id,

    COUNT(*) AS unmatched_transaction_count

FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis

WHERE store_name IS NULL

GROUP BY store_id

ORDER BY unmatched_transaction_count DESC;

-- ============================================================
-- SECTION 10: FINAL DATA INTEGRITY SUMMARY
-- PURPOSE: CONFIRM TRANSACTION PRESERVATION
-- ============================================================

WITH original AS (

    SELECT
        COUNT(*) AS original_count

    FROM `brighlearning`.`fresh_mart_dataset`.transactions

),

consolidated AS (

    SELECT
        COUNT(*) AS consolidated_count,

        COUNT(DISTINCT original_row_number)
            AS unique_source_rows,

        COUNT(*) -
        COUNT(DISTINCT original_row_number)
            AS duplicated_source_rows

    FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis

)

SELECT
    o.original_count,

    c.consolidated_count,

    c.unique_source_rows,

    c.duplicated_source_rows,

    o.original_count - c.unique_source_rows
        AS missing_source_rows,

    CASE
        WHEN o.original_count = c.consolidated_count
         AND o.original_count = c.unique_source_rows
         AND c.duplicated_source_rows = 0

        THEN 'PASS - DATA INTEGRITY CONFIRMED'

        ELSE 'FAIL - DATA INTEGRITY ISSUE DETECTED'

    END AS overall_validation_status

FROM original o
CROSS JOIN consolidated c;


-- ============================================================
-- SECTION 11: NULL CLEANING
-- PURPOSE: Replace NULL values without deleting transaction rows
-- ============================================================

CREATE OR REPLACE TABLE
brighlearning.fresh_mart_dataset.freshmart_2025_cleaned
USING DELTA
AS

SELECT

    -- TRANSACTION INFORMATION
    original_row_number,

    COALESCE(
        CAST(transaction_id AS STRING),
        'Unknown Transaction'
    ) AS transaction_id,

    COALESCE(
        CAST(store_id AS STRING),
        'Unknown Store'
    ) AS store_id,

    transaction_date,

    COALESCE(transaction_day, 'Unknown Day')
        AS transaction_day,

    COALESCE(
        CAST(customer_id AS STRING),
        'Unknown Customer'
    ) AS customer_id,

    COALESCE(loyalty_membership, 'Unknown')
        AS loyalty_membership,

    COALESCE(number_of_items, 0)
        AS number_of_items,

    COALESCE(basket_value_zar, 0)
        AS basket_value_zar,

    COALESCE(payment_method, 'Unknown')
        AS payment_method,

    -- STORE INFORMATION
    COALESCE(store_name, 'Unknown Store')
        AS store_name,

    COALESCE(province, 'Unknown Province')
        AS province,

    COALESCE(store_format, 'Unknown Format')
        AS store_format,

    COALESCE(store_floor_area_sqm, 0)
        AS store_floor_area_sqm,

    COALESCE(store_opening_year, 0)
        AS store_opening_year,

    COALESCE(regional_manager, 'Unknown Manager')
        AS regional_manager,

    -- COMPETITOR INFORMATION
    COALESCE(nearby_competitor, 'Unknown')
        AS nearby_competitor,

    competitor_opening_date,

    -- STOCKOUT INFORMATION
    COALESCE(stockout_recorded, 'No')
        AS stockout_recorded,

    COALESCE(number_of_stockout_events, 0)
        AS number_of_stockout_events,

    COALESCE(affected_product_categories, 0)
        AS affected_product_categories,

    COALESCE(stockout_duration_hours, 0)
        AS stockout_duration_hours,

    COALESCE(
        stockout_categories,
        'No Stockouts Recorded'
    ) AS stockout_categories,

    -- REPORTING PERIOD
    COALESCE(reporting_year, 0)
        AS reporting_year,

    COALESCE(reporting_month, 0)
        AS reporting_month,

    COALESCE(reporting_month_name, 'Unknown Month')
        AS reporting_month_name,

    COALESCE(reporting_quarter, 0)
        AS reporting_quarter,

    COALESCE(reporting_half_year, 'Unknown Period')
        AS reporting_half_year,

    -- CUSTOMER CLASSIFICATION
    COALESCE(
        customer_segment,
        'Unknown Customer Type'
    ) AS customer_segment,

    -- BASKET CLASSIFICATION
    COALESCE(
        basket_size_category,
        'Unknown Basket Size'
    ) AS basket_size_category,

    -- COMPETITOR CLASSIFICATION
    COALESCE(
        competitor_period,
        'No Competitor Opening Recorded'
    ) AS competitor_period,

    -- DATA QUALITY
    COALESCE(
        data_quality_status,
        'Unknown Data Quality'
    ) AS data_quality_status

FROM
brighlearning.fresh_mart_dataset.freshmart_2025_analysis;

-- ============================================================
-- VALIDATE NULL VALUES
-- ============================================================

SELECT

    COUNT(*) AS total_transactions,

    COUNT_IF(transaction_id IS NULL)
        AS null_transaction_ids,

    COUNT_IF(store_id IS NULL)
        AS null_store_ids,

    COUNT_IF(transaction_date IS NULL)
        AS null_transaction_dates,

    COUNT_IF(customer_id IS NULL)
        AS null_customer_ids,

    COUNT_IF(basket_value_zar IS NULL)
        AS null_basket_values,

    COUNT_IF(number_of_items IS NULL)
        AS null_item_counts,

    COUNT_IF(province IS NULL)
        AS null_provinces,

    COUNT_IF(store_name IS NULL)
        AS null_store_names,

    COUNT_IF(competitor_opening_date IS NULL)
        AS null_competitor_dates

FROM brighlearning.fresh_mart_dataset.freshmart_2025_analysis;
