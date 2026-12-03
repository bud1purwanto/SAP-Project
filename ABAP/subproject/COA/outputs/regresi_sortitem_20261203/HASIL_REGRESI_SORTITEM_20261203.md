# Regresi patch ZQM002: urut per item DO + perbaikan header IT_LOT (3 Des 2026)

## Isi patch
| Include | Perubahan |
|---|---|
| ZQMI_COA_TOP | Field baru `ITEM_SORT` (LIPS-UECHA) di `IT_DATA` |
| ZQMI_COA_F01 | FORM `SET_ITEM_SORT`: item induk terkecil per VBELN + material COA |
| ZQMI_COA_F01 | `ITEM_SORT` disisipkan setelah `VBELN` di 3 SORT IT_DATA (START-OF-SELECTION, akhir GET_DATA, SELMAPPING) |
| ZQMI_COA_F01 | Posisi roll (`LV_LOT_IX`) disimpan di awal `LOOP AT IT_LOT`, dibaca ulang setelah `PERFORM GET_BAR_AVG` |

File: `outputs/ZQMI_COA_TOP_sortitem_patch.abap`, `outputs/ZQMI_COA_F01_sortitem_patch.abap`, diff `outputs/ZQMI_COA_sortitem.diff`. Base = DEV 3 Des (`*_Development AIX_sortitem_base.abap`, sama dengan sandbox-new sebelum patch).

## Bug lama yang ikut diperbaiki
`GET_BAR_AVG` (rata-rata barrier MVTR/O2TR) menjalankan `LOOP AT IT_LOT`. Sesudahnya header `IT_LOT` menunjuk roll terakhir DO, sehingga MIC berikutnya pada roll yang sedang diproses mendapat COA_MAT, MATNR, dan WERKS dari roll lain. Kunci VBELN/POSNR/CHARG sudah diamankan sejak patch perf 30 Nov, field lain belum.

Contoh DO 0085006288: 12 MIC roll SRA9JI (item 10, batch 0003882667) berlabel SRAAAI.

## Metode
Harness subroutine pool di DEV (client 130), program DEV tidak diubah:
- `h_asis.abap` = program DEV sekarang
- `h_patch.abap` = TOP + F01 patch

Runner `runner_reg.abap` mencetak:
- semua baris ZQM002 (`#M`), termasuk yang tidak tercentang, dalam urutan tampil: item, material, COA_MAT, path, CHK, NUMMIC, NUM, MIC, MIC batch, lot, nilai, nilai QM, min, max, METHOD, UOM, plant, range flag;
- semua baris ZQM003 (`#A`).

Suite = 23 DO standar (§0.4 STANDAR_SKENARIO_TESTING_COA) + DO 0085006288.

## Hasil
| DO | ZQM002 baris (asis/patch) | Isi ZQM002 | Urutan ZQM002 | ZQM003 baris | ZQM003 |
|---|---|---|---|---|---|
| 23 DO suite (6234, 6235, 6240–6245, 6270–6272, 6276–6286, 3757, 3759) | sama | SAMA | SAMA | sama | SAMA |
| **0085006288** | 50 / 38 | BEDA (disengaja) | BEDA (disengaja) | 30.300 / 30.300 | BEDA (disengaja) |

Rincian per DO ada di `tabel.md`.

### Selisih DO 0085006288
| Bagian | As-is | Patch |
|---|---|---|
| Urutan item ZQM002 | 10 (SRA9JI) → 30 (SRAAAI) → **10 berlabel SRAAAI** → 20 (SRAABI) | **10 (SRA9JI) → 20 (SRAABI) → 30 (SRAAAI)** |
| Baris ZQM002 | 50: ada 12 baris MIC SRA9JI tak tercentang berlabel SRAAAI | 38: 12 baris palsu hilang, MIC-nya sudah masuk kelompok SRA9JI |
| ZQM003 roll 900001 / 0003882667 | 12 MIC NUM **99999** (urutan mapping tidak ketemu) | NUM mapping 004–016 |
| Nilai, limit, lot (ZQM002 dan ZQM003) | – | **tidak ada yang berubah** |

Catatan: nilai inspeksi DO 6288 semuanya 0, jadi efek perbaikan header IT_LOT pada nilai rata-rata tidak terlihat di DO ini. Di 23 DO suite tidak ada yang berubah.

## Status
- Sandbox-new: TOP 566 / F01 7079, RC 0, readback sama dengan file patch.
- DEV: belum, deploy oleh user.

Hasil mentah: `raw/`.
