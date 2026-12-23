# ZQM029 — Copy Inspection Result dan evaluasi upload OD

| Atribut | Isi |
|---|---|
| Program utama | `ZQMI_COPY_INS_RESULT` |
| TCODE | `ZQM029` |
| Modul | QM |
| Server analisa | DEV AIX (TRD), QA (TRQ) |
| Server write program | `sandbox-new` (TRS) |
| Dokumen status | [CHECKPOINT.md](CHECKPOINT.md) |
| Terakhir diperbarui | 2026-12-23 |

## 1. Tujuan

Memeriksa apakah fasilitas upload hasil inspeksi ZQM029 sesuai untuk Optical Density setelah slitting.

## 2. Isi Folder

| Folder | Isi |
|---|---|
| `docs/` | Analisa dan bukti pemeriksaan |
| `src/`, `scripts/`, `tests/`, `outputs/` | Folder standar kerja sub-project |

## 3. Dokumen Kunci

- [Analisa upload OD](docs/2026-12-23_ANALISA_ZQM029_UPLOAD_OD.md)
- [User manual ZQM004 Barrier](../BARRIER/docs/USER_MANUAL_ZQM004_BARRIER_INSPECTION.md)

## 4. Objek SAP Terkait

| Objek | Jenis | Keterangan |
|---|---|---|
| `ZQMI_COPY_INS_RESULT` | Module pool | Layar awal 7000, upload layar 7100 |
| `ZQMR_COPY_INS_RESULT` | Report | Menu Report Inspection Result |
