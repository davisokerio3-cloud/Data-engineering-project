USE DataProject
GO

-- ============================================================
-- SILVER LAYER — categories, cities, countries
-- ============================================================
-- What this script does:
-- Step 1: Drop existing silver tables if they exist
-- Step 2: Create fresh silver tables with correct structure
-- Step 3: Run data quality checks on bronze tables
-- Step 4: Load cleaned data from bronze into silver
-- Step 5: Verify row counts and data quality in silver
-- ============================================================

-- ============================================================
--                      CATEGORIES
-- ============================================================

-- STEP 1: Drop if exists
IF OBJECT_ID('silver.categories', 'U') IS NOT NULL
    DROP TABLE silver.categories
GO

-- STEP 2: Create silver table
CREATE TABLE silver.categories (
    category_id     INT             NOT NULL,
    category_name   NVARCHAR(50)    NOT NULL
)
GO

PRINT '================================================'
PRINT 'silver.categories table created'
PRINT '================================================'

-- STEP 3: Quality checks on bronze
PRINT 'Running quality checks on bronze.categories...'

SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN CategoryID   IS NULL THEN 1 END)   AS null_category_id,
    COUNT(CASE WHEN CategoryName IS NULL THEN 1 END)   AS null_category_name,
    COUNT(*) - COUNT(DISTINCT CategoryID)              AS duplicate_ids,
    COUNT(*) - COUNT(DISTINCT CategoryName)            AS duplicate_names,
    COUNT(CASE WHEN LEN(CategoryName) !=
          LEN(TRIM(CategoryName)) THEN 1 END)          AS whitespace_issues
FROM bronze.categories
GO

-- STEP 4: Load bronze into silver
PRINT 'Loading silver.categories...'

INSERT INTO silver.categories (
    category_id,
    category_name
)
SELECT
    CategoryID,

    -- Always TRIM even though no spaces found
    -- protects against future data loads
    TRIM(CategoryName)      AS category_name

FROM bronze.categories
WHERE CategoryID IS NOT NULL
GO

-- STEP 5: Verify
PRINT 'Verifying silver.categories...'

SELECT
    'categories'                                        AS table_name,
    (SELECT COUNT(*) FROM bronze.categories)           AS bronze_rows,
    (SELECT COUNT(*) FROM silver.categories)           AS silver_rows,
    CASE
        WHEN (SELECT COUNT(*) FROM bronze.categories)
           = (SELECT COUNT(*) FROM silver.categories)
        THEN 'MATCH ✓'
        ELSE 'MISMATCH ✗'
    END                                                AS status
GO

-- View all categories
SELECT * FROM silver.categories ORDER BY category_id
GO


-- ============================================================
--                        CITIES
-- ============================================================

-- STEP 1: Drop if exists
IF OBJECT_ID('silver.cities', 'U') IS NOT NULL
    DROP TABLE silver.cities
GO

-- STEP 2: Create silver table
-- Key change: Zipcode changed from INT to NVARCHAR(10)
--             to preserve leading zeros
CREATE TABLE silver.cities (
    city_id         INT             NOT NULL,
    city_name       NVARCHAR(50)    NOT NULL,
    zipcode         NVARCHAR(10)    NOT NULL,
    country_id      INT             NOT NULL
)
GO

PRINT '================================================'
PRINT 'silver.cities table created'
PRINT '================================================'

-- STEP 3: Quality checks on bronze
PRINT 'Running quality checks on bronze.cities...'

SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN CityID    IS NULL THEN 1 END)      AS null_city_id,
    COUNT(CASE WHEN CityName  IS NULL THEN 1 END)      AS null_city_name,
    COUNT(CASE WHEN Zipcode   IS NULL THEN 1 END)      AS null_zipcode,
    COUNT(CASE WHEN CountryID IS NULL THEN 1 END)      AS null_country_id,
    COUNT(*) - COUNT(DISTINCT CityID)                  AS duplicate_ids,
    COUNT(*) - COUNT(DISTINCT CityName)                AS duplicate_names,
    COUNT(CASE WHEN LEN(CityName) !=
          LEN(TRIM(CityName)) THEN 1 END)              AS whitespace_issues,
    COUNT(CASE WHEN LEN(CAST(Zipcode AS NVARCHAR)) < 5
          THEN 1 END)                                  AS short_zipcodes,
    COUNT(CASE WHEN Zipcode <= 0 THEN 1 END)           AS invalid_zipcodes,
    MAX(CityID) - MIN(CityID) + 1 - COUNT(*)          AS id_gaps
FROM bronze.cities
GO

-- Preview the 9 short zipcodes before fixing them
PRINT 'Zipcodes that need leading zero padding...'

SELECT
    CityID,
    CityName,
    Zipcode                                             AS original_zipcode,
    RIGHT('00000' + CAST(Zipcode AS NVARCHAR), 5)      AS padded_zipcode
FROM bronze.cities
WHERE LEN(CAST(Zipcode AS NVARCHAR)) < 5
ORDER BY Zipcode ASC
GO

-- STEP 4: Load bronze into silver
PRINT 'Loading silver.cities...'

INSERT INTO silver.cities (
    city_id,
    city_name,
    zipcode,
    country_id
)
SELECT
    CityID,

    -- Clean city name
    TRIM(CityName)                                      AS city_name,

    -- Convert INT to NVARCHAR and pad with leading zeros
    -- 781   → 00781
    -- 1439  → 01439
    -- 80563 → 80563 (unchanged — already 5 digits)
    RIGHT('00000' + CAST(Zipcode AS NVARCHAR), 5)      AS zipcode,

    CountryID

FROM bronze.cities
WHERE CityID IS NOT NULL
GO

-- STEP 5: Verify
PRINT 'Verifying silver.cities...'

-- Row count comparison
SELECT
    'cities'                                            AS table_name,
    (SELECT COUNT(*) FROM bronze.cities)               AS bronze_rows,
    (SELECT COUNT(*) FROM silver.cities)               AS silver_rows,
    CASE
        WHEN (SELECT COUNT(*) FROM bronze.cities)
           = (SELECT COUNT(*) FROM silver.cities)
        THEN 'MATCH ✓'
        ELSE 'MISMATCH ✗'
    END                                                AS status
GO

-- Confirm all zipcodes are now exactly 5 digits
SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN LEN(zipcode) = 5 THEN 1 END)      AS correct_length,
    COUNT(CASE WHEN LEN(zipcode) != 5 THEN 1 END)     AS wrong_length
FROM silver.cities
GO

-- Confirm the 9 previously short zipcodes are now padded
SELECT
    city_id,
    city_name,
    zipcode
FROM silver.cities
WHERE city_id IN (6, 7, 47, 49, 61, 70, 75, 77, 94)
ORDER BY city_id
GO

-- View all cities
SELECT * FROM silver.cities ORDER BY city_id
GO


-- ============================================================
--                       COUNTRIES
-- ============================================================

-- STEP 1: Drop if exists
IF OBJECT_ID('silver.countries', 'U') IS NOT NULL
    DROP TABLE silver.countries
GO

-- STEP 2: Create silver table
CREATE TABLE silver.countries (
    country_id      INT             NOT NULL,
    country_name    NVARCHAR(50)    NOT NULL,
    country_code    NVARCHAR(10)    NOT NULL    -- changed from NULL to NOT NULL
                                                -- NULL replaced with N/A in load
)
GO

PRINT '================================================'
PRINT 'silver.countries table created'
PRINT '================================================'

-- STEP 3: Quality checks on bronze
PRINT 'Running quality checks on bronze.countries...'

SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN CountryID   IS NULL THEN 1 END)    AS null_country_id,
    COUNT(CASE WHEN CountryName IS NULL THEN 1 END)    AS null_country_name,
    COUNT(CASE WHEN CountryCode IS NULL THEN 1 END)    AS null_country_code,
    COUNT(*) - COUNT(DISTINCT CountryID)               AS duplicate_ids,
    COUNT(*) - COUNT(DISTINCT CountryName)             AS duplicate_names,
    COUNT(CASE WHEN LEN(CountryName) !=
          LEN(TRIM(CountryName)) THEN 1 END)           AS whitespace_issues,
    COUNT(CASE WHEN LEN(CountryCode) !=
          LEN(TRIM(CountryCode)) THEN 1 END)           AS code_whitespace,
    MAX(CountryID) - MIN(CountryID) + 1 - COUNT(*)    AS id_gaps
FROM bronze.countries
GO

-- Show the row with NULL CountryCode
PRINT 'Row with NULL CountryCode...'

SELECT
    CountryID,
    CountryName,
    CountryCode,
    'Will be replaced with N/A in silver' AS action
FROM bronze.countries
WHERE CountryCode IS NULL
GO

-- STEP 4: Load bronze into silver
PRINT 'Loading silver.countries...'

INSERT INTO silver.countries (
    country_id,
    country_name,
    country_code
)
SELECT
    CountryID,

    -- Clean country name
    TRIM(CountryName)                                   AS country_name,

    -- Replace NULL CountryCode with N/A
    -- Australia (CountryID 146) has NULL code
    -- Every other country has a 2-character code
    ISNULL(TRIM(CountryCode), 'N/A')                   AS country_code

FROM bronze.countries
WHERE CountryID IS NOT NULL
GO

-- STEP 5: Verify
PRINT 'Verifying silver.countries...'

-- Row count comparison
SELECT
    'countries'                                         AS table_name,
    (SELECT COUNT(*) FROM bronze.countries)            AS bronze_rows,
    (SELECT COUNT(*) FROM silver.countries)            AS silver_rows,
    CASE
        WHEN (SELECT COUNT(*) FROM bronze.countries)
           = (SELECT COUNT(*) FROM silver.countries)
        THEN 'MATCH ✓'
        ELSE 'MISMATCH ✗'
    END                                                AS status
GO

-- Confirm no NULLs remain in silver
SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN country_id   IS NULL THEN 1 END)   AS null_ids,
    COUNT(CASE WHEN country_name IS NULL THEN 1 END)   AS null_names,
    COUNT(CASE WHEN country_code IS NULL THEN 1 END)   AS null_codes
FROM silver.countries
GO

-- Confirm Australia now has N/A instead of NULL
SELECT
    country_id,
    country_name,
    country_code
FROM silver.countries
WHERE country_id = 146
GO

-- View all countries
SELECT * FROM silver.countries ORDER BY country_id
GO

-- ============================================================
-- FINAL SUMMARY — all three silver tables
-- ============================================================
SELECT
    'categories'                                        AS table_name,
    (SELECT COUNT(*) FROM bronze.categories)           AS bronze_rows,
    (SELECT COUNT(*) FROM silver.categories)           AS silver_rows
UNION ALL
SELECT
    'cities',
    (SELECT COUNT(*) FROM bronze.cities),
    (SELECT COUNT(*) FROM silver.cities)
UNION ALL
SELECT
    'countries',
    (SELECT COUNT(*) FROM bronze.countries),
    (SELECT COUNT(*) FROM silver.countries)
GO




USE DataProject
GO

IF OBJECT_ID('silver.customers', 'U') IS NOT NULL
    DROP TABLE silver.customers
GO

CREATE TABLE silver.customers (
    customer_id     INT             NOT NULL,
    first_name      NVARCHAR(50)    NOT NULL,
    middle_initial  NVARCHAR(5)     NOT NULL,
    last_name       NVARCHAR(50)    NOT NULL,
    last_name_clean NVARCHAR(50)    NOT NULL,   -- added to table
    city_id         INT             NOT NULL,
    address         NVARCHAR(100)   NOT NULL
)
GO

INSERT INTO silver.customers (
    customer_id,        -- 1
    first_name,         -- 2
    middle_initial,     -- 3
    last_name,          -- 4
    last_name_clean,    -- 5  added to INSERT list
    city_id,            -- 6
    address             -- 7
)
SELECT
    CustomerID,                          -- 1
    TRIM(FirstName),                     -- 2
    CASE
        WHEN MiddleInitial IS NULL        THEN 'N/A'
        WHEN TRIM(MiddleInitial) = 'NULL' THEN 'N/A'
        ELSE TRIM(MiddleInitial)
    END,                                 -- 3
    TRIM(LastName),                      -- 4  original O'Connor
    REPLACE(TRIM(LastName), '''', ''),   -- 5  clean  OConnor
    CityID,                              -- 6
    TRIM(Address)                        -- 7
FROM bronze.customers
WHERE CustomerID IS NOT NULL
GO

SELECT *
FROM silver.customers


USE DataProject

GO 
IF OBJECT_ID('silver.customers', 'U') IS NOT NULL
    DROP TABLE silver.customers
GO

CREATE TABLE silver.employees (
    EmployeeID   INT             NOT NULL,
    FirstName     NVARCHAR(50)    NOT NULL,
    MiddleInitial NVARCHAR(5)     NOT NULL,
    LastName      NVARCHAR(50)    NOT NULL,
    BirthDate      DATE   NOT NULL,   -- added to table
    Gender         NVARCHAR(50)           NOT NULL,
    CityID         INT   NOT NULL,
    HireDate       DATETIME
)
GO

INSERT INTO silver.employees (
     EmployeeID,     -- 1
    FirstName  ,      -- 2
    MiddleInitial,  -- 3
   LastName,       -- 4
    BirthDate,       -- 5
    Gender  ,          -- 6
    CityID,         -- 7
    HireDate        -- 8
)
SELECT
    EmployeeID,                                 -- 1

    TRIM(FirstName),                            -- 2

    -- Handle real NULL and text NULL
    CASE
        WHEN MiddleInitial IS NULL        THEN 'N/A'
        WHEN TRIM(MiddleInitial) = 'NULL' THEN 'N/A'
        ELSE TRIM(MiddleInitial)
    END,                                        -- 3

    TRIM(LastName),                             -- 4

    -- Convert BirthDate from NVARCHAR to DATE
    -- '1981-03-07 00:00:00.000' → 1981-03-07
    CAST(BirthDate AS DATE),                    -- 5

    -- Standardise gender M → Male, F → Female
    CASE Gender
        WHEN 'M' THEN 'Male'
        WHEN 'F' THEN 'Female'
        ELSE 'Unknown'
    END,                                        -- 6

    CityID,                                     -- 7

    -- Convert HireDate from NVARCHAR to DATETIME
    -- '2011-06-20 07:15:36.920' → 2011-06-20 07:15:36.920
    CAST(HireDate AS DATETIME)                  -- 8

FROM bronze.employees
WHERE EmployeeID IS NOT NULL
GO

USE DataProject;
GO
--The source sales.csv contains records where TotalPrice equals zero. Because the Bronze layer preserves source data, these values were retained. 
--During the Silver transformation, records with TotalPrice = 0 and Quantity > 0 were treated as invalid sales and excluded from analytical datasets.

IF OBJECT_ID('silver.sales', 'U') IS NOT NULL
    DROP TABLE silver.sales;
GO

CREATE TABLE silver.sales
(
    SalesID             INT             NOT NULL,
    SalesPersonID       INT             NOT NULL,
    CustomerID          INT             NOT NULL,
    ProductID           INT             NOT NULL,
    Quantity            INT             NOT NULL,
    Discount            DECIMAL(10,2)   NOT NULL,
    TotalPrice          DECIMAL(10,2)   NOT NULL,
    SalesDate           DATE            NULL,
    TransactionNumber   NVARCHAR(25)    NOT NULL
);
GO

TRUNCATE TABLE silver.sales;

INSERT INTO silver.sales
(
    SalesID,
    SalesPersonID,
    CustomerID,
    ProductID,
    Quantity,
    Discount,
    TotalPrice,
    SalesDate,
    TransactionNumber
)
SELECT
    SalesID,
    SalesPersonID,
    CustomerID,
    ProductID,
    Quantity,

    CASE
        WHEN Discount < 0 THEN 0
        ELSE Discount
    END AS Discount,

    CASE
        WHEN TotalPrice < 0 THEN 0
        ELSE TotalPrice
    END AS TotalPrice,

    TRY_CAST(SalesDate AS DATE) AS SalesDate,

    TRIM(TransactionNumber) AS TransactionNumber

FROM bronze.sales
WHERE
    SalesID IS NOT NULL
    AND SalesPersonID IS NOT NULL
    AND CustomerID IS NOT NULL
    AND ProductID IS NOT NULL
    AND Quantity > 0;

    ---cleaning the dbo.bronze.products--------

    ---checkinh for row count--

 SELECT
 COUNT(*) number_of_rows
 FROM dbo.[bronze.products]

 ---expected rows 452

 ---null checks on all columns

 SELECT
 COUNT(*) AS count_of_rows,
  COUNT(CASE WHEN ProductID    IS NULL THEN 1 END)       AS null_product_id,
    COUNT(CASE WHEN ProductName  IS NULL THEN 1 END)       AS null_product_name,
    COUNT(CASE WHEN Price        IS NULL THEN 1 END)       AS null_price,
    COUNT(CASE WHEN CategoryID   IS NULL THEN 1 END)       AS null_category_id,
    COUNT(CASE WHEN Class        IS NULL THEN 1 END)       AS null_class,
    COUNT(CASE WHEN ModifyDate   IS NULL THEN 1 END)       AS null_modify_date,
    COUNT(CASE WHEN Resistant    IS NULL THEN 1 END)       AS null_resistant,
    COUNT(CASE WHEN IsAllergic   IS NULL THEN 1 END)       AS null_is_allergic,
    COUNT(CASE WHEN VitalityDays IS NULL THEN 1 END)       AS null_vitality_days
FROM dbo.[bronze.products]

---expected all zeros

-- text null check

SELECT
    COUNT(CASE WHEN TRIM(ProductName)  = 'NULL' THEN 1 END) AS text_null_name,
    COUNT(CASE WHEN TRIM(Class)        = 'NULL' THEN 1 END) AS text_null_class,
    COUNT(CASE WHEN TRIM(Resistant)    = 'NULL' THEN 1 END) AS text_null_resistant
FROM dbo.[bronze.products]

---expected value is 0

--checking for duplicate productID

SELECT
    ProductID,
    COUNT(*) AS duplicate_count
FROM dbo.[bronze.products]
WHERE ProductID IS NOT NULL
GROUP BY ProductID
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
-- Expected: 0 rows

-- Check 5: Duplicate ProductName
SELECT
    ProductName,
    COUNT(*) AS duplicate_count
FROM dbo.[bronze.products]
WHERE ProductName IS NOT NULL
GROUP BY ProductName
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
-- Expected: 0 rows

-- Check 6: Class values
SELECT
    Class,
    COUNT(*) AS count_of_rows
FROM dbo.[bronze.products]
GROUP BY Class
ORDER BY count_of_rows DESC
-- Expected: Medium=156, Low=153, High=143 ONLY
-- If you see numbers or decimals the table

-- Check 7: Resistant values
SELECT
    Resistant,
    COUNT(*) AS count_of_rows
FROM dbo.[bronze.products]
GROUP BY Resistant
ORDER BY count_of_rows DESC
-- Expected: Durable=164, Weak=148, Unknown=140

-- Check 8: IsAllergic values
SELECT
    IsAllergic,
    COUNT(*) AS count_of_rows
FROM dbo.[bronze.products]
GROUP BY IsAllergic
ORDER BY count_of_rows DESC
-- Expected: False=165, True=157, Unknown=130

-- Check 9: VitalityDays analysis
SELECT
    COUNT(*)                                                AS total_rows,
    COUNT(CASE WHEN VitalityDays = '0'  THEN 1 END)       AS zero_vitality,
    COUNT(CASE WHEN TRY_CAST(VitalityDays AS INT) < 0
          THEN 1 END)                                      AS negative_vitality,
    MIN(TRY_CAST(VitalityDays AS DECIMAL(10,1)))           AS min_days,
    MAX(TRY_CAST(VitalityDays AS DECIMAL(10,1)))           AS max_days
FROM dbo.[bronze.products]
-- 274 zero values are non-perishable products not errors
-- Price analysis
SELECT
    COUNT(*)                                                AS total_rows,
    COUNT(CASE WHEN TRY_CAST(Price AS DECIMAL(10,4)) <= 0
          THEN 1 END)                                      AS zero_or_negative,
    MIN(TRY_CAST(Price AS DECIMAL(10,4)))                  AS min_price,
    MAX(TRY_CAST(Price AS DECIMAL(10,4)))                  AS max_price,
    ROUND(AVG(TRY_CAST(Price AS DECIMAL(10,4))), 2)        AS avg_price
FROM dbo.[bronze.products]
-- Expected: no zero or negative prices
-- Min around 0.04, Max around 99.88


-- Check 11: ModifyDate format validation
SELECT
    ProductID,
    ProductName,
    ModifyDate                                              AS raw_date,
    TRY_CAST(ModifyDate AS DATETIME)                       AS converted_date
FROM dbo.[bronze.products]
WHERE TRY_CAST(ModifyDate AS DATETIME) IS NULL
-- Expected: 0 rows (all dates convert cleanly)


--Check 12: CategoryID relationship check
SELECT
    p.ProductID,
    p.ProductName,
    p.CategoryID
FROM dbo.[bronze.products] AS  p
LEFT JOIN bronze.categories c
    ON p.CategoryID = c.CategoryID
WHERE c.CategoryID IS NULL
-- Expected: 0 rows (all CategoryIDs match categories table)

-- Check 13: Whitespace check
SELECT
    COUNT(CASE WHEN LEN(ProductName) !=
          LEN(TRIM(ProductName)) THEN 1 END)               AS name_spaces,
    COUNT(CASE WHEN LEN(Class) !=
          LEN(TRIM(Class)) THEN 1 END)                     AS class_spaces,
    COUNT(CASE WHEN LEN(Resistant) !=
          LEN(TRIM(Resistant)) THEN 1 END)                 AS resistant_spaces
FROM dbo.[bronze.products]
-- Expected: all zeros

-- Check 14: Product names with commas (valid — awareness only)
SELECT
    COUNT(*) AS names_with_commas
FROM dbo.[bronze.products]
WHERE ProductName LIKE '%,%'
-- Expected: 83 (all valid product names like Sauce - Gravy, Au Jus, Mix)

/*
===============================================================================
Load Silver Customers
===============================================================================
Cleaning Rules:
    - Remove leading and trailing spaces.
    - Convert empty MiddleInitial values to NULL.
    - Remove records with missing CustomerID.
    - Remove records with missing FirstName.
    - Remove records with missing LastName.
    - Remove records with missing CityID.
    - Remove records with missing Address.
===============================================================================
*/

TRUNCATE TABLE silver.customers;

INSERT INTO silver.customers
(
    CustomerID,
    FirstName,
    MiddleInitial,
    LastName,
    CityID,
    Address
)

SELECT

    CustomerID,

    TRIM(FirstName),

    CASE
        WHEN TRIM(MiddleInitial) = '' THEN NULL
        ELSE TRIM(MiddleInitial)
    END AS MiddleInitial,

    TRIM(LastName),

    CityID,

    TRIM(Address)

FROM bronze.customers

WHERE
    CustomerID IS NOT NULL
    AND TRIM(FirstName) <> ''
    AND TRIM(LastName) <> ''
    AND CityID IS NOT NULL
    AND TRIM(Address) <> '';
