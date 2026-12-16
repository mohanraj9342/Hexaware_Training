-- Set 3: Hospital Patient Records (Task 2 - Schema & Constraints)

CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

DROP TABLE IF EXISTS Billing;
DROP TABLE IF EXISTS Visit;
DROP TABLE IF EXISTS Doctor;
DROP TABLE IF EXISTS Patient;
DROP TABLE IF EXISTS Department;

CREATE TABLE Department (
    dept_id INT AUTO_INCREMENT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    CONSTRAINT uq_dept_name UNIQUE (dept_name)
);

CREATE TABLE Doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100) NOT NULL,
    phone VARCHAR(20),
    dept_id INT NOT NULL,
    CONSTRAINT fk_doctor_dept FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE Patient (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    phone VARCHAR(20)
);

CREATE TABLE Visit (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    prescription VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    CONSTRAINT fk_visit_patient FOREIGN KEY (patient_id) REFERENCES Patient(patient_id),
    CONSTRAINT fk_visit_doctor FOREIGN KEY (doctor_id) REFERENCES Doctor(doctor_id),
    CONSTRAINT chk_visit_date CHECK (visit_date >= '2000-01-01' AND visit_date <= '2099-12-31'),
    CONSTRAINT chk_visit_status CHECK (status IN ('OPEN', 'CLOSED', 'CANCELLED'))
);

CREATE TABLE Billing (
    bill_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL,
    bill_amount DECIMAL(10,2) NOT NULL,
    bill_date DATE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    CONSTRAINT uq_billing_visit UNIQUE (visit_id),
    CONSTRAINT fk_billing_visit FOREIGN KEY (visit_id) REFERENCES Visit(visit_id),
    CONSTRAINT chk_bill_amount CHECK (bill_amount >= 0),
    CONSTRAINT chk_bill_status CHECK (status IN ('OPEN', 'PAID', 'CANCELLED'))
);
