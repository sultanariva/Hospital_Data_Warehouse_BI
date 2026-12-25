-- ============================================================
-- 04_validate.sql
-- Validasi jumlah baris dan rekonsiliasi angka antara OLTP dan DW.
-- Jalankan setelah ETL selesai:
--   mysql -uroot < sql/04_validate.sql
-- ============================================================

-- 1) Jumlah baris OLTP
SELECT 'OLTP' AS sumber, 'patients' AS tabel, COUNT(*) AS baris FROM hospital_oltp.patients
UNION ALL SELECT 'OLTP', 'visits_encounters', COUNT(*) FROM hospital_oltp.visits_encounters
UNION ALL SELECT 'OLTP', 'clinical_details', COUNT(*) FROM hospital_oltp.clinical_details
UNION ALL SELECT 'OLTP', 'hospital_billing', COUNT(*) FROM hospital_oltp.hospital_billing
UNION ALL SELECT 'OLTP', 'pharmacy_prescriptions', COUNT(*) FROM hospital_oltp.pharmacy_prescriptions;

-- 2) Jumlah baris DW (target di kolom target_baris)
SELECT 'DW' AS sumber, 'dim_date' AS tabel, COUNT(*) AS baris, 2191 AS target_baris FROM hospital_dw.dim_date
UNION ALL SELECT 'DW', 'dim_patient', COUNT(*), 5000 FROM hospital_dw.dim_patient
UNION ALL SELECT 'DW', 'dim_department', COUNT(*), 48 FROM hospital_dw.dim_department
UNION ALL SELECT 'DW', 'dim_diagnosis', COUNT(*), 13 FROM hospital_dw.dim_diagnosis
UNION ALL SELECT 'DW', 'dim_billing_status', COUNT(*), 9 FROM hospital_dw.dim_billing_status
UNION ALL SELECT 'DW', 'dim_drug', COUNT(*), 41 FROM hospital_dw.dim_drug
UNION ALL SELECT 'DW', 'fact_encounter', COUNT(*), 13214 FROM hospital_dw.fact_encounter
UNION ALL SELECT 'DW', 'fact_clinical', COUNT(*), 13214 FROM hospital_dw.fact_clinical
UNION ALL SELECT 'DW', 'fact_billing', COUNT(*), 13214 FROM hospital_dw.fact_billing
UNION ALL SELECT 'DW', 'fact_prescription', COUNT(*), 26715 FROM hospital_dw.fact_prescription;

-- 3) Rekonsiliasi angka OLTP vs DW
SELECT 'gross_total_amount' AS ukuran,
       (SELECT ROUND(SUM(gross_total_amount), 2) FROM hospital_oltp.hospital_billing) AS oltp,
       (SELECT ROUND(SUM(gross_total_amount), 2) FROM hospital_dw.fact_billing) AS dw,
       246173300.89 AS target
UNION ALL
SELECT 'total_drug_cost',
       (SELECT ROUND(SUM(total_drug_cost), 2) FROM hospital_oltp.pharmacy_prescriptions),
       (SELECT ROUND(SUM(total_drug_cost), 2) FROM hospital_dw.fact_prescription),
       18339573.32
UNION ALL
SELECT 'avg_length_of_stay',
       (SELECT ROUND(AVG(length_of_stay_days), 2) FROM hospital_oltp.visits_encounters),
       (SELECT ROUND(AVG(length_of_stay_days), 2) FROM hospital_dw.fact_encounter),
       5.76;

-- 4) Rentang dim_date
SELECT MIN(full_date) AS awal, MAX(full_date) AS akhir FROM hospital_dw.dim_date;

-- 5) Pemeriksaan SCD pada dim_patient
-- Versi aktif harus 1 baris per pasien:
SELECT COUNT(*) AS pasien_unik,
       SUM(is_current = 1) AS versi_aktif,
       SUM(is_current = 0) AS versi_lama
FROM hospital_dw.dim_patient
WHERE patient_id IS NOT NULL;

-- Pasien dengan lebih dari satu versi (hasil uji SCD Type 2):
SELECT patient_id, COUNT(*) AS jumlah_versi
FROM hospital_dw.dim_patient
GROUP BY patient_id
HAVING COUNT(*) > 1;

-- 6) Angka acuan dashboard (2023)
SELECT d.year_num, d.month_num,
       COUNT(DISTINCT f.patient_key) AS pasien_unik
FROM hospital_dw.fact_encounter f
JOIN hospital_dw.dim_date d ON d.date_key = f.admission_date_key
WHERE d.year_num = 2023
GROUP BY d.year_num, d.month_num
ORDER BY d.month_num;

SELECT ROUND(SUM(f.gross_total_amount), 2) AS pendapatan_bruto_2023
FROM hospital_dw.fact_billing f
JOIN hospital_dw.dim_date d ON d.date_key = f.billing_date_key
WHERE d.year_num = 2023;
