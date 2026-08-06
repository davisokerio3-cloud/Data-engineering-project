# Data-engineering-project
# Sales Data Warehouse Project

## Project Overview

This project demonstrates the design and implementation of a modern **Sales Data Warehouse** using **Microsoft SQL Server**. The objective was to build a complete ETL (Extract, Transform, Load) pipeline that transforms raw CSV files into a business-ready analytical model following the **Bronze, Silver, and Gold** architecture.

The project covers the complete data engineering workflow, including data ingestion, data cleaning, transformation, data quality validation, and analytical modeling. The final Gold layer provides business-friendly views that can be connected directly to reporting tools such as **Power BI**.

---

## Project Architecture

```
CSV Files
     │
     ▼
Bronze Layer
(Raw Data)
     │
     ▼
Silver Layer
(Cleaned & Standardized Data)
     │
     ▼
Gold Layer
(Business Views)
     │
     ▼
Power BI Dashboard
```

---

## Technologies Used

* Microsoft SQL Server 2025 Express
* SQL Server Management Studio (SSMS)
* T-SQL
* Git & GitHub
* Power BI

---

## Dataset

The project uses seven CSV files representing a retail sales system:

* Categories
* Cities
* Countries
* Customers
* Employees
* Products
* Sales

---

## ETL Process

### Bronze Layer

The Bronze layer stores the raw data exactly as received from the source files.

Tasks completed:

* Created Bronze schema
* Created raw tables
* Loaded CSV files using BULK INSERT
* Preserved original source data without transformations

---

### Silver Layer

The Silver layer contains cleaned and standardized data.

Data quality improvements include:

* Removing leading and trailing spaces
* Standardizing text values
* Handling NULL values
* Converting string dates using TRY_CAST()
* Validating numeric values
* Cleaning product classifications
* Converting IsAllergic values from 1/0 to True/False
* Removing invalid records
* Recalculating incorrect TotalPrice values using:

```
TotalPrice = Quantity × Product Price × (1 - Discount)
```

---

### Gold Layer

The Gold layer provides business-ready analytical views built from the Silver layer.

Views include:

* dim_customers
* dim_products
* dim_employees
* fact_sales

These views simplify reporting and support business intelligence dashboards.

---

## Data Quality Checks

The project includes several validation techniques:

* NULL value checks
* Duplicate detection
* Invalid date validation
* Text trimming
* Invalid product class handling
* Price validation
* Sales recalculation
* Referential integrity verification

---

## Project Structure

```
Sales-Data-Warehouse/
│
├── Bronze
│   ├── 01_Create_Bronze_Tables.sql
│   └── 02_Load_Bronze_Data.sql
│
├── Silver
│   ├── 01_Create_Silver_Tables.sql
│   └── 02_Load_Silver_Data.sql
│
├── Gold
│   ├── 01_Create_Gold_Views.sql
│   └── 02_Gold_Reporting_Queries.sql
│
├── PowerBI
│   └── SalesDashboard.pbix
│
├── Dataset
│   └── CSV Files
│
└── README.md
```

---

## Business Reports

The Gold layer supports business reporting through SQL queries and Power BI dashboards.

Example KPIs include:

* Total Sales
* Total Orders
* Total Customers
* Total Products Sold
* Total Quantity Sold
* Average Order Value
* Average Discount

Example reports include:

* Sales by Category
* Sales by Product
* Sales by Customer
* Employee Performance
* Sales by Country
* Sales by City
* Monthly Sales Trend
* Product Class Performance

---

## Skills Demonstrated

* Data Warehousing
* ETL Development
* Data Cleaning
* SQL Programming
* Data Modeling
* Data Quality Assessment
* Query Optimization
* Business Intelligence
* Relational Database Design
* Git Version Control

---

## Future Improvements

Potential enhancements for the project include:

* Implementing Slowly Changing Dimensions (SCD Type 2)
* Automating ETL with SQL Server Agent
* Adding incremental data loads
* Creating indexes for performance optimization
* Developing advanced Power BI dashboards
* Building stored procedures for the Gold layer

---

## Author

**Davis Okerio**

Information Science Graduate | Aspiring Data Engineer | Data Analyst


