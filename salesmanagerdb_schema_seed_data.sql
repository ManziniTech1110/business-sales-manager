/* 23 October 2026
   Started building the database first before touching C# or Power BI.
   I had a bug at the beginning where I deleted a product and all the old
   sales receipts broke, so I added proper foreign keys on Customers and
   Products and a CHECK constraint so StockQty can never drop below zero. */

CREATE DATABASE SalesManagerDB;
GO

USE SalesManagerDB;
GO

CREATE TABLE dbo.Customers (
    CustomerID INT PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    City NVARCHAR(80) NOT NULL,
    CreatedAt DATETIME2 NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE dbo.Products (
    ProductID INT PRIMARY KEY,
    SKU NVARCHAR(20) NOT NULL UNIQUE,
    ProductName NVARCHAR(120) NOT NULL,
    Category NVARCHAR(60) NOT NULL,
    UnitPrice DECIMAL(12, 2) NOT NULL CHECK (UnitPrice >= 0),
    StockQty INT NOT NULL CHECK (StockQty >= 0)
);
GO

/* 24 October 2026
   Created the Sales table to link CustomerID and ProductID together.
   Initially I forgot IDENTITY(5001, 1) on SaleID and had to type IDs manually
   during testing, which caused primary key duplicate errors. Fixed it here. */
CREATE TABLE dbo.Sales (
    SaleID INT IDENTITY(5001, 1) PRIMARY KEY,
    SaleDate DATE NOT NULL DEFAULT CAST(SYSDATETIME() AS DATE),
    SaleDay NVARCHAR(10) NOT NULL,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    TotalAmount DECIMAL(12, 2) NOT NULL CHECK (TotalAmount >= 0),
    FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),
    FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID)
);
GO

/* 25 October 2026
   Loaded the Johannesburg SME retail data so I had real numbers to test with.
   Used Lethabo Manzini, Pieter van der Merwe, Ayesha Patel, and Alon Mosk as
   the test accounts and priced the hardware in South African Rands. */
INSERT INTO dbo.Customers (CustomerID, FullName, City) VALUES
(101, N'Lethabo Manzini — ManDATA TECHzini', N'Johannesburg CBD'),
(102, N'Pieter van der Merwe — Vaal Logistics', N'Midrand'),
(103, N'Ayesha Patel — Greenstone Dental', N'Edenvale'),
(104, N'Alon Mosk — StarGrid Energy', N'Sandton');

INSERT INTO dbo.Products (ProductID, SKU, ProductName, Category, UnitPrice, StockQty) VALUES
(1, N'SKU-101', N'Dell Latitude 5440 Laptop', N'Computers', 14500.00, 6),
(2, N'SKU-102', N'Samsung 24" IPS Monitor', N'Displays', 3299.00, 3),
(3, N'SKU-103', N'Logitech MX Master 3S Mouse', N'Accessories', 2199.00, 9),
(4, N'SKU-104', N'TP-Link Wi-Fi 6 Dual Router', N'Networking', 1450.00, 7),
(5, N'SKU-105', N'Seagate 2TB External HDD', N'Storage', 1399.00, 11),
(6, N'SKU-106', N'APC 850VA Back-UPS', N'Power', 2450.00, 4);

INSERT INTO dbo.Sales (SaleDate, SaleDay, CustomerID, ProductID, Quantity, TotalAmount) VALUES
('2026-10-19', N'Mon', 102, 1, 1, 14500.00),
('2026-10-19', N'Mon', 101, 3, 2, 4398.00),
('2026-10-20', N'Tue', 104, 4, 3, 4350.00),
('2026-10-20', N'Tue', 103, 5, 2, 2798.00),
('2026-10-21', N'Wed', 103, 2, 2, 6598.00),
('2026-10-21', N'Wed', 102, 6, 2, 4900.00),
('2026-10-22', N'Thu', 101, 5, 3, 4197.00),
('2026-10-22', N'Thu', 104, 1, 1, 14500.00),
('2026-10-23', N'Fri', 103, 3, 3, 6597.00),
('2026-10-23', N'Fri', 104, 4, 2, 2900.00),
('2026-10-24', N'Sat', 102, 6, 2, 4900.00),
('2026-10-25', N'Sun', 101, 5, 2, 2798.00);
GO

/* 10 December 2026
   Came back after a break and noticed that doing table joins inside Power BI
   was slow and messy. Looked up SQL views as an alternative and made this single
   view using RIGHT JOIN on Products so even products with 0 sales still show up
   in Power BI's low-stock warning count. */
CREATE VIEW dbo.vw_PowerBI_SalesSummary AS
SELECT
    s.SaleID,
    s.SaleDate,
    s.SaleDay,
    c.CustomerID,
    c.FullName AS CustomerName,
    c.City AS CustomerCity,
    p.ProductID,
    p.SKU,
    p.ProductName,
    p.Category,
    p.UnitPrice,
    p.StockQty AS CurrentStock,
    ISNULL(s.Quantity, 0) AS UnitsSold,
    ISNULL(s.TotalAmount, 0) AS RevenueZAR,
    CASE WHEN p.StockQty <= 4 THEN N'Reorder Soon' ELSE N'In Stock' END AS StockStatus
FROM dbo.Sales s
JOIN dbo.Customers c ON s.CustomerID = c.CustomerID
RIGHT JOIN dbo.Products p ON s.ProductID = p.ProductID;
GO