-- ============================================================
-- 01_create_oltp.sql
-- Database sumber (OLTP) untuk Final Project BI - Layanan Rumah Sakit
-- Paket 1 hanya membaca tabel patients.
-- Jalankan di MySQL (Laragon): mysql -uroot < 01_create_oltp.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS hospital_oltp
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE hospital_oltp;

DROP TABLE IF EXISTS patients;

CREATE TABLE patients (
  patient_id                            VARCHAR(20)  NOT NULL,
  first_name                            VARCHAR(100) NOT NULL,
  last_name                             VARCHAR(100) NOT NULL,
  gender                                VARCHAR(10)  NOT NULL,
  date_of_birth                         DATE         NOT NULL,
  age                                   INT          NULL,
  blood_group                           VARCHAR(5)   NULL,
  marital_status                        VARCHAR(20)  NULL,
  race_ethnicity                        VARCHAR(50)  NULL,
  residential_zone                      VARCHAR(20)  NULL,
  socioeconomic_tier                    VARCHAR(20)  NULL,
  primary_insurance_provider            VARCHAR(50)  NULL,
  insurance_policy_id                   VARCHAR(50)  NULL,
  contact_phone                         VARCHAR(50)  NULL,
  emergency_contact_phone               VARCHAR(50)  NULL,
  street_address                        VARCHAR(200) NULL,
  zip_code                              VARCHAR(10)  NULL,
  baseline_bmi                          DECIMAL(5,2) NULL,
  smoker_status                         VARCHAR(20)  NULL,
  baseline_charlson_comorbidity_index   INT          NULL,
  registration_date                     DATE         NULL,
  PRIMARY KEY (patient_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
