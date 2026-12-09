# Review + regresi: versi MIC (Valid From terbaru) — 9 Des 2026

Sumber: diskusi Mbak Alfa (Topic MIC, COA Automation).
Dibandingkan: F01 DEV (sudah GET_PLAN_MIC) vs F01 sandbox-new (+ GET_QPMK_LATEST / GET_QPMT_LATEST). TOP/F02/ALV DEV = sandbox-new (0 beda).
Source DEV & sandbox-new diambil ulang 9 Des sebelum uji (`ZQMI_COA_*_micrev1209.abap`).

## Review terhadap permintaan
| Permintaan | Status |
|---|---|
| MIC ada di inspection lot: ikut versi plan saat lot dibuat | Sudah (QAMV), tidak diubah |
| Tanpa lot: limit dari inspection plan, bukan master | Sudah di DEV (GET_PLAN_MIC) |
| Tanpa lot, MIC tak ada di plan: master Valid From terbaru | Patch sandbox-new (GET_QPMK_LATEST), DEV belum |
| Desimal tampilan (MICFMT) pakai Valid From terbaru | Patch sandbox-new, DEV belum |
| Teks MIC (QPMT) versi terbaru | Patch sandbox-new, DEV belum |

## Uji unit (DEV, plant 1000): logika lama vs baru
| MIC | Lama (ver, desimal, lower-upper) | Baru |
|---|---|---|
| RESP30DT | v1, 0, 0-0 | v2, 1, 500-1000 |
| RESP30MR | v1, 0, 0-0 | v2, 1, 0-4 |
| REEAG5MR | v1, 0, 0-3 | v2, 1, 0-5 |
| XP6EGMLA | v1, 0, 16-20 | v2, 0, 237-241 |
| XP6EGMLN | v1, 1, 247-251 | v2, 1, 217-221 |
| XFBSFHAB | v1, 1, 150.5-154.5 | v2, 1, 188-192 |
| PKKTBECD | v1, 0, 400-900 | v1 (Valid From 23.01.2013 > v2 01.01.2013), sama |
| PCADELMD | v1 | v1, sama |

## Regresi 26 DO (24 skenario + JR-NOLOT 0085003759/0085003757), ZQM002 via harness DEV
Base (source DEV) vs patch (source sandbox-new): 271 baris, **0 beda**, 0 error. Hasil juga sama dengan run 13:20 (GET_PLAN_MIC).
Catatan: tidak ada DO uji yang memakai MIC berversi >1, jadi 0 beda = tidak ada regresi, belum membuktikan nilai versi baru lewat DO penuh.
