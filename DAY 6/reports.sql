-- Set 3: Telecom Usage and Billing (Reporting Queries)

USE telecom_db;

-- ============================================================
-- TASK 1: 8 Core Reporting Queries
-- ============================================================

-- 1.1 Total call minutes per plan
SELECT
    p.plan_name,
    COALESCE(SUM(c.call_minutes), 0) AS total_call_minutes
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
LEFT JOIN call_records c ON s.subscriber_id = c.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC;

-- 1.2 Subscribers exceeding their data limit
SELECT
    s.subscriber_id,
    s.full_name,
    p.plan_name,
    p.data_limit_gb,
    SUM(c.data_used_gb) AS total_data_gb
FROM subscribers s
JOIN plans p ON s.plan_id = p.plan_id
JOIN call_records c ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.full_name, p.plan_name, p.data_limit_gb
HAVING SUM(c.data_used_gb) > p.data_limit_gb
ORDER BY total_data_gb DESC;

-- 1.3 Month-wise revenue
SELECT
    DATE_FORMAT(billing_month, '%Y-%m') AS billing_month,
    COUNT(*) AS invoice_count,
    SUM(amount) AS total_billed_revenue,
    SUM(CASE WHEN status = 'PAID' THEN amount ELSE 0 END) AS collected_revenue
FROM invoices
GROUP BY DATE_FORMAT(billing_month, '%Y-%m')
ORDER BY billing_month;

-- 1.4 Invoices overdue by more than 15 days
SELECT
    i.invoice_id,
    s.full_name,
    i.due_date,
    i.amount,
    DATEDIFF(CURDATE(), i.due_date) AS days_overdue
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
WHERE i.status = 'UNPAID'
  AND DATEDIFF(CURDATE(), i.due_date) > 15
ORDER BY days_overdue DESC;

-- 1.5 Subscribers with no usage
SELECT
    s.subscriber_id,
    s.full_name,
    s.phone_number,
    s.circle
FROM subscribers s
LEFT JOIN call_records c ON s.subscriber_id = c.subscriber_id
WHERE c.record_id IS NULL
ORDER BY s.subscriber_id;

-- 1.6 ARPU (Average Revenue Per User) by circle (for December 2026)
SELECT
    s.circle,
    COUNT(DISTINCT s.subscriber_id) AS subscriber_count,
    COALESCE(SUM(i.amount), 0) AS total_dec_revenue,
    ROUND(COALESCE(SUM(i.amount), 0) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
LEFT JOIN invoices i
    ON s.subscriber_id = i.subscriber_id
    AND i.billing_month = '2026-12-01'
GROUP BY s.circle
ORDER BY arpu DESC;

-- 1.7 Plan popularity (number of subscribers per plan)
SELECT
    p.plan_name,
    p.monthly_fee,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name, p.monthly_fee
ORDER BY subscriber_count DESC, p.monthly_fee;

-- 1.8 Top-10 data consumers
SELECT
    s.subscriber_id,
    s.full_name,
    s.circle,
    SUM(c.data_used_gb) AS total_data_gb
FROM subscribers s
JOIN call_records c ON s.subscriber_id = c.subscriber_id
GROUP BY s.subscriber_id, s.full_name, s.circle
ORDER BY total_data_gb DESC
LIMIT 10;

-- ============================================================
-- TASK 2: String and Date Functions (Invoice Format & Due Status)
-- ============================================================

SELECT
    CONCAT('INV-', DATE_FORMAT(i.billing_month, '%Y%m'), '-', LPAD(i.invoice_id, 4, '0')) AS formatted_invoice_no,
    UPPER(s.full_name) AS subscriber_name,
    i.due_date,
    i.status,
    CASE
        WHEN i.status = 'PAID' THEN 'Settled'
        WHEN DATEDIFF(CURDATE(), i.due_date) > 0 THEN CONCAT('Overdue by ', DATEDIFF(CURDATE(), i.due_date), ' days')
        WHEN DATEDIFF(CURDATE(), i.due_date) = 0 THEN 'Due today'
        ELSE CONCAT('Due in ', ABS(DATEDIFF(CURDATE(), i.due_date)), ' days')
    END AS due_date_status
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
ORDER BY i.invoice_id;

-- ============================================================
-- TASK 3: Effect of NULL on SUM and AVG & Fix with IFNULL / COALESCE
-- ============================================================

-- 3A. Without IFNULL / COALESCE: AVG divides only across the 10 active subscribers (ignores NULL rows)
SELECT
    COUNT(u.total_minutes) AS counted_rows,
    SUM(u.total_minutes) AS sum_with_nulls,
    ROUND(AVG(u.total_minutes), 2) AS avg_ignoring_nulls
FROM (
    SELECT
        s.subscriber_id,
        SUM(c.call_minutes) AS total_minutes
    FROM subscribers s
    LEFT JOIN call_records c ON s.subscriber_id = c.subscriber_id
    GROUP BY s.subscriber_id
) u;

-- 3B. Fixed with IFNULL / COALESCE: missing usage becomes 0, so AVG divides across all 12 subscribers
SELECT
    COUNT(COALESCE(u.total_minutes, 0)) AS counted_rows,
    SUM(IFNULL(u.total_minutes, 0)) AS sum_with_zero_fix,
    ROUND(AVG(COALESCE(u.total_minutes, 0)), 2) AS avg_including_all_subscribers
FROM (
    SELECT
        s.subscriber_id,
        SUM(c.call_minutes) AS total_minutes
    FROM subscribers s
    LEFT JOIN call_records c ON s.subscriber_id = c.subscriber_id
    GROUP BY s.subscriber_id
) u;

-- ============================================================
-- TASK 4: Join + GROUP BY + Aggregate (Revenue per Plan & Circle)
-- ============================================================

SELECT
    s.circle,
    p.plan_name,
    COUNT(i.invoice_id) AS invoice_count,
    SUM(i.amount) AS total_revenue
FROM invoices i
JOIN subscribers s ON i.subscriber_id = s.subscriber_id
JOIN plans p ON s.plan_id = p.plan_id
GROUP BY s.circle, p.plan_name
ORDER BY s.circle, total_revenue DESC;
