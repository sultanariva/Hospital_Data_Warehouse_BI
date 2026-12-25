# ETL-2: dim_department + fact_encounter

Penanggung jawab: Muhammad Shabran (244107020112)

| File | Isi |
|---|---|
| `02_etl_fact_encounter.ktr` | Transformasi agregat per departemen dari `visits_encounters.csv` |

## Alur `02_etl_fact_encounter.ktr`

`CSV file input` (visits_encounters.csv) -> `Select values` -> `Filter rows` -> `Sort rows` -> `Group by` -> `Text file output`

| Urutan | Step | Tipe | Fungsi |
|---|---|---|---|
| 1 | `CSV file input` | CsvInput | Membaca `visits_encounters.csv` (13.214 baris) |
| 2 | `Select values` | SelectValues | Mengambil `encounter_id`, `department`, `length_of_stay_days`, `readmission_30d`, `admission_datetime` |
| 3 | `Filter rows` | FilterRows | Menyaring `length_of_stay_days IS NOT NULL AND department IS NOT NULL` |
| 4 | `Sort rows` | SortRows | Mengurutkan berdasarkan `department` |
| 5 | `Group by` | GroupBy | Group `department`, agregat `avg_los_days` (AVERAGE `length_of_stay_days`), `total_encounters` (COUNT_ANY `encounter_id`), `readmission_30d_count` (SUM `readmission_30d`) |
| 6 | `Text file output` | TextFileOutput | Menulis hasil agregat (CSV titik koma, ber-header) sebagai berkas antara |

Gambar alur: `../../images/etl/02_alur_paket2_dim_department.png`
