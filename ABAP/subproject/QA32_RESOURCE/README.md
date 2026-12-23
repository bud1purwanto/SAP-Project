# QA32_RESOURCE - Kolom Resource di QA32

| Atribut | Isi |
|---|---|
| Program utama | `RQEEAL10` lewat enhancement `ZQME0002` |
| TCODE | QA32, QA33, ZQA32A, ZQA32B, ZQA33 |
| Modul | QM |
| Server analisa | prod (read-only) |
| Server write | `sandbox-new` (TRS) |
| Dokumen status | [CHECKPOINT.md](CHECKPOINT.md) |
| Terakhir diperbarui | 2026-12-23 |

## Dokumen Kunci
| Dokumen | Isi |
|---|---|
| [Rancangan](docs/2026-12-23_RANCANGAN_QA32_KOLOM_RESOURCE.md) | Aturan, objek, antisipasi cancel, validasi, skenario uji |
| [Draf FM](src/ZQM_GET_LOT_RESOURCE.abap) | Belum dipasang |

## Test (baca saja)
| File | Isi |
|---|---|
| `tests/uji_draf_sandbox.mjs` | Jalankan draf sebagai report sementara di sandbox-new |
| `tests/cek_silang_sandbox.mjs` | Hitungan pembanding di luar ABAP |
| `tests/validasi_prd_des2026.mjs` | Validasi logika SR ke data PRD |
