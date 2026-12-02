# Matrix CR COA Automation

Sumber: E071 DEV (TRD), dicek 1 Des 2026 sore setelah objek dipindah ke masing-masing CR. Ref Issue 26032-01.

## Ringkasan CR

| Urutan | CR | Task | Deskripsi | Status | Jumlah objek |
|:-:|---|---|---|---|:-:|
| 1 | TRDK924965 | TRDK924966 | AB - Create new program Barrier Inspection Result for COA | Released (sudah di QA) | 2 |
| 2 | TRDK924967 | TRDK924968 | AB - Create table for COA Automation | Released 15:29, **sudah di QA** (import 15:38, RC 4) | 14 |
| 3 | TRDK924969 | TRDK924970 | AB - Create New Program Mapping COA & Batch List | Released, **sudah di QA** (1 Des 16:47) | 7 |
| 4 | TRDK924626 | TRDK924627 | AB - Enhancement Program for COA Automation Project | Released, **sudah di QA** (2 Des 13:08) | 13 |

Urutan import ke QA/PRD: 1 → 2 → 3 → 4.

## Matrix objek × CR

✅ = objek ada di CR tersebut. Setiap objek hanya ada di satu CR.

| No | Object Type | PGMID / Obj | Object | Keterangan | 1 Barrier | 2 Tabel | 3 Master Data | 4 Print & Report |
|:-:|---|---|---|---|:-:|:-:|:-:|:-:|
| 1 | Program | R3TR PROG | ZQMI_PENDING_BARRIER | Barrier Inspection Process | ✅ | | | |
| 2 | Tcode | R3TR TRAN | ZQM004 | Barrier Inspection Process | ✅ | | | |
| 3 | Table | R3TR TABL | ZMAP_COA | Mapping Data COA | | ✅ | | |
| 4 | Table | R3TR TABL | ZMAP_COA_GRP_COL | COA Batch List: Kolom per Group | | ✅ | | |
| 5 | Table | R3TR TABL | ZMAP_COA_GRP_CST | COA Batch List: Customer per Group | | ✅ | | |
| 6 | Table | R3TR TABL | ZMAP_COA_HDR_COL | COA Export Header: Field per Group | | ✅ | | |
| 7 | Table | R3TR TABL | ZMAP_COA_HDR_CST | COA Export Header: Customer per Group | | ✅ | | |
| 8 | Table | R3TR TABL | ZLOG_COA | Log Data COA | | ✅ | | |
| 9 | Table | R3TR TABL | ZLOG_PRT_COA | Log Print COA (ZQM002) | | ✅ | | |
| 10 | Table definition | LIMU TABD | ZMAP_COA | Definisi tabel | | ✅ | | |
| 11 | Table definition | LIMU TABD | ZMAP_COA_GRP_COL | Definisi tabel | | ✅ | | |
| 12 | Table definition | LIMU TABD | ZMAP_COA_GRP_CST | Definisi tabel | | ✅ | | |
| 13 | Table definition | LIMU TABD | ZMAP_COA_HDR_COL | Definisi tabel | | ✅ | | |
| 14 | Table definition | LIMU TABD | ZMAP_COA_HDR_CST | Definisi tabel | | ✅ | | |
| 15 | Table definition | LIMU TABD | ZLOG_COA | Definisi tabel | | ✅ | | |
| 16 | Table definition | LIMU TABD | ZLOG_PRT_COA | Definisi tabel | | ✅ | | |
| 17 | Program | R3TR PROG | ZMAP_COA | Mapping Batch List & Header COA | | | ✅ | |
| 18 | Program | R3TR PROG | ZMAP_COA_MIC | Mapping COA | | | ✅ | |
| 19 | Program | R3TR PROG | ZMAP_COA_BATCH | Mapping Batch List & Header COA (per group) | | | ✅ | |
| 20 | Program source | LIMU REPS | ZMAP_GLOBAL | Menu mapping global (source) | | | ✅ | |
| 21 | Program text | LIMU REPT | ZMAP_GLOBAL | Menu mapping global (text elements) | | | ✅ | |
| 22 | Tcode | R3TR TRAN | ZQM001A | Mapping COA | | | ✅ | |
| 23 | Tcode | R3TR TRAN | ZQM001B | Mapping Batch List & Header COA | | | ✅ | |
| 24 | Program | R3TR PROG | ZQMI_COA | Print Certificate of Analysis & Batch List / Report COA | | | | ✅ |
| 25 | Program (include) | R3TR PROG | ZQMI_COA_TOP | Include data | | | | ✅ |
| 26 | Program (include) | R3TR PROG | ZQMI_COA_F01 | Include logic | | | | ✅ |
| 27 | Program (include) | R3TR PROG | ZQMI_COA_F02 | Include screen | | | | ✅ |
| 28 | Program (include) | R3TR PROG | ZQMI_COA_ALV | Include report ALV | | | | ✅ |
| 29 | Tcode | R3TR TRAN | ZQM002 | Print Cert. of Analysis & Batch List | | | | ✅ |
| 30 | Tcode | R3TR TRAN | ZQM003 | Report COA | | | | ✅ |
| 31 | Smart Form | R3TR SSFO | ZQMF_COA | Form COA domestik + Batch List | | | | ✅ |
| 32 | Smart Form | R3TR SSFO | ZQMF_COA_EXPORT | Form COA export | | | | ✅ |
| 33 | Smart Style | R3TR SSST | ZQMF_COA | Style form COA | | | | ✅ |
| 34 | Variant | LIMU VARX | ZQMI_COA REPORT | Variant ZQM003 | | | | ✅ |
| 35 | Program source | LIMU REPS | ZQMI_PENDING_BARRIER | Revisi barrier setelah CR 1 naik ke QA | | | | ✅ |
| 36 | Variant | LIMU VARX | ZQMI_PENDING_BARRIER PENDING | Variant ZQM004 (pos 47, diikat 1 Des 16:35) | | | | ✅ |

## Rekap per object type

| Object Type | 1 Barrier | 2 Tabel | 3 Master Data | 4 Print & Report | Total |
|---|:-:|:-:|:-:|:-:|:-:|
| Program | 1 | | 3 | 5 | 9 |
| Program source / text (LIMU REPS/REPT) | | | 2 | 1 | 3 |
| Tcode | 1 | | 2 | 2 | 5 |
| Table | | 7 | | | 7 |
| Table definition (LIMU TABD) | | 7 | | | 7 |
| Smart Form | | | | 2 | 2 |
| Smart Style | | | | 1 | 1 |
| Variant | | | | 2 | 2 |
| **Total** | **2** | **14** | **7** | **13** | **36** |

## Catatan
- Variant `ZQMI_PENDING_BARRIER` `PENDING` sudah diikat ke CR 4 (`TRDK924627` pos 47, `LIMU VARX`, 1 Des 16:35) agar ikut ter-transport ke PRD.
- ZLOG_BARRIER tidak perlu CR: sudah ada di QA dan PRD.
- Tcode ZQM001 tidak ikut transport (dipecah menjadi ZQM001A/ZQM001B).
- ZMAP_GLOBAL juga tercatat di request TRD_P00023 (TRST-BASIS); perlu dikonfirmasi ke Basis.
- Detail pembagian dan langkah: `PEMBAGIAN_CR_COA_20261201.md`.
