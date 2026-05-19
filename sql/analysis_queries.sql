-- ================================================
-- Olist E-Commerce Analysis
-- Dataset: Brazilian E-Commerce Public Dataset
-- Author: Rishabh Singh
-- ================================================

USE olist_ecommerce;

-- ------------------------------------------------
-- Q1: Delivery Performance by State
-- Which states have the highest delivery delays?
-- ------------------------------------------------
SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, 
                       o.order_purchase_timestamp)), 1) AS avg_delivery_days,
    ROUND(AVG(DATEDIFF(o.order_delivered_customer_date, 
                       o.order_estimated_delivery_date)), 1) AS avg_delay_days
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delay_days DESC
LIMIT 10;

-- ------------------------------------------------
-- Q2: Revenue by Product Category
-- Which product categories generate most revenue?
-- ------------------------------------------------
SELECT 
    p.product_category_name,
    COUNT(oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    ROUND(AVG(oi.price), 2) AS avg_price
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
WHERE p.product_category_name IS NOT NULL
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;

-- ------------------------------------------------
-- Q3: Top 10 Sellers by Revenue (Window Function)
-- Seller ranking with review scores
-- ------------------------------------------------
SELECT 
    seller_id,
    total_revenue,
    total_orders,
    avg_review_score,
    RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM (
    SELECT 
        oi.seller_id,
        ROUND(SUM(oi.price), 2) AS total_revenue,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        ROUND(AVG(r.review_score), 2) AS avg_review_score
    FROM order_items oi
    LEFT JOIN order_reviews r ON oi.order_id = r.order_id
    GROUP BY oi.seller_id
) AS seller_stats
ORDER BY revenue_rank
LIMIT 10;

-- ------------------------------------------------
-- Q4: Payment Method Analysis
-- Most used payment types and avg order value
-- ------------------------------------------------
SELECT 
    payment_type,
    COUNT(*) AS total_transactions,
    ROUND(AVG(payment_value), 2) AS avg_order_value,
    ROUND(SUM(payment_value), 2) AS total_revenue,
    ROUND(AVG(payment_installments), 1) AS avg_installments
FROM order_payments
WHERE payment_type != 'not_defined'
GROUP BY payment_type
ORDER BY total_transactions DESC;

-- ------------------------------------------------
-- Q5: Review Score vs Delivery Delay
-- Does late delivery hurt customer satisfaction?
-- ------------------------------------------------
SELECT 
    CASE 
        WHEN DATEDIFF(o.order_delivered_customer_date, 
                      o.order_estimated_delivery_date) <= 0 THEN 'On Time'
        WHEN DATEDIFF(o.order_delivered_customer_date, 
                      o.order_estimated_delivery_date) BETWEEN 1 AND 7 THEN 'Late 1-7 days'
        ELSE 'Late 7+ days'
    END AS delivery_status,
    COUNT(*) AS total_orders,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM orders o
JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status
ORDER BY avg_review_score DESC;

-- ------------------------------------------------
-- Q6: Monthly Order Trends (LAG Window Function)
-- Month-over-month order growth 2016-2018
-- ------------------------------------------------
SELECT 
    order_month,
    total_orders,
    LAG(total_orders) OVER (ORDER BY order_month) AS prev_month_orders,
    total_orders - LAG(total_orders) OVER (ORDER BY order_month) AS month_growth
FROM (
    SELECT 
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(*) AS total_orders
    FROM orders
    WHERE order_purchase_timestamp IS NOT NULL
    GROUP BY order_month
) AS monthly_data
ORDER BY order_month;