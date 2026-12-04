# Uji GUI DEV CR TRDK924975 (revisi QA COA), 3 Des 2026

Sistem: DEV AIX (TRD) client 130, SAP GUI Java di server (sesi PCR TRST-BUDI, display :120). Objek CR dipasang user 15:36 dan sudah tervalidasi (source = patch, syntax RC 0).

Excel: `UJI_GUI_CR_TRDK924975_DEV_20261203.xlsx` (sheet Ringkasan + 1 sheet per permintaan). Screenshot di `gui/`, PDF COA dari spool di folder ini, data Batch List di `data/`, generator `build_excel.py`.

| No | Permintaan | Data uji | Hasil | Status |
|---|---|---|---|---|
| 1 | MIC ZQM002 urut per item DO | DO 6288 (item 10, 20, 30) | Screen 0100 urut 10 → 20 → 30 (dulu 10, 30, 20) | SESUAI |
| 2 | Validasi out limit di screen 0100 | DO 6234 kosong, 6235 out limit, 6277 OK | 6234 dan 6235 diblok di 0100 dengan pesan screen 2; 6277 masuk 0200 | SESUAI |
| 3 | Hari diganti Surabaya (domestik) | DO 6272 domestik, 6277 export | Domestik "Surabaya, 03 Desember 2026"; export tetap "Thursday, December 03, 2026" | SESUAI |
| 4 | Title 14, subtitle 12 | PDF spool 6272 dan 6277 | Title 14pt, header/tanggal 12pt (domestik dan export) | SESUAI |
| 5 | Expired Date Batch List dan Shelf Life header = ZZEXPIREDLIVE | DO 6201 (DOM-01), 6087 (DOM-02), 6277 (export) | Batch List "180 Days"/"365 Days" = ZZEXPIREDLIVE tiap batch (8/8); popup header Shelf Life "180 Days" (terkecil), tercetak "180 DAYS" | SESUAI |
| 6 | Total Roll = 1, Total Weight per pallet kosong | DO 6277 (EXP-01), 18 baris | 18/18 baris Total Rol 1, Total Weight kosong | SESUAI |

## 1. Urut item (DO 0085006288)
| Item | Material | Posisi di screen 0100 |
|---|---|---|
| 10 | SRA9JI | halaman 1 paling atas |
| 20 | SRAABI | setelah item 10 |
| 30 | SRAAAI | setelah item 20 |

Screenshot: `gui/11_DO6288_screen0100.png`, `12_DO6288_hal2.png`, `13_DO6288_hal3.png`.

## 2. Validasi screen 0100
| DO | Kondisi | Hasil klik Print di 0100 |
|---|---|---|
| 0085006234 | Elongation/Tensile 0 (belum di-record) | Popup "Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA.", tetap di 0100 |
| 0085006235 | COF Untreated Side Dyn 0.265 (limit 0.300–0.500) | Popup "Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA.", tetap di 0100 |
| 0085006277 | 14 MIC dalam limit | Masuk screen 0200 |

## 3–4. Print COA (Surabaya, title 14pt)
Cetak dari GUI: Print COA → NIK 943 → dialog Print, "Print immediately" dimatikan sehingga hanya masuk spool. Spool 24694 (6272) dan 24693 (6277) diubah ke PDF lewat RFC.

| DO | Form | Tanggal tercetak | Title | Header/tanggal |
|---|---|---|---|---|
| 6272 domestik | ZQMF_COA | Surabaya, 03 Desember 2026 | 14pt | 12pt |
| 6277 export | ZQMF_COA_EXPORT | Thursday, December 03, 2026 (tidak berubah) | 14pt | 12pt |

Ukuran diukur dari tinggi kotak teks PDF: title 12,6 dan teks lain 10,8 (= 0,9 × ukuran font).

## 5. Shelf Life / Expired Date
| DO | Batch | Production Date | ZZEXPIREDLIVE | Expired Date Batch List |
|---|---|---|---|---|
| 6201 | 0000278480 s.d. 0000278483 | 15.02.2013 | 180 | 180 Days |
| 6087 | 0000228109 | 01.02.2013 | 180 | 180 Days |
| 6087 | 0000362393 | 08.08.2018 | 180 | 180 Days |
| 6087 | 0000365726 | 08.03.2019 | 365 | 365 Days |
| 6087 | 0000395320 | 20.09.2023 | 180 | 180 Days |

Header export DO 6277: 18 batch, semua ZZEXPIREDLIVE 180 → popup Shelf Life terisi "180 Days"; setelah dicentang tercetak "Shelf Life : 180 DAYS". Huruf kapital berasal dari smartform export, sama dengan field header lain.

## 6. Total Roll dan Total Weight (DO 0085006277)
18/18 baris: Total Rol = 1, Total Weight per palet kosong. Rincian per baris di sheet 6.

## Batasan uji
- Download Batch List (OLE Excel) tidak bisa di SAP GUI Java Linux: "XLSX gagal disimpan; workbook tetap dibuka". Tombol dan popup Batch List diuji di GUI. Isi Batch List diambil lewat RFC dengan memanggil FORM program DEV yang sama (GET_DATA → PREPARE_DYNAMIC_ROLL_COLUMNS → GET_COA_COL_VALUE).
- Print preview tidak dipakai karena macet di GUI Java. COA dicetak ke spool lalu dibaca lewat RFC.
- Efek uji di DEV: 2 log cetak baru di ZLOG_PRT_COA (DO 6277 dan 6272, NIK 943) dan 2 spool yang tidak dikirim ke printer. Tidak ada data transaksi yang diubah.

## 9. Performa Batch List DO besar (tambahan 4 Des 2026)

Laporan Aisyah: Batch List DO **0085006288** (2.300 batch) belum terbuka setelah 7 menit. Patch `ZQMI_COA_F01` (`DOWNLOAD_BATCH_LIST_XLSX`: Cells + Value `NO FLUSH`, kirim per 200 baris, rata tengah + border sekali per range) sudah di DEV (deploy user 4 Des; source DEV = patch).

| Langkah (DEV 130, display :121) | Hasil | Status |
|---|---|---|
| ZQM002 DO 0085006288, F8 | Tampil 3 item (10 SRA9JI, 20 SRAABI, 30 SRAAAI) | SESUAI |
| Print semua baris | Popup "Tipe film tidak boleh berbeda!" (validasi lama) | SESUAI |
| Centang 16 MIC item 10, Print | Masuk screen 0200 | SESUAI |
| Batch List → Open + Tampilkan Header → OK | Selesai ±5,8 dtk, kembali ke screen 0200 tanpa error | SESUAI |

- GUI Java Linux tidak punya Excel: waktu di atas belum termasuk Excel mengisi sel. Perkiraan waktu riil di Windows ±25–40 dtk total; versi lama >7 menit.
- Regresi isi Batch List 24 DO skenario (DEV setelah patch vs baseline sebelum patch): **24/24 identik**. Emulasi format sel lama vs baru: 0 beda; round trip OLE 135.919 → 227 (DO 6288: 121.900 → 20). Detail: `../regresi_blfast_20261204/`.
- Excel: sheet `9 Batch List Performa` (sheet 7–8 = Barrier ZQM004).
