--this query is used to load data into the bronze layers from the  csv files.



USE DataProject;
GO

-- ==========================================
-- Categories
-- ==========================================
TRUNCATE TABLE bronze.categories;

BULK INSERT bronze.categories
FROM 'C:\Users\Admin\Desktop\sales new data\categories.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\categories_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'categories' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.categories;
GO

-- ==========================================
-- Cities
-- ==========================================
TRUNCATE TABLE bronze.cities;

BULK INSERT bronze.cities
FROM 'C:\Users\Admin\Desktop\sales new data\cities.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\cities_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'cities' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.cities;
GO

-- ==========================================
-- Countries
-- ==========================================
TRUNCATE TABLE bronze.countries;

BULK INSERT bronze.countries
FROM 'C:\Users\Admin\Desktop\sales new data\countries.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\countries_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'countries' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.countries;
GO

-- ==========================================
-- Customers
-- ==========================================
TRUNCATE TABLE bronze.customers;

BULK INSERT bronze.customers
FROM 'C:\Users\Admin\Desktop\sales new data\customers.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\customers_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'customers' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.customers;
GO

-- ==========================================
-- Employees
-- ==========================================
TRUNCATE TABLE bronze.employees;

BULK INSERT bronze.employees
FROM 'C:\Users\Admin\Desktop\sales new data\employees.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\employees_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'employees' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.employees;
GO

-- ==========================================
-- Products
-- ==========================================
TRUNCATE TABLE bronze.products;

BULK INSERT bronze.products
FROM 'C:\Users\Admin\Desktop\sales new data\products.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\products_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'products' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.products;
GO

-- ==========================================
-- Sales
-- ==========================================
TRUNCATE TABLE bronze.sales;

BULK INSERT bronze.sales
FROM 'C:\Users\Admin\Desktop\sales new data\sales.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0A',
    FIELDQUOTE = '"',
    ERRORFILE = 'C:\Temp\sales_error',
    MAXERRORS = 100,
    TABLOCK
);

SELECT 'sales' AS TableName, COUNT(*) AS RowsLoaded
FROM bronze.sales;
GO
