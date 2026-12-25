-- =====================================================
-- DASHBOARD VERIFICATION QUERIES (PostgreSQL)

-- ---------- PAGE 1: EXECUTIVE OVERVIEW ----------

-- [P1-01] KPI cards: Revenue, Orders, AOV, Profit, Margin
SELECT
    ROUND(SUM(oi.line_total) / 1e6, 2)                                   AS revenue_m,
    COUNT(DISTINCT o.order_id)                                           AS orders,
    ROUND(SUM(oi.line_total) / COUNT(DISTINCT o.order_id), 2)            AS aov,
    ROUND((SUM(oi.line_total) - SUM(oi.quantity * p.unit_cost)) / 1e6, 2) AS profit_m,
    ROUND(100.0 * (SUM(oi.line_total) - SUM(oi.quantity * p.unit_cost))
          / SUM(oi.line_total), 2)                                       AS margin_pct
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled';

-- [P1-02] Monthly revenue (Year-Month, sahi trend chart ke liye)
SELECT DATE_TRUNC('month', o.order_date)::date AS month,
       ROUND(SUM(oi.line_total) / 1e6, 2)      AS revenue_m
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY 1
ORDER BY 1;

-- [P1-03] Channel-wise revenue
-- Expected: web 21.03 | app 15.44 | marketplace 6.38 | store 2.73
SELECT o.channel, ROUND(SUM(oi.line_total) / 1e6, 2) AS revenue_m
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY o.channel
ORDER BY revenue_m DESC;

-- [P1-04] Payment method-wise orders (non-cancelled)
-- Expected: card 43666 | paypal 16886 | apple_pay 9218 | google_pay 6796 | klarna 4220 | bank_transfer 3377
SELECT pay.method, COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN payments pay ON pay.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY pay.method
ORDER BY orders DESC;

-- ---------- PAGE 2: PRODUCT PERFORMANCE ----------

-- [P2-01] Category-wise revenue & profit
SELECT p.category,
       ROUND(SUM(oi.line_total) / 1e6, 2)                                     AS revenue_m,
       ROUND((SUM(oi.line_total) - SUM(oi.quantity * p.unit_cost)) / 1e6, 2)  AS profit_m
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled'
GROUP BY p.category
ORDER BY revenue_m DESC;

-- [P2-02] Top 10 products by revenue
SELECT p.product_name, ROUND(SUM(oi.line_total) / 1e6, 2) AS revenue_m
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled'
GROUP BY p.product_name
ORDER BY revenue_m DESC
LIMIT 10;

-- [P2-03] Brand-wise profit margin %  (12 brands honi chahiye)
SELECT p.brand,
       ROUND(100.0 * (SUM(oi.line_total) - SUM(oi.quantity * p.unit_cost))
             / SUM(oi.line_total), 2) AS margin_pct
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled'
GROUP BY p.brand
ORDER BY margin_pct DESC;

-- [P2-04] Top 10 cities
SELECT c.city,
       COUNT(DISTINCT o.order_id)          AS total_orders,
       ROUND(SUM(oi.line_total) / 1e6, 2)  AS revenue_m,
       ROUND(100.0 * (SUM(oi.line_total) - SUM(oi.quantity * p.unit_cost))
             / SUM(oi.line_total), 2)      AS margin_pct
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.status <> 'cancelled'
GROUP BY c.city
ORDER BY total_orders DESC
LIMIT 10;

-- ---------- PAGE 3: CUSTOMER ANALYSIS ----------

-- [P3-01] Country-wise customers
SELECT country, COUNT(*) AS customers
FROM customers
GROUP BY country
ORDER BY customers DESC;

-- [P3-02] Customers by signup year
SELECT EXTRACT(YEAR FROM signup_date)::int AS signup_year, COUNT(*) AS customers
FROM customers
GROUP BY 1
ORDER BY 1;

-- [P3-03] Loyalty tier-wise revenue
-- Expected: none 31.85 | silver 7.89 | gold 4.42 | platinum 1.42  (total = 45.58)
SELECT c.loyalty_tier, ROUND(SUM(oi.line_total) / 1e6, 2) AS revenue_m
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.loyalty_tier
ORDER BY revenue_m DESC;

-- [P3-04] New vs Returning customers by year (first non-cancelled order = "new")
-- Expected: 2024 -> new 16157, returning 0
--           2025 -> new 7436,  returning 10877
--           2026 -> new 2129,  returning 13723
WITH ok AS (
    SELECT customer_id, order_date
    FROM orders
    WHERE status <> 'cancelled'
),
first_order AS (
    SELECT customer_id, MIN(order_date) AS first_dt
    FROM ok
    GROUP BY customer_id
),
yearly AS (
    SELECT DISTINCT customer_id, EXTRACT(YEAR FROM order_date)::int AS yr
    FROM ok
)
SELECT y.yr,
       COUNT(*)                                                                   AS active_customers,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM f.first_dt)::int = y.yr)          AS new_customers,
       COUNT(*) FILTER (WHERE EXTRACT(YEAR FROM f.first_dt)::int < y.yr)          AS returning_customers
FROM yearly y
JOIN first_order f ON f.customer_id = y.customer_id
GROUP BY y.yr
ORDER BY y.yr;

-- ---------- PAGE 4: OPERATIONS & RETURNS ----------

-- [P4-01] KPI cards
-- Expected: refund 1.39M | order return rate 7.20 | cancellation rate 6.49
SELECT
    (SELECT ROUND(SUM(refund_amount) / 1e6, 2) FROM returns WHERE status <> 'rejected') AS refund_m,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'returned')  / COUNT(*), 2)           AS order_return_rate_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*), 2)           AS cancellation_rate_pct
FROM orders;

-- [P4-02] Order status breakdown by year
-- Expected 2024: cancelled 1836, delivered 24060, returned 2146
SELECT EXTRACT(YEAR FROM order_date)::int AS yr, status, COUNT(*) AS orders
FROM orders
GROUP BY 1, 2
ORDER BY 1, 2;

-- [P4-03] Return reasons
-- Expected: wrong_size 2364 | changed_mind 1854 | not_as_described 1679 | damaged 1292 | arrived_late 811
SELECT reason, COUNT(*) AS returns, ROUND(SUM(refund_amount), 0) AS total_refund
FROM returns
GROUP BY reason
ORDER BY returns DESC;

-- [P4-04] Category-wise return rate (returned items / items sold)
SELECT p.category,
       COUNT(r.return_id)                                                AS returns,
       COUNT(oi.order_item_id)                                           AS items_sold,
       ROUND(100.0 * COUNT(r.return_id) / COUNT(oi.order_item_id), 2)    AS return_rate_pct
FROM order_items oi
JOIN products p      ON p.product_id = oi.product_id
LEFT JOIN returns r  ON r.order_item_id = oi.order_item_id
GROUP BY p.category
ORDER BY return_rate_pct DESC;

-- [P4-05] Carrier-wise average delivery days
-- Expected: FedEx 5.52 | UPS 5.52 | Royal Mail 5.51 | DPD 5.50 | USPS 5.50 | DHL 5.48 | Canada Post 5.42
SELECT carrier,
       ROUND(AVG(EXTRACT(EPOCH FROM (delivered_at - shipped_at)) / 86400)::numeric, 2) AS avg_delivery_days
FROM shipments
WHERE delivered_at IS NOT NULL
GROUP BY carrier
ORDER BY avg_delivery_days DESC;
