-- analysis.sql
-- Project 3: Supply Chain & Inventory Analysis
-- All queries run on dbo.supplychain_clean (made in clean.sql)
-- Profit = Units_Sold x (Selling_Price - Purchase_Cost), Revenue = Units_Sold x Selling_Price
-- A delivery is "delayed" when Shipping_Time_Days is more than 7

USE SupplyChainDB;
GO

-------------------------------------------------------
-- STEP 2: KPIs
-------------------------------------------------------

SELECT
    SUM(Units_Sold)                                              AS total_units_sold,     -- 2,222,508
    SUM(Revenue)                                                 AS total_revenue,        -- 3,076,312,144
    SUM(Total_Profit)                                            AS total_profit,         -- 612,924,204
    CAST(AVG(CAST(Shipping_Time_Days AS FLOAT)) AS DECIMAL(5,2)) AS avg_shipping_days,    -- 5.50
    SUM(Stock_Quantity)                                          AS total_stock,          -- 3,763,769
    CAST(SUM(Total_Profit) * 100.0 / SUM(Revenue) AS DECIMAL(5,2)) AS profit_margin_pct,  -- 19.92
    CAST(AVG(Unit_Profit) AS DECIMAL(10,2))                      AS avg_unit_profit       -- 275.80
FROM dbo.supplychain_clean;

-- stock available vs units sold, by product
SELECT Product_Name,
       SUM(Stock_Quantity) AS stock_available,
       SUM(Units_Sold)     AS units_sold,
       CAST(SUM(Stock_Quantity) * 1.0 / SUM(Units_Sold) AS DECIMAL(5,2)) AS stock_to_sales_ratio
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY stock_to_sales_ratio;


-------------------------------------------------------
-- STEP 3: BUSINESS INSIGHTS
-------------------------------------------------------

-- 3.1 inventory status (overall)
SELECT Stock_Status,
       COUNT(*) AS records,
       CAST(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER () AS DECIMAL(5,2)) AS pct
FROM dbo.supplychain_clean
GROUP BY Stock_Status
ORDER BY records DESC;

-- 3.2 overstock and understock by product
SELECT Product_Name,
       SUM(CASE WHEN Stock_Status = 'Out of Stock' THEN 1 ELSE 0 END) AS out_of_stock,
       SUM(CASE WHEN Stock_Status = 'Understock'   THEN 1 ELSE 0 END) AS understock,
       SUM(CASE WHEN Stock_Status = 'Healthy'      THEN 1 ELSE 0 END) AS healthy,
       SUM(CASE WHEN Stock_Status = 'Overstock'    THEN 1 ELSE 0 END) AS overstock,
       COUNT(*) AS total_records,
       CAST(SUM(CASE WHEN Stock_Status IN ('Out of Stock','Understock') THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS under_or_out_pct,
       CAST(SUM(CASE WHEN Stock_Status = 'Overstock' THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS overstock_pct
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY under_or_out_pct DESC;

-- 3.3 fast moving vs slow moving products
SELECT Product_Name,
       SUM(Units_Sold)                                   AS total_units,
       CAST(AVG(CAST(Units_Sold AS FLOAT)) AS DECIMAL(6,1)) AS avg_units_per_record,
       SUM(CASE WHEN Movement = 'Fast' THEN 1 ELSE 0 END) AS fast_records,
       SUM(CASE WHEN Movement = 'Slow' THEN 1 ELSE 0 END) AS slow_records,
       RANK() OVER (ORDER BY SUM(Units_Sold) DESC)        AS sales_rank
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY total_units DESC;

-- 3.4 supplier performance
SELECT Supplier_Name,
       COUNT(*)                                                       AS orders,
       CAST(AVG(CAST(Shipping_Time_Days AS FLOAT)) AS DECIMAL(4,2))   AS avg_shipping_days,
       SUM(Is_Delayed)                                                AS delayed_orders,
       CAST(SUM(Is_Delayed) * 100.0 / COUNT(*) AS DECIMAL(5,2))       AS delayed_pct,
       CAST(AVG(CAST(Delay_Days AS FLOAT)) AS DECIMAL(4,2))           AS avg_delay_days,
       SUM(Units_Sold)                                                AS units_sold,
       SUM(Revenue)                                                   AS revenue,
       SUM(Total_Profit)                                              AS profit
FROM dbo.supplychain_clean
GROUP BY Supplier_Name
ORDER BY avg_delay_days DESC;

-- 3.5 delivery delay (orders by shipping days)
SELECT Shipping_Time_Days,
       COUNT(*) AS orders,
       CASE WHEN Shipping_Time_Days > 7 THEN 'Delayed' ELSE 'On time' END AS delivery_status
FROM dbo.supplychain_clean
GROUP BY Shipping_Time_Days
ORDER BY Shipping_Time_Days;

SELECT CAST(SUM(Is_Delayed) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS delayed_pct_overall,      -- 30.01
       CAST(AVG(CAST(Delay_Days AS FLOAT)) AS DECIMAL(4,2))     AS avg_delay_days_all        -- 0.60
FROM dbo.supplychain_clean;

-- 3.6 high profit and low profit products
SELECT Product_Name,
       SUM(Units_Sold)   AS units_sold,
       SUM(Revenue)      AS revenue,
       SUM(Total_Profit) AS profit,
       CAST(SUM(Total_Profit) * 100.0 / SUM(Revenue) AS DECIMAL(5,2)) AS margin_pct,
       CAST(AVG(Unit_Profit) AS DECIMAL(10,2))                         AS avg_unit_profit,
       RANK() OVER (ORDER BY SUM(Total_Profit) DESC)                   AS profit_rank
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY profit DESC;

-- profit by category (for the dashboard)
SELECT Category, SUM(Revenue) AS revenue, SUM(Total_Profit) AS profit
FROM dbo.supplychain_clean
GROUP BY Category
ORDER BY profit DESC;


-------------------------------------------------------
-- BUSINESS QUESTIONS
-------------------------------------------------------

-- Q1. which products are frequently out of stock?
-- (fully out of stock is rare, so I also count records at or below the reorder level)
SELECT Product_Name,
       SUM(CASE WHEN Stock_Status = 'Out of Stock' THEN 1 ELSE 0 END) AS out_of_stock_records,
       SUM(CASE WHEN Stock_Quantity <= Reorder_Level THEN 1 ELSE 0 END) AS at_or_below_reorder,
       CAST(SUM(CASE WHEN Stock_Quantity <= Reorder_Level THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS pct_at_or_below_reorder
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY out_of_stock_records DESC, pct_at_or_below_reorder DESC;

-- Q2. which suppliers have the highest delivery delays?
SELECT TOP 1 Supplier_Name,
       CAST(AVG(CAST(Delay_Days AS FLOAT)) AS DECIMAL(4,2)) AS avg_delay_days,
       CAST(SUM(Is_Delayed) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS delayed_pct
FROM dbo.supplychain_clean
GROUP BY Supplier_Name
ORDER BY avg_delay_days DESC;

-- Q3. which products generate the highest profit? (top 3)
SELECT TOP 3 Product_Name, SUM(Total_Profit) AS profit
FROM dbo.supplychain_clean
GROUP BY Product_Name
ORDER BY profit DESC;

-- Q4. how can inventory be optimized?
-- (a) stock status by warehouse
SELECT Warehouse_Location,
       SUM(CASE WHEN Stock_Status IN ('Out of Stock','Understock') THEN 1 ELSE 0 END) AS understock_records,
       SUM(CASE WHEN Stock_Status = 'Overstock' THEN 1 ELSE 0 END)                   AS overstock_records,
       COUNT(*) AS total_records
FROM dbo.supplychain_clean
GROUP BY Warehouse_Location
ORDER BY Warehouse_Location;

-- (b) 10 records that need restocking the most
SELECT TOP 10 Product_ID, Product_Name, Supplier_Name, Warehouse_Location,
       Stock_Quantity, Reorder_Level, Reorder_Level - Stock_Quantity AS shortfall
FROM dbo.supplychain_clean
WHERE Stock_Status IN ('Out of Stock','Understock')
ORDER BY shortfall DESC, Units_Sold DESC;

-- (c) 10 records with the biggest excess stock (over 3 x reorder level)
SELECT TOP 10 Product_ID, Product_Name, Supplier_Name, Warehouse_Location,
       Stock_Quantity, Reorder_Level, Stock_Quantity - 3 * Reorder_Level AS excess_stock
FROM dbo.supplychain_clean
WHERE Stock_Status = 'Overstock'
ORDER BY excess_stock DESC;

-- Q5. what is the impact of delivery delays on sales?
SELECT b.delivery_bucket,
       COUNT(*)                                                    AS orders,
       CAST(AVG(CAST(s.Units_Sold AS FLOAT)) AS DECIMAL(6,1))      AS avg_units_sold,
       CAST(AVG(s.Revenue) AS DECIMAL(12,0))                       AS avg_revenue,
       CAST(AVG(s.Total_Profit) AS DECIMAL(12,0))                  AS avg_profit
FROM dbo.supplychain_clean s
CROSS APPLY (SELECT CASE WHEN s.Shipping_Time_Days <= 3 THEN '1-3 days (fast)'
                         WHEN s.Shipping_Time_Days <= 7 THEN '4-7 days (normal)'
                         ELSE '8-10 days (delayed)' END AS delivery_bucket) b
GROUP BY b.delivery_bucket
ORDER BY b.delivery_bucket;

-- correlation between shipping days and units sold (close to 0 = no relation)
SELECT CAST((n * sxy - sx * sy) / SQRT((n * sxx - sx * sx) * (n * syy - sy * sy)) AS DECIMAL(8,4)) AS correlation
FROM (
    SELECT CAST(COUNT(*) AS FLOAT)                                         AS n,
           SUM(CAST(Shipping_Time_Days AS FLOAT))                          AS sx,
           SUM(CAST(Units_Sold AS FLOAT))                                  AS sy,
           SUM(CAST(Shipping_Time_Days AS FLOAT) * Units_Sold)             AS sxy,
           SUM(POWER(CAST(Shipping_Time_Days AS FLOAT), 2))                AS sxx,
           SUM(POWER(CAST(Units_Sold AS FLOAT), 2))                        AS syy
    FROM dbo.supplychain_clean
) t;


-------------------------------------------------------
-- EXTRA CHECKS (for the summary and dashboard)
-------------------------------------------------------

-- 2023 vs 2024
SELECT Order_Year, SUM(Units_Sold) AS units, SUM(Revenue) AS revenue, SUM(Total_Profit) AS profit
FROM dbo.supplychain_clean
GROUP BY Order_Year
ORDER BY Order_Year;

-- monthly revenue
SELECT Order_Year, Order_Month, Month_Name, SUM(Revenue) AS revenue
FROM dbo.supplychain_clean
GROUP BY Order_Year, Order_Month, Month_Name
ORDER BY Order_Year, Order_Month;

-- best and worst month
SELECT TOP 1 'Best month' AS label, DATEFROMPARTS(Order_Year, Order_Month, 1) AS month_start, SUM(Revenue) AS revenue
FROM dbo.supplychain_clean GROUP BY Order_Year, Order_Month ORDER BY revenue DESC;
SELECT TOP 1 'Worst month' AS label, DATEFROMPARTS(Order_Year, Order_Month, 1) AS month_start, SUM(Revenue) AS revenue
FROM dbo.supplychain_clean GROUP BY Order_Year, Order_Month ORDER BY revenue ASC;
