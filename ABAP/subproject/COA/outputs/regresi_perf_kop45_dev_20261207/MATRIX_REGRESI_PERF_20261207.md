# Matrix regresi & performa: CR TRDK924983 di DEV (7 Des 2026)

CR **TRDK924983** / task **TRDK924984**: `ZQMI_COA_F01` (perf cache trace JR/SR + CABN + rata-rata SR) dan SSFO `ZQMF_COA` / `ZQMF_COA_EXPORT` (kop 4,5 cm halaman 1). Uji di Development AIX client 130, lewat harness subroutine pool. Program DEV tidak diubah oleh uji ini.

- **Before** = `ZQMI_COA_F01` DEV sebelum patch (`ZQMI_COA_F01_Development AIX_now20261207.abap`).
- **After** = source DEV sekarang, setelah deploy user (`*_after20261207.abap`).
- 24 DO = 23 DO skenario §0.1 + PERF-DO-BESAR 0085006288.

## 1. Kesimpulan

**Regresi OK.** Tidak ada data yang berubah karena CR ini, dan waktu proses lebih cepat.

| Cek | Jumlah | Sama | Beda | Hasil |
|---|--:|--:|--:|---|
| ZQM002 nilai tercetak (Value, MIC, urutan, lot), before vs after | 285 | 285 | 0 | OK |
| ZQM002 nilai asli tanpa override + Lower/Upper Limit, before vs after | 285 | 285 | 0 | OK |
| ZQM003 per roll (DO, item, batch, MIC, Value), before vs after | 33303 | 33303 | 0 | OK |
| Nilai asli + limit vs acuan nilai asli 30 Nov (23 DO) | 247 | 247 | 0 | OK |
| Waktu GET_DATA total 24 DO (dtk) | before 31.8 | after 20.2 | -11.6 | Lebih cepat 36% |

Catatan override: dibanding acuan 27 Nov (nilai **setelah** override ZLOG_COA), ada 6 beda. DO 6234 punya 5 MIC yang override-nya (05.11) sudah tidak ada di ZLOG_COA, dan DO 6270 PAABTH00 dapat override baru 20.53 (01.12). Ini perubahan data, bukan efek CR. Beda yang sama juga muncul di program before, sudah dicatat di §0.6.1 dan diabaikan.

## 2. Matrix performa before vs after

- **GET_DATA** = waktu murni `PERFORM GET_DATA` (GET RUN TIME di dalam SAP), rata-rata 2 run.
- **ZQM002 / ZQM003 ujung ke ujung** = waktu satu panggilan RFC (install + generate harness ±0,65 dtk + GET_DATA + output), rata-rata 2 run.
- Before dan after dijalankan bergantian di DEV pada jam yang sama.

| Skenario | DO | GET_DATA before (dtk) | GET_DATA after (dtk) | Selisih | % | ZQM002 E2E before | ZQM002 E2E after | ZQM003 E2E before | ZQM003 E2E after |
|---|---|--:|--:|--:|--:|--:|--:|--:|--:|
| L-QM01, L-QM15 | 0085006234 | 0.082 | 0.074 | -0.009 | -11% | 0.76 | 0.69 | 0.76 | 0.89 |
| L-QM02 | 0085006235 | 0.684 | 0.146 | -0.538 | -79% | 1.37 | 0.76 | 1.35 | 0.95 |
| L-QM03 | 0085006240 | 4.696 | 0.239 | -4.458 | -95% | 5.35 | 0.85 | 5.32 | 1.21 |
| L-QM04 | 0085006241 | 0.676 | 0.180 | -0.496 | -73% | 1.43 | 0.80 | 1.33 | 1.08 |
| L-QM05, L-QM06 | 0085006242 | 0.125 | 0.057 | -0.068 | -55% | 0.76 | 0.69 | 0.75 | 0.81 |
| L-QM07, L-QM08 | 0085006243 | 2.544 | 0.160 | -2.383 | -94% | 3.20 | 0.76 | 3.18 | 0.94 |
| L-QM09 | 0085006244 | 0.418 | 0.083 | -0.335 | -80% | 1.06 | 0.69 | 1.20 | 0.85 |
| L-QM10 | 0085006245 | 0.757 | 0.107 | -0.650 | -86% | 1.43 | 0.71 | 1.40 | 0.90 |
| L-QM11 | 0085006270 | 0.386 | 0.145 | -0.240 | -62% | 1.02 | 0.74 | 1.04 | 0.78 |
| L-QM12 | 0085006271 | 0.359 | 0.132 | -0.227 | -63% | 1.12 | 0.75 | 1.16 | 0.76 |
| L-QM13 | 0085006272 | 0.785 | 0.166 | -0.620 | -79% | 1.51 | 0.81 | 1.65 | 0.78 |
| ML-QM01 | 0085006276 | 0.257 | 0.115 | -0.142 | -55% | 0.87 | 0.74 | 1.19 | 0.85 |
| ML-QM02 | 0085006277 | 0.296 | 0.154 | -0.142 | -48% | 0.91 | 0.79 | 1.25 | 0.79 |
| ML-QM03 | 0085006278 | 0.492 | 0.433 | -0.059 | -12% | 1.13 | 1.06 | 1.35 | 1.08 |
| ML-QM04 | 0085006279 | 0.199 | 0.124 | -0.076 | -38% | 0.83 | 0.75 | 1.04 | 0.74 |
| AL-STRUKTUR | 0085006280 | 0.385 | 0.288 | -0.097 | -25% | 1.04 | 0.88 | 1.17 | 0.88 |
| AL-MIXED | 0085006281 | 0.035 | 0.034 | -0.001 | -2% | 0.70 | 0.66 | 0.90 | 0.64 |
| AL-VALUE1 | 0085006282 | 0.286 | 0.216 | -0.070 | -24% | 0.93 | 0.82 | 1.16 | 0.82 |
| AL-VALUE2 | 0085006284 | 0.563 | 0.239 | -0.325 | -58% | 1.25 | 0.85 | 1.36 | 0.88 |
| TTA-OUTSOURCE | 0085006285 | 0.056 | 0.053 | -0.003 | -5% | 0.69 | 0.67 | 0.86 | 0.66 |
| TTA-CONVERTING | 0085006286 | 0.052 | 0.050 | -0.002 | -3% | 0.80 | 0.66 | 0.89 | 0.73 |
| JR-NOLOT-1MIC | 0085003757 | 0.063 | 0.057 | -0.006 | -10% | 0.69 | 0.70 | 0.90 | 0.67 |
| JR-NOLOT | 0085003759 | 0.271 | 0.073 | -0.198 | -73% | 1.12 | 0.70 | 1.23 | 1.22 |
| PERF-DO-BESAR | 0085006288 | 17.332 | 16.906 | -0.426 | -2% | 18.34 | 17.96 | 23.10 | 22.62 |
| **Total** | 24 DO | **31.80** | **20.23** | **-11.57** | **-36%** | **48.3** | **35.5** | **55.5** | **42.5** |

Ringkasan performa:
- DO 0085006240 (L-QM03): GET_DATA 4.70 → 0.24 dtk (-95%).
- DO 0085006243 (L-QM07, L-QM08): GET_DATA 2.54 → 0.16 dtk (-94%).
- DO 0085006245 (L-QM10): GET_DATA 0.76 → 0.11 dtk (-86%).
- DO 0085006272 (L-QM13): GET_DATA 0.79 → 0.17 dtk (-79%).
- DO yang tidak punya rantai SR converting/multi-level hanya berubah sedikit, karena yang di-cache adalah trace JR/SR.
- DO 0085006288 (2.300 batch, tanpa rantai SS) hampir sama: waktunya didominasi bagian lain GET_DATA (QPMK, QALS, ZBATCHISTORY; lihat riwayat 30 Nov).
- Kasus PRD DO 0085462027/28 (SS multi-level, 302–504 dtk) tidak ada datanya di DEV. Ukur ulang dengan SAT di PRD setelah CR naik.

## 3. Matrix data per skenario

| Skenario | DO | Material | MIC | Value tercetak sama | Nilai asli + limit sama | ZQM003 baris sama | vs acuan nilai asli 30 Nov | Status |
|---|---|---|--:|--:|--:|--:|---|---|
| L-QM01, L-QM15 | 0085006234 | SRCADI | 10 | 10/10 | 10/10 | 120/120 | 10/10 | SAMA |
| L-QM02 | 0085006235 | SRAABI | 11 | 11/11 | 11/11 | 220/220 | 11/11 | SAMA |
| L-QM03 | 0085006240 | SRGIDI | 9 | 9/9 | 9/9 | 441/441 | 9/9 | SAMA |
| L-QM04 | 0085006241 | SREWEI | 13 | 13/13 | 13/13 | 260/260 | 13/13 | SAMA |
| L-QM05, L-QM06 | 0085006242 | SRVC2I | 12 | 12/12 | 12/12 | 60/60 | 12/12 | SAMA |
| L-QM07, L-QM08 | 0085006243 | SREASI | 10 | 10/10 | 10/10 | 170/170 | 10/10 | SAMA |
| L-QM09 | 0085006244 | SRAABI | 11 | 11/11 | 11/11 | 110/110 | 11/11 | SAMA |
| L-QM10 | 0085006245 | SRGJBI | 10 | 10/10 | 10/10 | 140/140 | 10/10 | SAMA |
| L-QM11 | 0085006270 | SRAABI | 12 | 12/12 | 12/12 | 168/168 | 12/12 | SAMA |
| L-QM12 | 0085006271 | SRAABI | 11 | 11/11 | 11/11 | 154/154 | 11/11 | SAMA |
| L-QM13 | 0085006272 | SREASI | 10 | 10/10 | 10/10 | 230/230 | 10/10 | SAMA |
| ML-QM01 | 0085006276 | SRACBI | 14 | 14/14 | 14/14 | 168/168 | 14/14 | SAMA |
| ML-QM02 | 0085006277 | SRACBI | 14 | 14/14 | 14/14 | 252/252 | 14/14 | SAMA |
| ML-QM03 | 0085006278 | SRGLBI | 10 | 10/10 | 10/10 | 100/100 | 10/10 | SAMA |
| ML-QM04 | 0085006279 | SREC7I | 10 | 10/10 | 10/10 | 100/100 | 10/10 | SAMA |
| AL-STRUKTUR | 0085006280 | SRABDI | 9 | 9/9 | 9/9 | 54/54 | 9/9 | SAMA |
| AL-MIXED | 0085006281 | SRAABI | 11 | 11/11 | 11/11 | 22/22 | 11/11 | SAMA |
| AL-VALUE1 | 0085006282 | SRAABI | 9 | 9/9 | 9/9 | 27/27 | 9/9 | SAMA |
| AL-VALUE2 | 0085006284 | SRAAAI | 9 | 9/9 | 9/9 | 36/36 | 9/9 | SAMA |
| TTA-OUTSOURCE | 0085006285 | SRCBUX | 10 | 10/10 | 10/10 | 30/30 | 10/10 | SAMA |
| TTA-CONVERTING | 0085006286 | SREYAI | 10 | 10/10 | 10/10 | 20/20 | 10/10 | SAMA |
| JR-NOLOT-1MIC | 0085003757 | SRAAAI | 11 | 11/11 | 11/11 | 66/66 | 11/11 | SAMA |
| JR-NOLOT | 0085003759 | SRAAAI | 11 | 11/11 | 11/11 | 55/55 | 11/11 | SAMA |
| PERF-DO-BESAR | 0085006288 | SRA9JI, SRAAAI | 38 | 38/38 | 38/38 | 30300/30300 | baru (tidak ada di acuan) | SAMA |

## 4. Detail per DO dan MIC

- Kolom **Asli** = hasil inspeksi asli (`QM_CMICMIT`, sebelum override ZLOG_COA).
- Kolom **Tercetak** = nilai setelah override (`CMICMIT`).
- Kolom "Acuan asli 30 Nov" diambil dari `../test_perf_20261130/reg23_value_asli_dev.txt`.

### L-QM01, L-QM15: DO `0085006234`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRCADI | PCADELMD | Elongation MD | 040000020662 | 70 | 150 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 002 | SRCADI | PCADELTD | Elongation TD | 040000020662 | 60 | 120 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 003 | SRCADI | PCADSHMD | Shrinkage MD | 040000020662 | 1.00 | 3.00 | 1.36 | 1.36 | 1.36 | 1.36 | 1.36 | SAMA |
| 004 | SRCADI | PCADSHTD | Shrinkage TD | 040000020662 | 0.00 | 0.50 | 0.81 | 0.81 | 0.81 | 0.81 | 0.81 | SAMA |
| 005 | SRCADI | PCADHZ00 | Haze | 040000020662 | 1.50 | 3.00 | 2.95 | 2.95 | 2.95 | 2.95 | 2.95 | SAMA |
| 006 | SRCADI | PCADG400 | Gloss 45° | 040000020662 | 120 | 140 | 127 | 127 | 127 | 127 | 127 | SAMA |
| 007 | SRCADI | PCADSTTR | Surface Tension Treated Side | 040000020662 | 55 | 58 | 58 | 58 | 58 | 58 | 58 | SAMA |
| 008 | SRCADI | PCADFDNT | COF Untreated Side Dyn | 040000020662 | 0.200 | 0.600 | 0.480 | 0.480 | 0.480 | 0.480 | 0.480 | SAMA |
| 009 | SRCADI | PCADTSMD | Tensile Strength MD | 040000020662 | 16.00 | 26.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 010 | SRCADI | PCADTSTD | Tensile Strength TD | 040000020662 | 18.00 | 30.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |

### L-QM02: DO `0085006235`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAABTH00 | Thickness | 040000020753 | 19.40 | 20.60 | 19.58 | 19.58 | 19.58 | 19.58 | 19.58 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 040000020753 | 11.00 | 18.00 | 12.92 | 12.92 | 12.92 | 12.92 | 12.92 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 040000020753 | 22.00 | 35.00 | 27.71 | 27.71 | 27.71 | 27.71 | 27.71 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 040000020753 | 120 | 240 | 151 | 151 | 151 | 151 | 151 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 040000020753 | 30 | 90 | 46 | 46 | 46 | 46 | 46 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 040000020753 | 3.00 | 5.00 | 4.33 | 4.33 | 4.33 | 4.33 | 4.33 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 040000020753 | 0.00 | 3.00 | 2.05 | 2.05 | 2.05 | 2.05 | 2.05 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 040000020753 | 1.00 | 2.00 | 1.75 | 1.75 | 1.75 | 1.75 | 1.75 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 040000020753 | 90 | 100 | 97 | 97 | 97 | 97 | 97 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 050000014208 | 38 | 42 | 39 | 39 | 39 | 39 | 39 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 040000020753 | 0.300 | 0.500 | 0.265 | 0.265 | 0.265 | 0.265 | 0.265 | SAMA |

### L-QM03: DO `0085006240`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRGIDI | PALZTH00 | Thickness | 040000020676 | 67.90 | 72.10 | 69.97 | 69.97 | 69.97 | 69.97 | 69.97 | SAMA |
| 002 | SRGIDI | PGIDTSMD | Tensile Strength MD | 040000020757 | 6.00 | 8.00 | 0.64 | 0.64 | 0.64 | 0.64 | 0.64 | SAMA |
| 003 | SRGIDI | PGIDTSTD | Tensile Strength TD | 040000020757 | 10.00 | 17.00 | 16.00 | 16.00 | 16.00 | 16.00 | 16.00 | SAMA |
| 004 | SRGIDI | PGIDELMD | Elongation MD | 040000020757 | 130 | 170 | 138 | 138 | 138 | 138 | 138 | SAMA |
| 005 | SRGIDI | PGIDELTD | Elongation TD | 040000020757 | 30 | 70 | 45 | 45 | 45 | 45 | 45 | SAMA |
| 006 | SRGIDI | PGIDSHMD | Shrinkage MD | 040000020757 | 1.00 | 4.00 | 3.25 | 3.25 | 3.25 | 3.25 | 3.25 | SAMA |
| 007 | SRGIDI | PGIDSHTD | Shrinkage TD | 040000020757 | 1.00 | 3.00 | 2.87 | 2.87 | 2.87 | 2.87 | 2.87 | SAMA |
| 008 | SRGIDI | SGIDSTCD | Surface Tension Coated Side | 050000014206 | 38 | 44 | 40 | 40 | 40 | 40 | 40 | SAMA |
| 009 | SRGIDI | PGIDFDG2 | Gloss 20° | 040000020757 | 50 | 80 | 67 | 67 | 67 | 67 | 67 | SAMA |

### L-QM04: DO `0085006241`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SREWEI | PCGATH00 | Thickness | 040000020693 | 11.64 | 12.36 | 12.17 | 12.17 | 12.17 | 12.17 | 12.17 | SAMA |
| 002 | SREWEI | PCGATSMD | Tensile Strength MD | 040000020693 | 18.00 | 26.00 | 27.00 | 27.00 | 27.00 | 27.00 | 27.00 | SAMA |
| 003 | SREWEI | PCGATSTD | Tensile Strength TD | 040000020693 | 20.00 | 30.00 | 26.00 | 26.00 | 26.00 | 26.00 | 26.00 | SAMA |
| 004 | SREWEI | PCGAELMD | Elongation MD | 040000020693 | 90 | 150 | 95 | 95 | 95 | 95 | 95 | SAMA |
| 005 | SREWEI | PCGAELTD | Elongation TD | 040000020693 | 75 | 120 | 85 | 85 | 85 | 85 | 85 | SAMA |
| 006 | SREWEI | PCGASHMD | Shrinkage MD | 040000020693 | 0.00 | 2.00 | 1.40 | 1.40 | 1.40 | 1.40 | 1.40 | SAMA |
| 007 | SREWEI | PCGASHTD | Shrinkage TD | 040000020693 | 0.00 | 0.60 | 0.32 | 0.32 | 0.32 | 0.32 | 0.32 | SAMA |
| 008 | SREWEI | SEWESTUZ | Surface Tension Unmetz Side | 050000014215 | 55 | 58 | 55 | 55 | 55 | 55 | 55 | SAMA |
| 009 | SREWEI | PEWEFDUZ | Surface Tension Metz Side | 040000020771 | 0.500 | 1.000 | 0.690 | 0.690 | 0.690 | 0.690 | 0.690 | SAMA |
| 009 | SREWEI | SEWESTMZ | COF Unmetz Side Dyn | 050000014215 | 50 | 58 | 55 | 55 | 55 | 55 | 55 | SAMA |
| 010 | SREWEI | SEWEMVTR | MVTR | 050000014215 | 0.00 | 0.20 | 0.19 | 0.19 | 0.19 | 0.19 | 0.19 | SAMA |
| 011 | SREWEI | SEWEO2TR | O2TR | 050000014215 | 0.00 | 0.20 | 0.21 | 0.21 | 0.21 | 0.21 | 0.21 | SAMA |
| 012 | SREWEI | SEWEODMZ | Optical Density | 050000014215 | 3.00 | 3.50 | 3.14 | 3.14 | 3.14 | 3.14 | 3.14 | SAMA |

### L-QM05, L-QM06: DO `0085006242`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRVC2I | PVC2TH00 | Thickness | 040000020671 | 24.25 | 25.75 | 25.07 | 25.07 | 25.07 | 25.07 | 25.07 | SAMA |
| 002 | SRVC2I | PVC2TSMD | Tensile Strength MD | 040000020671 | 5.53 | 6.11 | 6.48 | 6.48 | 6.48 | 6.48 | 6.48 | SAMA |
| 003 | SRVC2I | PVC2TSTD | Tensile Strength TD | 040000020671 | 3.78 | 4.18 | 2.73 | 2.73 | 2.73 | 2.73 | 2.73 | SAMA |
| 004 | SRVC2I | PVC2ELMD | Elongation MD | 040000020671 | 617 | 681 | 389 | 389 | 389 | 389 | 389 | SAMA |
| 005 | SRVC2I | PVC2ELTD | Elongation TD | 040000020671 | 725 | 801 | 640 | 640 | 640 | 640 | 640 | SAMA |
| 006 | SRVC2I | PVC2SHMD | Shrinkage MD | 040000020671 | -1.00 | 0.00 | -0.32 | -0.32 | -0.32 | -0.32 | -0.32 | SAMA |
| 007 | SRVC2I | PVC2SHTD | Shrinkage TD | 040000020671 | 0.00 | 2.00 | 1.39 | 1.39 | 1.39 | 1.39 | 1.39 | SAMA |
| 008 | SRVC2I | SVC2HZ00 | Haze | 050000014216 | 5.50 | 6.50 | 5.85 | 5.85 | 5.85 | 5.85 | 5.85 | SAMA |
| 009 | SRVC2I | PVC2G400 | Gloss 45° | 040000020671 | 70 | 90 | 79 | 79 | 79 | 79 | 79 | SAMA |
| 010 | SRVC2I | SVC2STNS | Surface Tension Non Seal Side | 050000014216 | 36 | 40 | 39 | 39 | 39 | 39 | 39 | SAMA |
| 011 | SRVC2I | SVC2SSSS | Seal Strength Sealable Side ( 115 °C ) | 050000014216 | 1900 | 2300 | 2185 | 2185 | 2185 | 2185 | 2185 | SAMA |
| 012 | SRVC2I | SVC2FDSS | COF Sealable Side Dyn | 050000014216 | 0.050 | 0.150 | 0.136 | 0.136 | 0.136 | 0.136 | 0.136 | SAMA |

### L-QM07, L-QM08: DO `0085006243`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SREASI | PAH8TH00 | Thickness | 040000020683 | 48.50 | 51.50 | 50.09 | 50.09 | 50.09 | 50.09 | 50.09 | SAMA |
| 002 | SREASI | PAH8TSMD | Tensile Strength MD | 040000020683 | 12.00 | 18.00 | 3.27 | 3.27 | 3.27 | 3.27 | 3.27 | SAMA |
| 003 | SREASI | PAH8TSTD | Tensile Strength TD | 040000020683 | 25.00 | 32.00 | 0.36 | 0.36 | 0.36 | 0.36 | 0.36 | SAMA |
| 004 | SREASI | PAH8ELMD | Elongation MD | 040000020683 | 150 | 220 | 1 | 1 | 1 | 1 | 1 | SAMA |
| 005 | SREASI | PAH8ELTD | Elongation TD | 040000020683 | 50 | 80 | 92 | 92 | 92 | 92 | 92 | SAMA |
| 006 | SREASI | PAH8SHMD | Shrinkage MD | 040000020683 | 3.00 | 5.00 | 0.58 | 0.58 | 0.58 | 0.58 | 0.58 | SAMA |
| 007 | SREASI | PAH8SHTD | Shrinkage TD | 040000020683 | 0.50 | 1.50 | 0.59 | 0.59 | 0.59 | 0.59 | 0.59 | SAMA |
| 008 | SREASI | SEASSTUZ | Surface Tension Unmetz Side | 050000014211 | 38 | 44 | 38 | 38 | 38 | 38 | 38 | SAMA |
| 009 | SREASI | PEASFDUZ | COF Unmetz Side Dyn | 040000020763 | 0.400 | 0.700 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 010 | SREASI | SEASODMZ | Optical Density | 050000014211 | 2.20 | 2.70 | 2.65 | 2.65 | 2.65 | 2.65 | 2.65 | SAMA |

### L-QM09: DO `0085006244`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAABTH00 | Thickness | 040000020754 | 19.40 | 20.60 | 19.58 | 19.58 | 19.58 | 19.58 | 19.58 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 040000020754 | 11.00 | 18.00 | 12.92 | 12.92 | 12.92 | 12.92 | 12.92 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 040000020754 | 22.00 | 35.00 | 27.71 | 27.71 | 27.71 | 27.71 | 27.71 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 040000020754 | 120 | 240 | 151 | 151 | 151 | 151 | 151 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 040000020754 | 30 | 90 | 46 | 46 | 46 | 46 | 46 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 040000020754 | 3.00 | 5.00 | 4.33 | 4.33 | 4.33 | 4.33 | 4.33 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 040000020754 | 0.00 | 3.00 | 2.05 | 2.05 | 2.05 | 2.05 | 2.05 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 040000020754 | 1.00 | 2.00 | 1.75 | 1.75 | 1.75 | 1.75 | 1.75 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 040000020754 | 90 | 100 | 97 | 97 | 97 | 97 | 97 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 050000014222 | 38 | 42 | 37 | 37 | 37 | 37 | 37 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 040000020754 | 0.300 | 0.500 | 0.265 | 0.265 | 0.265 | 0.265 | 0.265 | SAMA |

### L-QM10: DO `0085006245`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRGJBI | PAH8TH00 | Thickness | 040000020687 | 48.50 | 51.50 | 50.09 | 50.09 | 50.09 | 50.09 | 50.09 | SAMA |
| 002 | SRGJBI | PAH8TSMD | Tensile Strength MD | 040000020687 | 12.00 | 18.00 | 3.27 | 3.27 | 3.27 | 3.27 | 3.27 | SAMA |
| 003 | SRGJBI | PAH8TSTD | Tensile Strength TD | 040000020687 | 25.00 | 32.00 | 0.36 | 0.36 | 0.36 | 0.36 | 0.36 | SAMA |
| 004 | SRGJBI | PAH8ELMD | Elongation MD | 040000020687 | 150 | 220 | 1 | 1 | 1 | 1 | 1 | SAMA |
| 005 | SRGJBI | PAH8ELTD | Elongation TD | 040000020687 | 50 | 80 | 92 | 92 | 92 | 92 | 92 | SAMA |
| 006 | SRGJBI | PAH8SHMD | Shrinkage MD | 040000020687 | 3.00 | 5.00 | 0.58 | 0.58 | 0.58 | 0.58 | 0.58 | SAMA |
| 007 | SRGJBI | PAH8SHTD | Shrinkage TD | 040000020687 | 0.50 | 1.50 | 0.59 | 0.59 | 0.59 | 0.59 | 0.59 | SAMA |
| 008 | SRGJBI | PGJBHZ00 | Haze | 040000020773 | 1.80 | 3.00 | 2.04 | 2.04 | 2.04 | 2.04 | 2.04 | SAMA |
| 009 | SRGJBI | SGJBSTCD | Surface Tension Coated Side | 050000014224 | 40 | 44 | 45 | 45 | 45 | 45 | 45 | SAMA |
| 010 | SRGJBI | PGJBFDCD | COF Coated Side Dyn | 040000020773 | 0.300 | 0.600 | 0.600 | 0.600 | 0.600 | 0.600 | 0.600 | SAMA |

### L-QM11: DO `0085006270`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAABTH00 | Thickness | 040000020867 | 19.40 | 20.60 | 20.99 | 20.99 | 20.99 | 20.53 | 20.53 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 040000020867 | 11.00 | 18.00 | 13.46 | 13.46 | 13.46 | 13.46 | 13.46 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 040000020867 | 22.00 | 35.00 | 27.31 | 27.31 | 27.31 | 27.31 | 27.31 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 040000020867 | 120 | 240 | 166 | 166 | 166 | 166 | 166 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 040000020867 | 30 | 90 | 56 | 56 | 56 | 56 | 56 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 040000020867 | 3.00 | 5.00 | 4.49 | 4.49 | 4.49 | 4.49 | 4.49 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 040000020867 | 0.00 | 3.00 | 1.92 | 1.92 | 1.92 | 1.92 | 1.92 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 040000020867 | 1.00 | 2.00 | 1.38 | 1.38 | 1.38 | 1.38 | 1.38 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 040000020867 | 90 | 100 | 93 | 93 | 93 | 93 | 93 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 050000014263 | 38 | 42 | 40 | 40 | 40 | 40 | 40 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 040000020867 | 0.300 | 0.500 | 0.358 | 0.358 | 0.358 | 0.358 | 0.358 | SAMA |
| 012 | SRAABI | PAABFDTR | COF Treated Side Dyn | 040000020867 | 0.300 | 0.600 | 0.467 | 0.467 | 0.467 | 0.467 | 0.467 | SAMA |

### L-QM12: DO `0085006271`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAABTH00 | Thickness | 040000020892 | 19.40 | 20.60 | 21.25 | 21.25 | 21.25 | 21.25 | 21.25 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 040000020892 | 11.00 | 18.00 | 15.05 | 15.05 | 15.05 | 15.05 | 15.05 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 040000020892 | 22.00 | 35.00 | 27.45 | 27.45 | 27.45 | 27.45 | 27.45 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 040000020892 | 120 | 240 | 183 | 183 | 183 | 183 | 183 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 040000020892 | 30 | 90 | 60 | 60 | 60 | 60 | 60 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 040000020892 | 3.00 | 5.00 | 4.05 | 4.05 | 4.05 | 4.05 | 4.05 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 040000020892 | 0.00 | 3.00 | 1.67 | 1.67 | 1.67 | 1.67 | 1.67 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 040000020892 | 1.00 | 2.00 | 1.23 | 1.23 | 1.23 | 1.23 | 1.23 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 040000020892 | 90 | 100 | 93 | 93 | 93 | 93 | 93 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 050000014265 | 38 | 42 | 41 | 41 | 41 | 41 | 41 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 040000020892 | 0.300 | 0.500 | 0.399 | 0.399 | 0.399 | 0.399 | 0.399 | SAMA |

### L-QM13: DO `0085006272`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SREASI | PAH8TH00 | Thickness | 040000020690 | 48.50 | 51.50 | 50.14 | 50.14 | 50.14 | 50.14 | 50.14 | SAMA |
| 002 | SREASI | PAH8TSMD | Tensile Strength MD | 040000020690 | 12.00 | 18.00 | 3.27 | 3.27 | 3.27 | 13.27 | 13.27 | SAMA |
| 003 | SREASI | PAH8TSTD | Tensile Strength TD | 040000020690 | 25.00 | 32.00 | 0.36 | 0.36 | 0.36 | 27.36 | 27.36 | SAMA |
| 004 | SREASI | PAH8ELMD | Elongation MD | 040000020690 | 150 | 220 | 1 | 1 | 1 | 178 | 178 | SAMA |
| 005 | SREASI | PAH8ELTD | Elongation TD | 040000020690 | 50 | 80 | 92 | 92 | 92 | 72 | 72 | SAMA |
| 006 | SREASI | PAH8SHMD | Shrinkage MD | 040000020690 | 3.00 | 5.00 | 1.90 | 1.90 | 1.90 | 4.90 | 4.90 | SAMA |
| 007 | SREASI | PAH8SHTD | Shrinkage TD | 040000020690 | 0.50 | 1.50 | 0.37 | 0.37 | 0.37 | 1.37 | 1.37 | SAMA |
| 008 | SREASI | SEASSTUZ | Surface Tension Unmetz Side | 050000014269 | 38 | 44 | 42 | 42 | 42 | 42 | 42 | SAMA |
| 009 | SREASI | PEASFDUZ | COF Unmetz Side Dyn | 040000020894 | 0.400 | 0.700 | 0.543 | 0.543 | 0.543 | 0.543 | 0.543 | SAMA |
| 010 | SREASI | SEASODMZ | Optical Density | 050000014269 | 2.20 | 2.70 | 2.56 | 2.56 | 2.56 | 2.56 | 2.56 | SAMA |

### ML-QM01: DO `0085006276`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRACBI | PACBTH00 | Thickness | 040000021076 | 17.46 | 18.54 | 17.95 | 17.95 | 17.95 | 17.95 | 17.95 | SAMA |
| 002 | SRACBI | PACBTSMD | Tensile Strength MD | 040000021076 | 11.00 | 18.00 | 14.51 | 14.51 | 14.51 | 14.51 | 14.51 | SAMA |
| 003 | SRACBI | PACBTSTD | Tensile Strength TD | 040000021076 | 22.00 | 35.00 | 28.15 | 28.15 | 28.15 | 28.15 | 28.15 | SAMA |
| 004 | SRACBI | PACBELMD | Elongation MD | 040000021076 | 120 | 240 | 160 | 160 | 160 | 160 | 160 | SAMA |
| 005 | SRACBI | PACBELTD | Elongation TD | 040000021076 | 30 | 90 | 49 | 49 | 49 | 49 | 49 | SAMA |
| 006 | SRACBI | SACBSHMD | Shrinkage MD | 050000014308 | 6.00 | 8.00 | 4.84 | 4.84 | 4.84 | 4.84 | 4.84 | SAMA |
| 007 | SRACBI | SACBSHTD | Shrinkage TD | 050000014308 | 7.00 | 9.00 | 7.01 | 7.01 | 7.01 | 7.01 | 7.01 | SAMA |
| 008 | SRACBI | SACBHZ00 | Haze | 050000014308 | 1.50 | 2.50 | 2.21 | 2.21 | 2.21 | 2.21 | 2.21 | SAMA |
| 009 | SRACBI | SACBG400 | Gloss 45° | 050000014308 | 85 | 100 | 88 | 88 | 88 | 88 | 88 | SAMA |
| 010 | SRACBI | SACBSIIN | SIT Inside | 050000014308 | 102 | 108 | 111 | 111 | 111 | 111 | 111 | SAMA |
| 011 | SRACBI | SACBSIOT | SIT Outside | 050000014308 | 102 | 108 | 110 | 110 | 110 | 110 | 110 | SAMA |
| 012 | SRACBI | PACBSSIN | Seal Strength at SIT ( Inside ) | 040000021076 | 200 | 400 | 294 | 294 | 294 | 294 | 294 | SAMA |
| 013 | SRACBI | PACBSSOT | Seal Strength at SIT ( Outside ) | 040000021076 | 200 | 400 | 267 | 267 | 267 | 267 | 267 | SAMA |
| 014 | SRACBI | SACBFDIN | COF Inside Dyn | 050000014308 | 0.200 | 0.400 | 0.265 | 0.265 | 0.265 | 0.265 | 0.265 | SAMA |

### ML-QM02: DO `0085006277`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRACBI | PACBTH00 | Thickness | 040000021077 | 17.46 | 18.54 | 17.87 | 17.87 | 17.87 | 17.87 | 17.87 | SAMA |
| 002 | SRACBI | PACBTSMD | Tensile Strength MD | 040000021077 | 11.00 | 18.00 | 15.81 | 15.81 | 15.81 | 15.81 | 15.81 | SAMA |
| 003 | SRACBI | PACBTSTD | Tensile Strength TD | 040000021077 | 22.00 | 35.00 | 25.75 | 25.75 | 25.75 | 25.75 | 25.75 | SAMA |
| 004 | SRACBI | PACBELMD | Elongation MD | 040000021077 | 120 | 240 | 185 | 185 | 185 | 185 | 185 | SAMA |
| 005 | SRACBI | PACBELTD | Elongation TD | 040000021077 | 30 | 90 | 56 | 56 | 56 | 56 | 56 | SAMA |
| 006 | SRACBI | SACBSHMD | Shrinkage MD | 050000014311 | 6.00 | 8.00 | 6.93 | 6.93 | 6.93 | 6.93 | 6.93 | SAMA |
| 007 | SRACBI | SACBSHTD | Shrinkage TD | 050000014311 | 7.00 | 9.00 | 8.83 | 8.83 | 8.83 | 8.83 | 8.83 | SAMA |
| 008 | SRACBI | SACBHZ00 | Haze | 050000014311 | 1.50 | 2.50 | 1.72 | 1.72 | 1.72 | 1.72 | 1.72 | SAMA |
| 009 | SRACBI | SACBG400 | Gloss 45° | 050000014311 | 85 | 100 | 91 | 91 | 91 | 91 | 91 | SAMA |
| 010 | SRACBI | SACBSIIN | SIT Inside | 050000014311 | 102 | 108 | 108 | 108 | 108 | 108 | 108 | SAMA |
| 011 | SRACBI | SACBSIOT | SIT Outside | 050000014311 | 102 | 108 | 107 | 107 | 107 | 107 | 107 | SAMA |
| 012 | SRACBI | PACBSSIN | Seal Strength at SIT ( Inside ) | 040000021077 | 200 | 400 | 294 | 294 | 294 | 294 | 294 | SAMA |
| 013 | SRACBI | PACBSSOT | Seal Strength at SIT ( Outside ) | 040000021077 | 200 | 400 | 267 | 267 | 267 | 267 | 267 | SAMA |
| 014 | SRACBI | SACBFDIN | COF Inside Dyn | 050000014311 | 0.200 | 0.400 | 0.275 | 0.275 | 0.275 | 0.275 | 0.275 | SAMA |

### ML-QM03: DO `0085006278`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRGLBI | PAH8TSMD | Tensile Strength MD | 040000021013 | 12.00 | 18.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 002 | SRGLBI | PAH8TSTD | Tensile Strength TD | 040000021013 | 25.00 | 32.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 003 | SRGLBI | PAH8ELMD | Elongation MD | 040000021013 | 150 | 220 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 004 | SRGLBI | PAH8ELTD | Elongation TD | 040000021013 | 50 | 80 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 005 | SRGLBI | PGLASHMD | Shrinkage MD | 040000021042 | 3.00 | 5.00 | 2.62 | 2.62 | 2.62 | 2.62 | 2.62 | SAMA |
| 006 | SRGLBI | PGLASHTD | Shrinkage TD | 040000021042 | 0.00 | 2.00 | 0.34 | 0.34 | 0.34 | 0.34 | 0.34 | SAMA |
| 007 | SRGLBI | SGLASTCD | Surface Tension Coated Side | 050000014297 | 40 | 44 | 42 | 42 | 42 | 42 | 42 | SAMA |
| 008 | SRGLBI | SGLASTMZ | Surface Tension Metz Side | 050000014297 | 38 | 58 | 52 | 52 | 52 | 52 | 52 | SAMA |
| 009 | SRGLBI | PGLAG6CD | Gloss 60Â° ( Coated Side ) | 040000021042 | 600 | 660 | 636 | 636 | 636 | 636 | 636 | SAMA |
| 010 | SRGLBI | PGLBOD00 | Optical Density | 040000021052 | 2.20 | 2.80 | 2.38 | 2.38 | 2.38 | 2.38 | 2.38 | SAMA |

### ML-QM04: DO `0085006279`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SREC7I | SVLCTSMD | Tensile Strength MD | 050000014331 | 12.00 | 0.00 | 16.15 | 16.15 | 16.15 | 16.15 | 16.15 | SAMA |
| 002 | SREC7I | SVLCTSTD | Tensile Strength TD | 050000014331 | 22.00 | 0.00 | 24.17 | 24.17 | 24.17 | 24.17 | 24.17 | SAMA |
| 003 | SREC7I | SVLCELMD | Elongation MD | 050000014331 | 0 | 300 | 237 | 237 | 237 | 237 | 237 | SAMA |
| 004 | SREC7I | SVLCELTD | Elongation TD | 050000014331 | 0 | 80 | 73 | 73 | 73 | 73 | 73 | SAMA |
| 005 | SREC7I | SVLCSHMD | Shrinkage MD | 050000014331 | 0.00 | 5.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 006 | SREC7I | SVLCSHTD | Shrinkage TD | 050000014331 | 0.00 | 4.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 007 | SREC7I | SEC7STCD | Surface Tension Corona side | 050000014339 | 38 | 42 | 39 | 39 | 39 | 39 | 39 | SAMA |
| 008 | SREC7I | PEC7FDCD | COF Corona Side Dyn | 040000021127 | 0.300 | 0.800 | 0.470 | 0.470 | 0.470 | 0.470 | 0.470 | SAMA |
| 009 | SREC7I | SEC7MVTR | MVTR | 050000014339 | 0.05 | 0.15 | 0.07 | 0.07 | 0.07 | 0.07 | 0.07 | SAMA |
| 010 | SREC7I | SEC7O2TR | O2TR | 050000014339 | 0.05 | 0.15 | 0.07 | 0.07 | 0.07 | 0.07 | 0.07 | SAMA |

### AL-STRUKTUR: DO `0085006280`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRABDI | PAACTH00 | Thickness | 000000000000 | 19.40 | 20.60 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 002 | SRABDI | PAACTSMD | Tensile Strength MD | 000000000000 | 12.00 | 18.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 003 | SRABDI | PAACTSTD | Tensile Strength TD | 000000000000 | 28.00 | 35.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 004 | SRABDI | PAACELMD | Elongation MD | 000000000000 | 150 | 220 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 005 | SRABDI | PAACELTD | Elongation TD | 000000000000 | 50 | 80 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 006 | SRABDI | PAACSHMD | Shrinkage MD | 000000000000 | 3.00 | 5.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 007 | SRABDI | PAACSHTD | Shrinkage TD | 000000000000 | 0.50 | 1.50 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 008 | SRABDI | PAACHZ00 | Haze | 000000000000 | 1.00 | 1.50 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 009 | SRABDI | PAACG400 | Gloss 45 | 000000000000 | 90 | 99 | 0 | 0 | 0 | 0 | 0 | SAMA |

### AL-MIXED: DO `0085006281`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAABTH00 | Thickness | 000000000000 | 19.40 | 20.60 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 000000000000 | 11.00 | 18.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 000000000000 | 22.00 | 35.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 000000000000 | 120 | 240 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 000000000000 | 30 | 90 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 000000000000 | 3.00 | 5.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 000000000000 | 0.00 | 3.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 000000000000 | 1.00 | 2.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 000000000000 | 90 | 100 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 000000000000 | 38 | 42 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 000000000000 | 0.300 | 0.500 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |

### AL-VALUE1: DO `0085006282`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAABI | PAACTH00 | Thickness | 040000006674 | 19.40 | 20.60 | 20.05 | 20.05 | 20.05 | 20.05 | 20.05 | SAMA |
| 002 | SRAABI | PAACTSMD | Tensile Strength MD | 040000006674 | 11.00 | 18.00 | 13.57 | 13.57 | 13.57 | 13.57 | 13.57 | SAMA |
| 003 | SRAABI | PAACTSTD | Tensile Strength TD | 040000006674 | 22.00 | 35.00 | 32.51 | 32.51 | 32.51 | 32.51 | 32.51 | SAMA |
| 004 | SRAABI | PAACELMD | Elongation MD | 040000006674 | 120 | 240 | 179 | 179 | 179 | 179 | 179 | SAMA |
| 005 | SRAABI | PAACELTD | Elongation TD | 040000006674 | 30 | 90 | 44 | 44 | 44 | 44 | 44 | SAMA |
| 006 | SRAABI | PAACSHMD | Shrinkage MD | 040000006674 | 3.00 | 5.00 | 3.85 | 3.85 | 3.85 | 3.85 | 3.85 | SAMA |
| 007 | SRAABI | PAACSHTD | Shrinkage TD | 040000006674 | 0.00 | 3.00 | 1.30 | 1.30 | 1.30 | 1.30 | 1.30 | SAMA |
| 008 | SRAABI | PAACHZ00 | Haze | 040000006674 | 1.00 | 2.00 | 1.71 | 1.71 | 1.71 | 1.71 | 1.71 | SAMA |
| 009 | SRAABI | PAACG400 | Gloss 45 | 040000006674 | 90 | 100 | 96 | 96 | 96 | 96 | 96 | SAMA |

### AL-VALUE2: DO `0085006284`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRAAAI | PAACTH00 | Thickness | 040000007777 | 17.46 | 18.54 | 19.01 | 19.01 | 19.01 | 19.01 | 19.01 | SAMA |
| 002 | SRAAAI | PAACTSMD | Tensile Strength MD | 040000007777 | 11.00 | 18.00 | 13.53 | 13.53 | 13.53 | 13.53 | 13.53 | SAMA |
| 003 | SRAAAI | PAACTSTD | Tensile Strength TD | 040000007777 | 22.00 | 35.00 | 33.39 | 33.39 | 33.39 | 33.39 | 33.39 | SAMA |
| 004 | SRAAAI | PAACELMD | Elongation MD | 040000007777 | 120 | 240 | 179 | 179 | 179 | 179 | 179 | SAMA |
| 005 | SRAAAI | PAACELTD | Elongation TD | 040000007777 | 30 | 90 | 43 | 43 | 43 | 43 | 43 | SAMA |
| 006 | SRAAAI | PAACSHMD | Shrinkage MD | 040000007777 | 3.00 | 5.00 | 3.76 | 3.76 | 3.76 | 3.76 | 3.76 | SAMA |
| 007 | SRAAAI | PAACSHTD | Shrinkage TD | 040000007777 | 0.00 | 3.00 | 2.62 | 2.62 | 2.62 | 2.62 | 2.62 | SAMA |
| 008 | SRAAAI | PAACHZ00 | Haze | 040000007777 | 1.00 | 2.00 | 1.37 | 1.37 | 1.37 | 1.37 | 1.37 | SAMA |
| 009 | SRAAAI | PAACG400 | Gloss 45 | 040000007777 | 90 | 100 | 97 | 97 | 97 | 97 | 97 | SAMA |

### TTA-OUTSOURCE: DO `0085006285`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRCBUX | PCADTH00 | Thickness | 040000015885 | 11.64 | 12.35 | 12.00 | 12.00 | 12.00 | 12.00 | 12.00 | SAMA |
| 002 | SRCBUX | PCADTSMD | Tensile Strength MD | 040000015885 | 16.00 | 26.00 | 23.00 | 23.00 | 23.00 | 23.00 | 23.00 | SAMA |
| 003 | SRCBUX | PCADTSTD | Tensile Strength TD | 040000015885 | 18.00 | 30.00 | 27.00 | 27.00 | 27.00 | 27.00 | 27.00 | SAMA |
| 004 | SRCBUX | PCADELMD | Elongation MD | 040000015885 | 70 | 150 | 133 | 133 | 133 | 133 | 133 | SAMA |
| 005 | SRCBUX | PCADELTD | Elongation TD | 040000015885 | 60 | 120 | 123 | 123 | 123 | 123 | 123 | SAMA |
| 006 | SRCBUX | PCADSHMD | Shrinkage MD | 040000015885 | 1.00 | 3.00 | 2.00 | 2.00 | 2.00 | 2.00 | 2.00 | SAMA |
| 007 | SRCBUX | PCADSHTD | Shrinkage TD | 040000015885 | 0.00 | 0.50 | 0.30 | 0.30 | 0.30 | 0.30 | 0.30 | SAMA |
| 008 | SRCBUX | PCADHZ00 | Haze | 040000015885 | 1.50 | 2.50 | 2.00 | 2.00 | 2.00 | 2.00 | 2.00 | SAMA |
| 009 | SRCBUX | PCADG400 | Gloss 45 | 040000015885 | 120 | 140 | 128 | 128 | 128 | 128 | 128 | SAMA |
| 010 | SRCBUX | PCADSTNT | Surface Tension Untreated Side | 000000000000 | 44 | 50 | 0 | 0 | 0 | 0 | 0 | SAMA |

### TTA-CONVERTING: DO `0085006286`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SREYAI | PEYATH00 | Thickness | 040000015885 | 11.64 | 12.35 | 12.00 | 12.00 | 12.00 | 12.00 | 12.00 | SAMA |
| 002 | SREYAI | PEYATSMD | Tensile Strength MD | 040000015885 | 16.00 | 26.00 | 23.00 | 23.00 | 23.00 | 23.00 | 23.00 | SAMA |
| 003 | SREYAI | PEYATSTD | Tensile Strength TD | 040000015885 | 18.00 | 30.00 | 27.00 | 27.00 | 27.00 | 27.00 | 27.00 | SAMA |
| 004 | SREYAI | PEYAELMD | Elongation MD | 040000015885 | 70 | 150 | 133 | 133 | 133 | 133 | 133 | SAMA |
| 005 | SREYAI | PEYAELTD | Elongation TD | 040000015885 | 60 | 120 | 123 | 123 | 123 | 123 | 123 | SAMA |
| 006 | SREYAI | PEYASHMD | Shrinkage MD | 040000015885 | 1.00 | 3.00 | 2.00 | 2.00 | 2.00 | 2.00 | 2.00 | SAMA |
| 007 | SREYAI | PEYASHTD | Shrinkage TD | 040000015885 | 0.00 | 0.50 | 0.30 | 0.30 | 0.30 | 0.30 | 0.30 | SAMA |
| 008 | SREYAI | PEYAHZ00 | Haze | 040000015885 | 1.50 | 2.50 | 2.00 | 2.00 | 2.00 | 2.00 | 2.00 | SAMA |
| 009 | SREYAI | PEYAG400 | Gloss 45 | 040000015885 | 120 | 140 | 128 | 128 | 128 | 128 | 128 | SAMA |
| 010 | SREYAI | PEYASTNT | Surface Tension Untreated Side | 040000015885 | 44 | 50 | 47 | 47 | 47 | 47 | 47 | SAMA |

### JR-NOLOT-1MIC: DO `0085003757`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 999 | SRAAAI | PAAAELMD | Elongation MD | 040000009460 | 120 | 240 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAELTD | Elongation TD | 040000009460 | 30 | 90 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAFDNT | COF Untreated Side Dyn | 040000009460 | 0.300 | 0.500 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAFDTR | COF Treated Side Dyn | 040000009460 | 0.300 | 0.600 | 0.000 | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAG400 | Gloss 45° | 040000009460 | 90 | 100 | 0 | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAHZ00 | Haze | 040000009460 | 1.00 | 2.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHMD | Shrinkage MD | 040000009460 | 3.00 | 5.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHTD | Shrinkage TD | 040000009460 | 0.00 | 3.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSMD | Tensile Strength MD | 040000009460 | 11.00 | 18.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSTD | Tensile Strength TD | 040000009460 | 22.00 | 35.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | SAAASTTR | Surface Tension Treated Side | 000000000000 | 38 | 42 | 0 | 0 | 0 | 0 | 0 | SAMA |

### JR-NOLOT: DO `0085003759`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 999 | SRAAAI | PAAAELMD | Elongation MD | 040000009481 | 120 | 240 | 139 | 139 | 139 | 139 | 139 | SAMA |
| 999 | SRAAAI | PAAAELTD | Elongation TD | 040000009481 | 30 | 90 | 40 | 40 | 40 | 40 | 40 | SAMA |
| 999 | SRAAAI | PAAAFDNT | COF Untreated Side Dyn | 040000009481 | 0.300 | 0.500 | 0.400 | 0.400 | 0.400 | 0.400 | 0.400 | SAMA |
| 999 | SRAAAI | PAAAFDTR | COF Treated Side Dyn | 040000009481 | 0.300 | 0.600 | 0.400 | 0.400 | 0.400 | 0.400 | 0.400 | SAMA |
| 999 | SRAAAI | PAAAG400 | Gloss 45° | 040000009481 | 90 | 100 | 99 | 99 | 99 | 99 | 99 | SAMA |
| 999 | SRAAAI | PAAAHZ00 | Haze | 040000009481 | 1.00 | 2.00 | 1.00 | 1.00 | 1.00 | 1.00 | 1.00 | SAMA |
| 999 | SRAAAI | PAAASHMD | Shrinkage MD | 040000009481 | 3.00 | 5.00 | 4.00 | 4.00 | 4.00 | 4.00 | 4.00 | SAMA |
| 999 | SRAAAI | PAAASHTD | Shrinkage TD | 040000009481 | 0.00 | 3.00 | 4.00 | 4.00 | 4.00 | 4.00 | 4.00 | SAMA |
| 999 | SRAAAI | PAAATSMD | Tensile Strength MD | 040000009481 | 11.00 | 18.00 | 12.00 | 12.00 | 12.00 | 12.00 | 12.00 | SAMA |
| 999 | SRAAAI | PAAATSTD | Tensile Strength TD | 040000009481 | 22.00 | 35.00 | 23.00 | 23.00 | 23.00 | 23.00 | 23.00 | SAMA |
| 999 | SRAAAI | SAAASTTR | Surface Tension Treated Side | 050000010863 | 38 | 42 | 55 | 55 | 55 | 55 | 55 | SAMA |

### PERF-DO-BESAR: DO `0085006288`

| No | Material | MIC | Deskripsi | Lot | Lower | Upper | Acuan asli 30 Nov | Asli before | Asli after | Tercetak before | Tercetak after | Status |
|--:|---|---|---|---|--:|--:|--:|--:|--:|--:|--:|---|
| 001 | SRA9JI | SA9JSTMZ | - | 000000000000 | 38 | 58 | - | 0 | 0 | 39 | 39 | SAMA |
| 002 | SRA9JI | SA9JSTUZ | - | 000000000000 | 110 | 120 | - | 0 | 0 | 115 | 115 | SAMA |
| 003 | SRA9JI | SA9JSR00 | - | 000000000000 | 1500 | 2000 | - | 0 | 0 | 1600 | 1600 | SAMA |
| 004 | SRA9JI | SA9JMD00 | - | 000000000000 | 10.00 | 25.00 | - | 0.00 | 0.00 | 24 | 24 | SAMA |
| 005 | SRA9JI | SA9JML00 | - | 000000000000 | 1700.00 | 2500.00 | - | 0.00 | 0.00 | 1700 | 1700 | SAMA |
| 006 | SRA9JI | SA9JFDMZ | - | 000000000000 | 0.600 | 1.000 | - | 0.000 | 0.000 | 0.800 | 0.800 | SAMA |
| 007 | SRA9JI | SA9JFSMZ | - | 000000000000 | 0.600 | 1.000 | - | 0.000 | 0.000 | 0.800 | 0.800 | SAMA |
| 008 | SRA9JI | SA9JFDUZ | - | 000000000000 | 0.600 | 1.000 | - | 0.000 | 0.000 | 0.750 | 0.750 | SAMA |
| 009 | SRA9JI | SA9JFSUZ | - | 000000000000 | 0.600 | 1.000 | - | 0.000 | 0.000 | 0.650 | 0.650 | SAMA |
| 010 | SRA9JI | SA9JODMZ | - | 000000000000 | 2.25 | 3.50 | - | 0.00 | 0.00 | 2.27 | 2.27 | SAMA |
| 011 | SRA9JI | SA9JBRMZ | - | 000000000000 | 400 | 900 | - | 0 | 0 | 500 | 500 | SAMA |
| 012 | SRA9JI | SA9JBCMZ | - | 000000000000 | 400 | 900 | - | 0 | 0 | 600 | 600 | SAMA |
| 013 | SRA9JI | SA9JBLMZ | - | 000000000000 | 400 | 900 | - | 0 | 0 | 600 | 600 | SAMA |
| 014 | SRA9JI | SA9JMVTR | - | 000000000000 | 0.00 | 1.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 015 | SRA9JI | SA9JO2TR | - | 000000000000 | 30.00 | 50.00 | - | 0.00 | 0.00 | 40 | 40 | SAMA |
| 016 | SRA9JI | SA9JDING | - | 000000000000 | 0 | 0 | - | 0 | 0 | 0 | 0 | SAMA |
| 001 | SRAABI | PAABTH00 | - | 000000000000 | 19.40 | 20.60 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 002 | SRAABI | PAABTSMD | - | 000000000000 | 11.00 | 18.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 003 | SRAABI | PAABTSTD | - | 000000000000 | 22.00 | 35.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 004 | SRAABI | PAABELMD | - | 000000000000 | 120 | 240 | - | 0 | 0 | 0 | 0 | SAMA |
| 005 | SRAABI | PAABELTD | - | 000000000000 | 30 | 90 | - | 0 | 0 | 0 | 0 | SAMA |
| 006 | SRAABI | PAABSHMD | - | 000000000000 | 3.00 | 5.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 007 | SRAABI | PAABSHTD | - | 000000000000 | 0.00 | 3.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 008 | SRAABI | PAABHZ00 | - | 000000000000 | 1.00 | 2.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 009 | SRAABI | PAABG400 | - | 000000000000 | 90 | 100 | - | 0 | 0 | 0 | 0 | SAMA |
| 010 | SRAABI | SAABSTTR | - | 000000000000 | 38 | 42 | - | 0 | 0 | 0 | 0 | SAMA |
| 011 | SRAABI | PAABFDNT | - | 000000000000 | 0.300 | 0.500 | - | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAELMD | - | 000000000000 | 120 | 240 | - | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAELTD | - | 000000000000 | 30 | 90 | - | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAFDNT | - | 000000000000 | 0.300 | 0.500 | - | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAFDTR | - | 000000000000 | 0.300 | 0.600 | - | 0.000 | 0.000 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAG400 | - | 000000000000 | 90 | 100 | - | 0 | 0 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAHZ00 | - | 000000000000 | 1.00 | 2.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHMD | - | 000000000000 | 3.00 | 5.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHTD | - | 000000000000 | 0.00 | 3.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSMD | - | 000000000000 | 11.00 | 18.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSTD | - | 000000000000 | 22.00 | 35.00 | - | 0.00 | 0.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | SAAASTTR | - | 000000000000 | 38 | 42 | - | 0 | 0 | 0 | 0 | SAMA |

## 5. File

| File | Isi |
|---|---|
| `MT_before_*.txt`, `MT_after_*.txt` | ZQM002 nilai tercetak, 2 run |
| `Q_before*.txt`, `Q_after*.txt` | Nilai asli + limit + waktu GET_DATA (`#T`), 2 run |
| `ALV_before_*.txt`, `ALV_after_*.txt` | ZQM003 per roll, 2 run |
| `*.time` | Waktu ujung ke ujung per DO |
| `h*_before.abap`, `h*_after.abap`, `runner_*.abap` | Harness |
| `build_matrix.py` | Generator dokumen ini |
