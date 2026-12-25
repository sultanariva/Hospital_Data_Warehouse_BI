-- ============================================================
-- 02_create_dw.sql
-- Database tujuan (Data Warehouse): hospital_dw
-- Star schema: 6 dimensi + 4 fact table
--   Dimensi : dim_date, dim_patient, dim_department, dim_diagnosis,
--             dim_billing_status, dim_drug
--   Fakta   : fact_encounter (accumulating snapshot),
--             fact_clinical, fact_billing, fact_prescription (transactional)
--
-- Jalankan:  mysql -uroot < sql/02_create_dw.sql
-- Catatan : dim_date langsung diisi 2.191 baris (2021-01-01 s.d. 2026-12-31)
-- ============================================================

CREATE DATABASE IF NOT EXISTS hospital_dw
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE hospital_dw;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS fact_prescription;
DROP TABLE IF EXISTS fact_billing;
DROP TABLE IF EXISTS fact_clinical;
DROP TABLE IF EXISTS fact_encounter;
DROP TABLE IF EXISTS dim_drug;
DROP TABLE IF EXISTS dim_billing_status;
DROP TABLE IF EXISTS dim_diagnosis;
DROP TABLE IF EXISTS dim_department;
DROP TABLE IF EXISTS dim_patient;
DROP TABLE IF EXISTS dim_date;
SET FOREIGN_KEY_CHECKS = 1;

-- ------------------------------------------------------------
-- DIMENSI
-- ------------------------------------------------------------

CREATE TABLE dim_date (
  date_key     INT          NOT NULL,
  full_date    DATE         NOT NULL,
  day_name     VARCHAR(10)  NOT NULL,
  day_of_month TINYINT      NOT NULL,
  year_num     SMALLINT     NOT NULL,
  quarter_num  TINYINT      NOT NULL,
  month_num    TINYINT      NOT NULL,
  month_name   VARCHAR(10)  NOT NULL,
  is_weekend   TINYINT(1)   NOT NULL DEFAULT 0,
  PRIMARY KEY (date_key),
  KEY idx_dim_date_full (full_date),
  KEY idx_dim_date_year_month (year_num, month_num)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- dim_patient: SCD Type 0 (gender, date_of_birth, blood_group),
-- SCD Type 1 (contact_phone, emergency_contact_phone),
-- SCD Type 2 (8 atribut alamat/segmen + 2 nomor telepon tidak termasuk)
-- Kolom teknis diisi step Pentaho "Dimension lookup/update".
CREATE TABLE dim_patient (
  patient_key              INT          NOT NULL AUTO_INCREMENT,
  patient_id               VARCHAR(20)  NULL,   -- NULLABLE: placeholder "Unknown" Pentaho

  -- SCD Type 0 (fixed)
  gender                   VARCHAR(10)  NULL,
  date_of_birth            DATE         NULL,
  blood_group              VARCHAR(5)   NULL,

  -- SCD Type 1 (overwrite)
  contact_phone            VARCHAR(50)  NULL,
  emergency_contact_phone  VARCHAR(50)  NULL,

  -- SCD Type 2 (historical)
  street_address           VARCHAR(200) NULL,
  zip_code                 VARCHAR(10)  NULL,
  marital_status           VARCHAR(20)  NULL,
  residential_zone         VARCHAR(20)  NULL,
  socioeconomic_tier       VARCHAR(20)  NULL,
  primary_insurance_provider VARCHAR(50) NULL,
  insurance_policy_id      VARCHAR(50)  NULL,
  smoker_status            VARCHAR(20)  NULL,

  -- atribut statis lain (ikut versi baru bila berubah)
  first_name               VARCHAR(100) NULL,
  last_name                VARCHAR(100) NULL,
  race_ethnicity           VARCHAR(50)  NULL,
  baseline_bmi             DECIMAL(5,2) NULL,
  baseline_charlson_comorbidity_index INT NULL,
  registration_date        DATE         NULL,

  -- kolom teknis SCD
  version                  INT          NOT NULL DEFAULT 1,
  effective_date           DATE         NULL,
  expiry_date              DATE         NULL,   -- NULL untuk versi aktif
  is_current               TINYINT(1)   NOT NULL DEFAULT 1,
  last_updated             DATETIME     NULL,

  PRIMARY KEY (patient_key),
  KEY idx_dim_patient_bk (patient_id, is_current)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- dim_department: SCD Type 1, 48 kombinasi
CREATE TABLE dim_department (
  department_key   INT         NOT NULL AUTO_INCREMENT,
  department       VARCHAR(25) NOT NULL,
  encounter_type   VARCHAR(12) NOT NULL,
  admission_urgency VARCHAR(10) NOT NULL,
  last_updated     DATETIME    NULL,
  PRIMARY KEY (department_key),
  UNIQUE KEY uq_dim_department (department, encounter_type, admission_urgency)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- dim_diagnosis: SCD Type 1, 13 baris
CREATE TABLE dim_diagnosis (
  diagnosis_key            INT         NOT NULL AUTO_INCREMENT,
  primary_diagnosis_code   VARCHAR(8)  NOT NULL,
  primary_diagnosis_name   VARCHAR(80) NULL,
  disease_category         VARCHAR(20) NULL,
  last_updated             DATETIME    NULL,
  PRIMARY KEY (diagnosis_key),
  UNIQUE KEY uq_dim_diagnosis (primary_diagnosis_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- dim_billing_status: SCD Type 1, 9 kombinasi
CREATE TABLE dim_billing_status (
  billing_status_key  INT         NOT NULL AUTO_INCREMENT,
  payment_status      VARCHAR(20) NOT NULL,
  claim_status        VARCHAR(30) NOT NULL,
  claim_denial_reason VARCHAR(45) NULL,
  last_updated        DATETIME    NULL,
  PRIMARY KEY (billing_status_key),
  UNIQUE KEY uq_dim_billing_status (payment_status, claim_status, claim_denial_reason)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- dim_drug: SCD Type 0, 41 baris, business key drug_name
CREATE TABLE dim_drug (
  drug_key          INT         NOT NULL AUTO_INCREMENT,
  drug_name         VARCHAR(60) NOT NULL,
  therapeutic_class VARCHAR(35) NULL,
  dosage_form       VARCHAR(25) NULL,
  dose_strength     VARCHAR(20) NULL,
  PRIMARY KEY (drug_key),
  UNIQUE KEY uq_dim_drug (drug_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- FACT
-- ------------------------------------------------------------

-- fact_encounter: accumulating snapshot, 1 baris per kunjungan (13.214)
CREATE TABLE fact_encounter (
  encounter_key            INT          NOT NULL AUTO_INCREMENT,
  encounter_id             VARCHAR(12)  NOT NULL,
  patient_key              INT          NOT NULL,
  department_key           INT          NOT NULL,
  diagnosis_key            INT          NOT NULL,
  admission_date_key       INT          NOT NULL,
  discharge_date_key       INT          NULL,
  billing_date_key         INT          NULL,
  length_of_stay_days      DECIMAL(5,2) NULL,
  icu_days                 DECIMAL(5,2) NULL,
  news2_acuity_score       TINYINT      NULL,
  readmission_30d          TINYINT(1)   NULL,
  in_hospital_mortality    TINYINT(1)   NULL,
  attending_physician_id   VARCHAR(8)   NULL,
  discharge_disposition    VARCHAR(30)  NULL,
  days_since_last_discharge DECIMAL(6,2) NULL,
  PRIMARY KEY (encounter_key),
  UNIQUE KEY uq_fact_encounter_id (encounter_id),
  KEY idx_fe_patient (patient_key),
  KEY idx_fe_department (department_key),
  KEY idx_fe_diagnosis (diagnosis_key),
  KEY idx_fe_admission (admission_date_key),
  KEY idx_fe_discharge (discharge_date_key),
  KEY idx_fe_billing (billing_date_key),
  CONSTRAINT fk_fe_patient FOREIGN KEY (patient_key) REFERENCES dim_patient (patient_key),
  CONSTRAINT fk_fe_department FOREIGN KEY (department_key) REFERENCES dim_department (department_key),
  CONSTRAINT fk_fe_diagnosis FOREIGN KEY (diagnosis_key) REFERENCES dim_diagnosis (diagnosis_key),
  CONSTRAINT fk_fe_admission FOREIGN KEY (admission_date_key) REFERENCES dim_date (date_key),
  CONSTRAINT fk_fe_discharge FOREIGN KEY (discharge_date_key) REFERENCES dim_date (date_key),
  CONSTRAINT fk_fe_billing FOREIGN KEY (billing_date_key) REFERENCES dim_date (date_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- fact_clinical: transactional, 1 baris per catatan klinis (13.214)
CREATE TABLE fact_clinical (
  clinical_key             INT          NOT NULL AUTO_INCREMENT,
  clinical_record_id       VARCHAR(12)  NOT NULL,
  encounter_id             VARCHAR(12)  NOT NULL,
  patient_key              INT          NOT NULL,
  department_key           INT          NOT NULL,
  diagnosis_key            INT          NOT NULL,
  date_key                 INT          NOT NULL,
  disease_severity         VARCHAR(10)  NULL,
  procedure_complexity     VARCHAR(20)  NULL,
  systolic_bp_mmhg         DECIMAL(5,2) NULL,
  diastolic_bp_mmhg        DECIMAL(5,2) NULL,
  heart_rate_bpm           DECIMAL(5,2) NULL,
  respiratory_rate_bpm     DECIMAL(4,2) NULL,
  temperature_celsius      DECIMAL(3,1) NULL,
  spo2_percent             DECIMAL(4,1) NULL,
  blood_glucose_mg_dl      DECIMAL(6,2) NULL,
  serum_creatinine_mg_dl   DECIMAL(4,2) NULL,
  hemoglobin_g_dl          DECIMAL(4,1) NULL,
  white_blood_cell_count   DECIMAL(4,1) NULL,
  hai_flag                 TINYINT(1)   NULL,
  PRIMARY KEY (clinical_key),
  UNIQUE KEY uq_fact_clinical_record (clinical_record_id),
  KEY idx_fc_patient (patient_key),
  KEY idx_fc_department (department_key),
  KEY idx_fc_diagnosis (diagnosis_key),
  KEY idx_fc_date (date_key),
  CONSTRAINT fk_fc_patient FOREIGN KEY (patient_key) REFERENCES dim_patient (patient_key),
  CONSTRAINT fk_fc_department FOREIGN KEY (department_key) REFERENCES dim_department (department_key),
  CONSTRAINT fk_fc_diagnosis FOREIGN KEY (diagnosis_key) REFERENCES dim_diagnosis (diagnosis_key),
  CONSTRAINT fk_fc_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- fact_billing: transactional, 1 baris per tagihan (13.214)
CREATE TABLE fact_billing (
  billing_key                     INT           NOT NULL AUTO_INCREMENT,
  bill_id                         VARCHAR(12)   NOT NULL,
  encounter_id                    VARCHAR(12)   NOT NULL,
  patient_key                     INT           NOT NULL,
  department_key                  INT           NOT NULL,
  diagnosis_key                   INT           NOT NULL,
  billing_status_key              INT           NOT NULL,
  billing_date_key                INT           NOT NULL,
  room_and_board_charges          DECIMAL(12,2) NULL,
  physician_consultation_charges  DECIMAL(12,2) NULL,
  procedure_surgical_charges      DECIMAL(12,2) NULL,
  laboratory_diagnostic_charges   DECIMAL(12,2) NULL,
  pharmacy_charges                DECIMAL(12,2) NULL,
  gross_total_amount              DECIMAL(12,2) NULL,
  discount_contractual_adjustment DECIMAL(12,2) NULL,
  insurance_covered_amount        DECIMAL(12,2) NULL,
  patient_deductible_copay        DECIMAL(12,2) NULL,
  patient_paid_amount             DECIMAL(12,2) NULL,
  outstanding_balance             DECIMAL(12,2) NULL,
  PRIMARY KEY (billing_key),
  UNIQUE KEY uq_fact_billing_bill (bill_id),
  KEY idx_fb_patient (patient_key),
  KEY idx_fb_department (department_key),
  KEY idx_fb_diagnosis (diagnosis_key),
  KEY idx_fb_status (billing_status_key),
  KEY idx_fb_date (billing_date_key),
  CONSTRAINT fk_fb_patient FOREIGN KEY (patient_key) REFERENCES dim_patient (patient_key),
  CONSTRAINT fk_fb_department FOREIGN KEY (department_key) REFERENCES dim_department (department_key),
  CONSTRAINT fk_fb_diagnosis FOREIGN KEY (diagnosis_key) REFERENCES dim_diagnosis (diagnosis_key),
  CONSTRAINT fk_fb_status FOREIGN KEY (billing_status_key) REFERENCES dim_billing_status (billing_status_key),
  CONSTRAINT fk_fb_date FOREIGN KEY (billing_date_key) REFERENCES dim_date (date_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- fact_prescription: transactional, 1 baris per order obat (26.715)
CREATE TABLE fact_prescription (
  prescription_key             INT           NOT NULL AUTO_INCREMENT,
  pharmacy_order_id            VARCHAR(12)   NOT NULL,
  encounter_id                 VARCHAR(12)   NOT NULL,
  ndc_code                     VARCHAR(20)   NULL,
  patient_key                  INT           NOT NULL,
  drug_key                     INT           NOT NULL,
  date_key                     INT           NOT NULL,
  administration_frequency     VARCHAR(30)   NULL,
  days_supply                  SMALLINT      NULL,
  quantity_dispensed           SMALLINT      NULL,
  unit_cost_usd                DECIMAL(8,2)  NULL,
  total_drug_cost              DECIMAL(12,2) NULL,
  insurance_covered_drug_cost  DECIMAL(12,2) NULL,
  patient_copay_drug_cost      DECIMAL(12,2) NULL,
  high_risk_medication_flag    TINYINT(1)    NULL,
  PRIMARY KEY (prescription_key),
  UNIQUE KEY uq_fact_prescription_order (pharmacy_order_id),
  KEY idx_fp_patient (patient_key),
  KEY idx_fp_drug (drug_key),
  KEY idx_fp_date (date_key),
  CONSTRAINT fk_fp_patient FOREIGN KEY (patient_key) REFERENCES dim_patient (patient_key),
  CONSTRAINT fk_fp_drug FOREIGN KEY (drug_key) REFERENCES dim_drug (drug_key),
  CONSTRAINT fk_fp_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- ISI dim_date: 2021-01-01 s.d. 2026-12-31 = 2.191 baris
-- ------------------------------------------------------------
SET SESSION cte_max_recursion_depth = 3000;

INSERT INTO dim_date
  (date_key, full_date, day_name, day_of_month, year_num, quarter_num, month_num, month_name, is_weekend)
WITH RECURSIVE kalender AS (
  SELECT DATE('2021-01-01') AS dt
  UNION ALL
  SELECT dt + INTERVAL 1 DAY FROM kalender WHERE dt < '2026-12-31'
)
SELECT CAST(DATE_FORMAT(dt, '%Y%m%d') AS UNSIGNED),
       dt,
       DAYNAME(dt),
       DAY(dt),
       YEAR(dt),
       QUARTER(dt),
       MONTH(dt),
       MONTHNAME(dt),
       IF(DAYOFWEEK(dt) IN (1, 7), 1, 0)
FROM kalender;

-- Cek: SELECT COUNT(*) FROM dim_date;  -> 2191
--      SELECT MIN(full_date), MAX(full_date) FROM dim_date; -> 2021-01-01, 2026-12-31
