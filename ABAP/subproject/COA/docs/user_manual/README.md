# Panduan Pengguna (User Manual) — Modul COA & Barrier Inspection

Dokumen ini berisi panduan langkah demi langkah yang mudah diikuti untuk pengguna harian (Tim QA/QC, Operator Lab, dan Admin Pengiriman) pada sistem **SAP QA**.

---

## Daftar Panduan per Menu Transaksi

| No | Kode Menu | Nama Menu | Kegunaan Utama | Panduan Lengkap |
|:-:|:--|:--|:--|:--|
| 1 | **`ZQM001A`** | Mapping COA | Mengatur daftar parameter uji, batas toleransi, metode uji, dan urutan tampil per material/pelanggan | [Panduan ZQM001A (.docx)](USER_MANUAL_ZQM001A_MAPPING_COA.docx) · [(.md)](USER_MANUAL_ZQM001A_MAPPING_COA.md) |
| 2 | **`ZQM001B`** | Mapping Batch List & Header COA | Mengatur kolom apa saja yang tampil pada lembar Batch List dan bagian atas dokumen COA | [Panduan ZQM001B (.docx)](USER_MANUAL_ZQM001B_BATCHLIST_HEADER_COA.docx) · [(.md)](USER_MANUAL_ZQM001B_BATCHLIST_HEADER_COA.md) |
| 3 | **`ZQM002`** | Print Certificate of Analysis & Batch List | Mengecek hasil uji per surat jalan (ODO), menyesuaikan nilai bila perlu, dan mencetak COA & Batch List | [Panduan ZQM002 (.docx)](USER_MANUAL_ZQM002_PRINT_COA_BATCHLIST.docx) · [(.md)](USER_MANUAL_ZQM002_PRINT_COA_BATCHLIST.md) |
| 4 | **`ZQM003`** | Report COA | Melihat laporan riwayat hasil uji, perbandingan nilai asli vs nilai revisi, serta waktu cetak terakhir | [Panduan ZQM003 (.docx)](USER_MANUAL_ZQM003_REPORT_COA.docx) · [(.md)](USER_MANUAL_ZQM003_REPORT_COA.md) |
| 5 | **`ZQM004`** | Barrier Inspection Process | Memantau daftar antrean uji Barrier (MVTR & OTR), mengunduh template, mengunggah hasil lab Excel, dan menyimpan keputusan | [Panduan ZQM004 (.docx)](USER_MANUAL_ZQM004_BARRIER_INSPECTION.docx) · [(.md)](USER_MANUAL_ZQM004_BARRIER_INSPECTION.md) |

---

## Contoh Data Uji di SAP QA untuk Latihan

| Kode Menu | Contoh Data yang Dapat Dicoba |
|---|---|
| `ZQM001A` | Material: `SRAABI` (atau `SRAAAI` – `SRAACI`) |
| `ZQM001B` | Group bawaan: `DOM-G`, `EXP-G` · Group pelanggan: `DOM-01`, `EXP-01` |
| `ZQM002` | Nomor ODO Domestik: `0085051549` · Nomor ODO Export: `0085051584` |
| `ZQM003` | Nomor ODO tanpa revisi: `0085051549` · Nomor ODO dengan nilai revisi: `0085051582` |
| `ZQM004` | Plant: `2000`, Batch SR: `0000407203` (3 kali uji / `CYCLE = 3`, MVTR & OTR status Belum Diputuskan / Not Yet) |
