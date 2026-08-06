/*
===============================================================================
DDL Script: Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables 
    if they already exist.
	  Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/
USE DataProject

IF OBJECT_ID('bronze.categories', 'U') IS NOT NULL
    DROP TABLE bronze.categories;
GO

CREATE TABLE bronze.categories (
CategoryID INT,
CategoryName NVARCHAR(50)
   
);
GO

IF OBJECT_ID('bronze.cities', 'U') IS NOT NULL
    DROP TABLE bronze.cities;
GO

CREATE TABLE bronze.cities (
CityID  INT,
CityName NVARCHAR(50),
Zipcode INT,
CountryID INT
   
);
GO

IF OBJECT_ID('bronze.countries', 'U') IS NOT NULL
    DROP TABLE bronze.countries;
GO

CREATE TABLE bronze.countries (
   CountryID INT,
   CountryName NVARCHAR(50),
   CountryCode NVARCHAR(10)

);
GO

IF OBJECT_ID('bronze.customers', 'U') IS NOT NULL
    DROP TABLE bronze.customers;
GO

CREATE TABLE bronze.customers (
  CustomerID INT,
  FirstName NVARCHAR(50),
  MiddleInitial NVARCHAR(5),
  LastName NVARCHAR(50),
  CityID INT,
  Address NVARCHAR(100)

);
GO

IF OBJECT_ID('bronze.employees', 'U') IS NOT NULL
    DROP TABLE bronze.employees;
GO

CREATE TABLE bronze.employees(
EmployeeID INT,
FirstName NVARCHAR(50),
MiddleInitial NVARCHAR(5),
LastName NVARCHAR(50),
BirthDate NVARCHAR(30),
Gender NVARCHAR(50),
CityID INT,
HireDate NVARCHAR(30)

);

GO
IF OBJECT_ID('bronze.products', 'U') IS NOT NULL
    DROP TABLE bronze.products;
    
    GO
    CREATE TABLE  bronze.products(

    ProductID NVARCHAR(50),
    ProductName NVARCHAR(255),
    Price NVARCHAR(50),
    CategoryID NVARCHAR(50),
    Class NVARCHAR(50),
    ModifyDate NVARCHAR(50),
    Resistance NVARCHAR(50),
    IsAllergic NVARCHAR(50),
    VitalityDays NVARCHAR(50)

);
GO

IF OBJECT_ID('bronze.sales', 'U') IS NOT NULL
    DROP TABLE bronze.sales;
GO

CREATE TABLE bronze.sales (
  SalesID INT,
  SalesPersonID INT,
  CustomerID INT,
  ProductID INT,
  Quantity INT,
  Discount DECIMAL(10,2),
  TotalPrice DECIMAL(10, 2),
  SalesDate  NVARCHAR(30),
  TransactionNumber NVARCHAR(25)
);
GO

USE DataProject;
GO

IF OBJECT_ID('silver.products','U') IS NOT NULL
    DROP TABLE silver.products;
GO

CREATE TABLE silver.products
(
    ProductID      INT             NOT NULL,
    ProductName    NVARCHAR(100)   NOT NULL,
    Price          DECIMAL(10,4)   NOT NULL,
    CategoryID     INT             NOT NULL,
    Class          NVARCHAR(20)    NOT NULL,
    ModifyDate     DATE            NULL,
    Resistant      NVARCHAR(20)    NOT NULL,
    IsAllergic     NVARCHAR(20)    NOT NULL,
    VitalityDays   DECIMAL(10,1)   NULL
);
GO

TRUNCATE TABLE silver.products;

INSERT INTO silver.products
(
    ProductID,
    ProductName,
    Price,
    CategoryID,
    Class,
    ModifyDate,
    Resistant,
    IsAllergic,
    VitalityDays
)
SELECT

    ProductID,

    TRIM(ProductName),

    Price,

    CategoryID,

    CASE
        WHEN TRIM(Class) IN ('Low','Medium','High')
        THEN TRIM(Class)
        ELSE 'Unknown'
    END,

    TRY_CAST(ModifyDate AS DATE),

    CASE
        WHEN TRIM(Resistant) IN ('Durable','Weak','Unknown')
        THEN TRIM(Resistant)
        ELSE 'Unknown'
    END,
  CASE
        WHEN IsAllergic = 1 THEN 'True'
        WHEN IsAllergic = 0 THEN 'False'
        ELSE NULL
    END AS IsAllergic,

    CASE
        WHEN VitalityDays < 0 THEN NULL
        ELSE VitalityDays
    END

FROM dbo.[bronze.products]
WHERE
    ProductID IS NOT NULL
    AND ProductName IS NOT NULL
    AND Price > 0
    AND CategoryID IS NOT NULL;



    ALTER TABLE silver.products
ALTER COLUMN IsAllergic NVARCHAR(10) NULL;


------- Recalculate TotalPrice using the product's unit price, quantity, and discount.
-- The source TotalPrice contains invalid zero values, so it is recalculated
-- to ensure accurate and consistent sales values in the Silver layer.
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
    s.SalesID,
    s.SalesPersonID,
    s.CustomerID,
    s.ProductID,
    s.Quantity,
    s.Discount,

    ROUND(
        s.Quantity * p.Price * (1 - s.Discount),
        2
    ) AS TotalPrice,

    TRY_CAST(s.SalesDate AS DATE) AS SalesDate,

    TRIM(s.TransactionNumber)

FROM bronze.sales AS s
INNER JOIN dbo.[bronze.products] AS p
    ON s.ProductID = p.ProductID
WHERE
    s.SalesID IS NOT NULL
    AND s.SalesPersonID IS NOT NULL
    AND s.CustomerID IS NOT NULL
    AND s.ProductID IS NOT NULL
    AND s.Quantity > 0
    AND TRY_CAST(s.SalesDate AS DATE) IS NOT NULL;

   
