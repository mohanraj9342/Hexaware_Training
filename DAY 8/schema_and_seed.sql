-- Day 8 - Set 3: Retail Inventory Reservation (Schema & Sample Seed Data)

CREATE DATABASE IF NOT EXISTS inventory_reservation_db;
USE inventory_reservation_db;

DROP TABLE IF EXISTS monthly_sales;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;

CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category_id INT NOT NULL,
    stock_qty INT NOT NULL CHECK (stock_qty >= 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    CONSTRAINT fk_prod_cat FOREIGN KEY (category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB;

CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(12,2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    CONSTRAINT chk_ord_status CHECK (status IN ('PENDING', 'CONFIRMED', 'CANCELLED'))
) ENGINE=InnoDB;

CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    line_total DECIMAL(12,2) NOT NULL CHECK (line_total >= 0),
    CONSTRAINT fk_item_ord FOREIGN KEY (order_id) REFERENCES orders(order_id),
    CONSTRAINT fk_item_prod FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

CREATE TABLE monthly_sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    sale_month DATE NOT NULL,
    units_sold INT NOT NULL CHECK (units_sold >= 0),
    revenue DECIMAL(12,2) NOT NULL CHECK (revenue >= 0),
    CONSTRAINT fk_ms_prod FOREIGN KEY (product_id) REFERENCES products(product_id)
) ENGINE=InnoDB;

-- Seed data
INSERT INTO categories (category_id, category_name) VALUES
(1, 'Electronics'),
(2, 'Apparel'),
(3, 'Home Appliances');

INSERT INTO products (product_id, product_name, category_id, stock_qty, unit_price) VALUES
(1, 'Laptop Stand', 1, 25, 1500.00),
(2, 'Mechanical Keyboard', 1, 18, 3500.00),
(3, 'USB-C Hub', 1, 6, 1200.00),
(4, '4K Webcam', 1, 3, 5500.00),
(5, 'Denim Jacket', 2, 30, 2200.00),
(6, 'Cotton Polo Shirt', 2, 12, 900.00),
(7, 'Running Shorts', 2, 8, 750.00),
(8, 'Air Fryer', 3, 14, 6500.00),
(9, 'Electric Kettle', 3, 5, 1400.00),
(10, 'Coffee Maker', 3, 22, 3200.00);

INSERT INTO orders (order_id, customer_name, order_date, total_amount, status) VALUES
(1001, 'Aarav Sharma', '2026-12-10', 5000.00, 'CONFIRMED');

INSERT INTO order_items (item_id, order_id, product_id, quantity, line_total) VALUES
(1, 1001, 1, 1, 1500.00),
(2, 1001, 2, 1, 3500.00);

INSERT INTO monthly_sales (product_id, sale_month, units_sold, revenue) VALUES
(1, '2026-09-01', 40, 60000.00),
(1, '2026-10-01', 55, 82500.00),
(1, '2026-11-01', 50, 75000.00),
(1, '2026-12-01', 70, 105000.00),

(2, '2026-09-01', 25, 87500.00),
(2, '2026-10-01', 30, 105000.00),
(2, '2026-11-01', 38, 133000.00),
(2, '2026-12-01', 45, 157500.00),

(3, '2026-09-01', 60, 72000.00),
(3, '2026-10-01', 52, 62400.00),
(3, '2026-11-01', 75, 90000.00),
(3, '2026-12-01', 80, 96000.00),

(4, '2026-09-01', 10, 55000.00),
(4, '2026-10-01', 12, 66000.00),
(4, '2026-11-01', 9, 49500.00),
(4, '2026-12-01', 14, 77000.00),

(5, '2026-09-01', 35, 77000.00),
(5, '2026-10-01', 42, 92400.00),
(5, '2026-11-01', 50, 110000.00),
(5, '2026-12-01', 65, 143000.00),

(6, '2026-09-01', 70, 63000.00),
(6, '2026-10-01', 65, 58500.00),
(6, '2026-11-01', 80, 72000.00),
(6, '2026-12-01', 95, 85500.00),

(7, '2026-09-01', 50, 37500.00),
(7, '2026-10-01', 60, 45000.00),
(7, '2026-11-01', 55, 41250.00),
(7, '2026-12-01', 70, 52500.00),

(8, '2026-09-01', 18, 117000.00),
(8, '2026-10-01', 22, 143000.00),
(8, '2026-11-01', 20, 130000.00),
(8, '2026-12-01', 28, 182000.00),

(9, '2026-09-01', 45, 63000.00),
(9, '2026-10-01', 50, 70000.00),
(9, '2026-11-01', 48, 67200.00),
(9, '2026-12-01', 62, 86800.00),

(10, '2026-09-01', 24, 76800.00),
(10, '2026-10-01', 28, 89600.00),
(10, '2026-11-01', 30, 96000.00),
(10, '2026-12-01', 35, 112000.00);
