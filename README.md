# 🧭 Northwind SQL Analysis — Portfolio Project

> **Stack:** SQL Server 2017 · T-SQL · SSMS  
> **Dataset:** Northwind (Microsoft sample database)  
> **Author:** Suzanne Freire · Data Analyst  
> **Status:** 🟡 In Progress — Stage 1 complete

---

## 📋 Project Overview

End-to-end SQL analysis of the classic Northwind database, structured in 5 progressive stages — from data exploration to business KPIs and GitHub storytelling. The goal is to demonstrate analytical thinking, query craftsmanship, and the ability to extract business value from relational data.

---

## 🗂️ Project Stages

| Stage | Title | Status |
|-------|-------|--------|
| 1 | Setup & Data Exploration | ✅ Complete |
| 2 | Exploratory Data Analysis (EDA in SQL) | 🔲 Pending |
| 3 | Advanced Analysis (JOINs, CTEs, Window Functions) | 🔲 Pending |
| 4 | Business Metrics & KPIs | 🔲 Pending |
| 5 | Storytelling & GitHub Documentation | 🔲 Pending |

---

## 🗃️ Database Overview

**13 tables · 3,159 total records**

| Table | Records | Description |
|-------|---------|-------------|
| Order Details | 2,155 | Line items per order (product, quantity, price, discount) |
| Orders | 830 | Customer orders with dates, employee, and shipper |
| Customers | 91 | Company name, contact, country, city |
| Products | 77 | Product name, category, supplier, unit price, stock |
| Territories | 53 | Sales territories linked to regions |
| Suppliers | 29 | Supplier companies and contact info |
| Employees | 9 | Employee data including hierarchy (ReportsTo) |
| Categories | 8 | Product categories with descriptions |
| Region | 4 | Geographic regions |
| Shippers | 3 | Freight companies used for delivery |

> Tables `CustomerCustomerDemo`, `CustomerDemographics`, and `EmployeeTerritories` are junction/demographic tables with auxiliary roles.

---

## 🔗 Data Model — Entity Relationships

```
Region ──────────── Territories ──────── EmployeeTerritories ──── Employees
                                                                       │
Categories ──── Products ──────────────── Order Details               │
                    │                          │                       │
Suppliers ──────────┘                      Orders ────────────────────┘
                                               │
                                           Customers
                                               │
                                           Shippers
```

**Foreign Key Map (13 relationships):**

| From Table | Column | → To Table | Column |
|------------|--------|------------|--------|
| CustomerCustomerDemo | CustomerID | Customers | CustomerID |
| CustomerCustomerDemo | CustomerTypeID | CustomerDemographics | CustomerTypeID |
| Employees | ReportsTo | Employees | EmployeeID *(self-referencing)* |
| EmployeeTerritories | EmployeeID | Employees | EmployeeID |
| EmployeeTerritories | TerritoryID | Territories | TerritoryID |
| Order Details | OrderID | Orders | OrderID |
| Order Details | ProductID | Products | ProductID |
| Orders | CustomerID | Customers | CustomerID |
| Orders | EmployeeID | Employees | EmployeeID |
| Orders | ShipVia | Shippers | ShipperID |
| Products | CategoryID | Categories | CategoryID |
| Products | SupplierID | Suppliers | SupplierID |
| Territories | RegionID | Region | RegionID |

---

## 🔑 Key Table Structures

### Customers
| Column | Type | Nullable |
|--------|------|----------|
| CustomerID | nchar(5) | NOT NULL (PK) |
| CompanyName | nvarchar(40) | NOT NULL |
| ContactName | nvarchar(30) | YES |
| ContactTitle | nvarchar(30) | YES |
| Address | nvarchar(60) | YES |
| City | nvarchar(15) | YES |
| Region | nvarchar(15) | YES |
| PostalCode | nvarchar(10) | YES |
| Country | nvarchar(15) | YES |
| Phone | nvarchar(24) | YES |
| Fax | nvarchar(24) | YES |

### Orders
*(primary transactional table — joined to Customers, Employees, Shippers)*

### Order Details
*(line-item table — joined to Orders and Products; contains quantity, unit price, discount)*

---

## 📁 Repository Structure

```
northwind-sql-analysis/
│
├── README.md                  ← You are here
├── sql/
│   ├── 01_setup/
│   │   └── exploration.sql    ← Stage 1 queries
│   ├── 02_eda/                ← Stage 2 (coming soon)
│   ├── 03_advanced/           ← Stage 3 (coming soon)
│   └── 04_kpis/               ← Stage 4 (coming soon)
└── docs/
    └── data_model.md          ← Extended schema reference
```

---

## 💡 Analytical Questions (Preview)

Questions to be answered in upcoming stages:

- Which customers generate the most revenue?
- What are the top-selling products and categories?
- How does employee performance compare across regions?
- What is the average order value over time?
- Are there seasonal trends in orders?
- Which suppliers are associated with the highest-margin products?

---

## 🛠️ How to Run

1. Restore the Northwind database on SQL Server 2017+ (run `instnwnd.sql` with `USE Northwind` at the top)
2. Open SSMS and connect to your instance
3. Run scripts in order from the `sql/` folder

---

*Project by Suzanne Freire | [LinkedIn]linkedin.com/in/suzannefreire | [GitHub]https://github.com/suzannefreire
