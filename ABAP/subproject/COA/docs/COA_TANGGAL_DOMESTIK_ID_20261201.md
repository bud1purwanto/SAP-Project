# Tanggal COA Domestik Bahasa Indonesia

Tanggal: 1 Des 2026 · Status: **selesai di sandbox-new, DEV belum**

## Kebutuhan
Tanggal di bawah tabel COA: **domestik** pakai bahasa Indonesia, **export** tetap bahasa Inggris seperti sekarang.

## Sumber tanggal
Kedua Smart Form punya node kode `%CODE2` (output `V_DATE`, dicetak di `%TEXT15` sebagai `&V_DATE&`). Sebelumnya `RH_GET_DATE_DAYNAME` + `ISP_GET_MONTH_NAME` dengan `sy-langu` → `Tuesday, December 01, 2026`.

## Perubahan
- **`ZQMF_COA` (domestik)**: `%CODE2` diganti. Hari via `DATE_COMPUTE_DAY` (1 = Senin … 7 = Minggu), nama hari & bulan Indonesia ditulis langsung di kode (tidak bergantung teks bahasa Indonesia terpasang / bahasa logon). Format: `Selasa, 01 Desember 2026`.
- **`ZQMF_COA_EXPORT`**: tidak diubah (`Tuesday, December 01, 2026`).
- Program ABAP tidak berubah.

## Bukti sandbox-new
- Upload `outputs/ZQMF_COA_datefmt_id_candidate.xml`: STORE_OK, generate RC 0 (percobaan pertama RC 5 karena tipe `DAY` = `SCAL-INDICATOR`, sudah diperbaiki).
- Render PDF: domestik `Minggu, 08 Juli 2029`, export `Sunday, July 08, 2029` (tanggal sistem sandbox = 08.07.2029, hari Minggu benar). File: `outputs/coa_datefmt_20261201/`.
- Backup sebelum: `outputs/ZQMF_COA_sandbox-new_before_datefmt_20261201.xml`; sesudah: `outputs/ZQMF_COA_sandbox-new_after_datefmt_20261201.xml`.

## Rilis
Deploy Smart Form `ZQMF_COA` ke DEV oleh user. Objek `SSFO ZQMF_COA` sudah ada di task TRDK924627 (pos 23) / CR TRDK924626, jadi ikut transport tanpa diikat ulang.
