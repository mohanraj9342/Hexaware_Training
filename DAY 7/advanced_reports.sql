-- Day 7 - Set 3: Retail Returns and Refunds (Joins & Subqueries)

USE retail_returns_db;

-- ============================================================
-- TASK 1: Ten Business Questions Using Joins and Subqueries
-- ============================================================

-- 1.1 Products with a return rate above 10 percent
SELECT
    p.product_id,
    p.product_name,
    SUM(o.order_qty) AS total_sold,
    COALESCE(SUM(r.return_qty), 0) AS total_returned,
    ROUND(COALESCE(SUM(r.return_qty), 0) * 100.0 / SUM(o.order_qty), 2) AS return_rate_pct
FROM products p
JOIN orders o ON p.product_id = o.product_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY p.product_id, p.product_name
HAVING ROUND(COALESCE(SUM(r.return_qty), 0) * 100.0 / SUM(o.order_qty), 2) > 10
ORDER BY return_rate_pct DESC;

-- 1.2 Customers who filed returns but have no refund yet
SELECT
    c.customer_id,
    c.customer_name,
    r.return_id,
    r.return_date,
    r.reason
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_id IS NULL
ORDER BY r.return_id;

-- 1.3 Store(s) with the highest total refund value
SELECT
    s.store_id,
    s.store_name,
    s.region,
    SUM(rf.refund_amount) AS total_refund_value
FROM stores s
JOIN orders o ON s.store_id = o.store_id
JOIN returns r ON o.order_id = r.order_id
JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING SUM(rf.refund_amount) >= ALL (
    SELECT SUM(rf2.refund_amount)
    FROM stores s2
    JOIN orders o2 ON s2.store_id = o2.store_id
    JOIN returns r2 ON o2.order_id = r2.order_id
    JOIN refunds rf2 ON r2.return_id = rf2.return_id
    GROUP BY s2.store_id
);

-- 1.4 Employees and their managers (Self Join)
SELECT
    e.emp_id,
    e.emp_name AS employee_name,
    e.role,
    COALESCE(m.emp_name, 'Top Management') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- 1.5 All stores and their return counts, including stores with zero returns (LEFT JOIN)
SELECT
    s.store_id,
    s.store_name,
    s.region,
    COUNT(r.return_id) AS return_count
FROM stores s
LEFT JOIN orders o ON s.store_id = o.store_id
LEFT JOIN returns r ON o.order_id = r.order_id
GROUP BY s.store_id, s.store_name, s.region
ORDER BY return_count DESC, s.store_id;

-- 1.6 All refunds along with return reasons and order details (RIGHT JOIN)
SELECT
    r.return_id,
    r.reason,
    rf.refund_id,
    rf.refund_amount,
    rf.refund_date
FROM returns r
RIGHT JOIN refunds rf ON r.return_id = rf.return_id
ORDER BY rf.refund_id;

-- 1.7 Customers who have never placed a return (NOT EXISTS)
SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    JOIN returns r ON o.order_id = r.order_id
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- 1.8 Total and average refund amount per product category (INNER JOIN)
SELECT
    p.category,
    COUNT(rf.refund_id) AS refund_count,
    SUM(rf.refund_amount) AS total_refunds,
    ROUND(AVG(rf.refund_amount), 2) AS avg_refund
FROM refunds rf
JOIN returns r ON rf.return_id = r.return_id
JOIN orders o ON r.order_id = o.order_id
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
ORDER BY total_refunds DESC;

-- 1.9 Return details with handling employee and their store name
SELECT
    r.return_id,
    p.product_name,
    r.reason,
    COALESCE(e.emp_name, 'Pending Assignment') AS approved_by,
    s.store_name
FROM returns r
JOIN orders o ON r.order_id = o.order_id
JOIN products p ON o.product_id = p.product_id
JOIN stores s ON o.store_id = s.store_id
LEFT JOIN employees e ON r.approved_by_emp_id = e.emp_id
ORDER BY r.return_id;

-- 1.10 Customers whose total ordered quantity is above the average order quantity
SELECT
    c.customer_id,
    c.customer_name,
    SUM(o.order_qty) AS total_ordered_qty
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.order_qty) > (
    SELECT AVG(order_qty) FROM orders
)
ORDER BY total_ordered_qty DESC;

-- ============================================================
-- TASK 2: NULL Pitfall with NOT IN and Fix with NOT EXISTS
-- ============================================================

-- 2A. Pitfall: returns.approved_by_emp_id contains NULL (return_id 5006),
-- so NOT IN evaluates to UNKNOWN for every row and returns 0 rows.
SELECT emp_id, emp_name
FROM employees
WHERE emp_id NOT IN (
    SELECT approved_by_emp_id FROM returns
);

-- 2B. Fix with NOT EXISTS: safely ignores NULLs and returns employees who have approved 0 returns.
SELECT e.emp_id, e.emp_name
FROM employees e
WHERE NOT EXISTS (
    SELECT 1
    FROM returns r
    WHERE r.approved_by_emp_id = e.emp_id
)
ORDER BY e.emp_id;

-- ============================================================
-- TASK 3: ANY and ALL Comparing Store Refunds Within Same Region
-- ============================================================

-- 3A. Stores whose total refund is greater than ANY other store in the same region
SELECT
    s.store_id,
    s.store_name,
    s.region,
    COALESCE(SUM(rf.refund_amount), 0) AS store_refund
FROM stores s
LEFT JOIN orders o ON s.store_id = o.store_id
LEFT JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING COALESCE(SUM(rf.refund_amount), 0) > ANY (
    SELECT COALESCE(SUM(rf2.refund_amount), 0)
    FROM stores s2
    LEFT JOIN orders o2 ON s2.store_id = o2.store_id
    LEFT JOIN returns r2 ON o2.order_id = r2.order_id
    LEFT JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s.region
      AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);

-- 3B. Stores whose total refund is greater than ALL other stores in the same region
SELECT
    s.store_id,
    s.store_name,
    s.region,
    COALESCE(SUM(rf.refund_amount), 0) AS store_refund
FROM stores s
LEFT JOIN orders o ON s.store_id = o.store_id
LEFT JOIN returns r ON o.order_id = r.order_id
LEFT JOIN refunds rf ON r.return_id = rf.return_id
GROUP BY s.store_id, s.store_name, s.region
HAVING EXISTS (
    SELECT 1 FROM stores s3
    WHERE s3.region = s.region AND s3.store_id <> s.store_id
)
AND COALESCE(SUM(rf.refund_amount), 0) > ALL (
    SELECT COALESCE(SUM(rf2.refund_amount), 0)
    FROM stores s2
    LEFT JOIN orders o2 ON s2.store_id = o2.store_id
    LEFT JOIN returns r2 ON o2.order_id = r2.order_id
    LEFT JOIN refunds rf2 ON r2.return_id = rf2.return_id
    WHERE s2.region = s.region
      AND s2.store_id <> s.store_id
    GROUP BY s2.store_id
);

-- ============================================================
-- TASK 4: Two Nested Subqueries
-- ============================================================

-- 4A. Second-highest refund amount using a nested subquery
SELECT refund_id, return_id, refund_amount
FROM refunds
WHERE refund_amount = (
    SELECT MAX(refund_amount)
    FROM refunds
    WHERE refund_amount < (
        SELECT MAX(refund_amount) FROM refunds
    )
);

-- 4B. Customers who received a refund larger than the average refund of South region stores
SELECT DISTINCT
    c.customer_id,
    c.customer_name,
    rf.refund_amount
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN returns r ON o.order_id = r.order_id
JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_amount > (
    SELECT AVG(rf2.refund_amount)
    FROM refunds rf2
    WHERE rf2.return_id IN (
        SELECT r2.return_id
        FROM returns r2
        JOIN orders o2 ON r2.order_id = o2.order_id
        WHERE o2.store_id IN (
            SELECT store_id FROM stores WHERE region = 'South'
        )
    )
)
ORDER BY rf.refund_amount DESC;
