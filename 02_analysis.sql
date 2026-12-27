SELECT * FROM [dbo].[categories]
SELECT * FROM [dbo].[channels]
SELECT * FROM [dbo].[couriers]
SELECT order_id, COUNT(*) AS review_count
FROM reviews
GROUP BY order_id
HAVING COUNT(*) > 1;



 SELECT 
*
FROM [dbo].[payments]
WHERE payment_method ='online wallet'
UPDATE [dbo].[payments] 
SET payment_method = LOWER(payment_method)
SELECT  DISTINCT review_id,review_date
FROM [dbo].[reviews]



SELECT *

FROM [dbo].[customers]
WHERE   birth_year IS NULL AND birth_year > =2026



SELECT COUNT(*)
FROM [dbo].[deliveries]
GROUP BY delivered_date
HAVING delivered_date IS NULL

SELECT 
o.order_date,
d.delivered_date,
o.status,
COUNT(*) AS status_count
FROM [dbo].[orders] o JOIN 
[dbo].[deliveries] d ON o.order_id =d.order_id
GROUP BY o.order_date,d.delivered_date,o.status
HAVING o.status = 'Delivered'


SELECT
    COUNT(*) AS delivered_orders,
    COUNT(d.delivered_date) AS with_date,
    COUNT(*) - COUNT(d.delivered_date) AS no_date
FROM [dbo].[orders] AS o
JOIN [dbo].[deliveries] AS d
    ON o.order_id = d.order_id
WHERE o.status = 'Delivered';


SELECT
YEAR(o.order_date) AS order_year,
COUNT(DISTINCT(o.order_id) )AS count_order,
    SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)) AS total_sales 
FROM [dbo].[orders] AS o
JOIN [dbo].[order_items] AS oi
    ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled' AND MONTH(o.order_date) > 1 AND MONTH(o.order_date) <11
GROUP BY YEAR(o.order_date)
ORDER BY order_year


SELECT 
YEAR(o.order_date) Order_yaer,
CAST(SUM(oi.price * oi.quantity * (1- discount_percent/100.0) - (oi.cost * oi.quantity)) AS DECIMAL (12,1)) AS Profit_shop,
CAST(AVG(oi.discount_percent * 1.0) AS DECIMAL(12,1)) AS Avg_profit_percent
FROM [dbo].[order_items] oi JOIN [dbo].[orders] o ON o.order_id =oi.order_id
WHERE MONTH(o.order_date) <= 11 AND o.status <>'cancelled'
GROUP BY YEAR(o.order_date)
ORDER BY YEAR(o.order_date)


SELECT

YEAR(o.order_date) Order_yaer,
CAST(100*SUM(oi.price * oi.quantity * (1- discount_percent/100.0) - (oi.cost * oi.quantity)) / 
SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)) AS DECIMAL(5,1))  AS Profit_shop,
CAST(AVG(oi.discount_percent * 1.0) AS DECIMAL(12,1)) AS Avg_profit_percent
FROM [dbo].[order_items] oi JOIN [dbo].[orders] o ON o.order_id =oi.order_id
WHERE MONTH(o.order_date) <= 11 AND o.status <>'cancelled'
GROUP BY YEAR(o.order_date)
ORDER BY YEAR(o.order_date)

--- IF WE PAY MORE THAN CUSTOMER

WITH order_profit AS (
    SELECT
        oi.order_id,
        SUM(oi.price * oi.quantity * (1 - oi.discount_percent / 100.0)
            - oi.cost * oi.quantity) AS product_profit
    FROM [dbo].[order_items] AS oi
    GROUP BY oi.order_id
)
SELECT
    COUNT(*) AS all_orders,
    SUM(CASE WHEN op.product_profit - d.delivery_cost < 0 THEN 1 ELSE 0 END) AS loss_orders
FROM order_profit AS op
JOIN [dbo].[deliveries] AS d
    ON d.order_id = op.order_id;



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
ORDER BY sales DESC








SELECT
    b.brand_name,
    COUNT(*) AS items_sold,
    COUNT(r.return_id) AS items_returned,
    CAST(100.0 * COUNT(r.return_id) / COUNT(*) AS DECIMAL(5,1)) AS return_percent
FROM [dbo].[order_items] AS oi
JOIN [dbo].[orders] AS o
    ON o.order_id = oi.order_id
JOIN [dbo].[products] AS p
    ON p.product_id = oi.product_id
JOIN [dbo].[brands] AS b
    ON b.brand_id = p.brand_id
LEFT JOIN [dbo].[product_returns] AS r
    ON r.item_id = oi.item_id
WHERE o.status = 'Delivered'
GROUP BY b.brand_id, b.brand_name
ORDER BY return_percent DESC;



