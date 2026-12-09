# Regresi DEV setelah deploy CR TRDK924987 (9 Des 2026)

## Source DEV
ZQMI_COA_F01 (7.918 baris), F02 (1.415), TOP (585), ALV (635) di DEV **identik dengan sandbox-new**. Isinya v3 custmic ditambah dua patch lain dari sandbox-new: no.15 status lot (TOP/F01/F02) dan versi MIC dari plan (GET_PLAN_MIC). Kedua patch itu tidak tercantum di email CR TRDK924987.

## Regresi harness (26 DO, program DEV sesudah deploy)
`dev_after.txt` dibandingkan dengan `custmic_20261208/reg/asis2.txt` (DEV sebelum) dan `patch2.txt` (prediksi patch).

| Hasil | DO |
|---|---|
| Identik dengan sebelum deploy | 3757, 3759, 6234, 6235, 6240, 6241, 6243, 6244, 6245, 6248 (0 baris, sama), 6270, 6271, 6276, 6277, 6278, 6281, 6285, 6286, 6288 |
| Hanya kolom Item (perbaikan) | 6242, 6272, 6279 |
| Mapping customer berdiri sendiri | 6289 (11 → 10 MIC, Thickness hilang), 6280/6282/6284 (9 → 1 MIC, data uji 1141000514) |

Semua 26 DO **sama persis dengan prediksi patch2**. Catatan: 6248 sempat terbaca 10 MIC karena sisa sesi RFC dari DO 6245; dijalankan ulang di sesi terpisah hasilnya 0 baris (`dev_6248.txt`).
Kolom status no.15 (LOT_ST) tidak ikut dibandingkan di harness ini.

## Uji GUI DEV :120, DO 85006289 (customer 1141000506, SRAABI item 10+20)
- 10 MIC, Thickness (PAABTH00) tidak tampil, kolom Item seragam 10. Sesuai.
- **Masalah:** kolom Out Limit menampilkan teks mentah `@5D\QMIC...` dan bukan ikon. Penyebabnya, TOP OUT_ICON sudah C60 (ikon + tooltip no.15), tapi layar 0100/0200 DEV masih panjang 9 (generate 8 Des 11:47). Readback layar sandbox-new juga panjang 9.
- Uji centang dan Print belum selesai karena :120 ternyata dipakai bersamaan lewat VNC web (layar berpindah ke ZQM001A "Mapping COA - Add New").

Screenshot: `screenshot/`.
