CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50) REFERENCES customers(customer_id),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_approved_at TIMESTAMP,
    order_delivered_carrier_date TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);

CREATE TABLE order_items (
    order_id VARCHAR(50) REFERENCES orders(order_id),
    order_item_id INT,
    product_id VARCHAR(50) REFERENCES products(product_id),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);

SELECT * FROM customers LIMIT 10;

SELECT 
    o.order_id, 
    c.customer_city, 
    p.product_category_name, 
    oi.price
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LIMIT 10;

SELECT 'customers' as table_name, COUNT(*) FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;

WITH customer_metrics AS (
    SELECT 
        o.customer_id,
        MAX(o.order_purchase_timestamp) AS last_purchase,
        COUNT(o.order_id) AS total_orders,
        SUM(oi.price) AS total_spent
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    GROUP BY 1
),
rfm_scores AS (
    SELECT 
        customer_id,
        -- Higher score for more recent (NTILE 5: 5 is best)
        NTILE(5) OVER (ORDER BY last_purchase) AS r_score,
        -- Higher score for more frequent
        NTILE(5) OVER (ORDER BY total_orders) AS f_score,
        -- Higher score for more money spent
        NTILE(5) OVER (ORDER BY total_spent) AS m_score
    FROM customer_metrics
)
SELECT 
    customer_id,
    (r_score + f_score + m_score) AS rfm_total_score,
    CASE 
        WHEN (r_score + f_score + m_score) >= 13 THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 9 THEN 'Loyal Customers'
        WHEN (r_score + f_score + m_score) >= 5 THEN 'At Risk'
        ELSE 'Lost Customers'
    END AS customer_segment
FROM rfm_scores
ORDER BY rfm_total_score DESC;

SELECT 
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    -- Calculate average days from purchase to actual delivery
    ROUND(AVG(EXTRACT(DAY FROM (o.order_delivered_customer_date - o.order_purchase_timestamp))), 2) AS avg_delivery_days,
    -- Calculate average estimated days vs actual days
    ROUND(AVG(EXTRACT(DAY FROM (o.order_estimated_delivery_date - o.order_delivered_customer_date))), 2) AS avg_days_ahead_of_estimate,
    -- Count how many orders were actually late
    SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered' 
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC;

SELECT 
    p1.product_category_name AS product_a, 
    p2.product_category_name AS product_b, 
    COUNT(*) AS times_bought_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
GROUP BY p1.product_category_name, p2.product_category_name
ORDER BY times_bought_together DESC
LIMIT 10;

SELECT 
    p1.product_category_name AS product_a, 
    p2.product_category_name AS product_b, 
    COUNT(*) AS times_bought_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
WHERE p1.product_category_name <> p2.product_category_name -- Filter out same-category pairs
GROUP BY p1.product_category_name, p2.product_category_name
ORDER BY times_bought_together DESC
LIMIT 10;

CREATE MATERIALIZED VIEW mv_product_affinity AS
SELECT 
    p1.product_category_name AS product_a, 
    p2.product_category_name AS product_b, 
    COUNT(*) AS times_bought_together
FROM order_items oi1
JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id
JOIN products p1 ON oi1.product_id = p1.product_id
JOIN products p2 ON oi2.product_id = p2.product_id
WHERE p1.product_category_name <> p2.product_category_name
GROUP BY p1.product_category_name, p2.product_category_name;

CREATE TABLE category_translation (
    product_category_name VARCHAR(100),
    product_category_name_english VARCHAR(100)
);

CREATE OR REPLACE VIEW v_master_sales AS
SELECT 
    o.order_id,
    o.order_purchase_timestamp,
    c.customer_city,
    c.customer_state,
    t.product_category_name_english AS category,
    oi.price,
    oi.freight_value,
    (oi.price + oi.freight_value) AS total_order_value,
    o.order_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
JOIN category_translation t ON p.product_category_name = t.product_category_name;

SELECT 
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    ROUND(SUM(total_order_value)::numeric, 2) AS monthly_revenue,
    ROUND(
        ((SUM(total_order_value) - LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('month', order_purchase_timestamp))) 
        / LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('month', order_purchase_timestamp)) * 100)::numeric, 2
    ) AS percentage_growth
FROM v_master_sales
GROUP BY 1
ORDER BY 1;

SELECT COUNT(*) FROM category_translation;

SELECT 
    DATE_TRUNC('month', order_purchase_timestamp) AS order_month,
    ROUND(SUM(total_order_value)::numeric, 2) AS monthly_revenue,
    ROUND(
        ((SUM(total_order_value) - LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('month', order_purchase_timestamp))) 
        / LAG(SUM(total_order_value)) OVER (ORDER BY DATE_TRUNC('month', order_purchase_timestamp)) * 100)::numeric, 2
    ) AS percentage_growth
FROM v_master_sales
GROUP BY 1
ORDER BY 1;

SELECT * FROM v_master_sales;