/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates the Silver tables used in the ETL process.

    The Silver layer stores cleansed and standardized data loaded
    from the Bronze layer.
===============================================================================
*/

USE DataProject;
GO

/*=============================================================================
    Categories
=============================================================================*/

IF OBJECT_ID('silver.categories','U') IS NOT NULL
    DROP TABLE silver.categories;
GO

CREATE TABLE silver.categories
(
    CategoryID      INT             NOT NULL,
    CategoryName    NVARCHAR(50)    NOT NULL
);
GO

/*=============================================================================
    Cities
=============================================================================*/

IF OBJECT_ID('silver.cities','U') IS NOT NULL
    DROP TABLE silver.cities;
GO

CREATE TABLE silver.cities
(
    CityID          INT             NOT NULL,
    CityName        NVARCHAR(50)    NOT NULL,
    ZipCode         INT             NULL,
    CountryID       INT             NOT NULL
);
GO

/*=============================================================================
    Countries
=============================================================================*/

IF OBJECT_ID('silver.countries','U') IS NOT NULL
    DROP TABLE silver.countries;
GO

CREATE TABLE silver.countries
(
    CountryID       INT             NOT NULL,
    CountryName     NVARCHAR(50)    NOT NULL,
    CountryCode     NVARCHAR(10)    NOT NULL
);
GO

/*=============================================================================
    Customers
=============================================================================*/

IF OBJECT_ID('silver.customers','U') IS NOT NULL
    DROP TABLE silver.customers;
GO

CREATE TABLE silver.customers
(
    CustomerID      INT             NOT NULL,
    FirstName       NVARCHAR(50)    NOT NULL,
    MiddleInitial   NVARCHAR(5)     NULL,
    LastName        NVARCHAR(50)    NOT NULL,
    CityID          INT             NOT NULL,
    Address         NVARCHAR(100)   NOT NULL
);
GO

/*=============================================================================
    Employees
=============================================================================*/

IF OBJECT_ID('silver.employees','U') IS NOT NULL
    DROP TABLE silver.employees;
GO

CREATE TABLE silver.employees
(
    EmployeeID      INT             NOT NULL,
    FirstName       NVARCHAR(50)    NOT NULL,
    MiddleInitial   NVARCHAR(5)     NULL,
    LastName        NVARCHAR(50)    NOT NULL,
    BirthDate       DATE            NULL,
    Gender          NVARCHAR(20)    NOT NULL,
    CityID          INT             NOT NULL,
    HireDate        DATE            NULL
);
GO

/*=============================================================================
    Products
=============================================================================*/

IF OBJECT_ID('silver.products','U') IS NOT NULL
    DROP TABLE silver.products;
GO

CREATE TABLE silver.products
(
    ProductID       INT             NOT NULL,
    ProductName     NVARCHAR(100)   NOT NULL,
    Price           DECIMAL(10,4)   NOT NULL,
    CategoryID      INT             NOT NULL,
    Class           NVARCHAR(20)    NOT NULL,
    ModifyDate      DATE            NULL,
    Resistant       NVARCHAR(20)    NOT NULL,
    IsAllergic      NVARCHAR(10)    NULL,
    VitalityDays    DECIMAL(10,1)   NULL
);
GO

/*=============================================================================
    Sales
=============================================================================*/

IF OBJECT_ID('silver.sales','U') IS NOT NULL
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
