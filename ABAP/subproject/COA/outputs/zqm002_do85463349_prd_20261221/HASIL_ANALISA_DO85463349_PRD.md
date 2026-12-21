# Analisa PRD DO 0085463349 (SRAPHI, JR aktual JRATBI) — 21 Des 2026, baca saja

## Data PRD
- DO 0085463349, cust 1141000869, GI 18 Des. Item 10 SRAPHI, batch 0034278082/83/84 (order P21015504259).
- ZMAP_COA SRAPHI (umum, 11 baris): 10 MIC PAPH* = JR Base Film, SAPHSTTR = SR Base Film.
- Lot JR aktual 040001078434 = Z02 JRATBI batch 0034280899, plan PL7.20J. QAMV 23 MIC, semua PATB*; QAMR semua ada hasil.
- JRAPHI normal pakai plan PLE7.-20 (MIC PAPH*); JRATBI pakai PL7.20J (MIC PATB*).

## Program (source PRD ZQMI_COA_F01, 8.197 baris)
- GET_MIC baris 1290-1296: mapping 'JR Base Film' -> INS = LOT_JR_BASE.
- Baris 1347-1351: SELECT QAMV WHERE PRUEFLOS = INS AND VERWMERKM = LV_QMIC (MIC persis).
- LV_QMIC hanya diterjemahkan oleh TTA_MAP_MIC (baris 1303-1314) bila GV_TTA = 'X' (outsource TTA batch 9* + Z3).
- Selain itu hanya pengecualian MVTR/OTR. Tidak cocok -> SEQ 99, INSLOT kosong -> value 0.
- TTA_MAP_MIC (baris 7220) sudah punya aturan RULE: MIC(1) + MATNR+2(3) + MIC+4(4).
  Dengan material JRATBI: PAPHTH00 -> PATBTH00 dst., 10/10 ada di lot 040001078434.

## Kesimpulan
Program memang belum mengakomodasi JR Base Film beda kode material (non-TTA): pencocokan MIC persis, penerjemah MIC hanya aktif untuk TTA.

## Nilai lot 040001078434 (acuan COA manual)
| MIC mapping | MIC lot | Deskripsi | Mean | n |
|---|---|---|---|---|
| PAPHTH00 | PATBTH00 | Thickness | 20.0343 | 172 |
| PAPHTSMD | PATBTSMD | Tensile Strength MD | 15.3278 | 9 |
| PAPHTSTD | PATBTSTD | Tensile Strength TD | 30.8278 | 9 |
| PAPHELMD | PATBELMD | Elongation MD | 195.4778 | 9 |
| PAPHELTD | PATBELTD | Elongation TD | 67.3333 | 9 |
| PAPHSHMD | PATBSHMD | Shrinkage MD | 4.4267 | 3 |
| PAPHSHTD | PATBSHTD | Shrinkage TD | 0.2400 | 3 |
| PAPHHZ00 | PATBHZ00 | Haze | 1.3067 | 15 |
| PAPHG400 | PATBG400 | Gloss 45° | 93.3889 | 9 |
| PAPHFDNT | PATBFDNT | COF Untreated Side Dyn | 0.3480 | 1 |
