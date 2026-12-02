# Status QA environment COA (2 Des 2026 sore)

Dicek langsung ke QA (TRQ client 320) lewat RFC_READ_TABLE, baca saja. Snapshot: scratchpad `val/qa_role.json`.

## 1. Transport
| No | CR | Isi | Di QA |
|:-:|---|---|---|
| 1 | TRDK924965 | Barrier (ZQMI_PENDING_BARRIER, ZQM004) | ✅ 1 Des 14:09 |
| 2 | TRDK924967 | 7 tabel COA | ✅ 1 Des 15:38 |
| 3 | TRDK924969 | Program mapping, ZQM001A/ZQM001B, ZMAP_GLOBAL | ✅ 1 Des 16:47 |
| 4 | TRDK924626 | ZQMI_COA + include, ZQM002/ZQM003, Smart Form, variant, revisi barrier | ✅ 2 Des 13:08 |

## 2. Objek di QA
| Objek | Status |
|---|---|
| Program ZQMI_COA, TOP/F01/F02/ALV, ZQMI_PENDING_BARRIER | ✅ versi 2 Des |
| Program ZMAP_COA, ZMAP_COA_MIC, ZMAP_COA_BATCH, ZMAP_GLOBAL | ✅ versi 1 Des |
| Tcode | ✅ ZQM001A→ZMAP_COA_MIC, ZQM001B→ZMAP_COA, ZQM002/ZQM003→ZQMI_COA, ZQM004→ZQMI_PENDING_BARRIER |
| Teks tcode | ✅ sesuai BP Step (ZQM002 "Print Cert. of Analysis & Batch List") |
| Title GUI | ✅ T0100 `Print Certificate of Analysis && Batch List` (tampil dengan "&"); MAIN101–103 Mapping COA |
| Smart Form | ✅ ZQMF_COA, ZQMF_COA_EXPORT (2 Des) |
| Tabel | ✅ 7 tabel COA aktif + ZLOG_BARRIER |
| Variant | ✅ ZQMI_COA REPORT (ZQM003), ZQMI_PENDING_BARRIER PENDING (ZQM004) |
| Tcode ZQM001 lama | tidak ada di QA (sesuai rencana) |

## 3. Data
| Data | Isi |
|---|---|
| ZMAP_COA | 2.845 baris (data uji dari Excel; QA tidak perlu penuh, PRD wajib penuh) |
| Batch List | GRP_COL 43 baris (5 group), GRP_CST 44 customer |
| Header COA Export | HDR_COL 68 baris (11 group), HDR_CST 15 customer |
| DO uji | 18 DO 0085051549–583 (dibuat 26 Nov) |
| ZLOG_COA | 9 baris, edit New Value oleh TRST-AISYAH 2 Des 15:47–16:01 (DO 0085051582, 0085051571), jadi testing ZQM003 di QA sudah berjalan |
| ZLOG_PRT_COA | 0, belum ada cetak ZQM002 di QA |

## 4. Role / otorisasi di QA: **belum disetting**
- Role baru **ZTS_QM_COA** (ZQM001A/B/002/003) dan **ZTS_QM_BARRIER_INSPECTION** (ZQM004) **belum ada** di QA (AGR_DEFINE kosong). Juga belum ada di DEV client 130.
- **Tidak ada role** di QA yang berisi S_TCODE **ZQM001A, ZQM001B, ZQM003, ZQM004**. Pengecualian: Z_INTERNALAUDIT, karena range T108–ZSD025 mencakup semua tcode COA.
- ZQM002 masih ada di role lama, jadi 7 user uji saat ini hanya bisa ZQM002:

| User | Role yang memberi ZQM002 | ZQM001A/B, ZQM003, ZQM004 |
|---|---|---|
| QAK_CRD01 | ZTS/ZTA/ZUN_QM_COORDINATOR_1 (+ QA12 dari ZQM_CANCEL_UD, ZTA/ZTE_QM_CANCEL_UD) | ❌ |
| QAK_CRD02 | ZTS_QM_REP_COORDINATOR | ❌ |
| QAK_02, QAK_05 | ZTS_QM_DELIVERY_KR_1 | ❌ |
| QAW_02 | ZTS_QM_DELIVERY_WR_1 | ❌ |
| QAK_07, QAK_12 | tidak ada | ❌ (ZQM004 belum ada) |

Semua 7 user aktif (USR02). Sesuai email Mugi 1 Des:
- QAK_CRD01 mendapat semua tcode.
- QAK_CRD02, QAK_05, QAK_02, QAW_02 mendapat ZQM001A/B/002/003.
- QAK_07, QAK_12 mendapat ZQM004.

Temuan review role (2 Des) yang masih terbuka:
- QA12 dihapus dari ZTS_QM_BARRIER_INSPECTION, padahal ZQM004 cancel UD lewat QA12.
- ZQM002 masih ada di ZTA_QM_COORDINATOR_1, ZTA_QM_DELIVERY_KR_1, ZUN_QM_COORDINATOR_1.
- Range Z_INTERNALAUDIT mencakup semua tcode COA.

## 5. Belum / next
- Basis membuat role ZTS_QM_COA + ZTS_QM_BARRIER_INSPECTION dan assign ke 7 user di QA, sebelum UAT memakai user QA.
- UAT/EUT: ZQM001A/B, ZQM002 (cetak), ZQM003, ZQM004. Sementara ini testing jalan dengan user IT.
- PRD: import CR 1→2→3→4, role, isi mapping penuh.
