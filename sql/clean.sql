-- clean.sql
-- check.sql did not show any big problems, but I still want a final table with the correct
-- data types and the extra columns I need for the analysis (revenue, profit, delay, stock status).
-- The imported table dbo.supplychain stays untouched.

USE SupplyChainDB;
GO

IF OBJECT_ID('dbo.supplychain_clean', 'U') IS NOT NULL
    DROP TABLE dbo.supplychain_clean;
GO

WITH typed AS (
    SELECT
        LTRIM(RTRIM(Product_ID))                  AS Product_ID,
        LTRIM(RTRIM(Product_Name))                AS Product_Name,
        LTRIM(RTRIM(Category))                    AS Category,
        LTRIM(RTRIM(Supplier_Name))               AS Supplier_Name,
        TRY_CAST(Order_Date    AS DATE)           AS Order_Date,
        TRY_CAST(Delivery_Date AS DATE)           AS Delivery_Date,
        TRY_CAST(Stock_Quantity AS INT)           AS Stock_Quantity,
        TRY_CAST(Reorder_Level  AS INT)           AS Reorder_Level,
        TRY_CAST(Units_Sold     AS INT)           AS Units_Sold,
        TRY_CAST(Purchase_Cost  AS DECIMAL(10,2)) AS Purchase_Cost,
        TRY_CAST(Selling_Price  AS DECIMAL(10,2)) AS Selling_Price,
        LTRIM(RTRIM(Warehouse_Location))          AS Warehouse_Location,
        TRY_CAST(Shipping_Time_Days AS INT)       AS Shipping_Time_Days
    FROM dbo.supplychain
),
numbered AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY Product_ID ORDER BY Order_Date) AS rn
    FROM typed
),
good AS (
    -- one row per Product_ID and only valid rows
    SELECT *
    FROM numbered
    WHERE rn = 1
      AND Product_ID IS NOT NULL
      AND Order_Date IS NOT NULL
      AND Delivery_Date IS NOT NULL
      AND Delivery_Date >= Order_Date
      AND Stock_Quantity >= 0
      AND Units_Sold >= 0
      AND Purchase_Cost > 0
      AND Selling_Price > 0
      AND Shipping_Time_Days >= 0
),
cut AS (
    -- fast moving = top 25% of Units_Sold, slow moving = bottom 25%
    SELECT DISTINCT
           PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY Units_Sold) OVER () AS slow_cut,
           PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY Units_Sold) OVER () AS fast_cut
    FROM good
)
SELECT
    g.Product_ID, g.Product_Name, g.Category, g.Supplier_Name,
    g.Order_Date, g.Delivery_Date,
    g.Stock_Quantity, g.Reorder_Level, g.Units_Sold,
    g.Purchase_Cost, g.Selling_Price,
    g.Warehouse_Location, g.Shipping_Time_Days,

    -- money
    CAST(g.Units_Sold * g.Selling_Price AS DECIMAL(14,2))                      AS Revenue,
    CAST(g.Selling_Price - g.Purchase_Cost AS DECIMAL(10,2))                   AS Unit_Profit,
    CAST(g.Units_Sold * (g.Selling_Price - g.Purchase_Cost) AS DECIMAL(14,2))  AS Total_Profit,

    -- delivery (the dataset has no promised date, so I treat more than 7 days as a delay)
    DATEDIFF(DAY, g.Order_Date, g.Delivery_Date)                               AS Delivery_Days,
    CASE WHEN g.Shipping_Time_Days > 7 THEN g.Shipping_Time_Days - 7 ELSE 0 END AS Delay_Days,
    CASE WHEN g.Shipping_Time_Days > 7 THEN 1 ELSE 0 END                       AS Is_Delayed,

    -- stock status
    CASE WHEN g.Stock_Quantity = 0                        THEN 'Out of Stock'
         WHEN g.Stock_Quantity <= g.Reorder_Level         THEN 'Understock'
         WHEN g.Stock_Quantity >= 3 * g.Reorder_Level     THEN 'Overstock'
         ELSE 'Healthy' END                                                    AS Stock_Status,

    -- fast / slow moving
    CASE WHEN g.Units_Sold >= c.fast_cut THEN 'Fast'
         WHEN g.Units_Sold <= c.slow_cut THEN 'Slow'
         ELSE 'Medium' END                                                     AS Movement,

    YEAR(g.Order_Date)                                                         AS Order_Year,
    MONTH(g.Order_Date)                                                        AS Order_Month,
    DATENAME(MONTH, g.Order_Date)                                              AS Month_Name
INTO dbo.supplychain_clean
FROM good g
CROSS JOIN cut c;
GO

ALTER TABLE dbo.supplychain_clean ALTER COLUMN Product_ID VARCHAR(20) NOT NULL;
GO

-- did I lose any rows? both should be 15000
SELECT
    (SELECT COUNT(*) FROM dbo.supplychain)       AS rows_before,
    (SELECT COUNT(*) FROM dbo.supplychain_clean) AS rows_after;

-- stock status counts (expected: Overstock 6115, Healthy 5870, Understock 2983, Out of Stock 32)
SELECT Stock_Status, COUNT(*) AS records
FROM dbo.supplychain_clean
GROUP BY Stock_Status
ORDER BY records DESC;

-- delayed records (expected about 4502, which is 30%)
SELECT SUM(Is_Delayed) AS delayed_records, COUNT(*) AS total_records
FROM dbo.supplychain_clean;

SELECT TOP 10 * FROM dbo.supplychain_clean ORDER BY Order_Date;
