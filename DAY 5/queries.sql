-- Set 3: Hospital Patient Records (Task 3 & Task 4 Queries)

-- ============================================================
-- TASK 3: Database and Table Management (DDL)
-- ============================================================

-- 1. Create a user-defined database
CREATE DATABASE IF NOT EXISTS clinic_temp_db;
USE clinic_temp_db;

CREATE TABLE temp_visits (
    id INT PRIMARY KEY,
    notes VARCHAR(100)
);

-- 2. Rename the table
RENAME TABLE temp_visits TO archived_visits;
SHOW TABLES;

-- 3. Drop and recreate the database
DROP DATABASE clinic_temp_db;
CREATE DATABASE clinic_temp_db;
USE clinic_temp_db;
SHOW TABLES;

-- Clean up temporary demo database after verification
DROP DATABASE clinic_temp_db;

-- ============================================================
-- TASK 4: DML (Insert, Update, Delete) and Retrieval Queries
-- ============================================================

USE hospital_db;

-- Insert a new patient and visit
INSERT INTO Patient (patient_id, patient_name, address, phone)
VALUES (1009, 'Rajeshwari M', '64 Tambaram, Chennai', '9840011231');

INSERT INTO Visit (visit_id, patient_id, doctor_id, visit_date, diagnosis, prescription)
VALUES (5011, 1009, 106, '2026-12-16', 'General Fatigue', 'Multivitamin Tablet');

-- Update sample records
UPDATE Visit
SET status = 'CLOSED', prescription = 'Paracetamol 650mg + Rest'
WHERE visit_id = 5003;

UPDATE Billing
SET status = 'PAID'
WHERE visit_id = 5003;

-- Delete a sample record (the unbilled visit added above, then its patient)
DELETE FROM Visit WHERE visit_id = 5011;
DELETE FROM Patient WHERE patient_id = 1009;

-- Retrieve patients who visited in a given month (December 2026)
SELECT DISTINCT
    p.patient_id,
    p.patient_name,
    p.phone,
    v.visit_date,
    v.diagnosis,
    v.status
FROM Patient p
JOIN Visit v ON p.patient_id = v.patient_id
WHERE YEAR(v.visit_date) = 2026
  AND MONTH(v.visit_date) = 12
ORDER BY v.visit_date;

-- Retrieve doctors by department
SELECT
    d.dept_name,
    doc.doctor_id,
    doc.doctor_name,
    doc.specialization,
    doc.phone
FROM Doctor doc
JOIN Department d ON doc.dept_id = d.dept_id
WHERE d.dept_name = 'Cardiology'
ORDER BY doc.doctor_name;
