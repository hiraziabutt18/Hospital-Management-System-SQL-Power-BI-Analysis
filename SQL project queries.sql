-- =========================================
-- HOSPITAL MANAGEMENT SYSTEM ANALYSIS
-- Author: Hira
-- =========================================

select * from hospitals;
select * from doctors;
select * from patients;
select * from appointments;
select * from departments;
select * from medications;
select* from prescriptions;
select * from rooms;



-- ================================
-- QUERIES PART 1
-- ================================

-- Find all patients born after the year 2000

select *
from patients
where date_of_birth > "2000-01-01";


-- Find all prescriptions for patient_id 5

select * from patients
where patient_id = 5;


-- Show the number of appointments per month

select month(appointment_date) as months,
	count(*) as total_appointments
from appointments
group by month(appointment_date)
order by  month(appointment_date);


-- List all medications that include the keywords pain or infection in the description

select * from medications
where used_for like "%pain%" or used_for like "%infection%";


-- Show all doctors with their hospital name

select doctors.doctor_id, doctors.dr_name, hospitals.hospital_id, hospital_name
from doctors
join hospitals on doctors.hospital_id = hospitals.hospital_id
order by doctors.doctor_id;


-- Find the names, phones and appointment_dates of all patients with appointments in August 2025 

select p.patient_id, p.patient_name, p.phone, a.appointment_date
from patients p
join appointments a on p.patient_id = a.patient_id
where month(appointment_date) = 8 and year(appointment_date) = 2025;


-- Show all room numbers and their capacities from the Neurology departments

select r.room_no, r.capacity, d.department_name
from rooms r
join departments d on r.department_id = d.department_id
where department_name = "neurology";


-- Count how many doctors work in each hospital

select count(d.doctor_id) as total_doctors, h.hospital_name
from doctors d
join hospitals h on d.hospital_id= h.hospital_id
group by h.hospital_name;


-- Find patients who have more than 3 appointments

select patient_id, count(*) as total_appointments
from appointments
group by patient_id
having count(*) > 3;


-- List appointments with patient and doctor names

select a.appointment_id, d.dr_name, p.patient_name
from appointments a
join doctors d on a.doctor_id= d.doctor_id
join patients p on p.patient_id = a.patient_id;


-- ================================
-- QUERIES PART 2
-- ================================

-- For all the emergency appointments, show patient name, date of birth as well as age-group:
-- 18 or below - Pediatric
-- 19 to 64 - Adult
-- 65 or above - Geriatric


with age as (
select patient_id, patient_name, date_of_birth, timestampdiff(year, date_of_birth, curdate()) as age
from patients 
)
select age.patient_name, age.date_of_birth ,
case when age <= 18 then "Pediatric"
	when age between 19 and 64 then "Adult"
    else "Geriatric"
end as age_group
from age
join appointments on appointments.patient_id = age.patient_id
where appointments.reason = "emergency";


-- Show all departments of Green Valley Medical Center

select d. department_name, h.hospital_name
from departments d
join hospitals h on d.hospital_id = h.hospital_id
where h.hospital_name = "Green Valley Medical Center";


-- Find patients who have never had a prescription

select p.patient_id , p.patient_name, pres.prescription_id
from patients p
left join prescriptions pres on p.patient_id = pres.patient_id
where pres.prescription_id is null;


-- List name, address and phone for patients who have appointments in more than one hospital

select p.patient_name, p.address, p.phone
from patients p
join appointments a on a.patient_id= p.patient_id
join doctors d on a.doctor_id= d.doctor_id
group by p.patient_id
having count(distinct d.hospital_id) > 1;


-- Show the latest appointment for each patient

select patient_id, max(appointment_date) as latest_appointment
from appointments a
group by patient_id;

select * from (
	select *, row_number() over (partition by patient_id order by appointment_date desc) as latest_appointment
    from appointments) t
  where latest_appointment=1;  


-- Show the 3rd most frequently prescribed medication/medications

with t as (
select *,
	dense_rank () over(partition by medication_id order by prescription_id desc ) as prescription_rank
from prescriptions)

select prescription_id, medication_id, prescription_rank 
from t
where prescription_rank = 3;


-- Show all hospitals with the lowest doctor count

select *
from (
	select h.hospital_name, count(d.doctor_id) as dr_count, 
	rank() over (order by count(d.doctor_id)) as rank_
from hospitals h
join doctors d on h.hospital_id = d.hospital_id
group by h.hospital_id, h.hospital_name
) t
where rank_ = 1;


-- Find the department with the second largest room capacity in each hospital

select *
from (
    select 
        d.hospital_id,
        d.department_name,
        r.department_id,
        sum(r.capacity) as total_capacity,
        dense_rank() over (partition by d.hospital_id order by sum(r.capacity) desc) as rank_no
    from rooms r
    join departments d on r.department_id = d.department_id
    group by d.hospital_id, r.department_id
) t
where rank_no = 2;





-- ================================
-- KEY INSIGHTS
-- ================================


-- APPOINTMENT TRENDS

select appointment_date, count(*)
from appointments
group by appointment_date;


-- DOCTORS PER HOSPITAL

select h.hospital_name, d.speciality, count(d.doctor_id) as specialists,
sum(count(d.doctor_id)) over (partition by h.hospital_name) as total_doctors
from hospitals h 
join doctors d on h.hospital_id= d.hospital_id
group by h.hospital_name, d.speciality;


-- MOST COMMON APPOINTMENT REASON

select reason, count(*) as total
from appointments
group by reason 
order by total desc;


--  TOP MEDICATION

select m.medicine_name, count(*) as total
from prescriptions p
join medications m on p.medication_id = m.medication_id
group by m.medicine_name
order by total desc;


-- HIGH FREQUENCY PATIENTS

select patient_id , count(*) as visits
from appointments
group by patient_id
order by visits desc;