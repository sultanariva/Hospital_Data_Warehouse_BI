-- ============================================================
-- 03_load_oltp_patients.sql
-- Import data\patients.csv ke hospital_oltp.patients
-- Field kosong di CSV (,,) dibaca sebagai NULL, bukan ''.
-- Jalankan dari client mysql dengan LOCAL INFILE aktif:
--   mysql -uroot --local-infile=1 < 03_load_oltp_patients.sql
-- ============================================================

USE hospital_oltp;

TRUNCATE TABLE patients;

LOAD DATA LOCAL INFILE 'C:/Users/AXIOO/Documents/BI/hospital_etl/data/patients.csv'
INTO TABLE patients
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(
  patient_id, first_name, last_name, gender, date_of_birth, @age, blood_group,
  marital_status, race_ethnicity, residential_zone, socioeconomic_tier,
  primary_insurance_provider, @insurance_policy_id, @contact_phone,
  @emergency_contact_phone, street_address, zip_code, @baseline_bmi,
  @smoker_status, baseline_charlson_comorbidity_index, registration_date
)
SET
  age                     = NULLIF(@age, ''),
  insurance_policy_id     = NULLIF(@insurance_policy_id, ''),
  contact_phone           = NULLIF(@contact_phone, ''),
  emergency_contact_phone = NULLIF(@emergency_contact_phone, ''),
  baseline_bmi            = NULLIF(@baseline_bmi, ''),
  smoker_status           = NULLIF(@smoker_status, '');

-- Verifikasi: 5000 baris, NULL sesuai jumlah di CSV
SELECT COUNT(*) AS total_rows,
       SUM(insurance_policy_id IS NULL) AS null_insurance_policy_id,
       SUM(contact_phone IS NULL) AS null_contact_phone,
       SUM(emergency_contact_phone IS NULL) AS null_emergency_contact_phone,
       SUM(baseline_bmi IS NULL) AS null_baseline_bmi,
       SUM(smoker_status IS NULL) AS null_smoker_status
FROM patients;
