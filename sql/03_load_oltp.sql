-- ============================================================
-- 03_load_oltp.sql
-- Muat 5 CSV (data/) ke hospital_oltp.
-- Jalankan dari root repositori:
--   mysql -uroot --local-infile=1 < sql/03_load_oltp.sql
--
-- CSV memakai teks NULL untuk nilai kosong dan baris CRLF, jadi tiap kolom
-- dibaca ke variabel lalu diubah lewat NULLIF(@kolom, 'NULL').
-- foreign_key_checks dimatikan selama muat karena visits_encounters
-- merujuk dirinya sendiri (previous_encounter_id).
-- ============================================================

SET GLOBAL local_infile = 1;

USE hospital_oltp;

SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE patients;

LOAD DATA LOCAL INFILE 'data/patients.csv'
INTO TABLE patients
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@patient_id, @first_name, @last_name, @gender, @date_of_birth, @age, @blood_group, @marital_status, @race_ethnicity, @residential_zone, @socioeconomic_tier, @primary_insurance_provider, @insurance_policy_id, @contact_phone, @emergency_contact_phone, @street_address, @zip_code, @baseline_bmi, @smoker_status, @baseline_charlson_comorbidity_index, @registration_date)
SET
  patient_id = NULLIF(@patient_id, 'NULL'),
  first_name = NULLIF(@first_name, 'NULL'),
  last_name = NULLIF(@last_name, 'NULL'),
  gender = NULLIF(@gender, 'NULL'),
  date_of_birth = NULLIF(@date_of_birth, 'NULL'),
  age = NULLIF(@age, 'NULL'),
  blood_group = NULLIF(@blood_group, 'NULL'),
  marital_status = NULLIF(@marital_status, 'NULL'),
  race_ethnicity = NULLIF(@race_ethnicity, 'NULL'),
  residential_zone = NULLIF(@residential_zone, 'NULL'),
  socioeconomic_tier = NULLIF(@socioeconomic_tier, 'NULL'),
  primary_insurance_provider = NULLIF(@primary_insurance_provider, 'NULL'),
  insurance_policy_id = NULLIF(@insurance_policy_id, 'NULL'),
  contact_phone = NULLIF(@contact_phone, 'NULL'),
  emergency_contact_phone = NULLIF(@emergency_contact_phone, 'NULL'),
  street_address = NULLIF(@street_address, 'NULL'),
  zip_code = NULLIF(@zip_code, 'NULL'),
  baseline_bmi = NULLIF(@baseline_bmi, 'NULL'),
  smoker_status = NULLIF(@smoker_status, 'NULL'),
  baseline_charlson_comorbidity_index = NULLIF(@baseline_charlson_comorbidity_index, 'NULL'),
  registration_date = NULLIF(@registration_date, 'NULL');

TRUNCATE TABLE visits_encounters;

LOAD DATA LOCAL INFILE 'data/visits_encounters.csv'
INTO TABLE visits_encounters
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@encounter_id, @patient_id, @encounter_type, @admission_datetime, @discharge_datetime, @length_of_stay_days, @admission_urgency, @department, @attending_physician_id, @icu_admitted, @icu_days, @discharge_disposition, @news2_acuity_score, @revisit_count, @previous_encounter_id, @days_since_last_discharge, @readmission_30d, @in_hospital_mortality)
SET
  encounter_id = NULLIF(@encounter_id, 'NULL'),
  patient_id = NULLIF(@patient_id, 'NULL'),
  encounter_type = NULLIF(@encounter_type, 'NULL'),
  admission_datetime = NULLIF(@admission_datetime, 'NULL'),
  discharge_datetime = NULLIF(@discharge_datetime, 'NULL'),
  length_of_stay_days = NULLIF(@length_of_stay_days, 'NULL'),
  admission_urgency = NULLIF(@admission_urgency, 'NULL'),
  department = NULLIF(@department, 'NULL'),
  attending_physician_id = NULLIF(@attending_physician_id, 'NULL'),
  icu_admitted = NULLIF(@icu_admitted, 'NULL'),
  icu_days = NULLIF(@icu_days, 'NULL'),
  discharge_disposition = NULLIF(@discharge_disposition, 'NULL'),
  news2_acuity_score = NULLIF(@news2_acuity_score, 'NULL'),
  revisit_count = NULLIF(@revisit_count, 'NULL'),
  previous_encounter_id = NULLIF(@previous_encounter_id, 'NULL'),
  days_since_last_discharge = NULLIF(@days_since_last_discharge, 'NULL'),
  readmission_30d = NULLIF(@readmission_30d, 'NULL'),
  in_hospital_mortality = NULLIF(@in_hospital_mortality, 'NULL');

TRUNCATE TABLE clinical_details;

LOAD DATA LOCAL INFILE 'data/clinical_details.csv'
INTO TABLE clinical_details
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@clinical_record_id, @encounter_id, @patient_id, @primary_diagnosis_code, @primary_diagnosis_name, @disease_category, @disease_severity, @secondary_diagnosis_code, @systolic_bp_mmhg, @diastolic_bp_mmhg, @heart_rate_bpm, @respiratory_rate_bpm, @temperature_celsius, @spo2_percent, @blood_glucose_mg_dl, @serum_creatinine_mg_dl, @hemoglobin_g_dl, @white_blood_cell_count, @primary_procedure_code, @primary_procedure_name, @procedure_complexity, @hospital_acquired_infection)
SET
  clinical_record_id = NULLIF(@clinical_record_id, 'NULL'),
  encounter_id = NULLIF(@encounter_id, 'NULL'),
  patient_id = NULLIF(@patient_id, 'NULL'),
  primary_diagnosis_code = NULLIF(@primary_diagnosis_code, 'NULL'),
  primary_diagnosis_name = NULLIF(@primary_diagnosis_name, 'NULL'),
  disease_category = NULLIF(@disease_category, 'NULL'),
  disease_severity = NULLIF(@disease_severity, 'NULL'),
  secondary_diagnosis_code = NULLIF(@secondary_diagnosis_code, 'NULL'),
  systolic_bp_mmhg = NULLIF(@systolic_bp_mmhg, 'NULL'),
  diastolic_bp_mmhg = NULLIF(@diastolic_bp_mmhg, 'NULL'),
  heart_rate_bpm = NULLIF(@heart_rate_bpm, 'NULL'),
  respiratory_rate_bpm = NULLIF(@respiratory_rate_bpm, 'NULL'),
  temperature_celsius = NULLIF(@temperature_celsius, 'NULL'),
  spo2_percent = NULLIF(@spo2_percent, 'NULL'),
  blood_glucose_mg_dl = NULLIF(@blood_glucose_mg_dl, 'NULL'),
  serum_creatinine_mg_dl = NULLIF(@serum_creatinine_mg_dl, 'NULL'),
  hemoglobin_g_dl = NULLIF(@hemoglobin_g_dl, 'NULL'),
  white_blood_cell_count = NULLIF(@white_blood_cell_count, 'NULL'),
  primary_procedure_code = NULLIF(@primary_procedure_code, 'NULL'),
  primary_procedure_name = NULLIF(@primary_procedure_name, 'NULL'),
  procedure_complexity = NULLIF(@procedure_complexity, 'NULL'),
  hospital_acquired_infection = NULLIF(@hospital_acquired_infection, 'NULL');

TRUNCATE TABLE hospital_billing;

LOAD DATA LOCAL INFILE 'data/hospital_billing.csv'
INTO TABLE hospital_billing
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@bill_id, @encounter_id, @patient_id, @billing_date, @room_and_board_charges, @physician_consultation_charges, @procedure_surgical_charges, @laboratory_diagnostic_charges, @pharmacy_charges, @gross_total_amount, @discount_contractual_adjustment, @insurance_covered_amount, @patient_deductible_copay, @patient_paid_amount, @outstanding_balance, @payment_status, @claim_status, @claim_denial_reason)
SET
  bill_id = NULLIF(@bill_id, 'NULL'),
  encounter_id = NULLIF(@encounter_id, 'NULL'),
  patient_id = NULLIF(@patient_id, 'NULL'),
  billing_date = NULLIF(@billing_date, 'NULL'),
  room_and_board_charges = NULLIF(@room_and_board_charges, 'NULL'),
  physician_consultation_charges = NULLIF(@physician_consultation_charges, 'NULL'),
  procedure_surgical_charges = NULLIF(@procedure_surgical_charges, 'NULL'),
  laboratory_diagnostic_charges = NULLIF(@laboratory_diagnostic_charges, 'NULL'),
  pharmacy_charges = NULLIF(@pharmacy_charges, 'NULL'),
  gross_total_amount = NULLIF(@gross_total_amount, 'NULL'),
  discount_contractual_adjustment = NULLIF(@discount_contractual_adjustment, 'NULL'),
  insurance_covered_amount = NULLIF(@insurance_covered_amount, 'NULL'),
  patient_deductible_copay = NULLIF(@patient_deductible_copay, 'NULL'),
  patient_paid_amount = NULLIF(@patient_paid_amount, 'NULL'),
  outstanding_balance = NULLIF(@outstanding_balance, 'NULL'),
  payment_status = NULLIF(@payment_status, 'NULL'),
  claim_status = NULLIF(@claim_status, 'NULL'),
  claim_denial_reason = NULLIF(@claim_denial_reason, 'NULL');

TRUNCATE TABLE pharmacy_prescriptions;

LOAD DATA LOCAL INFILE 'data/pharmacy_prescriptions.csv'
INTO TABLE pharmacy_prescriptions
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(@pharmacy_order_id, @encounter_id, @patient_id, @ndc_code, @drug_name, @therapeutic_class, @dosage_form, @dose_strength, @administration_frequency, @days_supply, @quantity_dispensed, @unit_cost_usd, @total_drug_cost, @insurance_covered_drug_cost, @patient_copay_drug_cost, @high_risk_medication_flag)
SET
  pharmacy_order_id = NULLIF(@pharmacy_order_id, 'NULL'),
  encounter_id = NULLIF(@encounter_id, 'NULL'),
  patient_id = NULLIF(@patient_id, 'NULL'),
  ndc_code = NULLIF(@ndc_code, 'NULL'),
  drug_name = NULLIF(@drug_name, 'NULL'),
  therapeutic_class = NULLIF(@therapeutic_class, 'NULL'),
  dosage_form = NULLIF(@dosage_form, 'NULL'),
  dose_strength = NULLIF(@dose_strength, 'NULL'),
  administration_frequency = NULLIF(@administration_frequency, 'NULL'),
  days_supply = NULLIF(@days_supply, 'NULL'),
  quantity_dispensed = NULLIF(@quantity_dispensed, 'NULL'),
  unit_cost_usd = NULLIF(@unit_cost_usd, 'NULL'),
  total_drug_cost = NULLIF(@total_drug_cost, 'NULL'),
  insurance_covered_drug_cost = NULLIF(@insurance_covered_drug_cost, 'NULL'),
  patient_copay_drug_cost = NULLIF(@patient_copay_drug_cost, 'NULL'),
  high_risk_medication_flag = NULLIF(@high_risk_medication_flag, 'NULL');

SET FOREIGN_KEY_CHECKS = 1;

-- Cek jumlah baris setelah muat:
-- SELECT 'patients' AS tabel, COUNT(*) AS baris FROM patients
-- UNION ALL SELECT 'visits_encounters', COUNT(*) FROM visits_encounters
-- UNION ALL SELECT 'clinical_details', COUNT(*) FROM clinical_details
-- UNION ALL SELECT 'hospital_billing', COUNT(*) FROM hospital_billing
-- UNION ALL SELECT 'pharmacy_prescriptions', COUNT(*) FROM pharmacy_prescriptions;
-- Target: 5000, 13214, 13214, 13214, 26715
