# Olist E-Commerce — SQL Business Analysis

**Dataset:** Brazilian E-Commerce Public Dataset by Olist (Kaggle)  
**Author:** Rishabh Singh  
**Tools:** MySQL 8.0, MySQL Workbench  
**Scope:** 100,000+ orders | 7 relational tables | 2016–2018  

---

## Table of Contents
1. [Project Overview](#project-overview)
2. [Database Schema](#database-schema)
3. [Analysis Questions](#analysis-questions)
4. [Q1 — Delivery Performance by State](#q1--delivery-performance-by-state)
5. [Q2 — Revenue by Product Category](#q2--revenue-by-product-category)
6. [Q3 — Top Seller Performance](#q3--top-seller-performance)
7. [Q4 — Payment Behaviour Analysis](#q4--payment-behaviour-analysis)
8. [Q5 — Delivery Delay vs Customer Satisfaction](#q5--delivery-delay-vs-customer-satisfaction)
9. [Q6 — Monthly Order Growth Trends](#q6--monthly-order-growth-trends)
10. [Executive Summary](#executive-summary)
11. [Business Recommendations](#business-recommendations)

---

## Project Overview

This project performs end-to-end SQL analysis on Olist's Brazilian e-commerce dataset — one of the most comprehensive public e-commerce datasets available. The goal is to extract actionable business insights across logistics, revenue, seller performance, payments, and customer satisfaction using advanced SQL techniques.

**SQL Concepts Demonstrated:**
- Multi-table JOINs (up to 3 tables)
- Aggregate functions (SUM, AVG, COUNT)
- Window functions (RANK, LAG)
- Subqueries
- CASE WHEN conditional logic
- Date functions (DATEDIFF, DATE_FORMAT)
- NULL handling and data filtering

---

## Database Schema

```
customers ──────────── orders ──────────── order_items ──── products
                          │                     │
                          ├──── order_payments   └──── sellers
                          │
                          └──── order_reviews
```

| Table | Rows | Key Columns |
|---|---|---|
| customers | 99,441 | customer_id, customer_state |
| orders | 96,461 | order_id, customer_id, status, timestamps |
| order_items | 112,650 | order_id, product_id, seller_id, price |
| order_payments | 103,886 | order_id, payment_type, payment_value |
| order_reviews | 99,223 | order_id, review_score |
| products | 32,340 | product_id, product_category_name |
| sellers | 3,095 | seller_id, seller_state |

---

## Analysis Questions

| # | Business Question | SQL Concepts Used |
|---|---|---|
| 1 | Which states have worst delivery performance? | JOIN, DATEDIFF, GROUP BY, ORDER BY |
| 2 | Which product categories drive the most revenue? | JOIN, SUM, AVG, GROUP BY |
| 3 | Who are the top sellers and how satisfied are their customers? | Subquery, RANK(), LEFT JOIN |
| 4 | How do customers pay and how much do they spend? | GROUP BY, COUNT, AVG, SUM |
| 5 | Does late delivery hurt customer review scores? | CASE WHEN, JOIN, AVG |
| 6 | How did order volumes grow month-over-month? | DATE_FORMAT, LAG(), Subquery |

---

## Q1 — Delivery Performance by State

**Business Question:** Which Brazilian states experience the slowest deliveries and how far off are estimates?

**How to read this table:**
- `avg_delivery_days` = actual days from order placement to delivery
- `avg_delay_days` = difference between actual delivery and estimated delivery date
- **Negative value = arrived before estimated date (good)**
- Results ordered by `avg_delay_days DESC` — states with least buffer (closest to missing estimate) appear first

| customer_state | total_orders | avg_delivery_days | avg_delay_days |
|---|---|---|---|
| AL | 397 | 24.5 | -8.7 |
| MA | 716 | 21.5 | -9.5 |
| SE | 335 | 21.5 | -10.0 |
| ES | 1,995 | 15.7 | -10.5 |
| BA | 3,256 | 19.3 | -10.8 |
| CE | 1,278 | 21.2 | -10.8 |
| SP | 40,489 | 8.7 | -11.1 |
| MS | 701 | 15.5 | -11.1 |
| PI | 476 | 19.4 | -11.3 |
| SC | 3,547 | 14.9 | -11.5 |

> **Note on SP:** São Paulo appears in this list because it has the least buffer between actual and estimated delivery (-11.1 days). However, SP is actually the **fastest** state in absolute terms at 8.7 avg delivery days — it processes 40,489 orders (42% of total volume). Its inclusion here reflects tight estimation, not poor logistics.

**Findings:**
- **AL (Alagoas)** is the slowest state in absolute delivery time — 24.5 days average, nearly **3x slower** than SP's 8.7 days.
- **Northeast states** (AL, MA, SE, BA, CE) consistently take 19–25 days vs 8–15 days for South/Southeast states — a structural logistics infrastructure gap.
- All states in this list deliver before their estimated dates (all values negative) — Olist sets conservative delivery estimates across the board.
- **AL has the smallest buffer** at -8.7 days — meaning if any delay occurs, AL is closest to missing its promised date.
- **SP** despite its volume (40,489 orders) maintains the fastest absolute delivery at 8.7 days — proximity to distribution centers is the key driver.

**Business Impact:** Customers in northeastern states wait nearly 3x longer than São Paulo customers. This delivery gap directly affects satisfaction scores and repeat purchase rates in those regions.

---

## Q2 — Revenue by Product Category

**Business Question:** Which product categories are the biggest revenue drivers for the platform?

| product_category_name | total_orders | total_revenue (R$) | avg_price (R$) |
|---|---|---|---|
| beleza_saude | 9,670 | 1,258,681 | 130.16 |
| relogios_presentes | 5,991 | 1,205,006 | 201.14 |
| cama_mesa_banho | 11,115 | 1,036,989 | 93.30 |
| esporte_lazer | 8,641 | 988,049 | 114.34 |
| informatica_acessorios | 7,827 | 911,954 | 116.51 |
| moveis_decoracao | 8,334 | 729,762 | 87.56 |
| cool_stuff | 3,796 | 635,291 | 167.36 |
| utilidades_domesticas | 6,964 | 632,249 | 90.79 |
| automotivo | 4,235 | 592,720 | 139.96 |
| ferramentas_jardim | 4,347 | 485,256 | 111.63 |

**Findings:**
- **beleza_saude** (Beauty & Health) leads total revenue at R$1.26M — driven by volume (9,670 orders) not premium pricing (R$130 avg).
- **relogios_presentes** (Watches & Gifts) has the highest avg price at R$201.14 — premium segment generating R$1.2M with fewer orders.
- **cama_mesa_banho** (Bed, Bath & Table) has the most orders (11,115) but lower avg price (R$93.30) — high-frequency, everyday-purchase behaviour.
- Top 3 categories combined: **R$3.5M** — 42% of top-10 total revenue.
- **cool_stuff** shows an interesting pattern: only 3,796 orders but avg price R$167.36 — niche high-value segment worth monitoring.
- **Two revenue strategies visible:** volume-driven (beleza_saude, cama_mesa_banho) vs premium-driven (relogios_presentes, cool_stuff).

**Business Impact:** Beauty & Health and Watches are disproportionately valuable. Targeted seller recruitment and promotions in these two categories would have outsized revenue impact per campaign dollar spent.

---

## Q3 — Top Seller Performance

**Business Question:** Who are the top 10 sellers by revenue, and does high revenue correlate with customer satisfaction?

**SQL technique:** `RANK()` window function over subquery aggregation.

| revenue_rank | seller_id (truncated) | total_revenue (R$) | total_orders | avg_review_score |
|---|---|---|---|---|
| 1 | 4869f7a5... | 229,473 | 1,132 | 4.12 |
| 2 | 53243585... | 222,776 | 358 | 4.07 |
| 3 | 4a3ca931... | 203,000 | 1,806 | 3.80 |
| 4 | fa1c13f2... | 194,042 | 585 | 4.34 |
| 5 | 7c67e144... | 189,418 | 982 | 3.35 |
| 6 | 7e93a43e... | 176,432 | 336 | 4.21 |
| 7 | da8622b1... | 162,723 | 1,314 | 4.07 |
| 8 | 7a67c85e... | 142,325 | 1,160 | 4.23 |
| 9 | 1025f0e2... | 140,513 | 915 | 3.85 |
| 10 | 955fee92... | 135,242 | 1,287 | 4.05 |

**Findings:**
- **Rank 1** is the most balanced seller — R$229K revenue, 1,132 orders, 4.12 review score. High volume with maintained quality.
- **Rank 2** generates R$222K from only 358 orders (highest revenue-per-order in top 10) — likely high-ticket product seller.
- **Rank 3** has the most orders (1,806) but the lowest review score (3.80) among top 10 — classic volume-at-cost-of-quality pattern.
- **Rank 5** has the most concerning profile — 3.35 review score despite R$189K revenue. Below-average satisfaction at scale is a churn and reputation risk.
- **Rank 4** has the best review score (4.34) in the top 10 — proof that quality and revenue can coexist.
- **Key insight:** Revenue rank and review score show weak correlation. Spearman check across 10 rows shows no clear directional relationship.

**Business Impact:** Platform should flag any seller with review score below 3.5, regardless of revenue. Rank 5's 3.35 score across 982 orders is generating measurable dissatisfaction at scale.

---

## Q4 — Payment Behaviour Analysis

**Business Question:** What payment methods do customers prefer, and how does payment type affect order value?

| payment_type | total_transactions | avg_order_value (R$) | total_revenue (R$) | avg_installments |
|---|---|---|---|---|
| credit_card | 76,795 | 163.32 | 12,542,084 | 3.5 |
| boleto | 19,784 | 145.03 | 2,869,361 | 1.0 |
| voucher | 5,775 | 65.70 | 379,437 | 1.0 |
| debit_card | 1,529 | 142.57 | 217,990 | 1.0 |

**Findings:**
- **Credit card dominates** — 76,795 transactions = 73% of all payments, generating R$12.5M (78% of total revenue).
- Credit card users spend **14% more** on average (R$163.32) vs boleto (R$145.03) — installment availability directly drives higher spend per order.
- Average **3.5 installments** per credit card purchase reflects Brazil's parcelamento culture — buy now, split payment across months.
- **Boleto** (bank slip) is second at 19,784 transactions — used by customers without credit cards or preferring upfront payment.
- **Voucher** users have the lowest avg order value (R$65.70) — purely discount/promo-driven behaviour, not organic purchasing intent.
- **Debit card** is barely used (1,529 transactions = 1.5%) — customers strongly prefer the installment flexibility of credit.

**Business Impact:** Offering 6–12 installment options for high-ticket categories (Watches R$201, Automotive R$140) could meaningfully push avg order value higher. Voucher ROI should be evaluated carefully — it attracts low-value transactions.

---

## Q5 — Delivery Delay vs Customer Satisfaction

**Business Question:** Is there a measurable relationship between late delivery and customer review scores?

**SQL technique:** `CASE WHEN` to bucket orders into delivery status groups, then compare avg review scores across groups.

| delivery_status | total_orders | avg_review_score |
|---|---|---|
| On Time | 89,934 | 4.29 |
| Late 1–7 days | 3,611 | 2.71 |
| Late 7+ days | 2,798 | 1.70 |

**Findings:**
- **Strongest and most actionable insight in this analysis.**
- On-time delivery → avg score **4.29 / 5.00**
- Late by 1–7 days → avg score **2.71** — a **37% drop**
- Late by 7+ days → avg score **1.70** — a **60% drop** from on-time baseline
- Only **6,409 orders are late** (6.7% of total delivered) — but their satisfaction scores are dramatically lower.
- The decline from "Late 1-7 days" (2.71) to "Late 7+" (1.70) is steep — customers tolerate minor delays but severely punish major ones.
- 89,934 on-time orders (93.3%) maintain a strong 4.29 average — the platform's core delivery operation is working well.

**Business Impact:** The 2,798 orders delayed 7+ days are the single highest-priority fix. A 50% reduction in these cases would move platform-wide review scores measurably. Every day of additional delay beyond 7 days compounds customer dissatisfaction exponentially.

---

## Q6 — Monthly Order Growth Trends

**Business Question:** How did Olist's order volume grow from 2016 to 2018, and when were the key inflection points?

**SQL technique:** `LAG()` window function to calculate month-over-month growth delta from a subquery.

**Note:** 2016-11 (November 2016) is missing from the dataset — likely incomplete data recording for that month. 2016-12 shows only 1 order, also flagged as anomalous.

| order_month | total_orders | prev_month_orders | month_growth |
|---|---|---|---|
| 2016-09 | 1 | NULL | NULL |
| 2016-10 | 270 | 1 | +269 |
| 2016-12 | 1 | 270 | -269 ⚠️ anomaly |
| 2017-01 | 748 | 1 | +747 |
| 2017-02 | 1,641 | 748 | +893 |
| 2017-03 | 2,546 | 1,641 | +905 |
| 2017-04 | 2,303 | 2,546 | -243 |
| 2017-05 | 3,545 | 2,303 | +1,242 |
| 2017-06 | 3,135 | 3,545 | -410 |
| 2017-07 | 3,872 | 3,135 | +737 |
| 2017-08 | 4,193 | 3,872 | +321 |
| 2017-09 | 4,149 | 4,193 | -44 |
| 2017-10 | 4,478 | 4,149 | +329 |
| 2017-11 | 7,288 | 4,478 | **+2,810 ← Peak MoM growth** |
| 2017-12 | 5,513 | 7,288 | -1,775 |
| 2018-01 | 7,069 | 5,513 | +1,556 |
| 2018-02 | 6,556 | 7,069 | -513 |
| 2018-03 | 7,003 | 6,556 | +447 |
| 2018-04 | 6,798 | 7,003 | -205 |
| 2018-05 | 6,749 | 6,798 | -49 |
| 2018-06 | 6,096 | 6,749 | -653 |
| 2018-07 | 6,156 | 6,096 | +60 |
| 2018-08 | 6,351 | 6,156 | +195 |

**Findings:**
- Platform scaled from **1 order (Sep 2016) to 6,351 orders/month (Aug 2018)** — 6,000x+ growth in under 2 years.
- **Nov 2017 single biggest MoM jump:** +2,810 orders (+63% in one month) — almost certainly Black Friday / holiday season driven.
- **Early 2017 (Jan–Mar):** Sustained high growth (+893, +905 consecutive months) — platform hitting product-market fit and gaining organic traction.
- **2017-05:** +1,242 orders — possible seasonal promotion or marketing campaign effect.
- **2018 plateau:** Orders stabilize at 6,000–7,000/month from Jan 2018 onward — platform approaching market saturation or steady state in existing segments.
- **Data anomalies:** 2016-11 missing entirely; 2016-12 shows 1 order — these months should be excluded from growth rate calculations.
- Post-2017, MoM growth oscillates between small gains and losses — organic growth engine slowing down.

**Business Impact:** Seasonality is confirmed and significant — Nov-Dec demand surge (+63% in one month) requires logistics, inventory, and support pre-planning 6–8 weeks in advance. The 2018 plateau is a strategic signal: the platform needs new customer segments or geographic expansion to resume meaningful growth.

---

## Executive Summary

| # | Key Finding | Impact Level |
|---|---|---|
| 1 | AL state takes 24.5 days avg delivery — 3x slower than SP's 8.7 days | 🔴 High |
| 2 | Beauty & Health + Watches = R$2.46M — top 2 revenue categories | 🔴 High |
| 3 | Rank 5 seller: 3.35 review score across 982 orders — below-threshold at scale | 🟡 Medium |
| 4 | 73% payments via credit card; avg 3.5 installments — parcelamento culture dominant | 🟡 Medium |
| 5 | Late 7+ days delivery → review score drops 60% (4.29 → 1.70) | 🔴 Critical |
| 6 | Platform grew 6,000x in 2 years; plateaued ~6,500 orders/month from Jan 2018 | 🟡 Medium |

---

## Business Recommendations

**1. Fix Northeast Logistics**
AL, MA, SE average 20–25 day delivery vs SP's 8.7 days. Partner with regional carriers or establish fulfillment points in Northeast Brazil. Even reducing NE delivery to 15 days would be a significant improvement for 5,000+ customers.

**2. Prioritize Beauty & Watches**
These two categories generate R$2.46M combined. Targeted seller recruitment, category-specific promotions, and ad spend here would yield the highest revenue ROI per campaign dollar.

**3. Flag Sellers Below 3.5 Review Score**
Rank 5 seller's 3.35 score across 982 orders is generating measurable platform-wide dissatisfaction. Implement seller performance programs or reduce search visibility for persistent underperformers regardless of revenue contribution.

**4. Reduce 7+ Day Late Deliveries**
2,798 orders with 7+ day delays are dragging platform avg satisfaction to 1.70. This is the single highest-priority operational fix — each order resolved has outsized satisfaction impact compared to any other improvement.

**5. Expand Credit Installment Options**
Avg 3.5 installments confirms parcelamento behaviour. Offering 6–12 installment options specifically for high-ticket categories (Watches R$201, Automotive R$140) could push avg order value meaningfully higher.

**6. Pre-Plan for November Demand Spike**
Nov 2017 showed +63% MoM growth in a single month. Logistics capacity, seller inventory buffers, and customer support staffing need to be scaled up 6–8 weeks before Black Friday every year.

---

*Analysis performed on Brazilian E-Commerce Public Dataset by Olist. All revenue figures in Brazilian Real (R$). Dataset covers Sep 2016 – Aug 2018. Full query code in `sql/analysis_queries.sql`.*