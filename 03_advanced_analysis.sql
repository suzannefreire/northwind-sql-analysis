-- ============================================================
-- NORTHWIND SQL ANALYSIS | Stage 3: Advanced Analysis
-- Author : Suzanne Freire
-- Tool   : SQL Server 2017 (T-SQL)
-- Purpose: CTEs, Window Functions, multi-table JOINs
-- ============================================================


-- ------------------------------------------------------------
-- 3.1  Customer revenue ranking (CTE + RANK window function)
-- ------------------------------------------------------------
USE Northwind;

WITH customer_revenue AS (
    SELECT
        cu.CustomerID,
        cu.CompanyName,
        cu.Country,
        ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS revenue_total
    FROM [Order Details] od
    JOIN Orders    o  ON od.OrderID   = o.OrderID
    JOIN Customers cu ON o.CustomerID = cu.CustomerID
    GROUP BY cu.CustomerID, cu.CompanyName, cu.Country
)
SELECT
    RANK() OVER (ORDER BY revenue_total DESC) AS ranking,
    CompanyName,
    Country,
    revenue_total
FROM customer_revenue;
-- 89 customers with at least one order.
-- Top gap: QUICK-Stop (€110k) vs 2nd place Ernst Handel (€104k) is narrow,
-- but the drop to 6th place (Hanari Carnes, €32k) is significant.


-- ------------------------------------------------------------
-- 3.2  Monthly revenue with running total (SUM OVER window)
-- ------------------------------------------------------------
USE Northwind;

WITH monthly_revenue AS (
    SELECT
        YEAR(o.OrderDate)  AS ano,
        MONTH(o.OrderDate) AS mes,
        ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS revenue_mes
    FROM [Order Details] od
    JOIN Orders o ON od.OrderID = o.OrderID
    GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate)
)
SELECT
    ano,
    mes,
    revenue_mes,
    ROUND(SUM(revenue_mes) OVER (ORDER BY ano, mes), 2) AS revenue_acumulado
FROM monthly_revenue
ORDER BY ano, mes;
-- January 1997 was the strongest single month (€61k),
-- a notable jump from December 1996 (€45k).
-- Running total enables cumulative growth visualisation.


-- ------------------------------------------------------------
-- 3.3  Employee sales performance (JOIN + RANK)
-- ------------------------------------------------------------
USE Northwind;

SELECT
    e.FirstName + ' ' + e.LastName            AS employee,
    COUNT(DISTINCT o.OrderID)                 AS total_orders,
    ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS revenue_total,
    RANK() OVER (ORDER BY SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)) DESC) AS ranking
FROM Orders o
JOIN Employees       e  ON o.EmployeeID = e.EmployeeID
JOIN [Order Details] od ON o.OrderID    = od.OrderID
GROUP BY e.EmployeeID, e.FirstName, e.LastName;
-- Margaret Peacock leads: €232k from 156 orders.
-- Robert King ranks 6th in orders (72) but 6th in revenue (€124k) —
-- high implicit ticket average. Worth investigating further.
-- Revenue gap between 1st and last place: 3.4x.


-- ------------------------------------------------------------
-- 3.4  Average order value (ticket médio) per customer
--      CTE + AVG aggregation
-- ------------------------------------------------------------
USE Northwind;

WITH order_value AS (
    SELECT
        o.OrderID,
        o.CustomerID,
        ROUND(SUM(od.UnitPrice * od.Quantity * (1 - od.Discount)), 2) AS order_total
    FROM Orders o
    JOIN [Order Details] od ON o.OrderID = od.OrderID
    GROUP BY o.OrderID, o.CustomerID
)
SELECT
    cu.CompanyName,
    cu.Country,
    COUNT(ov.OrderID)             AS total_orders,
    ROUND(AVG(ov.order_total), 2) AS ticket_medio,
    ROUND(SUM(ov.order_total), 2) AS revenue_total
FROM order_value ov
JOIN Customers cu ON ov.CustomerID = cu.CustomerID
GROUP BY cu.CompanyName, cu.Country
ORDER BY ticket_medio DESC;
-- QUICK-Stop: highest ticket (€3,938) AND highest revenue.
-- Simons bistro (Denmark): only 7 orders but €2,402 average ticket —
-- low-frequency, high-value customer profile.
-- Hanari Carnes (Brazil): 7th in ticket medio (€2,345).
