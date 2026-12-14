# Business Sales Manager - C# & SQL Retail Model

Built by Lethabo Manzini (ManDATA TECHzini).

## What This Model Helps Small Shops Do

Small shops often run into the same everyday headaches: selling items that are already out of stock, losing track of customer purchases, or guessing which products actually bring in the most money. This project models a practical retail system using C# and SQL, with an offline interactive web model included so anyone can see how it works step by step:

- Stop Selling Out-of-Stock Items: Checks available warehouse stock before completing a sale so cashiers don't accidentally sell more units than are on the shelf.
- Track Every Sale & Customer Clearly: Links customers, products, and sales receipts in a structured SQL database so shop owners can see who bought what and when.
- Spot Best-Selling Products & Low Stock Early: Highlights top-moving items, daily sales totals, and products running low (4 units or left) so you know when to reorder.

## Project Files

- database/SalesManagerDB.sql - Creates the Customers, Products, and Sales tables, loads sample South African shop data (Lethabo Manzini, Pieter van der Merwe, Ayesha Patel, and Alon Mosk), and defines the vw_PowerBI_SalesSummary view.
- csharp/BusinessSalesManager.cs - .NET 8 application logic that validates stock levels, saves sales inside a SQL transaction, deducts inventory, and supports restocking.
- business_sales_manager.html - Interactive browser simulation that runs offline. Walks through the whole system in 4 stages: C# POS app, SQL database, Power BI dashboard, and the final business summary.

## The 4-Stage Interactive Model

Open business_sales_manager.html in any browser. No install, no server, no internet needed.

1. Stage 1 - C# POS App. Pick a customer, a product, and a quantity. Press Record Sale. Try ordering more than available stock and C# throws an InvalidOperationException and blocks the sale. This is the gatekeeper.
2. Stage 2 - SQL Database. Press Execute SQL Transaction and inspect the tables. You can flip between dbo.Sales, dbo.Products, and dbo.Customers. A pie chart shows revenue share by category.
3. Stage 3 - Power BI Dashboard. Daily sales bar chart (Mon to Sun), best-selling product ranking, average order value, and low-stock alerts. Click +5 Restock on any low item and the whole dashboard updates.
4. Stage 4 - Business Summary. Ranked product matrix (#1 best-seller through #6), VIP customer spend, warehouse health, and a plain-English explainer of how the three layers fit together.

Every action you take updates all four stages. Sell a laptop in Stage 1 and it appears in the SQL table in Stage 2, the pie chart, the Power BI KPI, and the Stage 4 ranking. The three tiers aren't separate tools. They're one system.

## Sample Data

The model is loaded with realistic South African SME data so every screen looks like a real business.

Customers

| ID | Name | City |
|---|---|---|
| 101 | Lethabo Manzini - ManDATA TECHzini | Johannesburg CBD |
| 102 | Pieter van der Merwe - Vaal Logistics | Midrand |
| 103 | Ayesha Patel - Greenstone Dental | Edenvale |
| 104 | Alon Mosk - StarGrid Energy | Sandton |

Products

| SKU | Product | Category | Price | Opening Stock |
|---|---|---|---|---|
| SKU-101 | Dell Latitude 5440 Laptop | Computers | R14,500 | 6 |
| SKU-102 | Samsung 24" IPS Monitor | Displays | R3,299 | 3 |
| SKU-103 | Logitech MX Master 3S Mouse | Accessories | R2,199 | 9 |
| SKU-104 | TP-Link Wi-Fi 6 Dual Router | Networking | R1,450 | 7 |
| SKU-105 | Seagate 2TB External HDD | Storage | R1,399 | 11 |
| SKU-106 | APC 850VA Back-UPS | Power | R2,450 | 4 |

12 sample sales across Mon to Sun, totalling R67,138.

## How the 3 Layers Work Together

- C# is the shop counter. It knows prices, calculates totals in Rands, and refuses to sell something that isn't in the storeroom.
- SQL is the filing cabinet. Every customer, product, and receipt goes in its own drawer, linked together. If the power goes out mid-sale, SQL rolls everything back.
- Power BI is the owner's decision board. It doesn't sell or store anything. It just reads the cabinet and tells the owner which products are making money, which one is running out, and who the best customer is this month.

## How to Run It

Browser version:

1. Open business_sales_manager.html in Chrome, Edge, Safari, or Firefox.
2. Press Enter The Simulation.
3. Work through Stage 1 to Stage 4.
4. Try ordering more than available stock in Stage 1 to see the C# validation block the sale.

Full C# + SQL version:

1. Run database/SalesManagerDB.sql in SQL Server Management Studio.
2. Open csharp/BusinessSalesManager.cs in Visual Studio 2022 inside a .NET 8 project.
3. Update the connection string to your local SQL Server.
4. Run it. Sales record, validate, and expose data for Power BI.

Power BI version:

1. Open Power BI Desktop.
2. Connect to your SQL Server with DirectQuery.
3. Load the vw_PowerBI_SalesSummary view.
4. The Stage 3 view in business_sales_manager.html shows what the dashboard looks like.

## What This Project Shows

- SQL schema design, primary and foreign keys, transaction control, views for reporting
- C# (.NET 8) validation, exception handling, parameterised SQL, transaction management
- Power BI DAX measures, KPI design, daily trend charts, ranking
- How a POS app, a database, and a reporting layer form one business system
- An offline 4-stage walkthrough so anyone can see the system work without installing anything

## Contact

Lethabo Manzini - ManDATA TECHzini
Email: manzinile06@gmail.com
GitHub: github.com/ManziniTech1110

For custom business intelligence, SQL, or C# models, get in touch.

## Licence

Educational and portfolio use. Sample data is fictional but modelled on realistic South African SME retail patterns. Fork it, learn from it, or adapt it for your own projects.
