# Uji T-Code COA di QA via SAP GUI — 02.12.2026

Sistem TRQ client 320, user TRST-ABAP. Uji baca saja (buka tcode, tampil data). Tidak ada Save/Print/Upload/Submit.

| T-Code | Diuji | Hasil | Status |
|---|---|---|:-:|
| ZQM001A | Display Master Data COA | ALV mapping tampil | OK |
| ZQM001B | Mapping Batch List, Mapping Header COA | 5 group Batch List, 11 group Header tampil | OK |
| ZQM002 | DO 0085051549 (domestik), 0085051584 (export) | 11 dan 14 MIC tampil; MIC bernilai 0 karena hasil inspeksi QA tidak ada | OK |
| ZQM003 | DO 0085051549 | Report per roll tampil, nilai sama dengan ZQM002 | OK |
| ZQM004 | Pending List (plant 1000, 2013, batch SR 0002081006), layar Upload | 2 baris MVTR/O2TR NOT YET; layar upload tampil | OK |

Catatan: judul ZQM003 masih "Print Certificate of Analysis & Batch List". ZQM004 wajib Batch SR; lot barrier QA hanya data 2013 plant 1000.
Excel: `UJI_TCODE_COA_QA_20261202.xlsx`, screenshot di `screenshots/`.
