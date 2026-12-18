-- Day 7 - Set 3: Retail Returns and Refunds (Schema & Sample Seed Data)

CREATE DATABASE IF NOT EXISTS retail_returns_db;
USE retail_returns_db;

DROP TABLE IF EXISTS refunds;
DROP TABLE IF EXISTS returns;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS stores;

CREATE TABLE stores (
    store_id INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL
);

CREATE TABLE employees (
    emp_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL,
    manager_id INT NULL,
    store_id INT NOT NULL,
    CONSTRAINT fk_emp_manager FOREIGN KEY (manager_id) REFERENCES employees(emp_id),
    CONSTRAINT fk_emp_store FOREIGN KEY (store_id) REFERENCES stores(store_id)
);

CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    store_id INT NOT NULL,
    product_id INT NOT NULL,
    order_qty INT NOT NULL CHECK (order_qty > 0),
    order_date DATE NOT NULL,
    CONSTRAINT fk_ord_cust FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    CONSTRAINT fk_ord_store FOREIGN KEY (store_id) REFERENCES stores(store_id),
    CONSTRAINT fk_ord_prod FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE returns (
    return_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    return_date DATE NOT NULL,
    return_qty INT NOT NULL CHECK (return_qty > 0),
    reason VARCHAR(150) NOT NULL,
    approved_by_emp_id INT NULL,
    CONSTRAINT fk_ret_ord FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_ret_emp FOREIGN KEY (approved_by_emp_id) REFERENCES employees(emp_id)
);

CREATE TABLE refunds (
    refund_id INT AUTO_INCREMENT PRIMARY KEY,
    return_id INT NOT NULL UNIQUE,
    refund_amount DECIMAL(10,2) NOT NULL CHECK (refund_amount >= 0),
    refund_date DATE NOT NULL,
    refund_status VARCHAR(20) NOT NULL DEFAULT 'PROCESSED',
    CONSTRAINT fk_ref_ret FOREIGN KEY (return_id) REFERENCES returns(return_id)
);

-- Seed data
INSERT INTO stores (store_id, store_name, region) VALUES
(1, 'Chennai Central', 'South'),
(2, 'Bangalore Hub', 'South'),
(3, 'Delhi Mall', 'North'),
(4, 'Jaipur Plaza', 'North'),
(5, 'Pune Express', 'West');

INSERT INTO employees (emp_id, emp_name, role, manager_id, store_id) VALUES
(10, 'Suresh Kumar', 'Regional Manager', NULL, 1),
(11, 'Anitha Raj', 'Store Lead', 10, 1),
(12, 'Rohan Mehta', 'Store Lead', 10, 2),
(13, 'Kiran Verma', 'Returns Desk', 11, 1),
(14, 'Deepa Nair', 'Returns Desk', 12, 2),
(15, 'Amit Singh', 'Store Lead', 10, 3),
(16, 'Neha Gupta', 'Returns Desk', 15, 3);

INSERT INTO customers (customer_id, customer_name, city, email) VALUES
(101, 'Aarav Sharma', 'Chennai', 'aarav@example.com'),
(102, 'Priya Menon', 'Bangalore', 'priya@example.com'),
(103, 'Karthik Das', 'Delhi', 'karthik@example.com'),
(104, 'Sneha Patel', 'Jaipur', 'sneha@example.com'),
(105, 'Vikram Rao', 'Chennai', 'vikram@example.com'),
(106, 'Meera Iyer', 'Pune', 'meera@example.com');

INSERT INTO products (product_id, product_name, category, unit_price) VALUES
(1, 'Wireless Mouse', 'Electronics', 800.00),
(2, 'Bluetooth Headphones', 'Electronics', 2500.00),
(3, 'Running Shoes', 'Footwear', 3000.00),
(4, 'Cotton Jacket', 'Apparel', 1800.00),
(5, 'Stainless Flask', 'Home', 600.00);

INSERT INTO orders (order_id, customer_id, store_id, product_id, order_qty, order_date) VALUES
(1001, 101, 1, 1, 10, '2026-11-01'),
(1002, 102, 2, 2, 8, '2026-11-03'),
(1003, 103, 3, 3, 6, '2026-11-05'),
(1004, 104, 4, 4, 10, '2026-11-07'),
(1005, 105, 1, 2, 5, '2026-11-10'),
(1006, 101, 1, 3, 4, '2026-11-12'),
(1007, 102, 2, 4, 5, '2026-11-15'),
(1008, 103, 3, 5, 20, '2026-11-18'),
(1009, 106, 5, 5, 10, '2026-11-20');

-- Return 5006 intentionally has approved_by_emp_id = NULL (for NOT IN vs NOT EXISTS demo)
-- Returns 5005 and 5006 intentionally have no refund yet (for returns-without-refund query)
INSERT INTO returns (return_id, order_id, return_date, return_qty, reason, approved_by_emp_id) VALUES
(5001, 1001, '2026-11-05', 2, 'Defective scroll wheel', 13),
(5002, 1002, '2026-11-08', 2, 'Audio distortion', 14),
(5003, 1003, '2026-11-10', 1, 'Size mismatch', 16),
(5004, 1005, '2026-11-14', 1, 'Damaged packaging', 11),
(5005, 1006, '2026-11-16', 1, 'Color mismatch', 13),
(5006, 1004, '2026-11-18', 1, 'Stitching issue', NULL);

INSERT INTO refunds (refund_id, return_id, refund_amount, refund_date, refund_status) VALUES
(9001, 5001, 1600.00, '2026-11-06', 'PROCESSED'),
(9002, 5002, 5000.00, '2026-11-09', 'PROCESSED'),
(9003, 5003, 3000.00, '2026-11-11', 'PROCESSED'),
(9004, 5004, 2500.00, '2026-11-15', 'PROCESSED');
