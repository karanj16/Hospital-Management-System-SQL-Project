CREATE DATABASE hospital;
use hospital;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    name VARCHAR(50),
    gender CHAR(1),
    age INT,
    phone VARCHAR(15),
    city VARCHAR(30)
);
INSERT INTO patients VALUES
(1, 'Rahul Sharma', 'M', 34, '9876543210', 'Mumbai'),
(2, 'Priya Verma', 'F', 28, '9123456789', 'Delhi'),
(3, 'Amit Patel', 'M', 45, '9988776655', 'Ahmedabad'),
(4, 'Neha Singh', 'F', 31, '9876123456', 'Pune'),
(5, 'Anil Kumar', 'M', 52, '9812345678', 'Bangalore');

select*
from patients;

CREATE TABLE departments (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(50)
);
INSERT INTO departments VALUES
(1, 'Cardiology'),
(2, 'Orthopedics'),
(3, 'Neurology'),
(4, 'General Medicine');

select*
from departments;

CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY,
    doctor_name VARCHAR(50),
    specialization VARCHAR(50),
    department_id INT,
    phone VARCHAR(15),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);


INSERT INTO doctors VALUES
(101, 'Dr. Mehta', 'Cardiologist', 1, '9001112233'),
(102, 'Dr. Rao', 'Orthopedic', 2, '9002223344'),
(103, 'Dr. Gupta', 'Neurologist', 3, '9003334455'),
(104, 'Dr. Khan', 'General Physician', 4, '9004445566');

select*
from doctors ;

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATE,
    status VARCHAR(20),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

INSERT INTO appointments VALUES
(201, 1, 101, '2024-02-01', 'Completed'),
(202, 2, 104, '2024-02-02', 'Completed'),
(203, 3, 102, '2024-02-03', 'Cancelled'),
(204, 4, 103, '2024-02-04', 'Completed'),
(205, 5, 101, '2024-02-05', 'Pending');

select*
from appointments;

CREATE TABLE admissions (
    admission_id INT PRIMARY KEY,
    patient_id INT,
    room_no INT,
    admission_date DATE,
    discharge_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

INSERT INTO admissions VALUES
(301, 1, 101, '2024-01-28', '2024-02-02'),
(302, 3, 203, '2024-02-01', '2024-02-06'),
(303, 5, 305, '2024-02-03', NULL);

select*
from admissions ;

CREATE TABLE treatments (
    treatment_id INT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    diagnosis VARCHAR(100),
    treatment_cost DECIMAL(10,2),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

INSERT INTO treatments VALUES
(401, 1, 101, 'Heart Checkup', 12000),
(402, 2, 104, 'Fever Treatment', 3000),
(403, 3, 102, 'Knee Surgery', 45000),
(404, 4, 103, 'Migraine Treatment', 8000);

select*
from treatments;

CREATE TABLE billing (
    bill_id INT PRIMARY KEY,
    patient_id INT,
    total_amount DECIMAL(10,2),
    payment_status VARCHAR(20),
    payment_date DATE,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);


INSERT INTO billing VALUES
(501, 1, 15000, 'Paid', '2024-02-02'),
(502, 2, 3000, 'Paid', '2024-02-02'),
(503, 3, 50000, 'Pending', NULL),
(504, 4, 8000, 'Paid', '2024-02-04');

select*
from billing ;

SELECT * FROM patients;
SELECT * FROM doctors;
SELECT * FROM appointments;
SELECT * FROM billing;

# List all patients
select * 
from patients;

# Patients older than 40
select name , age
from patients 
where age > 40;

# Display all patient records from the hospital database.

#Retrieve the names and ages of patients who are older than 40 years.
SELECT name, age
FROM patients
WHERE age > 40;

#Show appointment details along with patient names and doctor names.
SELECT p.name AS patient_name, d.doctor_name, a.appointment_date
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id;


#List all doctors with their respective department names.

select d.doctor_name, dep.department_name
from doctors d
join departments dep on d.department_id = dep.department_id;

#Find the total number of patients registered in the hospital.
select count(*) As total_patients
from patients;

#Calculate the average age of all patients.
select avg(age) as avg_age
from patients; 


#Display department-wise count of doctors.
select dep.department_name, count(d.doctor_id) as doctor_count
from departments dep
join doctors d on dep.department_id = d.department_id 
group by dep.department_name;

#Identify doctors who have handled more than one appointment.
select doctor_id, count(*) as appointment_no
from appointments
group by doctor_id
having count(*)>1;

#List the names of patients who consulted a Cardiologist.
select name
from patients 
where patient_id in (
select a.patient_id
from appointments a
join doctors d 
on d.doctor_id = a.doctor_id 
where d.specialization = 'Cardiologist'
);

#Find the doctor(s) who have the maximum number of appointments.
select doctor_id
from appointments
group by doctor_id 
having count(*) = (
select max(cnt)
from (
select count(*) as cnt
from appointments
group by doctor_id
)t
);

#Calculate the total number of days each discharged patient stayed in the hospital.
select patient_id,
DATEDIFF(admission_date,discharge_date)
from admissions
where discharge_date is not null;

#Display the list of patients who are currently admitted in the hospital.
select patient_id,room_no
from admissions
where discharge_date is null;

#Retrieve the top three most expensive treatments provided by the hospital.
select *
from treatments
order by treatment_cost desc
limit 3;

#Display patient billing details with payment status shown as Paid or Pending using a conditional statement.
select patient_id,
case 
when payment_status = 'paid' then 'payment_completed'
else 'payment_pending'
end as payment_status 
from billing;


#List all unique cities from which patients belong.

SELECT DISTINCT city
FROM patients;


#Identify doctors who have not received any appointments yet.
select d.doctor_name
from doctors d
left join appointments a 
on d.doctor_id = a.doctor_id
where a.appointment_id is null;


#Update the payment status of a pending bill after payment is completed.
update billing
set payment_status = 'paid',
payment_date = current_date
where bill_id = 503;

#Delete all appointments that were cancelled.
delete from appointments 
where status = 'cancelled';


#Create a view to display patient names along with their billing amounts and payment status.
CREATE VIEW patient_billing_view AS
SELECT p.name, b.total_amount, b.payment_status
FROM patients p
JOIN billing b ON p.patient_id = b.patient_id;

#Rank doctors based on the number of appointments handled using a window function.
SELECT doctor_id,
COUNT(*) AS total_appointments,
RANK() OVER (ORDER BY COUNT(*) DESC) AS rank_position
FROM appointments
GROUP BY doctor_id;
