-- Complete data quality report for bronze.countries
SELECT
    -- Volume
    COUNT(*)                                            AS total_rows,

    -- Nulls
    COUNT(CASE WHEN CountryID   IS NULL THEN 1 END)    AS null_country_id,
    COUNT(CASE WHEN CountryName IS NULL THEN 1 END)    AS null_country_name,
    COUNT(CASE WHEN CountryCode IS NULL THEN 1 END)    AS null_country_code,

    -- Uniqueness
    COUNT(DISTINCT CountryID)                           AS unique_ids,
    COUNT(DISTINCT CountryName)                         AS unique_names,
    COUNT(DISTINCT CountryCode)                         AS unique_codes,

    -- Duplicates
    COUNT(*) - COUNT(DISTINCT CountryID)                AS duplicate_ids,
    COUNT(*) - COUNT(DISTINCT CountryName)              AS duplicate_names,

    -- Whitespace
    COUNT(CASE WHEN LEN(CountryName) !=
          LEN(TRIM(CountryName)) THEN 1 END)           AS names_with_spaces,
    COUNT(CASE WHEN LEN(CountryCode) !=
          LEN(TRIM(CountryCode)) THEN 1 END)           AS codes_with_spaces,

    -- ID sequence gaps
    MAX(CountryID) - MIN(CountryID) + 1
    - COUNT(*)                                          AS id_gaps

FROM bronze.countries


-- ============================================
-- Complete data quality check for bronze.cities
-- ============================================

-- Check 1: Row count
SELECT COUNT(*) AS total_rows
FROM bronze.cities
-- Expected: 96

-- Check 2: NULL check on all columns
SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN CityID    IS NULL THEN 1 END)      AS null_city_id,
    COUNT(CASE WHEN CityName  IS NULL THEN 1 END)      AS null_city_name,
    COUNT(CASE WHEN Zipcode   IS NULL THEN 1 END)      AS null_zipcode,
    COUNT(CASE WHEN CountryID IS NULL THEN 1 END)      AS null_country_id
FROM bronze.cities

-- Check 3: Duplicate CityID
SELECT
    CityID,
    COUNT(*) AS duplicate_count
FROM bronze.cities
WHERE CityID IS NOT NULL
GROUP BY CityID
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
-- Expected: 0 rows

-- Check 4: Duplicate CityName
SELECT
    CityName,
    COUNT(*) AS duplicate_count
FROM bronze.cities
WHERE CityName IS NOT NULL
GROUP BY CityName
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC
-- Expected: 0 rows

-- Check 5: Full duplicate rows (every column identical)
SELECT
    CityID,
    CityName,
    Zipcode,
    CountryID,
    COUNT(*) AS duplicate_count
FROM bronze.cities
GROUP BY CityID, CityName, Zipcode, CountryID
HAVING COUNT(*) > 1
-- Expected: 0 rows

-- Check 6: Whitespace check
SELECT
    CityID,
    CityName,
    LEN(CityName)           AS name_length,
    LEN(TRIM(CityName))     AS trimmed_length
FROM bronze.cities
WHERE LEN(CityName) != LEN(TRIM(CityName))
-- Expected: 0 rows

-- Check 7: Zipcode analysis
-- Short zipcodes that might have lost leading zeros
SELECT
    CityID,
    CityName,
    Zipcode,
    LEN(CAST(Zipcode AS NVARCHAR)) AS zipcode_length
FROM bronze.cities
WHERE LEN(CAST(Zipcode AS NVARCHAR)) < 5
ORDER BY Zipcode ASC
-- Shows zipcodes shorter than 5 digits
-- These may have had leading zeros stripped

-- Check 8: Invalid zipcode values
SELECT
    COUNT(CASE WHEN Zipcode <= 0  THEN 1 END) AS zero_or_negative,
    COUNT(CASE WHEN Zipcode > 99999 THEN 1 END) AS too_large,
    MIN(Zipcode) AS min_zipcode,
    MAX(Zipcode) AS max_zipcode
FROM bronze.cities

-- Check 9: How many unique countries are referenced
SELECT
    CountryID,
    COUNT(*) AS city_count
FROM bronze.cities
GROUP BY CountryID
ORDER BY city_count DESC
-- Shows all countries that have cities

-- Check 10: Verify CountryID exists in countries table
SELECT
    c.CityID,
    c.CityName,
    c.CountryID
FROM bronze.cities c
LEFT JOIN bronze.countries co
    ON c.CountryID = co.CountryID
WHERE co.CountryID IS NULL
-- Expected: 0 rows (all city CountryIDs should match a country)

-- Check 11: ID sequence gap check
SELECT
    MIN(CityID)                         AS min_id,
    MAX(CityID)                         AS max_id,
    COUNT(*)                            AS total_rows,
    MAX(CityID) - MIN(CityID) + 1      AS expected_rows,
    MAX(CityID) - MIN(CityID) + 1
    - COUNT(*)                          AS missing_ids
FROM bronze.cities
-- If missing_ids = 0 then sequence is complete

-- Check 12: Complete summary in one query
SELECT
    COUNT(*)                                            AS total_rows,
    COUNT(CASE WHEN CityID    IS NULL THEN 1 END)      AS null_city_id,
    COUNT(CASE WHEN CityName  IS NULL THEN 1 END)      AS null_city_name,
    COUNT(CASE WHEN Zipcode   IS NULL THEN 1 END)      AS null_zipcode,
    COUNT(CASE WHEN CountryID IS NULL THEN 1 END)      AS null_country_id,
    COUNT(*) - COUNT(DISTINCT CityID)                  AS duplicate_ids,
    COUNT(*) - COUNT(DISTINCT CityName)                AS duplicate_names,
    COUNT(*) - COUNT(DISTINCT Zipcode)                 AS duplicate_zipcodes,
    COUNT(DISTINCT CountryID)                          AS unique_countries,
    COUNT(CASE WHEN LEN(CityName) !=
          LEN(TRIM(CityName)) THEN 1 END)              AS whitespace_issues,
    COUNT(CASE WHEN Zipcode <= 0 THEN 1 END)           AS invalid_zipcodes,
    MAX(CityID) - MIN(CityID) + 1 - COUNT(*)          AS id_gaps
FROM bronze.cities


-- data quality checks on bronze.customers
--row count
SELECT 
COUNT(*) AS total_row
FROM bronze.customers

-- expected 98759

-- checking nulls on all columns 

SELECT 
COUNT(*) AS total_rows,
    COUNT(CASE WHEN CustomerID IS NULL THEN 1 END) AS null_customer_id,
    COUNT(CASE WHEN FirstName     IS NULL THEN 1 END)      AS null_firstname,
    COUNT(CASE WHEN MiddleInitial IS NULL THEN 1 END)      AS null_middle_initial,
    COUNT(CASE WHEN LastName      IS NULL THEN 1 END)      AS null_lastname,
    COUNT(CASE WHEN CityID        IS NULL THEN 1 END)      AS null_city_id,
    COUNT(CASE WHEN Address       IS NULL THEN 1 END)      AS null_address
FROM bronze.customers
-- Expected: only null_middle_initial = 977, all others = 0

-- Check 3: Show the NULL MiddleInitial rows (sample)

SELECT 
CustomerID,
FirstName,
MiddleInitial,
LastName
FROM bronze.customers
WHERE  MiddleInitial IS NULL
ORDER BY CustomerID

-- checking for duplicates in customerid

SELECT
CustomerID,
COUNT(*) AS duplicate_count
FROM bronze.customers
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID
HAVING COUNT(*) > 1
ORDER BY duplicate_count DESC

-- Expected: 0 rows

-- checking for full duplicate rows

SELECT
    CustomerID,
    FirstName,
    MiddleInitial,
    LastName,
    CityID,
    Address,
    COUNT(*) AS duplicate_count
FROM bronze.customers
GROUP BY
    CustomerID,
    FirstName,
    MiddleInitial,
    LastName,
    CityID,
    Address
HAVING COUNT(*) > 1
-- Expected: 0 rows

SELECT
    COUNT(CASE WHEN LEN(FirstName)     != LEN(TRIM(FirstName))     THEN 1 END) AS firstname_spaces,
    COUNT(CASE WHEN LEN(LastName)      != LEN(TRIM(LastName))      THEN 1 END) AS lastname_spaces,
    COUNT(CASE WHEN LEN(Address)       != LEN(TRIM(Address))       THEN 1 END) AS address_spaces,
    COUNT(CASE WHEN LEN(MiddleInitial) != LEN(TRIM(MiddleInitial)) THEN 1 END) AS middle_spaces
FROM bronze.customers
WHERE MiddleInitial IS NOT NULL
-- Expected: all zeros

--check middle initial should be exactly 1 character

SELECT
LEN(MiddleInitial) AS initial_length,
COUNT(*) AS count_of_rows

FROM bronze.customers
WHERE MiddleInitial IS NOT NULL
GROUP BY LEN(MiddleInitial)
ORDER BY initial_length

--Expected: all values = 1
-- Check what the 4 character values actually are
SELECT
    MiddleInitial,
    LEN(MiddleInitial)  AS length,
    COUNT(*)            AS count_of_rows
FROM bronze.customers
WHERE LEN(MiddleInitial) = 4
GROUP BY MiddleInitial
ORDER BY count_of_rows DESC


-- Check 8: Last names with apostrophes (valid — just flagging)
SELECT
    COUNT(*) AS names_with_apostrophes
FROM bronze.customers
WHERE LastName LIKE '%''%'
-- Expected: 415 (these are valid names like O'Connor)

-- Check 9: Verify CityID links to cities table
SELECT
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.CityID
FROM bronze.customers c
LEFT JOIN bronze.cities ci
    ON c.CityID = ci.CityID
WHERE ci.CityID IS NULL
-- Expected: 0 rows (all CustomerID CityIDs match a city)


-- Check 10: Address length analysis
SELECT
    MIN(LEN(Address))   AS min_address_length,
    MAX(LEN(Address))   AS max_address_length,
    AVG(LEN(Address))   AS avg_address_length
FROM bronze.customers
-- Max is 35 — fits in NVARCHAR(100)


-- Check 11: ID sequence gap check
SELECT
    MIN(CustomerID)                                     AS min_id,
    MAX(CustomerID)                                     AS max_id,
    COUNT(*)                                            AS total_rows,
    MAX(CustomerID) - MIN(CustomerID) + 1              AS expected_rows,
    MAX(CustomerID) - MIN(CustomerID) + 1 - COUNT(*)  AS missing_ids
FROM bronze.customers
-- Expected: missing_ids = 0





-------------- data qualities on bronze.employees--------------------

--row count
select* from bronze.employees


SELECT
COUNT(*) AS row_count
FROM bronze.employees

--expected result 23

-- Check 2: NULL check on all columns

SELECT
    COUNT(*)                                                AS total_rows,
    COUNT(CASE WHEN EmployeeID    IS NULL THEN 1 END)      AS null_employee_id,
    COUNT(CASE WHEN FirstName     IS NULL THEN 1 END)      AS null_firstname,
    COUNT(CASE WHEN MiddleInitial IS NULL THEN 1 END)      AS null_middle_initial,
    COUNT(CASE WHEN LastName      IS NULL THEN 1 END)      AS null_lastname,
    COUNT(CASE WHEN BirthDate     IS NULL THEN 1 END)      AS null_birthdate,
    COUNT(CASE WHEN Gender        IS NULL THEN 1 END)      AS null_gender,
    COUNT(CASE WHEN CityID        IS NULL THEN 1 END)      AS null_city_id,
    COUNT(CASE WHEN HireDate      IS NULL THEN 1 END)      AS null_hiredate
FROM bronze.employees
-- Expected: all zeros

-- Check 3: Text NULL check (same issue as customers)
SELECT
    COUNT(CASE WHEN MiddleInitial = 'NULL' THEN 1 END)    AS text_null_middle,
    COUNT(CASE WHEN BirthDate     = 'NULL' THEN 1 END)    AS text_null_birthdate,
    COUNT(CASE WHEN HireDate      = 'NULL' THEN 1 END)    AS text_null_hiredate,
    COUNT(CASE WHEN Gender        = 'NULL' THEN 1 END)    AS text_null_gender
FROM bronze.employees
-- Expected: all zeros

-- Check 4: Duplicate EmployeeID
SELECT
    EmployeeID,
    COUNT(*) AS duplicate_count
FROM bronze.employees
WHERE EmployeeID IS NOT NULL
GROUP BY EmployeeID
HAVING COUNT(*) > 1

-- Expected: 0 rows


-- Check 5: Gender values — should only be M or F
SELECT
    Gender,
    COUNT(*) AS count_of_rows
FROM bronze.employees
GROUP BY Gender
ORDER BY count_of_rows DESC
-- Expected: M and F only


-- Check 6: Flag potential gender inconsistencies
-- Female names with Gender = M
SELECT
    EmployeeID,
    FirstName,
    LastName,
    Gender,
    'Possible gender mismatch — verify with HR' AS flag
FROM bronze.employees
WHERE (FirstName IN ('Holly', 'Julie', 'Nicole', 'Christine',
                     'Desiree', 'Daphne', 'Sonya', 'Lindsay',
                     'Katina', 'Wendi', 'Kari', 'Tonia', 'Janet',
                     'Shelby', 'Darnell')
       AND Gender = 'M')
   OR (FirstName IN ('Pablo', 'Chadwick', 'Jean', 'Bernard',
                     'Warren', 'Seth', 'Devon')
       AND Gender = 'F')
-- Shows employees where name and gender might not match
-- Business must confirm before changing

-- Check 7: BirthDate format validation
-- Should convert cleanly to DATE
SELECT
    EmployeeID,
    FirstName,
    BirthDate                                           AS raw_birthdate,
    TRY_CAST(BirthDate AS DATE)                        AS converted_date
FROM bronze.employees
WHERE TRY_CAST(BirthDate AS DATE) IS NULL
-- Expected: 0 rows (all dates should convert cleanly)


-- Check 8: HireDate format validation
SELECT
    EmployeeID,
    FirstName,
    HireDate                                            AS raw_hiredate,
    TRY_CAST(HireDate AS DATETIME)                     AS converted_datetime
FROM bronze.employees
WHERE TRY_CAST(HireDate AS DATETIME) IS NULL
-- Expected: 0 rows

-- Check 9: Age sanity check (should be between 18 and 80)
SELECT
    EmployeeID,
    FirstName,
    LastName,
    TRY_CAST(BirthDate AS DATE)                        AS birthdate,
    DATEDIFF(YEAR,
        TRY_CAST(BirthDate AS DATE),
        GETDATE())                                      AS age
FROM bronze.employees
WHERE DATEDIFF(YEAR,
        TRY_CAST(BirthDate AS DATE),
        GETDATE()) < 18
   OR DATEDIFF(YEAR,
        TRY_CAST(BirthDate AS DATE),
        GETDATE()) > 80
-- Expected: 0 rows but flag for review if any appear


-- Check 10: HireDate should be after BirthDate
-- Employee must be at least 16 when hired
SELECT
    EmployeeID,
    FirstName,
    LastName,
    TRY_CAST(BirthDate AS DATE)                        AS birthdate,
    TRY_CAST(HireDate  AS DATETIME)                    AS hiredate,
    DATEDIFF(YEAR,
        TRY_CAST(BirthDate AS DATE),
        TRY_CAST(HireDate  AS DATETIME))               AS age_at_hire
FROM bronze.employees
WHERE DATEDIFF(YEAR,
        TRY_CAST(BirthDate AS DATE),
        TRY_CAST(HireDate  AS DATETIME)) < 16
-- Expected: 0 rows


-- Check 11: Verify CityID links to cities table
SELECT
    e.EmployeeID,
    e.FirstName,
    e.LastName,
    e.CityID
FROM bronze.employees e
LEFT JOIN bronze.cities c
    ON e.CityID = c.CityID
WHERE c.CityID IS NULL
-- Expected: 0 rows


-- Check 12: MiddleInitial length check
SELECT
    LEN(MiddleInitial)  AS initial_length,
    COUNT(*)            AS count_of_rows
FROM bronze.employees
WHERE MiddleInitial IS NOT NULL
GROUP BY LEN(MiddleInitial)
-- Expected: all values = 1


-- Check 13: Whitespace check
SELECT
    COUNT(CASE WHEN LEN(FirstName)     != LEN(TRIM(FirstName))     THEN 1 END) AS firstname_spaces,
    COUNT(CASE WHEN LEN(MiddleInitial) != LEN(TRIM(MiddleInitial)) THEN 1 END) AS middle_spaces,
    COUNT(CASE WHEN LEN(LastName)      != LEN(TRIM(LastName))      THEN 1 END) AS lastname_spaces,
    COUNT(CASE WHEN LEN(Gender)        != LEN(TRIM(Gender))        THEN 1 END) AS gender_spaces
FROM bronze.employees


-- Check 14: ID sequence gap check
SELECT
    MIN(EmployeeID)                                     AS min_id,
    MAX(EmployeeID)                                     AS max_id,
    COUNT(*)                                            AS total_rows,
    MAX(EmployeeID) - MIN(EmployeeID) + 1              AS expected_rows,
    MAX(EmployeeID) - MIN(EmployeeID) + 1 - COUNT(*)  AS missing_ids
FROM bronze.employees
-- Expected: missing_ids = 0


-----------Checking for data quality in the bronze.sales table---------------
---count of rows


select
count(*) AS count_of_rows
from bronze.sales

---expected rows 6758125

--checking for null values

select
count(*) AS countofrows,
SUM(CASE WHEN SalesID IS NULL THEN 1 ELSE 0 END) AS NullSalesID,
    SUM(CASE WHEN SalesPersonID IS NULL THEN 1 ELSE 0 END) AS NullSalesPersonID,
    SUM(CASE WHEN CustomerID IS NULL THEN 1 ELSE 0 END) AS NullCustomerID,
    SUM(CASE WHEN ProductID IS NULL THEN 1 ELSE 0 END) AS NullProductID,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS NullQuantity,
    SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS NullDiscount,
    SUM(CASE WHEN TotalPrice IS NULL THEN 1 ELSE 0 END) AS NullTotalPrice,
    SUM(CASE WHEN SalesDate IS NULL THEN 1 ELSE 0 END) AS NullSalesDate,
    SUM(CASE WHEN TransactionNumber IS NULL THEN 1 ELSE 0 END) AS NullTransactionNumber
FROM bronze.sales;

----salesdate contains null values

---checking for duplicate salesID

SELECT
SalesID,
COUNT(*) AS duplicate_count
FROM bronze.sales
WHERE SalesID IS NOT NULL
GROUP BY salesID
HAVING COUNT(*) > 1 
ORDER BY duplicate_count DESC
---Expected no duplicates


---checking invalid quantities

SELECT* 
FROM bronze.sales
WHERE Quantity <0


---checking for invalid discounts

SELECT*
FROM bronze.sales
WHERE Discount < 0 OR DISCOUNT > 100

---checking for invalid totalprices

SELECT*
FROM bronze.sales
WHERE TotalPrice < 0

--- checking wether sales dates can be convereted
SELECT *
FROM bronze.sales
WHERE TRY_CAST(SalesDate AS DATE) IS NULL;

-- checking for leading/trailing spaces

SELECT
    COUNT(CASE WHEN LEN(TRIM(TransactionNumber)) <> LEN(TransactionNumber) THEN 1 END) AS TransactionNumberSpaces
FROM bronze.sales;

--- checking for orphan foreign keys
--invalid employees
SELECT s.*
FROM bronze.sales s
LEFT JOIN bronze.employees e
    ON s.SalesPersonID = e.EmployeeID
WHERE e.EmployeeID IS NULL;

-- invalid customers

SELECT s.*
FROM bronze.sales s
LEFT JOIN bronze.customers c
    ON s.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL;

--invalid products
SELECT s.*
FROM bronze.sales s
LEFT JOIN bronze.products p
    ON s.ProductID = p.ProductID
WHERE p.ProductID IS NULL;
