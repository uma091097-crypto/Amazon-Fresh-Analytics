create database healthcare;
use healthcare;
select * from patients;
select * from doctors;
select * from medications;
select * from appointments;
select * from diagnoses;
-- Inner and Equi Joins
select p.name,d.name,d.specialization,a.appointment_date
from appointments as a
inner join patients as p ON a.patient_id = p.patient_id
inner join doctors as d ON a.doctor_id = d.doctor_id
where a.status = 'completed';
-- Left Join with Null Handling
SELECT p.name,p.contact_number,p.address
FROM patients as p
LEFT JOIN appointments as a ON p.patient_id = a.patient_id
WHERE a.patient_id IS NULL;
-- Right Join and Aggregate Functions
SELECT d.name,d.specialization,
COUNT(di.diagnosis_id) AS total_diagnoses
FROM diagnoses as di
RIGHT JOIN doctors as d ON di.doctor_id = d.doctor_id
GROUP BY
d.name,
d.specialization;
-- Full Join for Overlapping Data
SELECT a.appointment_id,NULL as diagnosis_id,p.name,d.name,a.appointment_date,
NULL AS diagnosis_date,'Appointment without Diagnosis' as mismatch_type
FROM appointments as a
LEFT JOIN diagnoses as di ON a.appointment_id = di.diagnosis_id
INNER JOIN patients as p ON a.patient_id = p.patient_id
INNER JOIN doctors as d ON a.doctor_id = d.doctor_id
WHERE di.diagnosis_id IS NULL
UNION ALL
SELECT NULL as appointment_id,di.diagnosis_id,p.name,d.name,
NULL as appointment_date,di.diagnosis_date,'Diagnosis without Appointment' as mismatch_type
FROM diagnoses as di
LEFT JOIN appointments as a ON di.diagnosis_id = a.appointment_id
INNER JOIN patients as p ON di.patient_id = p.patient_id
INNER JOIN doctors as d ON di.doctor_id = d.doctor_id
WHERE a.appointment_id IS NULL;
-- Window Functions (Ranking and Aggregation)
SELECT d.name,p.name,
COUNT(a.appointment_id) AS total_appointments,
DENSE_RANK() OVER (
PARTITION BY d.doctor_id
ORDER BY COUNT(a.appointment_id) DESC) AS patient_rank
FROM appointments as a
INNER JOIN doctors as d ON a.doctor_id = d.doctor_id
INNER JOIN patients as p ON a.patient_id = p.patient_id
GROUP BY
d.doctor_id,
d.name,
p.patient_id,
p.name;
-- Conditional Expressions
SELECT
CASE
WHEN age BETWEEN 18 AND 30 THEN '18-30'
WHEN age BETWEEN 31 AND 50 THEN '31-50'
ELSE '51+'
END AS age_group,
COUNT(*) AS total_patients
FROM patients
GROUP BY
CASE
WHEN age BETWEEN 18 AND 30 THEN '18-30'
WHEN age BETWEEN 31 AND 50 THEN '31-50'
ELSE '51+'
END;
-- Numeric and String Functions
SELECT UPPER(name) AS patient_name_uppercase
FROM patients
WHERE contact_number LIKE '%1234';
-- Subqueries for Filtering
SELECT p.name
FROM patients as p
WHERE p.patient_id IN (
SELECT d.patient_id
FROM diagnoses as d
GROUP BY d.patient_id
HAVING
COUNT(DISTINCT d.diagnosis) = 1
AND MAX(d.diagnosis) = 'Insulin'
);
-- Date and Time Functions
SELECT diagnosis_id,
AVG(DATEDIFF(diagnosis_date, diagnosis_date)) AS avg_medication_duration_days
FROM diagnoses
GROUP BY diagnosis_id;
-- Complex Joins and Aggregation
SELECT d.name,d.specialization,
COUNT(DISTINCT a.patient_id) AS unique_patient_count
FROM doctors as d
INNER JOIN appointments as a ON d.doctor_id = a.doctor_id
GROUP BY
d.doctor_id,
d.name,
d.specialization
ORDER BY
unique_patient_count DESC;