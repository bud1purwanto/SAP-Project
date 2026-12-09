# ZQM001A (ZMAP_COA_MIC) – tolak Lower Limit > Upper Limit

Tanggal: 9 Des 2026 · Sumber: email Pak Mugi 8 Des ("RE: Go Live Enhancement: SAP Enhancement Streamlined COA"), DO PRD 85462026 SRCANX (limit terbalik → Out Limit, COA tidak bisa dicetak).

## Perubahan (sandbox-new, $TMP)
- FORM baru `CHECK_LIMIT_ORDER`: jika Lower dan Upper terisi dan Lower > Upper → pesan
  `Lower Limit <x> is greater than Upper Limit <y>!`, baris merah, tidak disimpan.
- Dipanggil di `F_CREATE_DATA` (Create + Upload) dan `F_CHANGE_DATA` (Edit), setelah cek format angka.
- Koma dibaca titik desimal (sama dengan `PARSE_LIMIT_TO_RAW` ZQM002). Lower = Upper diterima.
  Salah satu kosong / bukan angka valid → tidak dicek di form ini.

## Berkas
- Sebelum: `ZMAP_COA_MIC_sandbox-new_before_limit_order_20261209.abap` (identik PRD)
- Sesudah: `ZMAP_COA_MIC_sandbox-new_after_limit_order_20261209.abap`
- Harness: `scripts/hrn_zmap_coa_mic_limit_order.mjs` (tanpa tulis DB)

## Hasil uji
Syntax check RC 0. Harness 13/13 OK:

| Lower | Upper | Hasil |
|---|---|---|
| 100 | 30 | ditolak |
| 2 | 0.5 | ditolak |
| 2,5 | 1,5 | ditolak |
| 130 | 120 | ditolak |
| 0.5 | 150 | lolos |
| 19 | 26 | lolos |
| 24.25 | 25.75 | lolos |
| 1,5 | 2,5 | lolos |
| 10 | 10 | lolos |
| 0,200 | 0.6 | lolos |
| (kosong) | 30 | lolos |
| 100 | (kosong) | lolos |
| 1.000.5 | 2 | lolos (bukan angka valid) |

## Belum
- Uji GUI (Upload file + Edit) belum.
- DEV / CR belum (atas perintah user).
- Baris PRD yang sudah terbalik tidak tersentuh; perbaiki lewat Edit (Edit kini menolak baris terbalik saat Save).
- Poin 2 (MIC vs Mapping for Get Insp.) belum dikerjakan.
