-- Set 3: Hospital Patient Records (Task 4 - Sample Seed Data)

USE hospital_db;

INSERT INTO Department (dept_id, dept_name, location) VALUES
(1, 'Cardiology', 'Block A - Floor 2'),
(2, 'Orthopedics', 'Block B - Floor 1'),
(3, 'Neurology', 'Block A - Floor 3'),
(4, 'Pediatrics', 'Block C - Floor 1'),
(5, 'General Medicine', 'Block A - Ground Floor');

INSERT INTO Doctor (doctor_id, doctor_name, specialization, phone, dept_id) VALUES
(101, 'Dr. Arun Kumar', 'Interventional Cardiology', '9876543210', 1),
(102, 'Dr. Meera Nair', 'Clinical Cardiology', '9876543211', 1),
(103, 'Dr. Karthik Raja', 'Joint Replacement', '9876543212', 2),
(104, 'Dr. Sneha Iyer', 'Neurologist', '9876543213', 3),
(105, 'Dr. Vikram Rao', 'Child Specialist', '9876543214', 4),
(106, 'Dr. Priya Sharma', 'General Physician', '9876543215', 5);

INSERT INTO Patient (patient_id, patient_name, address, phone) VALUES
(1001, 'Ramesh Babu', '12 Anna Nagar, Chennai', '9840011223'),
(1002, 'Lakshmi Devi', '45 T Nagar, Chennai', '9840011224'),
(1003, 'Suresh Menon', '88 Adyar, Chennai', '9840011225'),
(1004, 'Ananya Krishnan', '23 Velachery, Chennai', '9840011226'),
(1005, 'Deepak Verma', '19 Tambaram, Chennai', '9840011227'),
(1006, 'Kavitha Sundar', '77 Mylapore, Chennai', '9840011228'),
(1007, 'Harish Patel', '34 Guindy, Chennai', '9840011229'),
(1008, 'Nithya Sri', '51 Porur, Chennai', '9840011230');

INSERT INTO Visit (visit_id, patient_id, doctor_id, visit_date, diagnosis, prescription, status) VALUES
(5001, 1001, 101, '2026-11-12', 'Mild Hypertension', 'Amlodipine 5mg', 'CLOSED'),
(5002, 1002, 103, '2026-11-20', 'Knee Sprain', 'Ibuprofen 400mg', 'CLOSED'),
(5003, 1003, 106, '2026-12-02', 'Seasonal Fever', 'Paracetamol 650mg', 'OPEN'),
(5004, 1004, 102, '2026-12-05', 'Chest Discomfort', 'ECG + Aspirin 75mg', 'OPEN'),
(5005, 1005, 104, '2026-12-07', 'Migraine', 'Sumatriptan 50mg', 'OPEN'),
(5006, 1006, 105, '2026-12-10', 'Throat Infection', 'Azithromycin 500mg', 'CLOSED'),
(5007, 1007, 101, '2026-12-11', 'Routine Cardiac Check', 'Atorvastatin 10mg', 'OPEN'),
(5008, 1008, 106, '2026-12-14', 'Vitamin D Deficiency', 'Cholecalciferol 60K', 'OPEN'),
(5009, 1001, 106, '2026-12-15', 'Follow-up Checkup', 'Continue current dose', 'OPEN'),
(5010, 1003, 103, '2026-12-16', 'Shoulder Pain', 'Physiotherapy + Gel', 'OPEN');

INSERT INTO Billing (bill_id, visit_id, bill_amount, bill_date, status) VALUES
(9001, 5001, 1200.00, '2026-11-12', 'PAID'),
(9002, 5002, 950.00, '2026-11-20', 'PAID'),
(9003, 5003, 450.00, '2026-12-02', 'OPEN'),
(9004, 5004, 1850.00, '2026-12-05', 'OPEN'),
(9005, 5005, 1100.00, '2026-12-07', 'OPEN'),
(9006, 5006, 700.00, '2026-12-10', 'PAID'),
(9007, 5007, 1500.00, '2026-12-11', 'OPEN'),
(9008, 5008, 600.00, '2026-12-14', 'OPEN'),
(9009, 5009, 400.00, '2026-12-15', 'OPEN'),
(9010, 5010, 850.00, '2026-12-16', 'OPEN');
