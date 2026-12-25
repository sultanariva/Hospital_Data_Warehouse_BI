-- ============================================================
-- 02_create_dw.sql
-- Database tujuan (Data Warehouse) - Star Schema
-- Untuk Paket 1: dim_patient (SCD Type 0, 1, 2)
-- Kolom version, effective_date, expiry_date, is_current, last_updated
-- adalah kolom teknis yang diisi oleh step Pentaho
-- "Dimension lookup/update".
-- ============================================================

CREATE DATABASE IF NOT EXISTS hospital_dw
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE hospital_dw;

DROP TABLE IF EXISTS dim_patient;

CREATE TABLE dim_patient (
  patient_key              INT          NOT NULL AUTO_INCREMENT,
  patient_id               VARCHAR(20)  NULL,   -- NULLABLE: placeholder "Unknown" Pentaho memakai (key, version) saja

  -- SCD Type 0 (fixed): tidak pernah berubah setelah versi pertama
  gender                   VARCHAR(10)  NULL,
  date_of_birth            DATE         NULL,
  blood_group              VARCHAR(5)   NULL,

  -- SCD Type 1 (overwrite): menimpa semua versi
  contact_phone            VARCHAR(50)  NULL,
  emergency_contact_phone  VARCHAR(50)  NULL,

  -- SCD Type 2 (historical): perubahan memicu versi baru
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
  effective_date           DATE         NULL,   -- NULLABLE: placeholder "Unknown" Pentaho
  expiry_date              DATE         NULL,   -- NULL untuk versi aktif (diisi NULL oleh job setelah ETL)
  is_current               TINYINT(1)   NOT NULL DEFAULT 1,
  last_updated             DATETIME     NULL,

  PRIMARY KEY (patient_key),
  KEY idx_dim_patient_bk (patient_id, is_current)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
