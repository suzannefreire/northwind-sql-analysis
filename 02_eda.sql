-- ============================================================
-- NORTHWIND SQL ANALYSIS | Stage 2: Exploratory Data Analysis
-- Author : Suzanne Freire
-- Tool   : SQL Server 2017 (T-SQL)
-- Purpose: Understand data distribution, volume and patterns
-- Note   : Data spans Jul 1996 – May 1998 (671 days).
--          1996 and 1998 are partial years; 1997 is the only
--          full year and should be used as the baseline.
-- ============================================================


-- ------------------------------------------------------------
-- 2.1  Customer distribution by country
-- ------------------------------------------------------------
USE Northwind;

SELECT
    Country,
    COUNT(CustomerID) AS total_customers
FROM Customers
GROUP BY Country
ORDER BY total_customers DESC;
-- USA leads (13), followed by France and Germany (11 each).
-- Brazil ranks 4th with 9 customers — strong presence for storytelling.
-- 21 countries total, predominantly Europe and Americas.


-- ------------------------------------------------------------
-- 2.2  Order volume by year
-- ------------------------------------------------------------
USE Northwind;

SELECT
    YEAR(OrderDate)  AS ano,
    COUNT(OrderID)   AS total_orders
FROM Orders
GROUP BY YEAR(OrderDate)
ORDER BY ano;
-- 1996: 152 | 1997: 408 | 1998: 270
-- WARNING: 1996 and 1998 are incomplete years.
-- The apparent drop in 1998 does NOT indicate a decline.


-- ------------------------------------------------------------
-- 2.3  Date range of the dataset
-- ------------------------------------------------------------
USE Northwind;

SELECT
    MIN(OrderDate)                                     AS primeira_ordem,
    MAX(OrderDate)                                     AS ultima_ordem,
    DATEDIFF(DAY, MIN(OrderDate), MAX(OrderDate))      AS dias_total
FROM Orders;
-- Range: 1996-07-04 to 1998-05-06 (671 days ~ 22 months)


-- ------------------------------------------------------------
-- 2.4  Top 10 products by quantity sold
-- ------------------------------------------------------------
USE Northwind;

SELECT TOP 10
    p.ProductName,
    SUM(od.Quantity) AS total_qty_sold
FROM [Order Details] od
JOIN Products p ON od.ProductID = p.ProductID
GROUP BY p.ProductName
ORDER BY total_qty_sold DESC;
-- Top 3 are all European cheeses (Dairy Products category).
-- High volume does not always equal high revenue — see 2.5.


-- ------------------------------------------------------------
-- 2.5  Revenue by product category
-- ------------------------------------------------------------
USE Northwind;

SELECT
    c.CategoryName,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS revenue_total
FROM [Order Details] od
JOIN Products  p ON od.ProductID  = p.ProductID
JOIN Categories c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY revenue_total DESC;
-- Beverages leads revenue (€267k) despite not dominating by volume.
-- Dairy Products ranks 2nd in revenue (€234k) but 1st in units sold —
-- indicating lower average price per unit.


-- ------------------------------------------------------------
-- 2.6  Top 10 customers by revenue
-- ------------------------------------------------------------
USE Northwind;

SELECT TOP 10
    cu.CompanyName,
    cu.Country,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS revenue_total
FROM [Order Details] od
JOIN Orders    o  ON od.OrderID   = o.OrderID
JOIN Customers cu ON o.CustomerID = cu.CustomerID
GROUP BY cu.CompanyName, cu.Country
ORDER BY revenue_total DESC;
-- QUICK-Stop (Germany) leads with €110k — nearly 3x the revenue
-- of the 6th-ranked customer. Two Brazilian companies in top 10.
