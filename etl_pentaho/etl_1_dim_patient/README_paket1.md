# Paket 1 ETL - dim_patient (Pentaho Data Integration / Spoon)

Final Project BI - Layanan Rumah Sakit. Paket ini mengisi `hospital_dw.dim_patient`
dari `hospital_oltp.patients` dengan SCD Type 0, 1, dan 2.

## Isi folder

```text
hospital_etl/
├── data/patients.csv                  CSV sumber (5.000 baris)
├── sql/
│   ├── 01_create_oltp.sql             buat database + tabel hospital_oltp.patients
│   ├── 02_create_dw.sql               buat database + tabel hospital_dw.dim_patient
│   ├── 03_load_oltp_patients.sql      LOAD DATA LOCAL INFILE ke hospital_oltp.patients
│   └── 04_validate_paket1.sql         query validasi (jumlah baris, NULL, SCD)
├── pentaho/
│   ├── 01_etl_dim_patient.ktr         transformasi utama (3 step)
│   ├── 01_run_paket1.kjb              job: jalankan .ktr lalu bersihkan baris Unknown
│   ├── run_paket1.bat                 jalankan job lewat Kitchen (headless)
│   └── run_paket1_ktr_only.bat        jalankan .ktr saja lewat Pan (headless)
├── logs/                              log eksekusi + bukti hasil validasi
└── scripts/                           generator .ktr/.kjb (build_ktr_paket1.py, build_kjb_paket1.py)
```

## Urutan menjalankan dari nol

```bash
mysql -uroot < sql/01_create_oltp.sql
mysql -uroot < sql/02_create_dw.sql
mysql -uroot --local-infile=1 < sql/03_load_oltp_patients.sql
```

Catatan: `LOAD DATA LOCAL INFILE` butuh `local_infile = ON` di server MySQL
(`SET GLOBAL local_infile = 1;` sekali saja).

Lalu jalankan ETL, pilih salah satu:

- **Spoon (GUI):** buka `pentaho/01_run_paket1.kjb`, klik Run.
  Untuk melihat isi transformasi: buka `pentaho/01_etl_dim_patient.ktr`.
- **Headless:** `pentaho\run_paket1.bat` (Kitchen), atau
  `pentaho\run_paket1_ktr_only.bat` (Pan, tanpa pembersihan baris Unknown).

Koneksi database ada di `~/.kettle/shared.xml`: `conn_oltp` -> `hospital_oltp`,
`conn_dw` -> `hospital_dw`.

## Alur transformasi `01_etl_dim_patient.ktr`

```text
Table input - patients  ->  If field value is null  ->  Dimension lookup/update - dim_patient
```

1. **Table input - patients** (conn_oltp)

   ```sql
   SELECT p.patient_id, p.first_name, p.last_name,
          COALESCE(d.gender, p.gender)               AS gender,
          COALESCE(d.date_of_birth, p.date_of_birth) AS date_of_birth,
          COALESCE(d.blood_group, p.blood_group)     AS blood_group,
          p.marital_status, ..., p.registration_date
   FROM hospital_oltp.patients p
   LEFT JOIN hospital_dw.dim_patient d
          ON d.patient_id = p.patient_id AND d.is_current = 1
   ```

   Join ke versi aktif DW dipakai untuk mengunci SCD Type 0: setelah baris pertama
   ada, nilai `gender`, `date_of_birth`, `blood_group` diambil dari versi pertama,
   bukan dari OLTP. Run pertama (DW kosong) memakai nilai OLTP.

2. **If field value is null** (mode *select fields*, bukan per tipe)

   | Field | Pengganti |
   |---|---|
   | `insurance_policy_id` | `Self-Pay` |
   | `contact_phone` | `Not Provided` |
   | `emergency_contact_phone` | `Not Provided` |
   | `smoker_status` | `Unknown` |

   `baseline_bmi` sengaja dibiarkan NULL (297 baris).

3. **Dimension lookup/update - dim_patient** (conn_dw)

   | Pengaturan | Nilai |
   |---|---|
   | Business key | `patient_id` |
   | Technical key | `patient_key` (auto increment) |
   | Version field | `version` |
   | Date range | `effective_date` - `expiry_date`, start date alternative = system date |
   | Insert (SCD 2) | `street_address`, `zip_code`, `marital_status`, `residential_zone`, `socioeconomic_tier`, `primary_insurance_provider`, `insurance_policy_id`, `smoker_status`, dan atribut statis lain |
   | Punch through (SCD 1) | `contact_phone`, `emergency_contact_phone` |
   | Last version | `is_current` |
   | Date of last insert or update | `last_updated` |

   `gender`, `date_of_birth`, `blood_group` di-set *Insert* (ikut versi baru) tetapi
   nilainya sudah dikunci oleh `COALESCE` di step 1, jadi tidak pernah berubah.

## Dua hal khas Pentaho yang perlu dijelaskan saat presentasi

1. **Baris placeholder "Unknown".** Step `Dimension lookup/update` selalu menyisipkan
   satu baris `(patient_key = 1, version = 1)` saat inisialisasi (tidak ada opsi untuk
   mematikannya di PDI 10.2). Job `01_run_paket1.kjb` menghapusnya setelah transformasi
   selesai: `DELETE FROM hospital_dw.dim_patient WHERE patient_id IS NULL`.
   Karena itu `patient_id`, `effective_date`, `expiry_date` dibuat NULLABLE di DDL.
2. **`expiry_date` versi aktif = `2200-01-01`, bukan NULL.** Step lookup memakai syarat
   `tanggal_stream < expiry_date`; kalau diisi NULL, baris aktif tidak pernah ketemu dan
   setiap run akan menambah versi baru. `2200-01-01` adalah konvensi "max date" standar
   data warehouse. Versi aktif dikenali dari `is_current = 1`.
   (Stored procedure SQL di panduan memakai `expiry_date NULL`; keduanya benar, beda alat.)

## Bukti verifikasi (16-12-2026)

| Uji | Hasil |
|---|---|
| Load awal | 5.000 baris masuk, 0 error (`logs/paket1_job.log`) |
| Cleaning NULL | 402 `Self-Pay`, 286 `contact_phone` + 291 `emergency_contact_phone` = `Not Provided`, 254 `smoker_status` = `Unknown`; `baseline_bmi` tetap 297 NULL |
| Re-run (idempotency) | jumlah baris tetap 5.000, tidak ada versi baru |
| Tes SCD pada `PAT-10001` | 2 baris: versi 1 `is_current = 0`, `expiry_date` terisi; versi 2 `is_current = 1`, alamat baru, `gender` tetap `Male`, `contact_phone` baru menimpa kedua baris (`logs/bukti_scd_pat10001.txt`) |
| Validasi akhir | 5.000 baris, 5.000 `is_current = 1`, 5.000 pasien unik (`logs/validasi_paket1.txt`) |
