# Supply Chain & Inventory Analysis (Data Analyst Project 3)

Mentor: Tarun Kumar
Tools: Excel, SQL Server (SSMS), Power BI

## About the project

This project is about how a company manages its supply chain and inventory. The dataset has 15,000 records with stock levels, reorder levels, units sold, costs, prices, suppliers, warehouses and shipping times. I cleaned the data in Excel, loaded it into SQL Server, checked and cleaned it again with SQL, did the analysis with queries, and built a dashboard in Power BI.

The business questions I wanted to answer:

1. Which products are frequently out of stock?
2. Which suppliers have the highest delivery delays?
3. Which products generate the highest profit?
4. How can inventory be optimized?
5. What is the impact of delivery delays on sales?

## Dataset

15,000 rows and 13 columns.

| Column | What it is |
|---|---|
| Product_ID | Unique id of the record |
| Product_Name | 10 products |
| Category | 4 categories |
| Supplier_Name | 5 suppliers |
| Order_Date | Date of the order (2023 to 2024) |
| Delivery_Date | Date the order was delivered |
| Stock_Quantity | Units in stock |
| Reorder_Level | Stock level at which the product should be reordered |
| Units_Sold | Units sold |
| Purchase_Cost | Cost per unit |
| Selling_Price | Price per unit |
| Warehouse_Location | 5 warehouses |
| Shipping_Time_Days | Days taken to deliver (1 to 10) |

## Definitions I used

The dataset does not give some of these directly, so I decided them myself:

- **Revenue** = Units_Sold x Selling_Price
- **Profit** = Units_Sold x (Selling_Price - Purchase_Cost). The project document gives the per-unit profit (Selling_Price - Purchase_Cost), so I keep that as `Unit_Profit` and use the total for the KPIs.
- **Delayed delivery:** there is no promised date in the data, so I treat a shipping time of more than 7 days as a delay. Delay days = shipping days - 7.
- **Stock status:**
  - Out of Stock: stock is 0
  - Understock: stock is at or below the reorder level
  - Overstock: stock is 3 times the reorder level or more
  - Healthy: everything else
- **Fast / slow moving:** top 25% of Units_Sold is fast, bottom 25% is slow, the rest is medium.

## Folder structure

```
Supply_chain_project/
├── raw_data/
│   └── Project-03_supply_chain_inventory_dataset_15000_rows.xlsx
├── cleaned_data/
│   ├── Project-03_supply_chain_inventory_dataset_15000_rows.xlsx
│   └── clean_supplychain_data.csv
├── sql/
│   ├── check.sql
│   ├── clean.sql
│   └── analysis.sql
├── dashboard/
│   ├── Supply_Chain_Dashboard.pbix
│   ├── supply_chain_Dashboard.pdf
│   └── supply_chain_dashboard_.png
├── documentation/
│   ├──Insights_Summary.md
└   ├──README.md
```

## How I did it

**1. Cleaning in Excel**
I made a copy of the raw file, converted it to a table and checked duplicates, blanks, date format, number format, text spaces, negative stock and price problems. The data was already quite clean: I found no duplicates, no blanks and no negative values. There are 32 rows with zero stock and 49 rows with zero sales, and I kept them because they are real records. I saved the result as `clean_supplychain_data.csv`.

**2. Import into SQL Server**
I imported the CSV into a database called `SupplyChainDB` using the SQL Server Import and Export Wizard. The table is `dbo.supplychain`.

**3. check.sql**
Checks only: row count, data types, duplicates, nulls, extra spaces, date range, delivery before order, shipping days against the date difference, negative values and the unique values of every text column.

**4. clean.sql**
Builds the final table `dbo.supplychain_clean` with correct data types and these extra columns: Revenue, Unit_Profit, Total_Profit, Delivery_Days, Delay_Days, Is_Delayed, Stock_Status, Movement, Order_Year, Order_Month and Month_Name. Row count before and after is the same (15,000).

**5. analysis.sql**
KPIs, stock vs units sold, inventory status, fast vs slow products, supplier performance, delivery delay, product profit, the 5 business questions, and a few extra checks (year comparison, monthly revenue).

**6. Dashboard**
Built in Power BI from `supplychain_clean`: KPI cards (Total Revenue, Total Profit and others), an inventory status chart, top selling products, supplier performance, a delivery delay chart and a profit by product chart, with slicers for year, category, supplier and warehouse.

## Main KPIs

| KPI | Value |
|---|---|
| Total Units Sold | 2,222,508 |
| Total Revenue | 3,076,312,144 |
| Total Profit | 612,924,204 |
| Average Shipping Time | 5.50 days |
| Total Stock | 3,763,769 |

The full insights are in `Insights_Summary.md`.

## How to run it

1. Open SSMS and create a database: `CREATE DATABASE SupplyChainDB;`
2. Import `cleaned_data/clean_supplychain_data.csv` as the table `supplychain` (close the CSV in Excel first).
3. Run `check.sql`.
4. Run `clean.sql`.
5. Run `analysis.sql`.

## Limitations

- There is no promised delivery date, so I had to define a delay myself (more than 7 days).
- Product and Category do not match in a logical way (for example Tablet appears under Fashion), so I mostly analysed by Product_Name.
- Units_Sold is higher than Stock_Quantity in about 30% of rows, so I treated stock as the stock level at that point and did not change it.
- The numbers are very evenly spread across products, suppliers and warehouses, so the differences are small and I did not try to force big conclusions from them.

## What I learned

- Cleaning data in Excel and double checking it in SQL.
- Working out business measures (revenue, profit, delay, stock status) from raw columns.
- Using `CASE`, `ROW_NUMBER`, window functions, `PERCENTILE_CONT` and `CROSS APPLY` in SQL Server.
- Why a result like "no impact of delay on sales" is also a useful finding.
