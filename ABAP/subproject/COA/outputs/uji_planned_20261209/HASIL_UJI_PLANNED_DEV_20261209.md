# Uji case PLANNED tracker COA di DEV (9 Des 2026)

DEV TRD 130 lewat SAP GUI :120, sesudah deploy CR TRDK924987 (task TRDK924988). Excel: `HASIL_UJI_PLANNED_DEV_20261209.xlsx` (satu sheet per case). Screenshot: `screenshot/`.

| No | Case | Hasil |
|---|---|---|
| 7 | Item campur (Pak Yopi) | OK: DO 6289 semua Item 10; uncheck/centang 1 baris = semua baris SRAABI |
| 8 | Thickness tetap muncul (Pak Yopi) | OK: DO 6289 10 MIC mapping customer, PAABTH00 tidak tampil |
| 9 | Lower > Upper (Pak Mugi) | OK: Upload 230–140 dan 40–22 ditolak, 140,5–230 lolos cek limit; Edit 25–20 ditolak, tabel tidak berubah |
| 12 | Expired Date/Days (Pak Hadi) | OK lewat harness: DO 6201 Expired Date 14.08.2013, Expired Days "180 Days"; ZQM001B menawarkan EXPIRED_DAYS. File Excel Batch List tidak bisa dibuka di GUI Java Linux (tanpa OLE) |
| 15 | Status lot MIC (Pak Mugi) | OK: R/T/L kuning + tooltip, merah "Di luar limit 102 - 108", Print ditolak dengan pesan spesifik; value Save manual tanpa ikon, Print lolos |

## Temuan
- Layar 0100/0200 DEV awalnya OUT_ICON panjang 9 → kolom Out Limit teks "@5D\Q…" tanpa hover. User ubah ke 60 (14:03); diuji ulang OK. Layar + R3TR PROG ZQMI_COA ditambahkan ke task TRDK924988.
- Status M (MIC tidak ada di plan) belum ada data uji.

## Data
Tidak ada data DEV yang disimpan: ZQM001A Create Data tidak ditekan, Edit ditolak (cek RFC 25.00–35.00), ZQM001B tidak disimpan (EXPIRED_DATE tetap 2 baris). Batch List gagal simpan file (tanpa Excel).
