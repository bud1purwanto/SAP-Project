# Arsip Audit Mapping COA

Tombol **Audit Mapping** di toolbar MIC Panel Terpadu ZQM001A. Popup ALV menampilkan siapa dan kapan baris `ZMAP_COA` dibuat dan terakhir diubah.

Status 23 Des 2026: aktif kembali di sandbox-new atas permintaan Baginda, bersama perbaikan Back/Exit/Cancel. Arsip tetap disimpan.

Status historis 22 Des 2026: inisiatif Budi, belum ada permintaan user. Dilepas dari sandbox-new, belum pernah dipasang di DEV. Pasang lagi hanya jika ada laporan atau permintaan.

| File | Isi |
|---|---|
| `ZMAP_COA_MIC_dengan_audit_mapping.abap` | Source lengkap dengan fitur (7.737 baris) |
| `ZMAP_COA_MIC_base_DEV_20261222.abap` | Source DEV yang jadi dasar (7.605 baris) |
| `audit_mapping.patch` | Selisihnya, +132 baris (`NV_MIC_AUDIT`, `NV_AUDIT_VALUE`, tombol toolbar) |

Cara pasang lagi: ambil source DEV terbaru, terapkan `audit_mapping.patch`, syntax check, lalu push ke sandbox-new. Jangan push file lengkap kalau DEV sudah berubah. Tampilan popup di SAP GUI belum diuji.
