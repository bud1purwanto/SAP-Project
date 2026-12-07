# Regresi & performa DEV: CR TRDK924983 (7 Des 2026)

CR **TRDK924983** / task **TRDK924984**, "AB - Update ZQM002 case tuning performance and smartforms" (status D, modifiable, owner TRSTDEV).

> **Matrix lengkap ada di `MATRIX_REGRESI_PERF_20261207.md`.** Isinya waktu GET_DATA murni before/after per DO, status per skenario, dan detail nilai per MIC. Kesimpulan: regresi OK, GET_DATA total 24 DO 31,8 → 20,2 dtk (−36%).

## 1. Objek di CR
| Pos | Objek | Isi DEV vs acuan | Status |
|---|---|---|---|
| 1 | R3TR PROG **ZQMI_COA_F01** | Sama dengan sandbox-new (compare_servers: tidak ada beda). Beda dengan DEV sebelumnya hanya di patch perf cache JR/SR + CABN + rata-rata SR | Terikat (lock X) |
| 2 | R3TR SSFO **ZQMF_COA** | Sama dengan kandidat `ZQMF_COA_kop45p1_candidate.xml` (beda hanya DEVCLASS ZTRD) | Terikat (lock X) |
| 3 | R3TR SSFO **ZQMF_COA_EXPORT** | Sama dengan kandidat `ZQMF_COA_EXPORT_kop45p1_candidate.xml` (beda hanya DEVCLASS dan FIRSTDATE) | Terikat (lock X) |

ZQMI_COA_TOP, F02, dan ALV di DEV tidak berubah. SSST ZQMF_COA tidak ikut CR, dan memang tidak diubah. TADIR ketiga objek: package ZTRD.

## 2. Regresi data (24 DO skenario §0.1 + PERF-DO-BESAR 6288)
Harness subroutine pool dijalankan di DEV client 130 (read-only).
- **before** = DEV sebelum patch (`ZQMI_COA_F01_Development AIX_now20261207.abap`, 16:20)
- **after** = source DEV sekarang (`*_after20261207.abap`)

| Uji | Baris output | before vs after | Ulang (run 1 vs 2) |
|---|---|---|---|
| ZQM002 GET_DATA (VBELN, MATNR, CHK, NUM, MIC, Value, Lot) | 285 | **0 beda** | 0 beda |
| ZQM003 (GET_DATA + RPT_FILTER + RPT_BUILD: VBELN, POSNR, CHARG, MIC, Value) | 33.303 | **0 beda** | 0 beda |

ZQM002 after juga identik dengan `perf_srjr_20261207/MT_orig.txt` (program lama, 16:22).

### Compare dengan acuan aktif
| Pembanding | Baris sama | Beda | Keterangan |
|---|---|---|---|
| `MT_20261127_dev_after_rollback_micver.txt` (acuan aktif, 23 DO) | 241/247 | 6 | DO 6234: PCADELMD 75 → 0, PCADELTD 110 → 0, PCADSHTD 0.43 → 0.81, PCADTSMD 17.5 → 0.00, PCADTSTD 22.5 → 0.00 (lot `040000020662`). DO 6270: PAABTH00 20.99 → 20.53 (lot `040000020867`). **Perubahan data override ZLOG_COA, diabaikan.** Override DO 6234 (05.11) sudah tidak ada di ZLOG_COA, jadi nilai kembali asli. DO 6270 punya override baru PAABTH00 = 20.53 (TRST-AISYAH, 01.12.2026). Beda ini juga ada di program before. Dicatat di docs §0.6.1 |
| `MT_20261207_dev_after_perf_cache.txt` (run sesi lain 17:35, 23 DO) | 247/247 | 0 | File ini tidak memuat DO 6288; DO 6288 (38 baris) hanya ada di run ini |

### Nilai asli tanpa override ZLOG_COA (`QM_CMICMIT`)
Harness `hq_before.abap`/`hq_after.abap` mencetak nilai inspeksi asli (sebelum override) dan limit per MIC. Output: `Q_before.txt`, `Q_after.txt`.

| Pembanding | MIC | Sama | Beda |
|---|---|---|---|
| Before vs after (24 DO) | 285 | 285 | **0** |
| After vs acuan nilai asli 30 Nov `../test_perf_20261130/reg23_value_asli_dev.txt` (23 DO; kolom nilai asli, Lower, Upper) | 247 | 247 | **0** |

Yang berbeda hanya kolom nilai setelah override (`CMICMIT`), yaitu DO 6234 (5 MIC) dan DO 6270 (PAABTH00), sesuai perubahan ZLOG_COA di atas. Kesimpulan: tanpa override, semua data regresi sama.

Raw after disimpan sebagai `../MT_20261207_dev_after_perfsrjr.txt`. Baris riwayat sudah ditambahkan di `docs/STANDAR_SKENARIO_TESTING_COA.md` §0.5.

## 3. Performa (rata-rata 2 run, before dan after dijalankan bergantian)
Waktu ini adalah waktu ujung ke ujung per RFC. Sekitar ±0,65 dtk di dalamnya adalah overhead install/generate harness, bukan waktu program.

| DO | ZQM002 before (dtk) | ZQM002 after (dtk) | Selisih | ZQM003 before (dtk) | ZQM003 after (dtk) | Selisih |
|---|--:|--:|--:|--:|--:|--:|
| 0085006234 | 0.76 | 0.69 | -0.07 | 0.76 | 0.89 | +0.12 |
| 0085006235 | 1.37 | 0.76 | -0.61 | 1.35 | 0.95 | -0.40 |
| 0085006240 | 5.35 | 0.85 | -4.50 | 5.32 | 1.21 | -4.11 |
| 0085006241 | 1.43 | 0.80 | -0.63 | 1.33 | 1.08 | -0.24 |
| 0085006242 | 0.76 | 0.69 | -0.07 | 0.75 | 0.81 | +0.06 |
| 0085006243 | 3.20 | 0.76 | -2.44 | 3.18 | 0.94 | -2.24 |
| 0085006244 | 1.06 | 0.69 | -0.37 | 1.20 | 0.85 | -0.35 |
| 0085006245 | 1.43 | 0.71 | -0.71 | 1.40 | 0.90 | -0.51 |
| 0085006270 | 1.02 | 0.74 | -0.28 | 1.04 | 0.78 | -0.26 |
| 0085006271 | 1.12 | 0.75 | -0.37 | 1.16 | 0.76 | -0.40 |
| 0085006272 | 1.51 | 0.81 | -0.70 | 1.65 | 0.78 | -0.87 |
| 0085006276 | 0.87 | 0.74 | -0.13 | 1.19 | 0.85 | -0.34 |
| 0085006277 | 0.91 | 0.79 | -0.13 | 1.25 | 0.79 | -0.46 |
| 0085006278 | 1.13 | 1.06 | -0.08 | 1.35 | 1.08 | -0.28 |
| 0085006279 | 0.83 | 0.75 | -0.08 | 1.04 | 0.74 | -0.30 |
| 0085006280 | 1.04 | 0.88 | -0.16 | 1.17 | 0.88 | -0.29 |
| 0085006281 | 0.70 | 0.66 | -0.04 | 0.90 | 0.64 | -0.26 |
| 0085006282 | 0.93 | 0.82 | -0.11 | 1.16 | 0.82 | -0.34 |
| 0085006284 | 1.25 | 0.85 | -0.41 | 1.36 | 0.88 | -0.48 |
| 0085006285 | 0.69 | 0.67 | -0.02 | 0.86 | 0.66 | -0.20 |
| 0085006286 | 0.80 | 0.66 | -0.13 | 0.89 | 0.73 | -0.15 |
| 0085003757 | 0.69 | 0.70 | +0.00 | 0.90 | 0.67 | -0.23 |
| 0085003759 | 1.12 | 0.70 | -0.42 | 1.23 | 1.22 | -0.01 |
| 0085006288 | 18.34 | 17.96 | -0.37 | 23.10 | 22.62 | -0.48 |
| **Total 24 DO** | **48.3** | **35.5** | **-12.8** | **55.5** | **42.5** | **-13.0** |

- Turun paling banyak di DO rantai converting/multi-level: **6240** (5,35 → 0,85 dtk) dan **6243** (3,20 → 0,76 dtk). DO lain turun sedikit atau sama.
- DO 6288 (2.300 batch, tanpa rantai SS) hampir sama. Waktunya didominasi bagian lain GET_DATA, bukan trace JR/SR.
- Kasus PRD (DO 0085462027/28, SS multi-level, 302–504 dtk) tidak ada datanya di DEV. Ukur ulang dengan SAT di PRD setelah CR naik.

## 4. Smart Form di DEV (render langsung dari DEV, data dummy)
| Form | Data | Hal. 1: mulai | Hal. 1: baris MIC | Hal. 2: mulai | Hal. 2: baris MIC |
|---|---|---|---|---|---|
| ZQMF_COA | 1 MIC | 172,6 pt (6,09 cm) | 1 | - | - |
| ZQMF_COA | 60 MIC | 172,6 pt | 30 | 46,4 pt (1,64 cm) | 30 |
| ZQMF_COA_EXPORT | 1 MIC | 172,6 pt (6,09 cm) | 1 | - | - |
| ZQMF_COA_EXPORT | 60 MIC | 172,6 pt | 33 | 46,4 pt (1,64 cm) | 27 |

Hasilnya sama dengan render sandbox: kop 4,5 cm hanya di halaman 1. PDF ada di folder ini (`*_dev_after_*.pdf`). Cetak lewat GUI dengan DO asli belum dilakukan.

## Catatan
- Draf GLPI `../GLPI_PERMINTAAN_CR_ZQM002_PERF_SMARTFORM_20261207.html` masih menyebut "window MAIN 1,5 → 6,0 cm, tinggi 25,5 → 21,0 cm". Yang terpasang sekarang adalah template %KOP45 4,5 cm di awal MAIN (window tetap 1,5 / 25,5 cm, kop hanya di halaman 1).

## File
`h_before.abap`, `h_after.abap` (ZQM002), `ha_before.abap`, `ha_after.abap` (ZQM003), `MT_*.txt`, `ALV_*.txt`, `*.time`, `tabel_waktu.md`, `run_timed.sh`.
