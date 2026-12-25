-- ============================================================
-- 01_create_oltp.sql
-- Database sumber (OLTP): hospital_oltp, 5 tabel, 95 kolom, 71.357 baris
-- Final Project BI - Layanan Rumah Sakit
--
-- Jalankan:  mysql -uroot < sql/01_create_oltp.sql
-- Lalu muat CSV: mysql -uroot --local-infile=1 < sql/03_load_oltp.sql
--
-- Catatan tipe: kolom BIT pada berkas sumber ditulis TINYINT(1) di MySQL,
-- DATETIME2 ditulis DATETIME. Urutan kolom mengikuti header CSV.
-- ============================================================

CREATE DATABASE IF NOT EXISTS hospital_oltp
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE hospital_oltp;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS pharmacy_prescriptions;
DROP TABLE IF EXISTS hospital_billing;
DROP TABLE IF EXISTS clinical_details;
DROP TABLE IF EXISTS visits_encounters;
DROP TABLE IF EXISTS patients;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- 1. patients (5.000 baris, 21 kolom)
-- ------------------------------------------------------------
CREATE TABLE patients (
  patient_id                          VARCHAR(20)  NOT NULL,
  first_name                          VARCHAR(100) NOT NULL,
  last_name                           VARCHAR(100) NOT NULL,
  gender                              VARCHAR(10)  NOT NULL,
  date_of_birth                       DATE         NOT NULL,
  age                                 INT          NULL,
  blood_group                         VARCHAR(5)   NULL,
  marital_status                      VARCHAR(20)  NULL,
  race_ethnicity                      VARCHAR(50)  NULL,
  residential_zone                    VARCHAR(20)  NULL,
  socioeconomic_tier                  VARCHAR(20)  NULL,
  primary_insurance_provider          VARCHAR(50)  NULL,
  insurance_policy_id                 VARCHAR(50)  NULL,
  contact_phone                       VARCHAR(50)  NULL,
  emergency_contact_phone             VARCHAR(50)  NULL,
  street_address                      VARCHAR(200) NULL,
  zip_code                            VARCHAR(10)  NULL,
  baseline_bmi                        DECIMAL(5,2) NULL,
  smoker_status                       VARCHAR(20)  NULL,
  baseline_charlson_comorbidity_index INT          NULL,
  registration_date                   DATE         NULL,
  PRIMARY KEY (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 2. visits_encounters (13.214 baris, 18 kolom)
-- ------------------------------------------------------------
CREATE TABLE visits_encounters (
  encounter_id            VARCHAR(12)  NOT NULL,
  patient_id              VARCHAR(12)  NOT NULL,
  encounter_type          VARCHAR(12)  NOT NULL,
  admission_datetime      DATETIME     NOT NULL,
  discharge_datetime      DATETIME     NULL,
  length_of_stay_days     DECIMAL(5,2) NULL,
  admission_urgency       VARCHAR(10)  NULL,
  department              VARCHAR(25)  NULL,
  attending_physician_id  VARCHAR(8)   NULL,
  icu_admitted            TINYINT(1)   NULL,
  icu_days                DECIMAL(5,2) NULL,
  discharge_disposition   VARCHAR(30)  NULL,
  news2_acuity_score      TINYINT      NULL,
  revisit_count           SMALLINT     NULL,
  previous_encounter_id   VARCHAR(12)  NULL,
  days_since_last_discharge DECIMAL(6,2) NULL,
  readmission_30d         TINYINT(1)   NULL,
  in_hospital_mortality   TINYINT(1)   NULL,
  PRIMARY KEY (encounter_id),
  KEY idx_visits_patient (patient_id),
  KEY idx_visits_prev (previous_encounter_id),
  CONSTRAINT fk_visits_patient FOREIGN KEY (patient_id) REFERENCES patients (patient_id),
  CONSTRAINT fk_visits_prev FOREIGN KEY (previous_encounter_id) REFERENCES visits_encounters (encounter_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 3. clinical_details (13.214 baris, 22 kolom) - 1:1 dengan visits_encounters
-- ------------------------------------------------------------
CREATE TABLE clinical_details (
  clinical_record_id              VARCHAR(12)  NOT NULL,
  encounter_id                    VARCHAR(12)  NOT NULL,
  patient_id                      VARCHAR(12)  NOT NULL,
  primary_diagnosis_code          VARCHAR(8)   NULL,
  primary_diagnosis_name          VARCHAR(80)  NULL,
  disease_category                VARCHAR(20)  NULL,
  disease_severity                VARCHAR(10)  NULL,
  secondary_diagnosis_code        VARCHAR(8)   NULL,
  systolic_bp_mmhg                DECIMAL(5,2) NULL,
  diastolic_bp_mmhg               DECIMAL(5,2) NULL,
  heart_rate_bpm                  DECIMAL(5,2) NULL,
  respiratory_rate_bpm            DECIMAL(4,2) NULL,
  temperature_celsius             DECIMAL(3,1) NULL,
  spo2_percent                    DECIMAL(4,1) NULL,
  blood_glucose_mg_dl             DECIMAL(6,2) NULL,
  serum_creatinine_mg_dl          DECIMAL(4,2) NULL,
  hemoglobin_g_dl                 DECIMAL(4,1) NULL,
  white_blood_cell_count          DECIMAL(4,1) NULL,
  primary_procedure_code          VARCHAR(8)   NULL,
  primary_procedure_name          VARCHAR(80)  NULL,
  procedure_complexity            VARCHAR(20)  NULL,
  hospital_acquired_infection     TINYINT(1)   NULL,
  PRIMARY KEY (clinical_record_id),
  UNIQUE KEY uq_clinical_encounter (encounter_id),
  KEY idx_clinical_patient (patient_id),
  CONSTRAINT fk_clinical_encounter FOREIGN KEY (encounter_id) REFERENCES visits_encounters (encounter_id),
  CONSTRAINT fk_clinical_patient FOREIGN KEY (patient_id) REFERENCES patients (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 4. hospital_billing (13.214 baris, 18 kolom) - 1:1 dengan visits_encounters
-- ------------------------------------------------------------
CREATE TABLE hospital_billing (
  bill_id                        VARCHAR(12)   NOT NULL,
  encounter_id                   VARCHAR(12)   NOT NULL,
  patient_id                     VARCHAR(12)   NOT NULL,
  billing_date                   DATE          NULL,
  room_and_board_charges         DECIMAL(12,2) NULL,
  physician_consultation_charges DECIMAL(12,2) NULL,
  procedure_surgical_charges     DECIMAL(12,2) NULL,
  laboratory_diagnostic_charges  DECIMAL(12,2) NULL,
  pharmacy_charges               DECIMAL(12,2) NULL,
  gross_total_amount             DECIMAL(12,2) NULL,
  discount_contractual_adjustment DECIMAL(12,2) NULL,
  insurance_covered_amount       DECIMAL(12,2) NULL,
  patient_deductible_copay       DECIMAL(12,2) NULL,
  patient_paid_amount            DECIMAL(12,2) NULL,
  outstanding_balance            DECIMAL(12,2) NULL,
  payment_status                 VARCHAR(20)   NULL,
  claim_status                   VARCHAR(30)   NULL,
  claim_denial_reason            VARCHAR(45)   NULL,
  PRIMARY KEY (bill_id),
  UNIQUE KEY uq_billing_encounter (encounter_id),
  KEY idx_billing_patient (patient_id),
  CONSTRAINT fk_billing_encounter FOREIGN KEY (encounter_id) REFERENCES visits_encounters (encounter_id),
  CONSTRAINT fk_billing_patient FOREIGN KEY (patient_id) REFERENCES patients (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 5. pharmacy_prescriptions (26.715 baris, 16 kolom) - 1:N dengan visits_encounters
-- ------------------------------------------------------------
CREATE TABLE pharmacy_prescriptions (
  pharmacy_order_id           VARCHAR(12)   NOT NULL,
  encounter_id                VARCHAR(12)   NOT NULL,
  patient_id                  VARCHAR(12)   NOT NULL,
  ndc_code                    VARCHAR(20)   NULL,
  drug_name                   VARCHAR(60)   NULL,
  therapeutic_class           VARCHAR(35)   NULL,
  dosage_form                 VARCHAR(25)   NULL,
  dose_strength               VARCHAR(20)   NULL,
  administration_frequency    VARCHAR(30)   NULL,
  days_supply                 SMALLINT      NULL,
  quantity_dispensed          SMALLINT      NULL,
  unit_cost_usd               DECIMAL(8,2)  NULL,
  total_drug_cost             DECIMAL(12,2) NULL,
  insurance_covered_drug_cost DECIMAL(12,2) NULL,
  patient_copay_drug_cost     DECIMAL(12,2) NULL,
  high_risk_medication_flag   TINYINT(1)    NULL,
  PRIMARY KEY (pharmacy_order_id),
  KEY idx_pharmacy_encounter (encounter_id),
  KEY idx_pharmacy_patient (patient_id),
  KEY idx_pharmacy_drug (drug_name),
  CONSTRAINT fk_pharmacy_encounter FOREIGN KEY (encounter_id) REFERENCES visits_encounters (encounter_id),
  CONSTRAINT fk_pharmacy_patient FOREIGN KEY (patient_id) REFERENCES patients (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
