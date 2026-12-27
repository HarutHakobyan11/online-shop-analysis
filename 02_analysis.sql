-- ONLINE SHOP ANALYSIS (SQL Server)
-- Run 01_load_data.sql first.

USE online_shop;
GO

-- ===== 1. DATA CLEANING =====

-- Payment methods are written in different ways: card, CARD, ' Card'
SELECT
    payment_method COLLATE Latin1_General_BIN2 AS payment_method,
    COUNT(*) AS row_count
FROM dbo.payments
GROUP BY payment_method COLLATE Latin1_General_BIN2;

UPDATE dbo.payments
SET payment_method = 'Card'
WHERE LOWER(LTRIM(RTRIM(payment_method))) = 'card';

UPDATE dbo.payments
SET payment_method = 'Cash'
WHERE LOWER(LTRIM(RTRIM(payment_method))) = 'cash';

UPDATE dbo.payments
SET payment_method = 'Online wallet'
WHERE LOWER(LTRIM(RTRIM(payment_method))) = 'online wallet';

-- Repeated reviews: find them, then keep only the first one
SELECT order_id, COUNT(*) AS review_count
FROM dbo.reviews
GROUP BY order_id
HAVING COUNT(*) > 1;

DELETE FROM dbo.reviews
WHERE review_id NOT IN (
    SELECT MIN(review_id)
    FROM dbo.reviews
    GROUP BY order_id
);

-- Impossible birth years become NULL
UPDATE dbo.customers
SET birth_year = NULL
WHERE birth_year < 1930
    OR birth_year > 2015;

-- Delivered orders without a delivery date. They stay NULL.
SELECT
    COUNT(*) AS delivered_orders,
    COUNT(d.delivered_date) AS with_date,
    COUNT(*) - COUNT(d.delivered_date) AS no_date
FROM dbo.orders AS o
JOIN dbo.deliveries AS d
    ON o.order_id = d.order_id
WHERE o.status = 'Delivered';

-- ===== 2. IS THE SHOP GROWING? =====
-- 2026 has no December, so every year is January - November.
SELECT
    YEAR(o.order_date) AS order_year,
    COUNT(DISTINCT o.order_id) AS order_count,
    CAST(SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)) AS DECIMAL(12,1)) AS total_sales
FROM dbo.orders AS o
JOIN dbo.order_items AS oi
    ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled'
    AND MONTH(o.order_date) <= 11
GROUP BY YEAR(o.order_date)
ORDER BY order_year;

-- ===== 3. IS PROFIT GROWING TOO? =====
SELECT
    YEAR(o.order_date) AS order_year,
    CAST(SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)
        - oi.cost * oi.quantity) AS DECIMAL(12,1)) AS profit,
    CAST(100.0
        * SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0) - oi.cost * oi.quantity)
        / SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0))
        AS DECIMAL(5,1)) AS profit_percent,
    CAST(AVG(oi.discount_percent * 1.0) AS DECIMAL(5,1)) AS average_discount
FROM dbo.order_items AS oi
JOIN dbo.orders AS o
    ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled'
    AND MONTH(o.order_date) <= 11
GROUP BY YEAR(o.order_date)
ORDER BY order_year;

-- ===== 4. WHICH CATEGORIES EARN THE MOST? =====
SELECT
    c.category_name,
    CAST(SUM(oi.quantity * oi.price * (1 - oi.discount_percent / 100.0)) AS DECIMAL(12,1)) AS sales,
    CAST(SUM(oi.quantity * (oi.price * (1 - oi.discount_percent / 100.0) - oi.cost)) AS DECIMAL(12,1)) AS profit,
    CAST(100.0
        * SUM(oi.quantity * (oi.price * (1 - oi.discount_percent / 100.0) - oi.cost))
        / SUM(oi.quantity * oi.price * (1 - oi.discount_percent / 100.0))
        AS DECIMAL(5,1)) AS profit_percent
FROM dbo.order_items AS oi
JOIN dbo.orders AS o
    ON o.order_id = oi.order_id
JOIN dbo.products AS p
    ON p.product_id = oi.product_id
JOIN dbo.categories AS c
    ON c.category_id = p.category_id
WHERE o.status <> 'Cancelled'
GROUP BY c.category_name
ORDER BY sales DESC;

-- ===== 5. WHICH BRAND IS RETURNED MOST OFTEN, AND WHY? =====
SELECT
    b.brand_name,
    COUNT(*) AS items_sold,
    COUNT(r.return_id) AS items_returned,
    CAST(100.0 * COUNT(r.return_id) / COUNT(*) AS DECIMAL(5,1)) AS return_percent
FROM dbo.order_items AS oi
JOIN dbo.orders AS o
    ON o.order_id = oi.order_id
JOIN dbo.products AS p
    ON p.product_id = oi.product_id
JOIN dbo.brands AS b
    ON b.brand_id = p.brand_id
LEFT JOIN dbo.product_returns AS r
    ON r.item_id = oi.item_id
WHERE o.status = 'Delivered'
GROUP BY b.brand_id, b.brand_name
ORDER BY return_percent DESC;

SELECT r.reason, COUNT(*) AS return_count
FROM dbo.product_returns AS r
JOIN dbo.order_items AS oi
    ON oi.item_id = r.item_id
JOIN dbo.products AS p
    ON p.product_id = oi.product_id
JOIN dbo.brands AS b
    ON b.brand_id = p.brand_id
WHERE b.brand_name = 'Veltrix'
GROUP BY r.reason
ORDER BY return_count DESC;

-- ===== 6. WHICH COURIER IS LATE, AND DOES IT HURT? =====
SELECT
    c.courier_name,
    COUNT(*) AS delivery_count,
    CAST(100.0 * SUM(CASE WHEN d.delivered_date > d.promised_date THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(5,1)) AS late_percent
FROM dbo.deliveries AS d
JOIN dbo.couriers AS c
    ON c.courier_id = d.courier_id
WHERE d.delivered_date IS NOT NULL
GROUP BY c.courier_name
ORDER BY late_percent DESC;

SELECT
    CASE WHEN d.delivered_date > d.promised_date THEN 'late' ELSE 'on time' END AS delivery,
    CAST(AVG(r.score * 1.0) AS DECIMAL(4,2)) AS average_score
FROM dbo.deliveries AS d
JOIN dbo.reviews AS r
    ON r.order_id = d.order_id
WHERE d.delivered_date IS NOT NULL
GROUP BY CASE WHEN d.delivered_date > d.promised_date THEN 'late' ELSE 'on time' END;

-- ===== 7. WHICH ADS ARE TOO EXPENSIVE? =====
WITH new_customers AS (
    SELECT channel_id, COUNT(*) AS customer_count
    FROM dbo.customers
    GROUP BY channel_id
),
ad_money AS (
    SELECT channel_id, SUM(amount) AS total_cost
    FROM dbo.ad_costs
    GROUP BY channel_id
)
SELECT
    ch.channel_name,
    n.customer_count,
    a.total_cost / n.customer_count AS cost_per_customer
FROM dbo.channels AS ch
JOIN new_customers AS n
    ON n.channel_id = ch.channel_id
JOIN ad_money AS a
    ON a.channel_id = ch.channel_id
ORDER BY cost_per_customer DESC;

-- ===== 8. DO CUSTOMERS COME BACK AFTER A LATE FIRST DELIVERY? =====
-- Only first orders before June 2026, so everyone had time to come back.
WITH numbered AS (
    SELECT
        order_id,
        order_date,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS order_number,
        COUNT(*) OVER (PARTITION BY customer_id) AS order_count
    FROM dbo.orders
)
SELECT
    CASE WHEN d.delivered_date > d.promised_date THEN 'late' ELSE 'on time' END AS first_delivery,
    COUNT(*) AS customer_count,
    CAST(100.0 * SUM(CASE WHEN n.order_count > 1 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(5,1)) AS came_back_percent
FROM numbered AS n
JOIN dbo.deliveries AS d
    ON d.order_id = n.order_id
WHERE n.order_number = 1
    AND n.order_date < '2026-06-01'
    AND d.delivered_date IS NOT NULL
GROUP BY CASE WHEN d.delivered_date > d.promised_date THEN 'late' ELSE 'on time' END;

-- ===== 9. HOW MANY ORDERS LOSE MONEY? =====
-- First one row per order, then subtract the delivery cost one time.
WITH order_profit AS (
    SELECT
        oi.order_id,
        SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)
            - oi.cost * oi.quantity) AS product_profit
    FROM dbo.order_items AS oi
    GROUP BY oi.order_id
)
SELECT
    YEAR(o.order_date) AS order_year,
    COUNT(*) AS all_orders,
    SUM(CASE WHEN op.product_profit - d.delivery_cost < 0 THEN 1 ELSE 0 END) AS loss_orders,
    CAST(100.0 * SUM(CASE WHEN op.product_profit - d.delivery_cost < 0 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(5,1)) AS loss_percent
FROM order_profit AS op
JOIN dbo.orders AS o
    ON o.order_id = op.order_id
JOIN dbo.deliveries AS d
    ON d.order_id = op.order_id
WHERE MONTH(o.order_date) <= 11
GROUP BY YEAR(o.order_date)
ORDER BY order_year;
