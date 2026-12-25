-- ============================================================
-- 04_validate_paket1.sql
-- Validasi hasil Paket 1 (dim_patient) setelah 01_etl_dim_patient.ktr jalan
-- ============================================================

-- 1. Jumlah baris: harus 5000 (satu versi aktif per pasien)
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT patient_id) AS distinct_patients,
       SUM(is_current = 1) AS current_rows
FROM hospital_dw.dim_patient;

-- 2. Setiap pasien harus punya tepat 1 versi aktif
SELECT patient_id, COUNT(*) AS versi, SUM(is_current = 1) AS aktif
FROM hospital_dw.dim_patient
GROUP BY patient_id
HAVING aktif <> 1;

-- 3. Cleaning NULL: tidak boleh ada NULL di 4 kolom ini
SELECT SUM(insurance_policy_id IS NULL) AS null_policy,
       SUM(contact_phone IS NULL) AS null_contact,
       SUM(emergency_contact_phone IS NULL) AS null_emergency,
       SUM(smoker_status IS NULL) AS null_smoker,
       SUM(baseline_bmi IS NULL) AS null_bmi_expected_297
FROM hospital_dw.dim_patient;

-- 4. Rekonsiliasi OLTP vs DW
SELECT (SELECT COUNT(*) FROM hospital_oltp.patients) AS oltp_patients,
       (SELECT COUNT(DISTINCT patient_id) FROM hospital_dw.dim_patient WHERE is_current = 1) AS dw_patients;

-- 5. Tes SCD: riwayat PAT-10001 setelah UPDATE di OLTP
SELECT patient_key, patient_id, gender, contact_phone, street_address,
       version, effective_date, expiry_date, is_current, last_updated
FROM hospital_dw.dim_patient
WHERE patient_id = 'PAT-10001'
ORDER BY version;
