# Supply Chain & Inventory Analysis: Short Insights Summary

Project 3 | Mentor: Tarun Kumar
Data: 15,000 records (orders from Jan 2023 to Dec 2024) | Tools: Excel, SQL Server (SupplyChainDB), Power BI

## Key numbers

| KPI | Value |
|---|---|
| Total Units Sold | 2,222,508 |
| Total Revenue | 3,076,312,144 |
| Total Profit | 612,924,204 |
| Profit Margin | 19.92% |
| Average Shipping Time | 5.50 days |
| Total Stock Available | 3,763,769 units |

Revenue = Units Sold x Selling Price. Profit = Units Sold x (Selling Price - Purchase Cost). A delivery is counted as delayed when shipping takes more than 7 days.

## Answers to the 5 business questions

1. **Products often out of stock:** Completely out of stock is rare (32 records, 0.2%). Phone (6), TV (5), Laptop (4) and Watch (4) have the most. If I count stock at or below the reorder level, about 20% of records are affected, and Tablet is the highest (21.7%), then AC (20.9%) and Camera (20.8%).
2. **Suppliers with the highest delays:** Supplier E has the highest delays: 30.9% of its orders took more than 7 days and its average delay is 0.63 days. Supplier C is the best with 28.9% delayed and an average shipping time of 5.39 days. The gap between suppliers is small. Overall, 30.0% of all orders are delayed.
3. **Highest profit products:** Camera (67.29 million, 20.1% margin), then Laptop (62.30 million) and Fan (61.63 million). Shoes has the lowest profit (57.86 million) but actually the best margin (20.4%). By category, Fashion earns the most (157.85 million) and Sports the least (150.94 million).
4. **Optimizing inventory:** 40.8% of records are overstocked (stock is 3 times the reorder level or more) and only 39.1% are at a healthy level. Overall, stock is 1.69 times the units sold. Mixer (43.3% overstock) and Watch (42.8%) have the most excess, while Tablet, AC and Camera need restocking first. Reorder levels should be set from actual sales, and the 10 most overstocked and 10 most understocked records from `analysis.sql` are a good starting list.
5. **Impact of delivery delays on sales:** I could not find any impact. Average units sold per order are 149.2 for 1 to 3 days, 147.7 for 4 to 7 days and 147.8 for 8 to 10 days. The correlation between shipping days and units sold is about -0.007, which is almost zero.

## Other points

- Revenue was 1.57 billion in 2023 and 1.50 billion in 2024 (about 4.3% lower), and profit fell about 4.0%.
- Best month: July 2023 (145.58 million). Worst month: April 2024 (115.45 million).
- Camera is the fastest moving product (153.5 units per record) and Fan the slowest (146.5), but all 10 products are very close.

## Suggestions

- Move or reduce stock where records are overstocked, and raise reorder levels for Tablet, AC and Camera.
- Work with Supplier E on delivery time, since 3 out of 10 orders are late for every supplier.
- Keep Camera and Laptop well stocked, as they bring the highest profit.

## Limitations

- The data has no promised delivery date, so a delay is defined as more than 7 days.
- Product and Category do not match logically, so most results are by product.
- Sales and stock are very evenly spread, so differences between products, suppliers and warehouses are small.

##dashboard

![dashboard](image.png)
