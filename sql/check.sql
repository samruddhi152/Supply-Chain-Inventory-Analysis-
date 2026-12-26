-- check.sql
-- Project 3: Supply Chain & Inventory Analysis
-- I imported clean_supplychain_data.csv with the SQL Server Import and Export Wizard
-- into dbo.supplychain. This file only checks the data, it does not change anything.

USE SupplyChainDB;
GO

-- 1. did all the rows come in?
SELECT COUNT(*) AS total_rows FROM dbo.supplychain;          -- should be 15000

SELECT TOP 10 * FROM dbo.supplychain;

-- 2. data types picked by the wizard
SELECT COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'supplychain';

-- 3. duplicates
SELECT Product_ID, COUNT(*) AS times
FROM dbo.supplychain
GROUP BY Product_ID
HAVING COUNT(*) > 1;

-- 4. nulls in every column
SELECT
    SUM(CASE WHEN Product_ID          IS NULL THEN 1 ELSE 0 END) AS product_id_null,
    SUM(CASE WHEN Product_Name        IS NULL THEN 1 ELSE 0 END) AS product_name_null,
    SUM(CASE WHEN Category            IS NULL THEN 1 ELSE 0 END) AS category_null,
    SUM(CASE WHEN Supplier_Name       IS NULL THEN 1 ELSE 0 END) AS supplier_null,
    SUM(CASE WHEN Order_Date          IS NULL THEN 1 ELSE 0 END) AS order_date_null,
    SUM(CASE WHEN Delivery_Date       IS NULL THEN 1 ELSE 0 END) AS delivery_date_null,
    SUM(CASE WHEN Stock_Quantity      IS NULL THEN 1 ELSE 0 END) AS stock_null,
    SUM(CASE WHEN Reorder_Level       IS NULL THEN 1 ELSE 0 END) AS reorder_null,
    SUM(CASE WHEN Units_Sold          IS NULL THEN 1 ELSE 0 END) AS units_sold_null,
    SUM(CASE WHEN Purchase_Cost       IS NULL THEN 1 ELSE 0 END) AS purchase_cost_null,
    SUM(CASE WHEN Selling_Price       IS NULL THEN 1 ELSE 0 END) AS selling_price_null,
    SUM(CASE WHEN Warehouse_Location  IS NULL THEN 1 ELSE 0 END) AS warehouse_null,
    SUM(CASE WHEN Shipping_Time_Days  IS NULL THEN 1 ELSE 0 END) AS shipping_null
FROM dbo.supplychain;

-- 5. extra spaces or empty text
SELECT COUNT(*) AS rows_with_space_problem
FROM dbo.supplychain
WHERE DATALENGTH(Product_ID)         <> DATALENGTH(LTRIM(RTRIM(Product_ID)))
   OR DATALENGTH(Product_Name)       <> DATALENGTH(LTRIM(RTRIM(Product_Name)))
   OR DATALENGTH(Category)           <> DATALENGTH(LTRIM(RTRIM(Category)))
   OR DATALENGTH(Supplier_Name)      <> DATALENGTH(LTRIM(RTRIM(Supplier_Name)))
   OR DATALENGTH(Warehouse_Location) <> DATALENGTH(LTRIM(RTRIM(Warehouse_Location)))
   OR Product_Name = '' OR Supplier_Name = '' OR Warehouse_Location = '';
-- (DATALENGTH because SQL Server ignores trailing spaces when comparing with <>)

-- 6. dates
SELECT MIN(Order_Date)    AS first_order,    MAX(Order_Date)    AS last_order,
       MIN(Delivery_Date) AS first_delivery, MAX(Delivery_Date) AS last_delivery
FROM dbo.supplychain;

-- delivery before order should not happen
SELECT COUNT(*) AS delivery_before_order
FROM dbo.supplychain
WHERE Delivery_Date < Order_Date;

-- does Shipping_Time_Days match the real date difference?
SELECT COUNT(*) AS shipping_days_mismatch
FROM dbo.supplychain
WHERE DATEDIFF(DAY, Order_Date, Delivery_Date) <> Shipping_Time_Days;

-- 7. numbers
SELECT MIN(Stock_Quantity)     AS min_stock,    MAX(Stock_Quantity)     AS max_stock,
       MIN(Reorder_Level)      AS min_reorder,  MAX(Reorder_Level)      AS max_reorder,
       MIN(Units_Sold)         AS min_sold,     MAX(Units_Sold)         AS max_sold,
       MIN(Purchase_Cost)      AS min_cost,     MAX(Purchase_Cost)      AS max_cost,
       MIN(Selling_Price)      AS min_price,    MAX(Selling_Price)      AS max_price,
       MIN(Shipping_Time_Days) AS min_ship,     MAX(Shipping_Time_Days) AS max_ship
FROM dbo.supplychain;

SELECT COUNT(*) AS negative_or_wrong_values
FROM dbo.supplychain
WHERE Stock_Quantity < 0 OR Reorder_Level <= 0 OR Units_Sold < 0
   OR Purchase_Cost <= 0 OR Selling_Price <= 0 OR Shipping_Time_Days < 0;

-- selling price should not be lower than purchase cost
SELECT COUNT(*) AS selling_below_cost
FROM dbo.supplychain
WHERE Selling_Price < Purchase_Cost;

-- zero stock and zero sales (valid rows, just good to know)
SELECT SUM(CASE WHEN Stock_Quantity = 0 THEN 1 ELSE 0 END) AS zero_stock_rows,
       SUM(CASE WHEN Units_Sold     = 0 THEN 1 ELSE 0 END) AS zero_sales_rows,
       SUM(CASE WHEN Units_Sold > Stock_Quantity THEN 1 ELSE 0 END) AS sold_more_than_stock
FROM dbo.supplychain;

-- 8. unique values (looking for spelling mistakes)
SELECT Product_Name,       COUNT(*) AS rows_count FROM dbo.supplychain GROUP BY Product_Name       ORDER BY 1;
SELECT Category,           COUNT(*) AS rows_count FROM dbo.supplychain GROUP BY Category           ORDER BY 1;
SELECT Supplier_Name,      COUNT(*) AS rows_count FROM dbo.supplychain GROUP BY Supplier_Name      ORDER BY 1;
SELECT Warehouse_Location, COUNT(*) AS rows_count FROM dbo.supplychain GROUP BY Warehouse_Location ORDER BY 1;

-- 9. does one product appear under more than one category? (just to see how bad it is)
SELECT Product_Name, COUNT(DISTINCT Category) AS categories
FROM dbo.supplychain
GROUP BY Product_Name
ORDER BY Product_Name;

/*
Result of my checks:
- 15000 rows, no duplicate Product_ID, no nulls, no extra spaces
- order dates 2023-01-01 to 2024-12-31, deliveries up to 2025-01-10
- delivery is never before order, and Shipping_Time_Days matches the date difference
- no negative values, selling price is never below purchase cost
- 32 rows with zero stock and 49 rows with zero sales, both valid so I keep them
- Product and Category do not match logically (each product appears in all 4 categories),
  so I mainly analyse by Product_Name
Data types are set properly in clean.sql
*/
