# Smartform COA export: nama hari diganti "Surabaya" (4 Des 2026)

Permintaan Tim QA (Aisyah, chat 4 Des 08:18): tanggal COA export jadi `Surabaya, December 03, 2026`. Domestik tetap `Surabaya, 03 Desember 2026` (sudah di CR TRDK924975).

## Perubahan
| Objek | Node | Sebelum | Sesudah |
|---|---|---|---|
| Smartform **ZQMF_COA_EXPORT** | %CODE2 (V_DATE) | `RH_GET_DATE_DAYNAME` → `Thursday, December 03, 2026` | panggilan nama hari dihapus, teks tetap `Surabaya` → `Surabaya, December 03, 2026` |

Nama bulan tetap dari `ISP_GET_MONTH_NAME` (bahasa logon, sama seperti sebelumnya). Node dan form lain tidak berubah.

Kode %CODE2 sesudah:
```abap
* 04/12/2026 (Tim QA): nama hari diganti kota Surabaya
data: v_month like T247-LTX.
CALL FUNCTION 'ISP_GET_MONTH_NAME' ... LONGTEXT = v_month ...
concatenate 'Surabaya' ',' into v_date.
concatenate v_date v_month sy-datum+6(2) into v_date separated by space.
concatenate v_date ',' into v_date.
concatenate v_date sy-datum+0(4) into v_date separated by space.
```

## Status sandbox-new
- Upload `../ZQMF_COA_EXPORT_surabaya_candidate.xml`: STORE_OK, generate RC 0.
- Baca ulang (`../ZQMF_COA_EXPORT_sandbox-new_sbx_after_surabaya_20261204.xml`) sama persis dengan kandidat.
- Backup sebelum patch: `../ZQMF_COA_EXPORT_sandbox-new_before_surabaya_20261204.xml` (isi = DEV 4 Des).

## Uji render PDF (data dummy, form dipanggil langsung)
| Sistem | Baris tanggal |
|---|---|
| DEV (sebelum) | Friday, December 04, 2026 |
| Sandbox (sesudah) | Surabaya, July 11, 2029 (tanggal sistem sandbox 2029) |

Bagian lain halaman sama. Gambar: `BANDING_export_surabaya.png`.

## Untuk DEV (dikerjakan user)
- SMARTFORMS → ZQMF_COA_EXPORT → node %CODE2: ganti sesuai kode di atas (atau unggah kandidat XML), Activate.
- ZQMF_COA_EXPORT belum ada di CR TRDK924975: perlu ditambahkan ke task TRDK924976.
- Setelah di DEV: uji cetak DO export 6277, update sheet 3 Excel CR dan draf balasan GLPI (baris "COA export tidak berubah").

## Uji DEV (4 Des, setelah deploy user)
- Form DEV = sandbox (hanya beda header package/tanggal dibuat), `../ZQMF_COA_EXPORT_Development AIX_dev_after_surabaya_20261204.xml`.
- GUI DEV 130 (sesi :120 TRST-BUDI): ZQM002 DO 0085006277 → Print → Print COA → NIK 943 → popup header export → dialog Print (Print immediately dimatikan) → spool **24702**.
- PDF spool (`COA_export_DO6277_spool24702.pdf`): **"Surabaya, December 04, 2026"**. SESUAI.
- Screenshot: `gui/01..09`. Efek: 1 log cetak ZLOG_PRT_COA (sequence 2), 1 spool, tidak dikirim ke printer.
- Excel CR (`../uji_gui_cr6_dev_20261203/UJI_GUI_CR_TRDK924975_DEV_20261203.xlsx`) sheet 3 dan Ringkasan no 3 diperbarui.
