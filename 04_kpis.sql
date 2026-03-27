-- ============================================================
-- NORTHWIND SQL ANALYSIS | Stage 4: Business KPIs
-- Author : Suzanne Freire
-- Tool   : SQL Server 2017 (T-SQL)
-- Purpose: Executive-level metrics for business decision-making
-- ============================================================


-- ------------------------------------------------------------
-- 4.1  Executive summary — all core KPIs in one result set
-- ------------------------------------------------------------
USE Northwind;

SELECT
    COUNT(DISTINCT o.OrderID)                                                         AS total_orders,
    COUNT(DISTINCT o.CustomerID)                                                      AS total_customers,
    COUNT(DISTINCT o.EmployeeID)                                                      AS total_employees,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2)                    AS total_revenue,
    ROUND(AVG(order_totals.order_total), 2)                                           AS avg_order_value,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) /
          COUNT(DISTINCT o.CustomerID), 2)                                            AS revenue_per_customer
FROM Orders o
JOIN [Order Details] od ON o.OrderID = od.OrderID
JOIN (
    SELECT OrderID,
           SUM(UnitPrice * Quantity * (1 - Discount)) AS order_total
    FROM [Order Details]
    GROUP BY OrderID
) order_totals ON o.OrderID = order_totals.OrderID;
-- total_orders: 830 | total_customers: 89 | total_employees: 9
-- total_revenue: €1,265,793 | avg_order_value: €1,854
-- revenue_per_customer: €14,222


-- ------------------------------------------------------------
-- 4.2  Customer retention rate
--      (% of customers with more than 1 order)
-- ------------------------------------------------------------
USE Northwind;

WITH customer_orders AS (
    SELECT
        CustomerID,
        COUNT(OrderID) AS total_orders
    FROM Orders
    GROUP BY CustomerID
)
SELECT
    COUNT(*)                                                                          AS total_customers,
    SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END)                               AS returning_customers,
    ROUND(100.0 * SUM(CASE WHEN total_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 1)  AS retention_rate_pct
FROM customer_orders;
-- 88 of 89 customers placed more than one order: 98.9% retention.
-- NOTE: This is a B2B dataset (distributors, wholesalers).
-- High retention is expected — the commercial relationship is ongoing.


-- ------------------------------------------------------------
-- 4.3  Stock risk alert
--      Active products where stock <= reorder level
-- ------------------------------------------------------------
USE Northwind;

SELECT
    p.ProductName,
    p.UnitsInStock,
    p.ReorderLevel,
    p.Discontinued,
    SUM(od.Quantity)                                                                  AS total_sold,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2)                   AS revenue_total
FROM Products p
JOIN [Order Details] od ON p.ProductID = od.ProductID
WHERE p.UnitsInStock <= p.ReorderLevel
GROUP BY p.ProductID, p.ProductName, p.UnitsInStock, p.ReorderLevel, p.Discontinued
ORDER BY p.UnitsInStock ASC;
-- 22 products flagged. First 4 rows are discontinued (Discontinued = 1) — not operational risk.
-- CRITICAL: Gorgonzola Telino — stock = 0, active, 1,397 units sold (€14,920 revenue).
-- Several active products with stock below reorder level require immediate attention.


-- ------------------------------------------------------------
-- 4.4  Order processing time (OrderDate → ShippedDate)
--      Operational efficiency KPI
-- ------------------------------------------------------------
USE Northwind;

SELECT
    YEAR(OrderDate)                                                                   AS ano,
    ROUND(AVG(CAST(DATEDIFF(DAY, OrderDate, ShippedDate) AS FLOAT)), 1)             AS avg_days_to_ship,
    MIN(DATEDIFF(DAY, OrderDate, ShippedDate))                                       AS min_days,
    MAX(DATEDIFF(DAY, OrderDate, ShippedDate))                                       AS max_days,
    COUNT(*)                                                                          AS total_shipped
FROM Orders
WHERE ShippedDate IS NOT NULL
GROUP BY YEAR(OrderDate)
ORDER BY ano;
-- Average consistently ~8 days across all 3 years — stable operations.
-- Max of 37 days in 1997 is an outlier worth investigating.
-- Min of 1 day across all years shows the system can be highly responsive.
