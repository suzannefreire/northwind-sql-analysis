-- ============================================================
-- NORTHWIND SQL ANALYSIS | Stage 1: Setup & Data Exploration
-- Author : Suzanne Freire
-- Tool   : SQL Server 2017 (T-SQL)
-- Purpose: Verify installation, map tables and relationships
-- ============================================================


-- ------------------------------------------------------------
-- 1.1  Confirm all 13 tables are present
-- ------------------------------------------------------------
USE Northwind;

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
-- Expected: 13 tables


-- ------------------------------------------------------------
-- 1.2  Row count per table (volume overview)
-- ------------------------------------------------------------
USE Northwind;

SELECT 'Categories'           AS tabela, COUNT(*) AS total FROM Categories         UNION ALL
SELECT 'CustomerCustomerDemo',           COUNT(*)          FROM CustomerCustomerDemo UNION ALL
SELECT 'CustomerDemographics',           COUNT(*)          FROM CustomerDemographics UNION ALL
SELECT 'Customers',                      COUNT(*)          FROM Customers            UNION ALL
SELECT 'Employees',                      COUNT(*)          FROM Employees            UNION ALL
SELECT 'EmployeeTerritories',            COUNT(*)          FROM EmployeeTerritories  UNION ALL
SELECT 'Order Details',                  COUNT(*)          FROM [Order Details]      UNION ALL
SELECT 'Orders',                         COUNT(*)          FROM Orders               UNION ALL
SELECT 'Products',                       COUNT(*)          FROM Products             UNION ALL
SELECT 'Region',                         COUNT(*)          FROM Region               UNION ALL
SELECT 'Shippers',                       COUNT(*)          FROM Shippers             UNION ALL
SELECT 'Suppliers',                      COUNT(*)          FROM Suppliers            UNION ALL
SELECT 'Territories',                    COUNT(*)          FROM Territories
ORDER BY total DESC;
-- Results: Order Details (2155), Orders (830), Customers (91) are the largest tables


-- ------------------------------------------------------------
-- 1.3  Column structure of core tables
-- ------------------------------------------------------------
USE Northwind;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'Customers', 'Orders', 'Order Details',
    'Products', 'Employees', 'Suppliers', 'Categories'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;
-- 74 columns across 7 core tables


-- ------------------------------------------------------------
-- 1.4  Foreign key map (all 13 relationships)
-- ------------------------------------------------------------
USE Northwind;

SELECT
    fk.name                  AS fk_name,
    tp.name                  AS tabela_origem,
    cp.name                  AS coluna_origem,
    tr.name                  AS tabela_destino,
    cr.name                  AS coluna_destino
FROM sys.foreign_keys fk
JOIN sys.tables              tp  ON fk.parent_object_id      = tp.object_id
JOIN sys.tables              tr  ON fk.referenced_object_id  = tr.object_id
JOIN sys.foreign_key_columns fkc ON fk.object_id             = fkc.constraint_object_id
JOIN sys.columns             cp  ON fkc.parent_object_id     = cp.object_id
                                 AND fkc.parent_column_id    = cp.column_id
JOIN sys.columns             cr  ON fkc.referenced_object_id = cr.object_id
                                 AND fkc.referenced_column_id= cr.column_id
ORDER BY tabela_origem, coluna_origem;
-- Key relationships: Orders → Customers, Orders → Employees,
-- Order Details → Orders, Order Details → Products, Products → Categories
