-- Day 8 - Set 3: Retail Inventory Reservation (Task 1 - Transaction & Rollback Proof)

USE inventory_reservation_db;

-- ============================================================
-- PART A: Successful Order Reservation (COMMIT)
-- ============================================================

-- Check stock before reservation
SELECT product_id, product_name, stock_qty FROM products WHERE product_id IN (1, 2);

START TRANSACTION;

-- Reserve 2 units of Laptop Stand (product_id = 1) and 1 unit of Mechanical Keyboard (product_id = 2)
UPDATE products
SET stock_qty = stock_qty - 2
WHERE product_id = 1 AND stock_qty >= 2;

UPDATE products
SET stock_qty = stock_qty - 1
WHERE product_id = 2 AND stock_qty >= 1;

INSERT INTO orders (order_id, customer_name, order_date, total_amount, status)
VALUES (1002, 'Divya Nair', '2026-12-18', 6500.00, 'CONFIRMED');

INSERT INTO order_items (order_id, product_id, quantity, line_total)
VALUES
    (1002, 1, 2, 3000.00),
    (1002, 2, 1, 3500.00);

COMMIT;

-- Verify committed stock and new order
SELECT product_id, product_name, stock_qty FROM products WHERE product_id IN (1, 2);
SELECT * FROM orders WHERE order_id = 1002;
SELECT * FROM order_items WHERE order_id = 1002;

-- ============================================================
-- PART B: Insufficient Stock / Payment Failure (ROLLBACK Proof)
-- ============================================================

-- Check initial state for 4K Webcam (product_id = 4, stock_qty = 3) and total orders
SELECT product_id, product_name, stock_qty FROM products WHERE product_id = 4;
SELECT COUNT(*) AS order_count_before FROM orders;

START TRANSACTION;

-- Reserve available stock for another item first
UPDATE products
SET stock_qty = stock_qty - 1
WHERE product_id = 1 AND stock_qty >= 1;

-- Insert provisional order
INSERT INTO orders (order_id, customer_name, order_date, total_amount, status)
VALUES (1003, 'Rohan Verma', '2026-12-18', 55000.00, 'PENDING');

-- Attempt to reserve 10 units of 4K Webcam (only 3 in stock -> 0 rows updated!)
UPDATE products
SET stock_qty = stock_qty - 10
WHERE product_id = 4 AND stock_qty >= 10;

-- Check affected rows (ROW_COUNT() = 0 signals insufficient stock -> abort transaction)
SELECT ROW_COUNT() AS webcam_rows_updated;

-- Roll back the entire transaction so partial updates and the provisional order are undone
ROLLBACK;

-- Confirm stock and order count remain completely unchanged after ROLLBACK
SELECT product_id, product_name, stock_qty FROM products WHERE product_id IN (1, 4);
SELECT COUNT(*) AS order_count_after FROM orders;
SELECT * FROM orders WHERE order_id = 1003;
