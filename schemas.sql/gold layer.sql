CREATE VIEW gold.dim_products AS
SELECT
    p.ProductID,
    p.ProductName,
    c.Category_Name,
    p.Price,
    p.Class,
    p.Resistant,
    p.IsAllergic,
    p.VitalityDays
FROM silver.products p
LEFT JOIN silver.categories c
    ON p.CategoryID = c.category_ID;


    CREATE VIEW gold.dim_customers AS
SELECT
    c.CustomerID,
    c.FirstName,
    c.LastName,
    c.Address,
    ct.city_name,
    co.country_name
FROM silver.customers c
LEFT JOIN silver.cities ct
    ON c.CityID = ct.city_id
LEFT JOIN silver.countries co
    ON ct.country_id = co.country_id;


    CREATE VIEW gold.dim_employees AS
SELECT
    e.EmployeeID,
    e.FirstName + ' ' + e.LastName AS EmployeeName,
    e.Gender,
    e.HireDate,
    ct.city_name,
    co.country_name
FROM silver.employees e
LEFT JOIN silver.cities ct
    ON e.CityID = ct.city_id
LEFT JOIN silver.countries co
    ON ct.country_id = co.country_id;

    CREATE VIEW gold.fact_sales AS
SELECT
    SalesID,
    SalesPersonID,
    CustomerID,
    ProductID,
    Quantity,
    Discount,
    TotalPrice,
    SalesDate,
    TransactionNumber
FROM silver.sales;
  

