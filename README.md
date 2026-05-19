# Olist E-Commerce SQL Analysis

> End-to-end SQL business analysis on 100,000+ Brazilian e-commerce orders across 7 relational tables — uncovering insights in logistics, revenue, seller performance, payments, and customer satisfaction.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Dataset](#dataset)
- [Database Schema](#database-schema)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Business Questions Answered](#business-questions-answered)
- [Key Findings](#key-findings)
- [SQL Concepts Demonstrated](#sql-concepts-demonstrated)
- [How to Run](#how-to-run)
- [Author](#author)

---

## Project Overview

This project performs structured SQL analysis on the **Brazilian E-Commerce Public Dataset by Olist** — one of the most comprehensive real-world e-commerce datasets publicly available.

The objective is to answer 6 business questions spanning delivery operations, product revenue, seller quality, payment behaviour, customer satisfaction, and platform growth — using only SQL, without any external BI tool or Python script.

All insights are derived directly from query results and documented with business context in `analysis.md`.

---

## Dataset

| Property | Details |
|---|---|
| Source | [Kaggle — Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) |
| Time Period | September 2016 – August 2018 |
| Total Orders | 96,461 |
| Total Tables | 7 |
| Total Records | 500,000+ across all tables |

### Tables and Row Counts

| Table | Rows | Description |
|---|---|---|
| olist_customers_dataset | 99,441 | Customer location and ID data |
| olist_orders_dataset | 96,461 | Order status, timestamps, delivery dates |
| olist_order_items_dataset | 112,650 | Products, sellers, prices per order |
| olist_order_payments_dataset | 103,886 | Payment method, value, installments |
| olist_order_reviews_dataset | 99,223 | Customer review scores and comments |
| olist_products_dataset | 32,340 | Product categories and dimensions |
| olist_sellers_dataset | 3,095 | Seller location data |

---

## Database Schema

```
customers ──────────── orders ──────────── order_items ──── products
                          │                     │
                          ├──── order_payments   └──── sellers
                          │
                          └──── order_reviews
```

**Primary Relationships:**
- `customers.customer_id` → `orders.customer_id`
- `orders.order_id` → `order_items.order_id`
- `orders.order_id` → `order_payments.order_id`
- `orders.order_id` → `order_reviews.order_id`
- `order_items.product_id` → `products.product_id`
- `order_items.seller_id` → `sellers.seller_id`

---

## Tech Stack

| Tool | Purpose |
|---|---|
| MySQL 8.0 | Database engine |
| MySQL Workbench | Query editor and schema management |
| CSV (Kaggle) | Raw data source |

No Python. No BI tools. Pure SQL.

---

## Project Structure

```
olist-ecommerce-analysis/
│
├── README.md                  # Project overview (this file)
│
├── sql/
│   └── analysis_queries.sql   # All 6 business queries with comments
│
└── analysis.md                # Full results, findings, and business recommendations
```

---

## Business Questions Answered

| # | Question | SQL Techniques |
|---|---|---|
| 1 | Which states have the slowest delivery times? | JOIN, DATEDIFF, GROUP BY, ORDER BY |
| 2 | Which product categories generate the most revenue? | JOIN, SUM, AVG, GROUP BY |
| 3 | Who are the top 10 sellers and how satisfied are their customers? | Subquery, RANK() window function, LEFT JOIN |
| 4 | Which payment methods do customers prefer and how much do they spend? | GROUP BY, COUNT, AVG, SUM |
| 5 | Does late delivery hurt customer review scores? | CASE WHEN, JOIN, AVG, GROUP BY |
| 6 | How did monthly order volumes grow from 2016 to 2018? | DATE_FORMAT, LAG() window function, Subquery |

---

## Key Findings

**Delivery**
- AL (Alagoas) is the slowest state at 24.5 days average delivery — nearly **3x slower** than SP's 8.7 days
- Northeast states (AL, MA, SE, BA, CE) average 19–25 days vs 8–15 days in South/Southeast — structural logistics gap
- SP handles 40,489 orders (42% of total volume) with the fastest delivery in the dataset

**Revenue**
- `beleza_saude` (Beauty & Health) is the top revenue category at **R$1,258,681** driven by volume (9,670 orders)
- `relogios_presentes` (Watches & Gifts) has the highest avg price at **R$201.14** — premium segment
- Top 3 categories generate **R$3.5M combined** — 42% of top-10 category revenue

**Sellers**
- Rank 1 seller generates R$229,473 across 1,132 orders with a 4.12 avg review score — best quality-volume balance
- Rank 5 seller has the lowest review score (3.35) despite R$189,418 revenue — below-threshold quality at scale
- High revenue and high review score show **weak correlation** across top 10 sellers

**Payments**
- Credit card accounts for **73% of all transactions** and **78% of total revenue** (R$12.5M)
- Credit card users spend 14% more on average (R$163.32) vs boleto (R$145.03)
- Average **3.5 installments** per credit card order — parcelamento culture is dominant

**Customer Satisfaction**
- On-time delivery → avg review score **4.29 / 5.00**
- Late by 1–7 days → avg review score **2.71** — 37% drop
- Late by 7+ days → avg review score **1.70** — **60% drop**
- Only 6.7% of orders are late, but they generate disproportionate dissatisfaction

**Growth**
- Platform grew from **1 order (Sep 2016) to 6,351 orders/month (Aug 2018)** — 6,000x in under 2 years
- Nov 2017 single biggest monthly jump: **+2,810 orders (+63% MoM)** — Black Friday effect
- Orders plateaued at ~6,000–7,000/month from Jan 2018 onward — growth slowdown signal

---

## SQL Concepts Demonstrated

```sql
-- Multi-table JOIN (Q1 example)
SELECT c.customer_state, COUNT(o.order_id), AVG(DATEDIFF(...))
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
...

-- RANK() Window Function (Q3 example)
SELECT seller_id, total_revenue,
       RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM (subquery) AS seller_stats
...

-- CASE WHEN bucketing (Q5 example)
CASE
  WHEN DATEDIFF(...) <= 0 THEN 'On Time'
  WHEN DATEDIFF(...) BETWEEN 1 AND 7 THEN 'Late 1-7 days'
  ELSE 'Late 7+ days'
END AS delivery_status
...

-- LAG() Window Function (Q6 example)
SELECT order_month, total_orders,
       LAG(total_orders) OVER (ORDER BY order_month) AS prev_month_orders,
       total_orders - LAG(total_orders) OVER (ORDER BY order_month) AS month_growth
FROM (subquery) AS monthly_data
...
```

Full query code with comments → [`sql/analysis_queries.sql`](sql/analysis_queries.sql)

---

## How to Run

**Prerequisites:**
- MySQL 8.0 installed
- MySQL Workbench installed
- Dataset downloaded from [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Steps:**

**1. Create the database**
```sql
CREATE DATABASE olist_ecommerce;
USE olist_ecommerce;
```

**2. Create tables**
Run the `CREATE TABLE` statements from `sql/analysis_queries.sql` (lines 1–70).

**3. Import CSV data**
For each table, use MySQL Workbench:
- Right-click table → Table Data Import Wizard
- Select corresponding CSV file
- Follow wizard steps

For `olist_order_reviews_dataset.csv`, use `LOAD DATA INFILE` with `SET SESSION sql_mode = ''` to handle datetime formatting.

**4. Run analysis queries**
Open `sql/analysis_queries.sql` in MySQL Workbench and run all queries with `Ctrl + Shift + Enter`.

**5. Read findings**
Full results, insights, and business recommendations → [`analysis.md`](analysis.md)

---

## Author

**Rishabh Singh**  

---

*Dataset: Brazilian E-Commerce Public Dataset by Olist — available on Kaggle under CC BY-NC-SA 4.0 license.*