# Data Tuning Performa ZQM002 (GET_DATA) — Before / After

Patch: cache `ZQM_GET_BATCH_JR_BY_SR` / `ZQM_GET_BATCH_SR_BY_JR` per batch, `T_CABN` dari INITIALIZATION, blok rata-rata SR sibling GET_MIC sekali per pasangan lot (`src/perf_srjr_sbx/ZQMI_COA_F01.abap`).

Cara ukur DEV/QA: harness subroutine pool read-only (program di sistem tidak diubah), `GET RUN TIME` tepat di sekitar `PERFORM GET_DATA`, 3 run per DO, satu sesi RFC baru per run. Angka = detik di server SAP (tanpa overhead RFC/GUI). Median dipakai sebagai nilai acuan; run 1 bisa lebih lambat karena buffer DB masih dingin.

## DEV

| Skenario | DO | Material | Roll | Baris MIC | Before run 1–3 (dtk) | Before median (dtk) | After median (dtk) | Lebih cepat | Catatan |
|---|---|---|--:|--:|---|--:|--:|--:|---|
| L-QM01 / L-QM15 | `0085006234` | SRCADI | 12 | 10 | 0.075 / 0.075 / 0.076 | 0.075 |  |  |  |
| L-QM02 | `0085006235` | SRAABI | 20 | 11 | 0.672 / 0.664 / 0.671 | 0.671 |  |  |  |
| L-QM03 | `0085006240` | SRGIDI | 49 | 9 | 4.611 / 4.715 / 4.631 | 4.631 |  |  |  |
| L-QM04 | `0085006241` | SREWEI | 20 | 13 | 0.688 / 0.673 / 0.670 | 0.673 |  |  |  |
| L-QM05 / L-QM06 | `0085006242` | SRVC2I | 5 | 12 | 0.123 / 0.122 / 0.125 | 0.123 |  |  |  |
| L-QM07 / L-QM08 | `0085006243` | SREASI | 17 | 10 | 2.464 / 2.467 / 2.470 | 2.467 |  |  |  |
| L-QM09 | `0085006244` | SRAABI | 10 | 11 | 0.422 / 0.423 / 0.424 | 0.423 |  |  |  |
| L-QM10 | `0085006245` | SRGJBI | 14 | 10 | 0.756 / 0.750 / 0.749 | 0.750 |  |  |  |
| L-QM11 | `0085006270` | SRAABI | 14 | 12 | 0.399 / 0.383 / 0.423 | 0.399 |  |  |  |
| L-QM12 | `0085006271` | SRAABI | 14 | 11 | 0.358 / 0.358 / 0.360 | 0.358 |  |  |  |
| L-QM13 | `0085006272` | SREASI | 23 | 10 | 0.912 / 0.825 / 0.783 | 0.825 |  |  |  |
| ML-QM01 | `0085006276` | SRACBI | 12 | 14 | 0.262 / 0.255 / 0.256 | 0.256 |  |  |  |
| ML-QM02 | `0085006277` | SRACBI | 18 | 14 | 0.290 / 0.295 / 0.304 | 0.295 |  |  |  |
| ML-QM03 | `0085006278` | SRGLBI | 10 | 10 | 0.499 / 0.501 / 0.489 | 0.499 |  |  |  |
| ML-QM04 | `0085006279` | SREC7I | 10 | 10 | 0.194 / 0.191 / 0.194 | 0.194 |  |  |  |
| AL-STRUKTUR | `0085006280` | SRAABI, SRABDI | 6 | 9 | 0.389 / 0.375 / 0.379 | 0.379 |  |  |  |
| AL-MIXED | `0085006281` | SRAABI | 2 | 11 | 0.035 / 0.035 / 0.038 | 0.035 |  |  |  |
| AL-VALUE1 | `0085006282` | SRAABI | 3 | 9 | 0.277 / 0.280 / 0.279 | 0.279 |  |  |  |
| AL-VALUE2 | `0085006284` | SRAABI, SRAAAI | 4 | 9 | 0.553 / 0.575 / 0.560 | 0.560 |  |  |  |
| TTA-OUTSOURCE | `0085006285` | SRCBUX | 3 | 10 | 0.057 / 0.053 / 0.052 | 0.053 |  |  |  |
| TTA-CONVERTING | `0085006286` | SREYAI | 2 | 10 | 0.051 / 0.051 / 0.050 | 0.051 |  |  |  |
| JR-NOLOT-1MIC | `0085003757` | SRAAAI | 6 | 11 | 0.061 / 0.062 / 0.060 | 0.061 |  |  |  |
| JR-NOLOT | `0085003759` | SRAAAI | 5 | 11 | 0.240 / 0.240 / 0.265 | 0.240 |  |  |  |
| PERF-DO-BESAR | `0085006288` | SRA9JI, SRAAAI | 2300 | 38 | 17.403 / 17.686 / 17.605 | 17.605 |  |  |  |
| **Total** | | | | | | **31.900** | | | |

## QA

| Skenario | DO | Material | Roll | Baris MIC | Before run 1–3 (dtk) | Before median (dtk) | After median (dtk) | Lebih cepat | Catatan |
|---|---|---|--:|--:|---|--:|--:|--:|---|
| L-QM01 | `0085051555` | SRCADI | 2 | 11 | 0.234 / 0.063 / 0.063 | 0.063 |  |  |  |
| L-QM02 | `0085051551` | SRAABI | 18 | 11 | 0.377 / 0.145 / 0.140 | 0.145 |  |  |  |
| L-QM03 | `0085051556` | SRGIDI | 12 | 9 | 0.258 / 0.110 / 0.108 | 0.110 |  |  |  |
| L-QM04 | `0085051557` | SREWEI | 9 | 14 | 0.436 / 0.234 / 0.230 | 0.234 |  |  |  |
| L-QM05/06 | `0085051562` | SRVC2I | 2 | 12 | 0.057 / 0.024 / 0.024 | 0.024 |  |  |  |
| L-QM07/08 | `0085051563` | SREASI | 0 | 0 | 0.001 / 0.001 / 0.001 | 0.001 |  |  | DO kosong di sistem ini |
| L-QM09 | `0085051549` | SRAABI | 17 | 11 | 0.437 / 0.128 / 0.128 | 0.128 |  |  |  |
| L-QM10 | `0085051570` | SRGJBI | 2 | 10 | 0.760 / 0.096 / 0.093 | 0.096 |  |  |  |
| ML-QM01 | `0085051564` | SRIA5I | 24 | 10 | 0.281 / 0.174 / 0.173 | 0.174 |  |  |  |
| ML-QM02 | `0085051565` | SRACBI | 18 | 14 | 0.353 / 0.159 / 0.251 | 0.251 |  |  |  |
| ML-QM03 | `0085051571` | SRGLAI | 14 | 9 | 0.435 / 0.318 / 0.317 | 0.318 |  |  |  |
| ML-QM04 | `0085051572` | SRVLCX |  |  |  |  |  |  | STOP: material belum di mapping |
| AL-STRUKTUR | `0085051573` | SRAABI | 13 | 11 | 0.133 / 0.112 / 0.118 | 0.118 |  |  |  |
| AL-MIXED | `0085051577` | SRAABI | 14 | 11 | 0.274 / 0.170 / 0.114 | 0.170 |  |  |  |
| AL-VALUE2 | `0085051582` | SRAABI + SRAAAI | 11 | 22 | 0.272 / 0.133 / 0.134 | 0.134 |  |  |  |
| TTA-Z3 | `0085051583` | SRCBUX | 1 | 10 | 0.099 / 0.020 / 0.020 | 0.020 |  |  |  |
| TTA-CONV | `0085051578` | SREYAI | 1 | 9 | 0.173 / 0.038 / 0.036 | 0.038 |  |  |  |
| SRWCNI | `0085051579` | SRWCNI |  |  |  |  |  |  | STOP: material belum di mapping |
| **Total** | | | | | | **2.024** | | | |

## PRD

| Skenario | DO | Material | Roll | Lot SR Z04 | Before (dtk) | Sumber | After (dtk) |
|---|---|---|--:|--:|--:|---|--:|
| PRD-SS-514 | `0085462027` | SRAC2I | 514 | 5 | **504.5** | SAT1 07.12.2026 (ZQM002) | |
| PRD-SS-240 | `0085462028` | SRAC2I | 240 | 2 | **302.7** | SAT2 07.12.2026 (ZQM002) | |

