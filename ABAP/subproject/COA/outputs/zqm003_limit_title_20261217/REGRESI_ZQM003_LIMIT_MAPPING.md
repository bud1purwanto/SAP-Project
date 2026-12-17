# Regresi ZQM003 — Lower/Upper Limit dari mapping (17 Des 2026)

Metode: harness subroutine pool (program tidak diubah), ZQMI_COA_ALV sebelum vs sesudah patch.
DEV memakai source sandbox-new (= DEV). QA memakai source QA (= PRD). Pembanding independen: isi ZMAP_COA
(customer bila customer DO punya mapping material, selain itu umum; limit kosong = nilai SAP).

## Limit dari mapping (cek langsung ke ZMAP_COA)
| Sistem | DO | Material | Customer | MIC | Mapping L/U | ZQM003 sebelum | ZQM003 sesudah | ZQM002 | Status |
|---|---|---|---|---|---|---|---|---|---|
| QA | 85051593 | SREZKI | 1141000004 | PEZKFDMZ | - | 0.400 / 0.800 | 0.400 / 0.800 | 0.400 / 0.800 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | PEZKSTMZ | - | 36 / 44 | 36 / 44 | 36 / 44 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | PEZKSTPT | - | 44 / 50 | 44 / 50 | 44 / 50 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | SVLCELMD | - | 0 / 300 | 0 / 300 | 0 / 300 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | SVLCELTD | - | 0 / 80 | 0 / 80 | 0 / 80 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | SVLCSHMD | - | 0.00 / 5.00 | 0.00 / 5.00 | 0.00 / 5.00 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | SVLCSHTD | - | 0.00 / 4.00 | 0.00 / 4.00 | 0.00 / 4.00 | tanpa limit mapping, sama ZQM002 |
| QA | 85051593 | SREZKI | 1141000004 | SVLCTSMD | 16/26 | 12.00 / 0.00 | 16 / 26 | 16 / 26 | OK |
| QA | 85051593 | SREZKI | 1141000004 | SVLCTSTD | 20/30 | 22.00 / 0.00 | 20 / 30 | 20 / 30 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABELMD | 120/240 | 0 / 0 | 120 / 240 | 120 / 240 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABELTD | 30/90 | 0 / 0 | 30 / 90 | 30 / 90 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABFDNT | 0.20/0.35 | 0.000 / 0.000 | 0.20 / 0.35 | 0.20 / 0.35 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABG400 | 85/95 | 0 / 0 | 85 / 95 | 85 / 95 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABHZ00 | 1.5/3.5 | 0.00 / 0.00 | 1.5 / 3.5 | 1.5 / 3.5 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABSHMD | 3.0/5.0 | 0.00 / 0.00 | 3.0 / 5.0 | 3.0 / 5.0 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABSHTD | 0.0/2.0 | 0.00 / 0.00 | 0.0 / 2.0 | 0.0 / 2.0 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABTSMD | 11/18 | 0.00 / 0.00 | 11 / 18 | 11 / 18 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | PAABTSTD | 22/35 | 0.00 / 0.00 | 22 / 35 | 22 / 35 | OK |
| DEV | 85006289 | SRAABI | 1141000506 | SAABSTTR | 38/42 | 38 / 42 | 38 / 42 | 38 / 42 | OK |

MIC dengan limit mapping: 12/12 OK

## Regresi per DO (sebelum vs sesudah, dan sesudah vs ZQM002)
| Sistem | DO | Baris ZQM003 | Limit berubah | Method berubah | Value/New Value berubah | Sesudah ≠ ZQM002 |
|---|---|--:|--:|--:|--:|--:|
| DEV | 85003757 | 66 | 0 | 0 | 0 | 0 |
| DEV | 85003759 | 55 | 0 | 0 | 0 | 0 |
| DEV | 85006234 | 120 | 0 | 0 | 0 | 0 |
| DEV | 85006235 | 220 | 0 | 0 | 0 | 0 |
| DEV | 85006240 | 441 | 0 | 0 | 0 | 0 |
| DEV | 85006241 | 260 | 0 | 0 | 0 | 0 |
| DEV | 85006242 | 60 | 0 | 0 | 0 | 0 |
| DEV | 85006243 | 170 | 0 | 0 | 0 | 0 |
| DEV | 85006244 | 110 | 0 | 0 | 0 | 0 |
| DEV | 85006245 | 140 | 0 | 0 | 0 | 0 |
| DEV | 85006270 | 168 | 0 | 0 | 0 | 0 |
| DEV | 85006271 | 154 | 0 | 0 | 0 | 0 |
| DEV | 85006272 | 230 | 0 | 0 | 0 | 0 |
| DEV | 85006276 | 168 | 0 | 0 | 0 | 0 |
| DEV | 85006277 | 252 | 0 | 0 | 0 | 0 |
| DEV | 85006289 | 40 | 36 | 0 | 0 | 0 |
| DEV | 85006290 | 28 | 0 | 0 | 0 | 0 |
| QA | 85051593 | 18 | 4 | 0 | 0 | 0 |

Run awal (runner 1, sama metode): DO 85006181, 6278, 6279, 6280, 6282, 6284, 6287, 6288 = 0 beda; DO 85006286 PEYATH00 12/12 -> 11.64/12.35 (= ZQM002).
Catatan data: mapping dengan limit di DEV hanya 5 pasangan material/customer, di QA 6; PRD 604 baris (56 material).
