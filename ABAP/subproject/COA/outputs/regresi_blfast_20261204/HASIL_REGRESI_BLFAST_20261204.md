# Regresi Patch Performa Batch List XLSX (4 Des 2026)

## Ringkasan
- Masalah: Batch List DO besar di DEV (DO **0085006288**, 2.300 batch, 7 kolom) tidak terbuka setelah 7 menit (laporan Aisyah).
- Penyebab: `FORM DOWNLOAD_BATCH_LIST_XLSX` (`ZQMI_COA_F01`) menulis Excel sel per sel dengan 7–8 perintah OLE per sel, tiap perintah satu round trip ke SAP GUI/Excel (±122 ribu untuk DO 6288). Ambil data sendiri hanya ±19 dtk (GET_DATA 17,5 dtk + siapkan 1,2 dtk).
- Patch (sandbox-new saja, **DEV belum**): per sel hanya `Value` (+ format teks untuk angka berawalan 0 di kolom non-teks), diantre `NO FLUSH` dan dikirim per 200 baris. Format teks kolom tetap dari loop header; rata tengah + border dipasang sekali untuk seluruh area data. Bagian lain (lebar kolom AutoFit, header, orientasi, simpan) tidak berubah.
- Push sandbox-new: `RS_SYNTAX_CHECK` RC 0, readback identik. Diff hanya di dalam `DOWNLOAD_BATCH_LIST_XLSX` (`ZQMI_COA_F01_blfast.diff`).

## Cara uji
- Baseline isi Batch List 24 DO skenario (§0.1 STANDAR_SKENARIO_TESTING_COA + DO besar 6288) dari DEV: `../baseline_batchlist_skenario_dev_20261204/raw/`.
- `regresi_blfast.py`: emulasi loop data lama vs baru per sel (Value, NumberFormat, rata H/V, border) memakai data baseline, plus hitung perintah OLE dan round trip.
- Batasan: Excel OLE tidak bisa dijalankan dari server (SAP GUI Java Linux), jadi **waktu riil di Excel belum diukur**. Perlu uji di SAP GUI Windows.

## Hasil per DO
| Skenario | DO | Group | Kolom | Baris | Sel | Sel beda | OLE lama | Round trip lama | OLE baru | Round trip baru |
|---|---|---|---|---|---|---|---|---|---|---|
| JR-NOLOT-1MIC | 0085003757 | DOM-G | 6 | 6 | 36 | 0 | 264 | 264 | 80 | 9 |
| JR-NOLOT | 0085003759 | DOM-G | 6 | 5 | 30 | 0 | 220 | 220 | 68 | 9 |
| L-QM01,L-QM15 | 0085006234 | DOM-G | 6 | 12 | 72 | 0 | 528 | 528 | 152 | 9 |
| L-QM02 | 0085006235 | EXP-G | 7 | 20 | 140 | 0 | 1,060 | 1,060 | 288 | 9 |
| L-QM03 | 0085006240 | DOM-G | 6 | 49 | 294 | 0 | 2,156 | 2,156 | 596 | 9 |
| L-QM04 | 0085006241 | DOM-G | 6 | 20 | 120 | 0 | 880 | 880 | 248 | 9 |
| L-QM05,L-QM06 | 0085006242 | DOM-03 | 6 | 5 | 30 | 0 | 225 | 225 | 68 | 9 |
| L-QM07,L-QM08 | 0085006243 | DOM-03 | 6 | 17 | 102 | 0 | 765 | 765 | 212 | 9 |
| L-QM09 | 0085006244 | DOM-03 | 6 | 10 | 60 | 0 | 450 | 450 | 128 | 9 |
| L-QM10 | 0085006245 | DOM-03 | 6 | 14 | 84 | 0 | 630 | 630 | 176 | 9 |
| L-QM11 | 0085006270 | DOM-G | 6 | 14 | 84 | 0 | 616 | 616 | 176 | 9 |
| L-QM12 | 0085006271 | EXP-G | 7 | 14 | 98 | 0 | 742 | 742 | 204 | 9 |
| L-QM13 | 0085006272 | DOM-G | 6 | 23 | 138 | 0 | 1,012 | 1,012 | 284 | 9 |
| ML-QM01 | 0085006276 | EXP-01 | 11 | 12 | 132 | 0 | 972 | 972 | 284 | 9 |
| ML-QM02 | 0085006277 | EXP-01 | 11 | 18 | 198 | 0 | 1,457 | 1,457 | 421 | 9 |
| ML-QM03 | 0085006278 | DOM-G | 6 | 10 | 60 | 0 | 440 | 440 | 128 | 9 |
| ML-QM04 | 0085006279 | EXP-01 | 11 | 10 | 110 | 0 | 810 | 810 | 238 | 9 |
| AL-STRUKTUR | 0085006280 | DOM-G | 6 | 6 | 36 | 0 | 264 | 264 | 80 | 9 |
| AL-MIXED | 0085006281 | DOM-G | 6 | 2 | 12 | 0 | 88 | 88 | 32 | 9 |
| AL-VALUE1 | 0085006282 | DOM-G | 6 | 3 | 18 | 0 | 132 | 132 | 44 | 9 |
| AL-VALUE2 | 0085006284 | DOM-G | 6 | 2 | 12 | 0 | 88 | 88 | 32 | 9 |
| TTA-OUTSOURCE | 0085006285 | DOM-G | 6 | 3 | 18 | 0 | 132 | 132 | 44 | 9 |
| TTA-CONVERTING | 0085006286 | DOM-G | 6 | 2 | 12 | 0 | 88 | 88 | 32 | 9 |
| PERF-DO-BESAR | 0085006288 | EXP-G | 7 | 2,300 | 16,100 | 0 | 121,900 | 121,900 | 32,208 | 20 |

TOTAL sel 17,996, beda 0, round trip 135,919 -> 227

Semua sel sama (0 beda). Round trip ke GUI turun dari 135.919 menjadi 227 (DO 6288: 121.900 → 20).

## Uji lanjutan (SAP GUI Windows)
- sandbox-new: DO **0085002159** (1.800 batch) / **0085002158** (1.800 batch): Batch List → Open, catat waktu, bandingkan tampilan (isi, format teks nomor, border, rata tengah, lebar kolom) dengan versi lama.
- Setelah user deploy ke DEV: DO **0085006288**, lalu ulang snapshot `node snapshot_batchlist.mjs 2` ke folder baru dan `python3 compare.py` terhadap baseline.

## Berkas
- Source sebelum patch: `../ZQMI_COA_F01_sbx_pre_blfast_20261204.abap` (sandbox-new), `../ZQMI_COA_F01_dev_pre_blfast_20261204.abap` (DEV)
- Source patch: `../ZQMI_COA_F01_sbx_blfast_patch_20261204.abap`

## Setelah deploy DEV (4 Des 2026)
- Source `ZQMI_COA_F01` DEV = patch (identik).
- Snapshot ulang 24 DO di DEV (`snapshot_dev_after/`) vs baseline: **Identik 24, Beda 0** (`compare_dev_after.txt`).
- Uji GUI DEV 130 di display :121: DO 0085006288 → Print (item 10) → Batch List Open + Header: selesai **±5,8 dtk** tanpa error (GUI Java, tanpa Excel). Screenshot: `screenshots/`. Excel: sheet `9 Batch List Performa` di `../uji_gui_cr6_dev_20261203/UJI_GUI_CR_TRDK924975_DEV_20261203.xlsx`.
- Belum: waktu riil di SAP GUI Windows (Excel).
