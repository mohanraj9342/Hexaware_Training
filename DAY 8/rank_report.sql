-- Day 8 - Set 3: Retail Inventory Reservation (Tasks 2, 3, and 4)

USE inventory_reservation_db;

-- ============================================================
-- TASK 2: Correlated Subquery (Stock Below Category Average)
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.stock_qty,
    ROUND((
        SELECT AVG(p2.stock_qty)
        FROM products p2
        WHERE p2.category_id = p.category_id
    ), 2) AS category_avg_stock
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.stock_qty < (
    SELECT AVG(p2.stock_qty)
    FROM products p2
    WHERE p2.category_id = p.category_id
)
ORDER BY c.category_name, p.stock_qty;

-- ============================================================
-- TASK 3: CTE + ROW_NUMBER() Top-3 Products by Sales per Category
-- ============================================================

WITH product_totals AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        SUM(ms.units_sold) AS total_units,
        SUM(ms.revenue) AS total_revenue
    FROM monthly_sales ms
    JOIN products p ON ms.product_id = p.product_id
    JOIN categories c ON p.category_id = c.category_id
    GROUP BY c.category_name, p.product_id, p.product_name
),
ranked_products AS (
    SELECT
        category_name,
        product_id,
        product_name,
        total_units,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_revenue DESC
        ) AS category_rank
    FROM product_totals
)
SELECT
    category_name,
    category_rank,
    product_name,
    total_units,
    total_revenue
FROM ranked_products
WHERE category_rank <= 3
ORDER BY category_name, category_rank;

-- ============================================================
-- TASK 4: Month-on-Month Change in Sales Using LAG and LEAD
-- ============================================================

SELECT
    p.product_id,
    p.product_name,
    DATE_FORMAT(ms.sale_month, '%Y-%m') AS sale_month,
    ms.revenue AS current_revenue,
    LAG(ms.revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS prev_month_revenue,
    ms.revenue - LAG(ms.revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS mom_change,
    LEAD(ms.revenue) OVER (
        PARTITION BY ms.product_id
        ORDER BY ms.sale_month
    ) AS next_month_revenue
FROM monthly_sales ms
JOIN products p ON ms.product_id = p.product_id
ORDER BY p.product_id, ms.sale_month;
