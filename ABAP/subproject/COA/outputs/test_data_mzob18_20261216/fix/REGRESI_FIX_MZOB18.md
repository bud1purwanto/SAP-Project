# Regresi fix MZOB-18 (ALIAS_TRANSLATE_GROUP + cek ZMAP_COA material batch) — DEV, 17 Des 2026

Metode: harness pool (GENERATE SUBROUTINE POOL dari include DEV + F01 patch), GET_DATA asli, read-only, tanpa ubah program.
Sumber: REG_orig.txt (program DEV saat ini) vs REG_fix.txt (dengan patch).

| DO | Baris orig | Baris fix | Status |
|---|---|---|---|
| 23 DO standar (6234–6286, 3757, 3759) | sama | sama | SAMA semua |
| 0085461246 (replika PRD MZOB-18) | 35 (3 grup, 7 MIC NONE) | 23 (2 grup) | BERUBAH — sesuai tujuan |
| 0085006290 (data uji SRGJBI alias MZOB-50) | 17 | 7 | BERUBAH — sesuai tujuan |

Catatan: selisih harness orig vs acuan 8 Des (6241, 6278, 6286, 3759, 6280/6282/6284) identik di orig dan fix → bukan akibat patch (perubahan data DEV / aturan sebelumnya).

Pembanding regresi DEV terakhir 15 Des (`outputs/regresi_dev_item15_20261215/off.txt`): 23 DO, 223/223 baris MIC+nilai **sama persis** dengan program DEV sekarang (orig). Selisih vs acuan 8 Des (6241, 6278, 6280/6282/6284, 6286, 3759) sudah ada sejak regresi 15 Des.

## Regresi live DEV setelah deploy user (17 Des 2026)
F01 DEV = `ZQMI_COA_F01_fix_mzob18.abap` (8.214 baris; TOP/F02/ALV/main tidak berubah). Program DEV asli dijalankan (GET_DATA, read-only) 25 DO, raw `REG_dev_live.txt`.

| Kelompok | Hasil |
|---|---|
| 23 DO skenario standar | MIC + nilai + lot **identik** dengan sebelum patch (= regresi 15 Des) dan prediksi pool |
| 0085461246 (AL-BASEFILM) | 23 baris, 2 kelompok, **identik** dengan prediksi pool |
| 0085006290 (data uji) | 7 baris, **identik** dengan prediksi pool |
