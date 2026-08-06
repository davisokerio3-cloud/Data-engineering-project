/*
===============================================================================
Gold Layer Reporting Queries
===============================================================================
Script Purpose:
    This script contains business reporting queries used for dashboards
    and KPI analysis. The queries are based on the Gold layer views and
    can be connected directly to Power BI for visualization.

Author: Davis Okerio
===============================================================================
*/

USE DataProject;
GO

/*=============================================================================
    KPI 1 - Total Sales
=============================================================================*/
SELECT
    SUM(TotalPrice) AS TotalSales
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 2 - Total Orders
=============================================================================*/
SELECT
    COUNT(*) AS TotalOrders
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 3 - Total Customers
=============================================================================*/
SELECT
    COUNT(DISTINCT CustomerID) AS TotalCustomers
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 4 - Total Products Sold
=============================================================================*/
SELECT
    COUNT(DISTINCT ProductID) AS TotalProductsSold
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 5 - Total Quantity Sold
=============================================================================*/
SELECT
    SUM(Quantity) AS TotalQuantitySold
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 6 - Average Order Value
=============================================================================*/
SELECT
    AVG(TotalPrice) AS AverageOrderValue
FROM gold.fact_sales;
GO

/*=============================================================================
    KPI 7 - Average Discount
=============================================================================*/
SELECT
    AVG(Discount) AS AverageDiscount
FROM gold.fact_sales;
GO

/*=============================================================================
    Report 1 - Sales by Category
=============================================================================*/
SELECT
    p.CategoryName,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.ProductID = p.ProductID
GROUP BY
    p.CategoryName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 2 - Top 10 Best Selling Products
=============================================================================*/
SELECT TOP (10)
    p.ProductName,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.ProductID = p.ProductID
GROUP BY
    p.ProductName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 3 - Top 10 Customers by Revenue
=============================================================================*/
SELECT TOP (10)
    CONCAT(c.FirstName,' ',c.LastName) AS CustomerName,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_customers AS c
    ON f.CustomerID = c.CustomerID
GROUP BY
    c.FirstName,
    c.LastName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 4 - Employee Performance
=============================================================================*/
SELECT
    e.EmployeeName,
    SUM(f.TotalPrice) AS TotalSales,
    COUNT(f.SalesID) AS OrdersHandled
FROM gold.fact_sales AS f
JOIN gold.dim_employees AS e
    ON f.SalesPersonID = e.EmployeeID
GROUP BY
    e.EmployeeName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 5 - Sales by Country
=============================================================================*/
SELECT
    c.CountryName,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_customers AS c
    ON f.CustomerID = c.CustomerID
GROUP BY
    c.CountryName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 6 - Sales by City
=============================================================================*/
SELECT
    c.CityName,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_customers AS c
    ON f.CustomerID = c.CustomerID
GROUP BY
    c.CityName
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 7 - Monthly Sales Trend
=============================================================================*/
SELECT
    YEAR(SalesDate) AS SalesYear,
    MONTH(SalesDate) AS SalesMonth,
    SUM(TotalPrice) AS TotalSales
FROM gold.fact_sales
GROUP BY
    YEAR(SalesDate),
    MONTH(SalesDate)
ORDER BY
    SalesYear,
    SalesMonth;
GO

/*=============================================================================
    Report 8 - Sales by Product Class
=============================================================================*/
SELECT
    p.Class,
    SUM(f.TotalPrice) AS TotalSales
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.ProductID = p.ProductID
GROUP BY
    p.Class
ORDER BY
    TotalSales DESC;
GO

/*=============================================================================
    Report 9 - Allergic vs Non-Allergic Products
=============================================================================*/
SELECT
    IsAllergic,
    COUNT(*) AS ProductCount
FROM gold.dim_products
GROUP BY
    IsAllergic;
GO

/*=============================================================================
    Report 10 - Best Selling Products by Quantity
=============================================================================*/
SELECT TOP (10)
    p.ProductName,
    SUM(f.Quantity) AS QuantitySold
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.ProductID = p.ProductID
GROUP BY
    p.ProductName
ORDER BY
    QuantitySold DESC;
GO
