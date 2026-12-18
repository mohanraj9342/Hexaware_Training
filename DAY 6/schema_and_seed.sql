-- Set 3: Telecom Usage and Billing (Schema & Sample Seed Data)

CREATE DATABASE IF NOT EXISTS telecom_db;
USE telecom_db;

DROP TABLE IF EXISTS invoices;
DROP TABLE IF EXISTS call_records;
DROP TABLE IF EXISTS subscribers;
DROP TABLE IF EXISTS plans;

CREATE TABLE plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL,
    monthly_fee DECIMAL(10,2) NOT NULL,
    data_limit_gb DECIMAL(6,2) NOT NULL,
    CONSTRAINT uq_plan_name UNIQUE (plan_name),
    CONSTRAINT chk_plan_fee CHECK (monthly_fee >= 0),
    CONSTRAINT chk_plan_data CHECK (data_limit_gb >= 0)
);

CREATE TABLE subscribers (
    subscriber_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    circle VARCHAR(50) NOT NULL,
    plan_id INT NOT NULL,
    joined_date DATE NOT NULL,
    CONSTRAINT uq_subscriber_phone UNIQUE (phone_number),
    CONSTRAINT fk_sub_plan FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE call_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    call_date DATE NOT NULL,
    call_minutes INT NOT NULL,
    data_used_gb DECIMAL(6,2) NOT NULL,
    CONSTRAINT fk_call_sub FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
    CONSTRAINT chk_call_mins CHECK (call_minutes >= 0),
    CONSTRAINT chk_data_used CHECK (data_used_gb >= 0)
);

CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    billing_month DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'UNPAID',
    CONSTRAINT fk_inv_sub FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
    CONSTRAINT chk_inv_amount CHECK (amount >= 0),
    CONSTRAINT chk_inv_status CHECK (status IN ('PAID', 'UNPAID'))
);

-- Seed data
INSERT INTO plans (plan_id, plan_name, monthly_fee, data_limit_gb) VALUES
(1, 'Basic 199', 199.00, 10.00),
(2, 'Smart 399', 399.00, 30.00),
(3, 'Pro 599', 599.00, 75.00),
(4, 'Ultra 999', 999.00, 150.00);

INSERT INTO subscribers (subscriber_id, full_name, phone_number, circle, plan_id, joined_date) VALUES
(101, 'Arjun Reddy', '9840100001', 'Chennai', 1, '2026-08-10'),
(102, 'Divya Bharathi', '9840100002', 'Chennai', 2, '2026-09-05'),
(103, 'Karthik Subramanian', '9840100003', 'Chennai', 3, '2026-07-15'),
(104, 'Sneha Nair', '9840100004', 'Bangalore', 2, '2026-09-12'),
(105, 'Rohit Verma', '9840100005', 'Bangalore', 4, '2026-06-20'),
(106, 'Meenakshi Iyer', '9840100006', 'Bangalore', 3, '2026-10-01'),
(107, 'Vikram Malhotra', '9840100007', 'Mumbai', 4, '2026-05-18'),
(108, 'Pooja Deshmukh', '9840100008', 'Mumbai', 2, '2026-09-22'),
(109, 'Siddharth Joshi', '9840100009', 'Mumbai', 1, '2026-10-14'),
(110, 'Ananya Chatterjee', '9840100010', 'Delhi', 3, '2026-08-29'),
(111, 'Nikhil Kapoor', '9840100011', 'Delhi', 1, '2026-11-01'),
(112, 'Ritu Sharma', '9840100012', 'Delhi', 2, '2026-11-10');

-- Subscribers 111 and 112 intentionally have NO usage rows (for NULL & no-usage demos)
INSERT INTO call_records (record_id, subscriber_id, call_date, call_minutes, data_used_gb) VALUES
(1, 101, '2026-12-01', 120, 6.50),
(2, 101, '2026-12-08', 95, 5.20),
(3, 102, '2026-12-02', 210, 14.00),
(4, 102, '2026-12-10', 180, 11.50),
(5, 103, '2026-12-03', 340, 42.00),
(6, 103, '2026-12-12', 260, 38.50),
(7, 104, '2026-12-04', 190, 18.00),
(8, 104, '2026-12-11', 140, 15.00),
(9, 105, '2026-12-05', 450, 92.00),
(10, 105, '2026-12-14', 320, 45.00),
(11, 106, '2026-12-06', 230, 31.00),
(12, 107, '2026-12-07', 510, 110.00),
(13, 107, '2026-12-15', 390, 52.00),
(14, 108, '2026-12-09', 160, 19.50),
(15, 109, '2026-12-10', 85, 7.25),
(16, 110, '2026-12-13', 275, 48.00);

INSERT INTO invoices (invoice_id, subscriber_id, billing_month, due_date, amount, status) VALUES
(1, 101, '2026-10-01', '2026-10-20', 199.00, 'PAID'),
(2, 102, '2026-10-01', '2026-10-20', 399.00, 'PAID'),
(3, 105, '2026-10-01', '2026-10-20', 999.00, 'PAID'),
(4, 107, '2026-10-01', '2026-10-20', 999.00, 'PAID'),
(5, 101, '2026-11-01', '2026-11-25', 249.00, 'UNPAID'),
(6, 102, '2026-11-01', '2026-11-25', 399.00, 'PAID'),
(7, 103, '2026-11-01', '2026-11-25', 599.00, 'PAID'),
(8, 104, '2026-11-01', '2026-11-30', 449.00, 'UNPAID'),
(9, 105, '2026-11-01', '2026-11-25', 999.00, 'PAID'),
(10, 107, '2026-11-01', '2026-11-25', 1149.00, 'PAID'),
(11, 110, '2026-11-01', '2026-11-30', 599.00, 'PAID'),
(12, 101, '2026-12-01', '2026-12-25', 249.00, 'UNPAID'),
(13, 102, '2026-12-01', '2026-12-25', 399.00, 'PAID'),
(14, 103, '2026-12-01', '2026-12-10', 699.00, 'UNPAID'),
(15, 104, '2026-12-01', '2026-12-25', 449.00, 'PAID'),
(16, 105, '2026-12-01', '2026-12-25', 999.00, 'PAID'),
(17, 106, '2026-12-01', '2026-12-25', 599.00, 'PAID'),
(18, 107, '2026-12-01', '2026-12-10', 1149.00, 'UNPAID'),
(19, 108, '2026-12-01', '2026-12-25', 399.00, 'PAID'),
(20, 109, '2026-12-01', '2026-12-25', 199.00, 'PAID'),
(21, 110, '2026-12-01', '2026-12-25', 599.00, 'PAID'),
(22, 111, '2026-12-01', '2026-12-25', 199.00, 'UNPAID'),
(23, 112, '2026-12-01', '2026-12-25', 399.00, 'PAID');
