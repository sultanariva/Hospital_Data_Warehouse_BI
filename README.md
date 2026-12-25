# Dokumentasi Data Warehouse dan Dashboard Layanan Rumah Sakit (Hospital)

Repositori: https://github.com/sultanariva/Hospital_Data_Warehouse_BI

**Studi kasus:** layanan rumah sakit (rawat inap, rawat jalan, dan gawat darurat)
**Sumber data:** `hospital_oltp` (5 tabel, 71.357 baris)
**Data warehouse:** `hospital_dw` (star schema: 6 dimensi + 4 fact table)
**Dokumen acuan:** `docs/Kelompok5_KPI_OLTP_Star_Schema_Minggu15.pdf`

**Anggota Kelompok**

- Ghazwan Ababil - 244107020151
- Ahmad Kevin Malik Zakaria - 244107020125
- Handino Asa Galih R - 244107020237
- Muhammad Shabran - 244107020112
- Sultan Nashira Ariva - 244107020187

**Teknologi yang Digunakan**

- Database OLTP & DW: MySQL 8.0 (Laragon)
- ETL Tool: Pentaho Data Integration (Spoon)
- Business Intelligence Tool: Power BI Desktop

> Catatan penulisan: di laporan akademik nama tabel ditulis dengan huruf kapital awal (`Fact_Encounter`, `Dim_Patient`), sedangkan di database dan README ini memakai huruf kecil (`fact_encounter`, `dim_patient`) sesuai nama objek yang benar-benar dibuat.

---

## Ketentuan Tugas dan Pemenuhannya

### Ketentuan

**Data Warehouse**

- Minimal 2 jenis fact table (transactional, periodic snapshot, accumulating snapshot).
- Minimal 1 kolom untuk setiap SCD Type 0, 1, dan 2.
- 1 orang hanya membuat 1 paket ETL.

**Dashboard**

- 1 orang hanya membuat 1 visualisasi (1 KPI/metric untuk 1 visualisasi).
- Minimal 3 jenis visualisasi yang berbeda, disesuaikan dengan KPI/metric-nya.

### Pemenuhan pada proyek Hospital

| Ketentuan | Pemenuhan | Status |
|---|---|---|
| Minimal 2 jenis fact table | 2 jenis dipakai: **accumulating snapshot** (`fact_encounter`) dan **transactional** (`fact_clinical`, `fact_billing`, `fact_prescription`) | Terpenuhi |
| SCD Type 0 | `dim_patient`: `gender`, `date_of_birth`, `blood_group` tidak pernah berubah; `dim_drug` (katalog obat) seluruh atributnya statis | Terpenuhi |
| SCD Type 1 | `dim_patient`: `contact_phone`, `emergency_contact_phone`; `dim_department`, `dim_diagnosis`, `dim_billing_status` (koreksi menimpa nilai lama) | Terpenuhi |
| SCD Type 2 | `dim_patient`: `street_address`, `zip_code`, `marital_status`, `residential_zone`, `socioeconomic_tier`, `primary_insurance_provider`, `insurance_policy_id`, `smoker_status` + `effective_date`, `expiry_date`, `is_current` | Terpenuhi |
| 1 orang 1 paket ETL | 5 anggota, 5 paket (ETL-1 s.d. ETL-5), satu paket per anggota | Terpenuhi |
| 1 orang 1 visualisasi | 5 anggota, 5 KPI, 5 visualisasi utama | Terpenuhi |
| 3 jenis visualisasi berbeda | 5 jenis: **line chart** (KPI 1), **bar chart** (KPI 2), **treemap** (KPI 3), **column chart** (KPI 4), **donut chart** (KPI 5) | Terpenuhi |

Pemetaan anggota ke paket ETL dan visualisasi:

| Anggota | Paket ETL | Target tabel | Visualisasi (KPI) | Jenis |
|---|---|---|---|---|
| Sultan Nashira Ariva | ETL-1 | `dim_patient` | KPI 1: jumlah pasien unik per bulan | Line chart |
| Muhammad Shabran | ETL-2 | `dim_department` + `fact_encounter` | KPI 2: rata-rata lama rawat per departemen | Bar chart |
| Ahmad Kevin Malik Zakaria | ETL-3 | `dim_diagnosis` + `fact_clinical` | KPI 3: jumlah kunjungan per kategori penyakit | Treemap |
| Handino Asa Galih R | ETL-4 | `dim_billing_status` + `fact_billing` | KPI 4: total pendapatan tagihan per bulan | Column chart |
| Ghazwan Ababil | ETL-5 | `dim_drug` + `fact_prescription` | KPI 5: total resep per kategori obat | Donut chart |

---

## Cara menjalankan dari nol

Jalankan dari root repositori (MySQL 8, Laragon):

```bash
mysql -uroot < sql/01_create_oltp.sql
mysql -uroot --local-infile=1 < sql/03_load_oltp.sql
mysql -uroot < sql/02_create_dw.sql
# jalankan paket ETL 1..5 (lihat etl_pentaho/), lalu:
mysql -uroot < sql/04_validate.sql
```

Paket 1 sudah lengkap dengan `.ktr`, `.kjb`, log, dan SQL validasinya sendiri di `etl_pentaho/etl_1_dim_patient/` (termasuk `sql/` versi paket 1). 

## Bagian A. Dokumentasi Data Warehouse

### A.1 Dataset sumber

| Sumber CSV | Isi | Jumlah baris |
|---|---|---:|
| `patients.csv` | Data demografis pasien | 5.000 |
| `visits_encounters.csv` | Kunjungan (rawat inap, rawat jalan, gawat darurat) | 13.214 |
| `clinical_details.csv` | Catatan klinis tiap kunjungan | 13.214 |
| `hospital_billing.csv` | Tagihan tiap kunjungan | 13.214 |
| `pharmacy_prescriptions.csv` | Order obat per kunjungan | 26.715 |
| **Total** | | **71.357** |

### A.2 Skema OLTP (`hospital_oltp`)

Data disimpan apa adanya dari lima berkas sumber, belum diagregasi. Riwayat perubahan atribut pasien (alamat, asuransi, dan sejenisnya) tidak dicatat sebagai baris terpisah di OLTP; versi historis baru dibentuk di data warehouse melalui SCD Type 2.

| Tabel | Baris | Kolom | Primary Key | Grain |
|---|---:|---:|---|---|
| `patients` | 5.000 | 21 | `patient_id` | Satu baris per pasien terdaftar |
| `visits_encounters` | 13.214 | 18 | `encounter_id` | Satu baris per kunjungan |
| `clinical_details` | 13.214 | 22 | `clinical_record_id` | Satu baris per catatan klinis |
| `hospital_billing` | 13.214 | 18 | `bill_id` | Satu baris per tagihan |
| `pharmacy_prescriptions` | 26.715 | 16 | `pharmacy_order_id` | Satu baris per order obat |

| Relasi | Kardinalitas | Jumlah baris | Keterangan |
|---|---|---|---|
| `patients` → `visits_encounters` | 1 : N | 5.000 : 13.214 | Satu pasien memiliki 1 sampai 8 kunjungan |
| `visits_encounters` → `clinical_details` | 1 : 1 | 13.214 : 13.214 | `encounter_id` unik di sisi anak |
| `visits_encounters` → `hospital_billing` | 1 : 1 | 13.214 : 13.214 | `encounter_id` unik di sisi anak |
| `visits_encounters` → `pharmacy_prescriptions` | 1 : N | 13.214 : 26.715 | 1 sampai 3 resep per kunjungan, rata-rata 2,02 |
| `visits_encounters` → `visits_encounters` | 1 : N | 8.214 terisi | Rujukan mandiri melalui `previous_encounter_id` |

ERD: [`images/diagram/01_erd_oltp_5_tabel.png`](images/diagram/01_erd_oltp_5_tabel.png)

Skrip: `sql/01_create_oltp.sql` (DDL 5 tabel), `sql/03_load_oltp.sql` (muat 5 CSV; teks `NULL` di CSV diubah menjadi NULL sejati, baris CRLF).

**Keputusan desain OLTP**

- Kunci utama memakai ID natural berformat (`PAT-10001`, `ENC-...`, dan seterusnya) sesuai data sumber; surrogate key baru dibuat di data warehouse.
- `clinical_details` dan `hospital_billing` berelasi satu ke satu ke `visits_encounters`, sedangkan `pharmacy_prescriptions` satu ke banyak karena satu kunjungan bisa menghasilkan lebih dari satu order obat.
- `previous_encounter_id` merujuk ke kunjungan lain pada tabel yang sama untuk menandai rujukan atau kunjungan ulang.
- Kolom tanggal dan waktu tetap bertipe `DATETIME`/`DATE` di OLTP; pembentukan `date_key` dilakukan di ETL.

**Struktur kolom tiap tabel**

<details>
<summary><b>patients</b> (21 kolom)</summary>

| Kolom | Tipe | Kunci / Null | Keterangan dari data |
|---|---|---|---|
| patient_id | VARCHAR(12) | PK | Format PAT-10001 |
| first_name, last_name | VARCHAR(50) |  |  |
| gender | VARCHAR(10) |  | Male 2.486, Female 2.514 |
| date_of_birth | DATE |  | 1932-03-20 sampai 2022-12-25 |
| age | TINYINT |  | 0 sampai 90, dibekukan saat registrasi |
| blood_group | VARCHAR(3) |  | 8 nilai, terbanyak O+ (1.899) |
| marital_status | VARCHAR(15) |  | Married, Single, Divorced, Widowed |
| race_ethnicity | VARCHAR(30) |  | 5 nilai, terbanyak Caucasian (2.966) |
| residential_zone | VARCHAR(12) |  | Urban 2.722, Suburban 1.591, Rural 687 |
| socioeconomic_tier | VARCHAR(10) |  | Middle 2.443, Low 1.450, High 1.107 |
| primary_insurance_provider | VARCHAR(20) |  | 6 nilai, terbanyak BlueCross (1.318) |
| insurance_policy_id | VARCHAR(15) | NULL | 402 kosong, seluruhnya pasien Self-Pay |
| contact_phone | VARCHAR(20) | NULL | 286 kosong |
| emergency_contact_phone | VARCHAR(20) | NULL | 291 kosong |
| street_address | VARCHAR(100) |  | 5.000 nilai unik |
| zip_code | VARCHAR(10) |  | 4.880 nilai unik |
| baseline_bmi | DECIMAL(4,1) | NULL | 297 kosong, 15,0 sampai 45,4 |
| smoker_status | VARCHAR(10) | NULL | 254 kosong, 4 nilai |
| baseline_charlson_comorbidity_index | TINYINT |  | 0 sampai 8, rata-rata 1,97 |
| registration_date | DATE |  | 2021-01-02 sampai 2022-07-05 |

</details>

<details>
<summary><b>visits_encounters</b> (18 kolom)</summary>

| Kolom | Tipe | Kunci / Null | Keterangan dari data |
|---|---|---|---|
| encounter_id | VARCHAR(12) | PK | Format ENC-100001 |
| patient_id | VARCHAR(12) | FK | Ke patients, tidak ada rujukan yatim |
| encounter_type | VARCHAR(12) |  | Outpatient 5.389, Inpatient 4.867, Emergency 2.958 |
| admission_datetime | DATETIME2 |  | 2023-01-01 sampai 2026-02-22 |
| discharge_datetime | DATETIME2 |  | Tidak ada baris dengan keluar sebelum masuk |
| length_of_stay_days | DECIMAL(5,2) |  | 0,15 sampai 34,00, rata-rata 5,76 |
| admission_urgency | VARCHAR(10) |  | Elective 6.423, Emergency 4.244, Urgent 2.547 |
| department | VARCHAR(25) |  | 8 nilai, terbanyak General Medicine (4.918) |
| attending_physician_id | VARCHAR(8) | NULL | 739 kosong, 61 dokter berbeda |
| icu_admitted | BIT |  | 538 kunjungan masuk ICU |
| icu_days | DECIMAL(5,2) |  | 0 sampai 14, konsisten dengan icu_admitted |
| discharge_disposition | VARCHAR(30) | NULL | 705 kosong, 6 nilai terisi |
| news2_acuity_score | TINYINT |  | 0 sampai 18, rata-rata 5,50 |
| revisit_count | SMALLINT |  | Jumlah kunjungan sebelumnya oleh pasien yang sama |
| previous_encounter_id | VARCHAR(12) | FK | Rujukan mandiri, 8.214 terisi |
| days_since_last_discharge | DECIMAL(6,2) | NULL | 1 sampai 320, kosong pada kunjungan pertama |
| readmission_30d | BIT |  | 4.364 kunjungan (33,03%) |
| in_hospital_mortality | BIT |  | 1.334 kunjungan (10,10%) |

</details>

<details>
<summary><b>clinical_details</b> (22 kolom)</summary>

| Kolom | Tipe | Kunci / Null | Keterangan dari data |
|---|---|---|---|
| clinical_record_id | VARCHAR(12) | PK | Format CLN-100001 |
| encounter_id | VARCHAR(12) | FK | Ke visits_encounters, UNIQUE karena relasi satu ke satu |
| patient_id | VARCHAR(12) | FK | Denormalisasi dipertahankan agar sumber mudah diaudit |
| primary_diagnosis_code | VARCHAR(8) |  | 13 kode ICD-10 |
| primary_diagnosis_name | VARCHAR(80) |  | 13 nama, sepadan satu ke satu dengan kode |
| disease_category | VARCHAR(20) |  | 11 kategori |
| disease_severity | VARCHAR(10) |  | Moderate 5.104, Severe 3.436, Mild 3.181, Critical 1.493 |
| secondary_diagnosis_code | VARCHAR(8) | NULL | 11.711 kode berbeda, sebagian kosong |
| systolic_bp_mmhg | DECIMAL(5,2) |  | 68,00 sampai 197,80 |
| diastolic_bp_mmhg | DECIMAL(5,2) |  | 45,00 sampai 120,00 |
| heart_rate_bpm | DECIMAL(5,2) |  | 55,00 sampai 155,00 |
| respiratory_rate_bpm | DECIMAL(4,2) |  | 12,00 sampai 39,20 |
| temperature_celsius | DECIMAL(3,1) |  | 36,0 sampai 40,4 |
| spo2_percent | DECIMAL(4,1) | NULL | 755 kosong, 77,9 sampai 100,0 |
| blood_glucose_mg_dl | DECIMAL(6,2) | NULL | 823 kosong, 65,00 sampai 349,20 |
| serum_creatinine_mg_dl | DECIMAL(4,2) | NULL | 755 kosong, 0,50 sampai 7,50 |
| hemoglobin_g_dl | DECIMAL(4,1) | NULL | 674 kosong, 6,5 sampai 17,5 |
| white_blood_cell_count | DECIMAL(4,1) | NULL | 802 kosong, 3,2 sampai 31,0 |
| primary_procedure_code | VARCHAR(8) |  | 11 kode, dua di antaranya memiliki dua nama |
| primary_procedure_name | VARCHAR(80) |  | 13 nama |
| procedure_complexity | VARCHAR(20) |  | None 5.654, Moderate 3.270, Major 2.612, High 875, Minor 803 |
| hospital_acquired_infection | BIT |  | 362 kasus |

</details>

<details>
<summary><b>hospital_billing</b> (18 kolom)</summary>

| Kolom | Tipe | Kunci / Null | Keterangan dari data |
|---|---|---|---|
| bill_id | VARCHAR(12) | PK | Format BIL-100001 |
| encounter_id | VARCHAR(12) | FK | Ke visits_encounters, UNIQUE karena relasi satu ke satu |
| patient_id | VARCHAR(12) | FK |  |
| billing_date | DATE |  | 2023-01-01 sampai 2026-03-01 |
| room_and_board_charges | DECIMAL(12,2) |  | 250,00 sampai 117.479,27 |
| physician_consultation_charges | DECIMAL(12,2) |  | 280,02 sampai 14.242,89 |
| procedure_surgical_charges | DECIMAL(12,2) |  | 0,00 sampai 59.259,44 |
| laboratory_diagnostic_charges | DECIMAL(12,2) |  | 270,00 sampai 3.257,26 |
| pharmacy_charges | DECIMAL(12,2) |  | 0,29 sampai 27.328,80 |
| gross_total_amount | DECIMAL(12,2) |  | 846,02 sampai 147.313,66, jumlah tepat lima komponen di atas |
| discount_contractual_adjustment | DECIMAL(12,2) | NULL | 776 kosong |
| insurance_covered_amount | DECIMAL(12,2) |  | 0,00 sampai 80.418,61 |
| patient_deductible_copay | DECIMAL(12,2) |  | 30,88 sampai 82.787,40 |
| patient_paid_amount | DECIMAL(12,2) |  | 0,05 sampai 68.773,55 |
| outstanding_balance | DECIMAL(12,2) |  | 0,01 sampai 65.071,11 |
| payment_status | VARCHAR(20) |  | Partial Payment 12.989, Paid in Full 225 |
| claim_status | VARCHAR(30) |  | Approved 10.686, Rejected 1.541, Self-Pay 987 |
| claim_denial_reason | VARCHAR(45) | NULL | 4 alasan penolakan, 11.778 kosong |

</details>

<details>
<summary><b>pharmacy_prescriptions</b> (16 kolom)</summary>

| Kolom | Tipe | Kunci / Null | Keterangan dari data |
|---|---|---|---|
| pharmacy_order_id | VARCHAR(12) | PK | Format RX-1000001 |
| encounter_id | VARCHAR(12) | FK | Ke visits_encounters, 1 sampai 3 resep per kunjungan |
| patient_id | VARCHAR(12) | FK |  |
| ndc_code | VARCHAR(20) |  | 26.715 nilai unik, jadi unik per baris dan bukan per obat |
| drug_name | VARCHAR(60) |  | 41 obat unik, calon business key Dim_Drug |
| therapeutic_class | VARCHAR(35) |  | 31 kelas terapi |
| dosage_form | VARCHAR(25) | NULL | 1.377 baris berisi teks 'NULL', bukan nilai kosong sejati |
| dose_strength | VARCHAR(20) |  | Konsisten satu nilai per obat |
| administration_frequency | VARCHAR(30) |  |  |
| days_supply | SMALLINT |  | 1 sampai 90, total 645.446 hari |
| quantity_dispensed | SMALLINT |  | 1 sampai 360, total 1.185.272 unit |
| unit_cost_usd | DECIMAL(8,2) |  | 0,18 sampai 252,97 |
| total_drug_cost | DECIMAL(12,2) |  | 0,28 sampai 22.383,90, total 18.339.573,32 |
| insurance_covered_drug_cost | DECIMAL(12,2) |  | 0,00 sampai 20.518,29 |
| patient_copay_drug_cost | DECIMAL(12,2) |  | 0,03 sampai 19.780,20 |
| high_risk_medication_flag | BIT |  | 5.465 resep bertanda risiko tinggi |

</details>

### A.3 Penentuan KPI

Setiap KPI dipetakan ke satu visualisasi dan dihitung dari satu tabel fakta.

| No | Pertanyaan bisnis | KPI / metric | Rumus | Dimensi | Fact | Visualisasi |
|---|---|---|---|---|---|---|
| 1 | Berapa pasien berbeda yang dilayani setiap bulan? | Jumlah pasien unik per bulan | `COUNT(DISTINCT patient_key)` | `dim_date` | `fact_encounter` | Line chart |
| 2 | Departemen mana yang paling lama merawat pasien? | Rata-rata lama rawat (Average LOS) per departemen | `AVERAGE(length_of_stay_days)` | `dim_department` | `fact_encounter` | Bar chart |
| 3 | Kategori penyakit apa yang paling banyak ditangani? | Jumlah kunjungan per kategori penyakit | `COUNT(clinical_record_id)` | `dim_diagnosis` | `fact_clinical` | Treemap |
| 4 | Berapa pendapatan tagihan bruto setiap bulan? | Total pendapatan tagihan per bulan | `SUM(gross_total_amount)` | `dim_date` | `fact_billing` | Column chart |
| 5 | Kelas terapi obat apa yang paling banyak diresepkan? | Total resep per kategori obat | `COUNT(pharmacy_order_id)` | `dim_drug` | `fact_prescription` | Donut chart |

**Target SMART**

| KPI | Baseline | Target |
|---|---|---|
| KPI 1 | Rata-rata 756,75 pasien unik per bulan (2023), puncak 1.281 (Juni 2023) | Minimal 817 pasien/bulan (+8%) pada Januari-Maret 2027, penurunan antar bulan tidak lebih dari 10% |
| KPI 2 | Rata-rata RS 5,76 hari; ICU 16,79 hari | ICU turun menjadi maksimal 15,45 hari (-8%) pada Juli-Desember 2027 tanpa menaikkan readmisi 30 hari di atas 33,03% |
| KPI 3 | Respiratory 2.498 kunjungan (18,9% dari 13.214) | Proporsi Respiratory maksimal 17% (2.246 kunjungan) pada Juli-Desember 2027 |
| KPI 4 | Rata-rata 15.933.805,07 per bulan (2023), puncak 25.626.420,15 (Mei 2023) | Minimal 17.208.509,47 per bulan (+8%) pada Januari-Maret 2027 |
| KPI 5 | Cephalosporin Antibiotic 2.115 resep (7,92% dari 26.715) | Maksimal 6,5% (1.736 resep) pada Juli-Desember 2027 |

**Angka acuan untuk memeriksa dashboard**

| Ukuran | Nilai |
|---|---|
| Jumlah pasien, kunjungan, resep | 5.000 pasien, 13.214 kunjungan, 26.715 resep |
| Pendapatan bruto seluruh periode | 246.173.300,89 |
| Rata-rata pendapatan bruto per bulan (2023) | 15.933.805,07 |
| Rata-rata lama rawat seluruh kunjungan / pasien inap | 5,76 hari / 8,94 hari |
| Rata-rata lama rawat ICU | 16,79 hari |
| Pasien unik per bulan (rata-rata 2023, puncak) | 756,75 pasien ; 1.281 pasien (Juni 2023) |
| Kunjungan kategori Respiratory | 2.498 kunjungan (18,9%) |
| Resep kelas Cephalosporin Antibiotic | 2.115 resep (7,92%) |
| Readmisi 30 hari dan mortalitas | 33,03% dan 10,10% |
| Biaya obat terhadap pendapatan bruto | 18.339.573,32 atau 7,45% |

### A.4 Skema data warehouse (star schema, `hospital_dw`)

| Tabel | Tipe | Grain | Relasi ke |
|---|---|---|---|
| `dim_date` | Dimensi (conformed) | 1 baris = 1 hari kalender, 2021-01-01 s.d. 2026-12-31 (2.191 baris) | - |
| `dim_patient` | Dimensi (SCD 0/1/2) | 1 baris = 1 versi pasien | - |
| `dim_department` | Dimensi (SCD 1) | 1 baris = 1 kombinasi departemen, jenis kunjungan, urgensi masuk (48 baris) | - |
| `dim_diagnosis` | Dimensi (SCD 1) | 1 baris = 1 diagnosis (13 baris) | - |
| `dim_billing_status` | Dimensi (SCD 1) | 1 baris = 1 kombinasi status bayar, status klaim, alasan penolakan (9 baris) | - |
| `dim_drug` | Dimensi (SCD 0) | 1 baris = 1 obat, business key `drug_name` (41 baris) | - |
| `fact_encounter` | Fact, accumulating snapshot | 1 baris per kunjungan (13.214) | `dim_patient`, `dim_department`, `dim_diagnosis`, `dim_date` (3 peran tanggal) |
| `fact_clinical` | Fact, transactional | 1 baris per catatan klinis (13.214) | `dim_patient`, `dim_department`, `dim_diagnosis`, `dim_date` |
| `fact_billing` | Fact, transactional | 1 baris per tagihan (13.214) | `dim_patient`, `dim_department`, `dim_diagnosis`, `dim_billing_status`, `dim_date` |
| `fact_prescription` | Fact, transactional | 1 baris per order obat (26.715) | `dim_patient`, `dim_drug`, `dim_date` |

**Kolom utama**

| Tabel | Kolom |
|---|---|
| `dim_date` | `date_key` (PK, YYYYMMDD), `full_date`, `day_name`, `year_num`, `quarter_num`, `month_num`, `month_name`, `is_weekend` |
| `dim_patient` | `patient_key` (PK), `patient_id` (BK), `gender`, `date_of_birth`, `blood_group`, `contact_phone`, `emergency_contact_phone`, `street_address`, `zip_code`, `marital_status`, `residential_zone`, `socioeconomic_tier`, `primary_insurance_provider`, `insurance_policy_id`, `smoker_status`, `race_ethnicity`, `baseline_bmi`, `baseline_charlson_comorbidity_index`, `registration_date`, `effective_date`, `expiry_date`, `is_current`, `last_updated`, `version` |
| `dim_department` | `department_key` (PK), `department`, `encounter_type`, `admission_urgency` |
| `dim_diagnosis` | `diagnosis_key` (PK), `primary_diagnosis_code`, `primary_diagnosis_name`, `disease_category` |
| `dim_billing_status` | `billing_status_key` (PK), `payment_status`, `claim_status`, `claim_denial_reason` |
| `dim_drug` | `drug_key` (PK), `drug_name` (BK), `therapeutic_class`, `dosage_form`, `dose_strength` |
| `fact_encounter` | `encounter_key`, `patient_key`, `department_key`, `diagnosis_key`, `admission_date_key`, `discharge_date_key`, `billing_date_key`, `length_of_stay_days`, `icu_days`, `news2_acuity_score`, `readmission_30d`, `in_hospital_mortality` |
| `fact_clinical` | `clinical_key`, `patient_key`, `department_key`, `diagnosis_key`, `date_key`, `clinical_record_id`, `disease_severity`, `procedure_complexity`, 10 tanda vital dan lab, `hai_flag` |
| `fact_billing` | `billing_key`, `patient_key`, `department_key`, `diagnosis_key`, `billing_status_key`, `billing_date_key`, `bill_id`, `encounter_id`, `room_and_board`, `physician_consultation`, `procedure_surgical`, `laboratory_diagnostic`, `pharmacy_charges`, `gross_total_amount`, `discount_adjustment`, `insurance_covered`, `patient_copay`, `patient_paid`, `outstanding_balance` |
| `fact_prescription` | `patient_key`, `drug_key`, `date_key`, `pharmacy_order_id`, `encounter_id`, `days_supply`, `quantity_dispensed`, `unit_cost_usd`, `total_drug_cost`, `insurance_covered`, `patient_copay`, `high_risk_flag` |

Skrip: `sql/02_create_dw.sql` (DDL 10 tabel + isi `dim_date` 2.191 baris lewat recursive CTE), `sql/04_validate.sql` (jumlah baris, rekonsiliasi, cek SCD).

Star schema digambar satu bintang per fact table supaya tiap garis lurus dan tidak bersilangan:

**a. `fact_encounter` (accumulating snapshot)**

![Star schema fact_encounter](images/diagram/02_star_schema_fact_encounter.png)

**b. `fact_clinical` (transactional)**

![Star schema fact_clinical](images/diagram/03_star_schema_fact_clinical.png)

**c. `fact_billing` (transactional)**

![Star schema fact_billing](images/diagram/04_star_schema_fact_billing.png)

**d. `fact_prescription` (transactional)**

![Star schema fact_prescription](images/diagram/05_star_schema_fact_prescription.png)

Matriks conformed dimension:

| Dimensi | `fact_encounter` | `fact_clinical` | `fact_billing` | `fact_prescription` |
|---|---|---|---|---|
| `dim_date` | Ya (3 peran) | Ya | Ya | Ya |
| `dim_patient` | Ya | Ya | Ya | Ya |
| `dim_department` | Ya | Ya | Ya | - |
| `dim_diagnosis` | Ya | Ya | Ya | - |
| `dim_billing_status` | - | - | Ya | - |
| `dim_drug` | - | - | - | Ya |

**Kebijakan SCD pada `dim_patient`**

| Atribut | SCD | Alasan |
|---|---|---|
| `gender`, `date_of_birth`, `blood_group` | 0 | Fakta biologis yang tidak pernah berubah |
| `contact_phone`, `emergency_contact_phone` | 1 | Nomor berubah saat pasien berganti kontak; histori tidak diperlukan |
| `street_address`, `zip_code`, `marital_status`, `residential_zone`, `socioeconomic_tier`, `primary_insurance_provider`, `insurance_policy_id`, `smoker_status` | 2 | Perubahan alamat, zona, status pernikahan, penanggung biaya, polis, dan status merokok mengubah cara pasien dianalisis sehingga setiap versi disimpan |
| `race_ethnicity`, `baseline_bmi`, `baseline_charlson_comorbidity_index`, `registration_date` | 1 | Atribut baseline saat registrasi; koreksi menimpa nilai lama |

Kolom kendali versi: `effective_date`, `expiry_date`, `is_current`, `last_updated`, dan `version` (khusus step Dimension lookup/update Pentaho). Versi aktif dikenali dari `is_current = 1`; pada implementasi Pentaho `expiry_date` versi aktif diisi `2200-01-01` (konvensi max date step tersebut), sedangkan laporan akademik menulis `NULL`. Keduanya benar dan hanya berbeda alat.

**Bukti SCD Type 0, 1, 2 (paket 1, 16-12-2026)**

- SCD Type 0: `gender`, `date_of_birth`, `blood_group` terkunci pada nilai versi pertama lewat `COALESCE` di query sumber; setelah versi kedua muncul, `gender` pasien `PAT-10001` tetap `Male`.
- SCD Type 1: `contact_phone` baru menimpa baris aktif (punch through) tanpa menambah versi.
- SCD Type 2: perubahan `street_address` menghasilkan 2 baris untuk `PAT-10001`, versi 1 `is_current = 0` dengan `expiry_date` terisi, versi 2 `is_current = 1` dengan alamat baru.
- Log: [`etl_pentaho/etl_1_dim_patient/bukti_scd_pat10001.txt`](etl_pentaho/etl_1_dim_patient/bukti_scd_pat10001.txt)

### A.5 Paket ETL (Pentaho Data Integration)

| Paket | Anggota | File | Sumber → Target | Transformasi utama | KPI | Status |
|---|---|---|---|---|---|---|
| ETL-1 | Sultan Nashira Ariva | `etl_pentaho/etl_1_dim_patient/01_etl_dim_patient.ktr` + `01_run_paket1.kjb` | `hospital_oltp.patients` → `hospital_dw.dim_patient` | Cleaning NULL, Dimension lookup/update dengan SCD 0/1/2 | KPI 1 | Lengkap (ktr, kjb, log, validasi) |
| ETL-2 | Muhammad Shabran | `etl_pentaho/etl_2_dim_department_fact_encounter/02_etl_fact_encounter.ktr` | `visits_encounters.csv` → agregat per departemen → `fact_encounter` | Filter baris valid, Group by `department` untuk `avg_los_days`, `total_encounters`, `readmission_30d_count` | KPI 2 | ktr tersedia |
| ETL-3 | Ahmad Kevin Malik Zakaria | `etl_pentaho/etl_3_fact_clinical/03_etl_fact_clinical.ktr` | `clinical_details` + `visits_encounters` → `dim_diagnosis` + `fact_clinical` | Dimension lookup/update SCD 1 untuk diagnosis, lookup `patient_key`, insert only | KPI 3 | ktr tersedia |
| ETL-4 | Handino Asa Galih R | `etl_pentaho/etl_4_fact_billing/04_etl_fact_billing.ktr` | `hospital_billing` → `dim_billing_status` + `fact_billing` | Combination lookup/update status tagihan, lookup `patient_key`, insert only | KPI 4 | ktr tersedia |
| ETL-5 | Ghazwan Ababil | `etl_pentaho/etl_5_fact_prescription/05_etl_fact_prescription.ktr` | `pharmacy_prescriptions` + `visits_encounters` → `dim_drug` + `fact_prescription` | `dim_drug` SCD 0 dari 41 `drug_name`, lookup `drug_key`, barrier menunggu `dim_drug` selesai, insert only | KPI 5 | ktr tersedia |

Urutan ketergantungan: ETL-1 wajib pertama karena menghasilkan `patient_key`; paket 3, 4, 5 membutuhkan `dim_patient` dan dimensi masing-masing; paket 5 membutuhkan `dim_drug` selesai sebelum lookup `drug_key`.

#### ETL-1: `dim_patient`

Alur: `Table input - patients` -> `If field value is null` -> `Dimension lookup/update - dim_patient`.

| Urutan | Nama step | Tipe | Fungsi |
|---|---|---|---|
| 1 | `Table input - patients` | Table input | Membaca `hospital_oltp.patients` (5.000 baris) dan mengunci atribut SCD 0 lewat `COALESCE` dengan baris aktif `dim_patient` |
| 2 | `If field value is null` | If field value is null | `insurance_policy_id` -> `Self-Pay` (402), `contact_phone` -> `Not Provided` (286), `emergency_contact_phone` -> `Not Provided` (291), `smoker_status` -> `Unknown` (254); `baseline_bmi` dibiarkan NULL (297) |
| 3 | `Dimension lookup/update - dim_patient` | Dimension lookup/update | Business key `patient_id`, surrogate `patient_key`; Insert (SCD 2) untuk 8 atribut alamat/segmen, Punch through (SCD 1) untuk dua nomor telepon, Last version `is_current` |
| 4 | Job `01_run_paket1.kjb` | Job | Menghapus baris placeholder `Unknown` (`patient_id IS NULL`) yang selalu dibuat step Dimension lookup/update saat inisialisasi |

![Alur paket 1](images/etl/01_alur_paket1_dim_patient.png)

*Gambar: alur paket 1 (dim_patient).*

#### ETL-2: `dim_department` + `fact_encounter`

Berkas transformasi: `etl_pentaho/etl_2_dim_department_fact_encounter/02_etl_fact_encounter.ktr`.

| Urutan | Nama step | Tipe | Fungsi |
|---|---|---|---|
| 1 | `CSV file input` | CSV file input | Membaca `visits_encounters.csv` (13.214 baris) |
| 2 | `Select values` | Select values | Mengambil `encounter_id`, `department`, `length_of_stay_days`, `readmission_30d`, `admission_datetime` |
| 3 | `Filter rows` | Filter rows | Menyaring `length_of_stay_days IS NOT NULL AND department IS NOT NULL` |
| 4 | `Sort rows` | Sort rows | Mengurutkan berdasarkan `department` |
| 5 | `Group by` | Group by | Group `department`; agregat `avg_los_days` (AVERAGE `length_of_stay_days`), `total_encounters` (COUNT_ANY `encounter_id`), `readmission_30d_count` (SUM `readmission_30d`) |
| 6 | `Text file output` | Text file output | Menulis hasil agregat (berkas ber-header, pemisah titik koma) sebagai berkas antara |

![Alur paket 2](images/etl/02_alur_paket2_dim_department.png)

*Gambar: alur paket 2 (`02_etl_fact_encounter.ktr`).*

#### ETL-3: `dim_diagnosis` + `fact_clinical`

Membaca `clinical_details` yang digabung dengan `visits_encounters` untuk memperoleh tanggal admisi. `Dimension lookup/update` memuat 13 diagnosis ke `dim_diagnosis` dengan perlakuan SCD Type 1, lalu `Lookup patient_key` mengambil kunci pasien, dan `fact_clinical` dimuat insert only (13.214 baris, idempoten).

![Alur paket 3](images/etl/03_alur_paket3_fact_clinical.png)

#### ETL-4: `dim_billing_status` + `fact_billing`

Membaca `hospital_billing`, membentuk `dim_billing_status` (9 kombinasi, SCD Type 1) lewat `Combination lookup/update`, mengambil `patient_key`, lalu memuat 13.214 baris ke `fact_billing` insert only.

![Alur paket 4](images/etl/04_alur_paket4_fact_billing.png)

#### ETL-5: `dim_drug` + `fact_prescription`

Dua alur beriringan: alur bawah membentuk `dim_drug` dari 41 `drug_name` (SCD Type 0, business key `drug_name`; `dosage_form` teks `'NULL'` pada 1.377 baris dinetralkan lebih dulu), alur atas membaca `pharmacy_prescriptions` + tanggal admisi, lookup `patient_key`, menunggu `dim_drug` selesai sebelum lookup `drug_key`, lalu memuat 26.715 baris ke `fact_prescription` insert only.

![Alur paket 5](images/etl/05_alur_paket5_fact_prescription.png)

#### Validasi hasil ETL

| Tabel DW | Target baris |
|---|---:|
| `dim_date` | 2.191 |
| `dim_patient` | 5.000 |
| `dim_department` | 48 |
| `dim_diagnosis` | 13 |
| `dim_billing_status` | 9 |
| `dim_drug` | 41 |
| `fact_encounter` | 13.214 |
| `fact_clinical` | 13.214 |
| `fact_billing` | 13.214 |
| `fact_prescription` | 26.715 |

Rekonsiliasi OLTP vs DW: gross billing 246.173.300,89; total drug cost 18.339.573,32; rata-rata LOS 5,76 hari.

Status uji: paket 1 sudah lolos load awal 5.000 baris, idempotency (re-run tetap 5.000), cleaning NULL, dan tes SCD pada `PAT-10001`.

### A.6 Dashboard dan pembagian tugas

Dashboard Power BI terdiri dari 5 halaman, satu halaman untuk satu KPI, dengan media dan slicer berbeda per halaman (rincian di Bagian B). Paket ETL tiap anggota tercantum pada tabel A.5, visualisasi tiap anggota pada tabel B.7.

---

## Bagian B. Dashboard Power BI (`powerbi/Hospital_DW_Dashboard.pbix`)

### B.1 Model data

Sepuluh tabel dihubungkan pada Model View dengan arah satu ke banyak dari setiap dimensi ke tabel fakta, tanpa relasi fakta ke fakta. `dim_date` dan `dim_patient` menjadi conformed dimension. Pada `fact_encounter` hanya relasi ke `admission_date_key` yang aktif; relasi ke `discharge_date_key` dan `billing_date_key` tidak aktif dan diaktifkan lewat `USERELATIONSHIP` bila diperlukan.

![Model View Power BI](images/diagram/06_powerbi_model_view.png)

*Gambar: Model View sepuluh tabel dan tabel Measures pada Power BI.*

### B.2 Halaman 1: Jumlah pasien unik per bulan (KPI 1)

*Penanggung jawab: Sultan Nashira Ariva (244107020187)*

![Dashboard KPI 1](images/diagram/07_kpi1_pasien_unik_per_bulan.png)

| Elemen | Jenis | Field |
|---|---|---|
| Grafik utama | Line chart | Sumbu X `dim_date[YearMonth]`; sumbu Y measure `Unique Patients` = `DISTINCTCOUNT(fact_encounter[patient_key])` |
| Garis acuan | Constant line | Target 817 dan baseline 757 |
| Filter | Slicer | `dim_date[year_num]` (2023) |

### B.3 Halaman 2: Rata-rata lama rawat per departemen (KPI 2)

*Penanggung jawab: Muhammad Shabran (244107020112)*

![Dashboard KPI 2](images/diagram/08_kpi2_avg_los_per_departemen.png)

| Elemen | Jenis | Field |
|---|---|---|
| Grafik utama | Bar chart horizontal | Sumbu Y `dim_department[department]`; sumbu X measure `Avg LOS (Days)` = `AVERAGE(fact_encounter[length_of_stay_days])`; urut menurun |

### B.4 Halaman 3: Jumlah kunjungan per kategori penyakit (KPI 3)

*Penanggung jawab: Ahmad Kevin Malik Zakaria (244107020125)*

![Dashboard KPI 3](images/diagram/09_kpi3_kunjungan_per_kategori_penyakit.png)

| Elemen | Jenis | Field |
|---|---|---|
| Grafik utama | Treemap | Kategori `dim_diagnosis[disease_category]`; nilai measure `Total Clinical Visits` = `COUNTROWS(fact_clinical)` |
| Slicer | 3 buah | `dim_patient[primary_insurance_provider]`, `fact_clinical[disease_severity]`, `dim_date[year_num]` |

### B.5 Halaman 4: Total pendapatan tagihan per bulan (KPI 4)

*Penanggung jawab: Handino Asa Galih R (244107020237)*

![Dashboard KPI 4](images/diagram/10_kpi4_pendapatan_tagihan_per_bulan.png)

| Elemen | Jenis | Field |
|---|---|---|
| Grafik utama | Clustered column chart | Sumbu X `dim_date[month_name]`; seri `dim_date[year_num]`; nilai measure `Total Revenue` = `SUM(fact_billing[gross_total_amount])` |

### B.6 Halaman 5: Total resep per kategori obat (KPI 5)

*Penanggung jawab: Ghazwan Ababil (244107020151)*

![Dashboard KPI 5](images/diagram/11_kpi5_resep_per_kelas_terapi.png)

| Elemen | Jenis | Field |
|---|---|---|
| Grafik utama | Donut chart | Legend `dim_drug[therapeutic_class]`; nilai measure `Total Prescriptions` = `COUNTROWS(fact_prescription)`; filter Top 8 kelas terapi |
| Label | Data labels | Nilai dan persentase terhadap delapan kelas yang ditampilkan (12 ribu resep) |

Catatan: persentase pada donut dihitung terhadap Top 8 yang ditampilkan, sedangkan angka 7,92% pada Bagian A.3 adalah pangsa Cephalosporin terhadap seluruh 26.715 resep.

### B.7 Ringkasan visual per halaman

| Halaman | Judul | Anggota | Visual utama | Measure / agregasi |
|---|---|---|---|---|
| 1 | Jumlah pasien unik per bulan | Sultan Nashira Ariva | Line chart | `DISTINCTCOUNT(fact_encounter[patient_key])` |
| 2 | Rata-rata lama rawat per departemen | Muhammad Shabran | Bar chart | `AVERAGE(fact_encounter[length_of_stay_days])` |
| 3 | Jumlah kunjungan per kategori penyakit | Ahmad Kevin Malik Zakaria | Treemap | `COUNTROWS(fact_clinical)` |
| 4 | Total pendapatan tagihan per bulan | Handino Asa Galih R | Column chart | `SUM(fact_billing[gross_total_amount])` |
| 5 | Total resep per kategori obat | Ghazwan Ababil | Donut chart | `COUNTROWS(fact_prescription)`, Top 8 |

---

## Files

```text
Hospital_Data_Warehouse_BI/
├── README.md
├── .gitattributes
├── data/                                 5 CSV OLTP (71.357 baris)
├── docs/
│   ├── Kelompok5_KPI_OLTP_Star_Schema_Minggu15.pdf
│   └── Kelompok5_KPI_OLTP_Star_Schema_Minggu15.docx
├── etl_pentaho/
│   ├── etl_1_dim_patient/                ktr, kjb, bat, log, bukti SCD, README paket 1, sql/ paket 1
│   ├── etl_2_dim_department_fact_encounter/   02_etl_fact_encounter.ktr, README
│   ├── etl_3_fact_clinical/              03_etl_fact_clinical.ktr
│   ├── etl_4_fact_billing/               04_etl_fact_billing.ktr
│   └── etl_5_fact_prescription/          05_etl_fact_prescription.ktr
├── images/
│   ├── diagram/                          ERD, 4 star schema, Model View, 5 visual KPI
│   └── etl/                              gambar alur paket 1-5
├── powerbi/
│   └── Hospital_DW_Dashboard.pbix
└── sql/
    ├── 01_create_oltp.sql                DDL 5 tabel OLTP (95 kolom)
    ├── 02_create_dw.sql                  DDL 10 tabel DW + isi dim_date 2.191 baris
    ├── 03_load_oltp.sql                  muat 5 CSV ke hospital_oltp
    └── 04_validate.sql                   jumlah baris + rekonsiliasi + cek SCD
```
