# ZMAP_TYPE — Maintenance mapping lintas program

| Atribut | Isi |
|---|---|
| Program utama | `ZMAP_TYPE` |
| TCODE | `SE38` untuk menjalankan report. Transaksi langsung belum ditemukan pada sandbox-new. |
| Modul | ABAP lintas modul |
| Server analisa | sandbox-new, hanya baca |
| Dokumen status | [CHECKPOINT.md](CHECKPOINT.md) |
| Terakhir diperbarui | 2026-12-22 |

## 1. Tujuan

Pemeliharaan mapping yang dipakai program SAP lintas modul. Sub-project ini menangani report maintenance dan desain panelnya.

## 2. Isi Folder

| Folder | Isi |
|---|---|
| `src/` | Salinan kerja ABAP |
| `scripts/` | Skrip pendukung |
| `docs/` | Analisa dan rancangan |
| `tests/` | Skenario uji |
| `outputs/` | Mockup dan bukti |

## 3. Dokumen Kunci

[Konsultasi Panel Terpadu](docs/2026-12-22_ANALISA_PANEL_TERPADU_ZMAP_TYPE.md)

[Implementasi menu Panel Terpadu](docs/BRIEF_MENU_PANEL_TERPADU.md)

## 4. Aturan Khusus Sub-Project

Aturan mapping per konsumen tetap dirujuk ke sub-project terkait. Identifikasi program pemakai dan arti setiap field sebelum mengubah mapping.

## 5. Objek SAP Terkait

| Objek | Jenis | Keterangan |
|---|---|---|
| `ZMAP_TYPE` | Report dan tabel | Maintenance klasik dan penyimpanan mapping |
| `ZMAP_COA_MIC` | Report | Referensi desain Panel Terpadu ZQM001A |
