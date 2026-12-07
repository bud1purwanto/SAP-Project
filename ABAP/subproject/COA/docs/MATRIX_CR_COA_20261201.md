# Matrix CR COA Automation

Sumber: E071 DEV (TRD), dicek 1 Des 2026 sore setelah objek dipindah ke masing-masing CR. Ref Issue 26032-01.
Update 7 Des 2026: CR 8 TRDK924981 (fix lebar kolom ALV ZQM001A/B, issue 26032-08). Update 5 Des 2026: CR 7 TRDK924977 (revisi ZQM004 input manual). Update 3 Des 2026: CR revisi 5 (TRDK924971, issue 26032-05) dan 6 (TRDK924975, issue 26032-06).

## Ringkasan CR

| Urutan | CR | Task | Deskripsi | Status | Jumlah objek |
|:-:|---|---|---|---|:-:|
| 1 | TRDK924965 | TRDK924966 | AB - Create new program Barrier Inspection Result for COA | Released (sudah di QA) | 2 |
| 2 | TRDK924967 | TRDK924968 | AB - Create table for COA Automation | Released 15:29, **sudah di QA** (import 15:38, RC 4) | 14 |
| 3 | TRDK924969 | TRDK924970 | AB - Create New Program Mapping COA & Batch List | Released, **sudah di QA** (1 Des 16:47) | 7 |
| 4 | TRDK924626 | TRDK924627 | AB - Enhancement Program for COA Automation Project | Released, **sudah di QA** (2 Des 13:08) | 13 |
| 5 | TRDK924971 | TRDK924972 | AB - Update ZQM003 case fix bug new value COA | Released 3 Des 10:24, **sudah di QA** | 1 |
| 6 | TRDK924975 | TRDK924976 | AB - Update ZQM002 case bug validation data | **Released 4 Des 09:43**; import QA diminta ke Basis 4 Des | 8 |
| 7 | TRDK924977 | TRDK924978 | AB - Update ZQM004 case bug Last Value and Status | **Modifiable** (dibuat 4 Des 22:07); source DEV = patch sandbox (cek 5 Des) | 1 |
| 8 | TRDK924981 | TRDK924982 | AB - Update ZQM001A/B case bug length of data type | **Released 7 Des 13:02**; transport QA + PRD diminta ke Basis (GLPI #0020431) | 2 |

Urutan import ke QA/PRD: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8. CR 8 membawa versi baru ZMAP_COA_MIC dan ZMAP_COA_BATCH dari CR 3 dan 6, jadi wajib sesudahnya. CR 7 membawa versi baru ZQMI_PENDING_BARRIER dari CR 6, jadi wajib sesudahnya. CR 5 dan 6 membawa versi baru objek CR 4 (dan ZMAP_COA_BATCH dari CR 3), jadi wajib diimport sesudahnya.

## Matrix objek × CR

✅ = objek ada di CR tersebut. CR 1–4: setiap objek hanya di satu CR. CR 5–6 dan 8 adalah CR revisi yang membawa versi baru objek yang sudah ada di CR 3/4.

| No | Object Type | PGMID / Obj | Object | Keterangan | 1 Barrier | 2 Tabel | 3 Master Data | 4 Print & Report | 5 Fix ZQM003 | 6 Revisi QA | 8 Fix ALV ZQM001A/B |
|:-:|---|---|---|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| 1 | Program | R3TR PROG | ZQMI_PENDING_BARRIER | Barrier Inspection Process | ✅ | | | |  |  |  |
| 2 | Tcode | R3TR TRAN | ZQM004 | Barrier Inspection Process | ✅ | | | |  |  |  |
| 3 | Table | R3TR TABL | ZMAP_COA | Mapping Data COA | | ✅ | | |  |  |  |
| 4 | Table | R3TR TABL | ZMAP_COA_GRP_COL | COA Batch List: Kolom per Group | | ✅ | | |  |  |  |
| 5 | Table | R3TR TABL | ZMAP_COA_GRP_CST | COA Batch List: Customer per Group | | ✅ | | |  |  |  |
| 6 | Table | R3TR TABL | ZMAP_COA_HDR_COL | COA Export Header: Field per Group | | ✅ | | |  |  |  |
| 7 | Table | R3TR TABL | ZMAP_COA_HDR_CST | COA Export Header: Customer per Group | | ✅ | | |  |  |  |
| 8 | Table | R3TR TABL | ZLOG_COA | Log Data COA | | ✅ | | |  |  |  |
| 9 | Table | R3TR TABL | ZLOG_PRT_COA | Log Print COA (ZQM002) | | ✅ | | |  |  |  |
| 10 | Table definition | LIMU TABD | ZMAP_COA | Definisi tabel | | ✅ | | |  |  |  |
| 11 | Table definition | LIMU TABD | ZMAP_COA_GRP_COL | Definisi tabel | | ✅ | | |  |  |  |
| 12 | Table definition | LIMU TABD | ZMAP_COA_GRP_CST | Definisi tabel | | ✅ | | |  |  |  |
| 13 | Table definition | LIMU TABD | ZMAP_COA_HDR_COL | Definisi tabel | | ✅ | | |  |  |  |
| 14 | Table definition | LIMU TABD | ZMAP_COA_HDR_CST | Definisi tabel | | ✅ | | |  |  |  |
| 15 | Table definition | LIMU TABD | ZLOG_COA | Definisi tabel | | ✅ | | |  |  |  |
| 16 | Table definition | LIMU TABD | ZLOG_PRT_COA | Definisi tabel | | ✅ | | |  |  |  |
| 17 | Program | R3TR PROG | ZMAP_COA | Mapping Batch List & Header COA | | | ✅ | |  |  |  |
| 18 | Program | R3TR PROG | ZMAP_COA_MIC | Mapping COA | | | ✅ | |  |  | ✅ |
| 19 | Program | R3TR PROG | ZMAP_COA_BATCH | Mapping Batch List & Header COA (per group) | | | ✅ | |  | ✅ | ✅ |
| 20 | Program source | LIMU REPS | ZMAP_GLOBAL | Menu mapping global (source) | | | ✅ | |  |  |  |
| 21 | Program text | LIMU REPT | ZMAP_GLOBAL | Menu mapping global (text elements) | | | ✅ | |  |  |  |
| 22 | Tcode | R3TR TRAN | ZQM001A | Mapping COA | | | ✅ | |  |  |  |
| 23 | Tcode | R3TR TRAN | ZQM001B | Mapping Batch List & Header COA | | | ✅ | |  |  |  |
| 24 | Program | R3TR PROG | ZQMI_COA | Print Certificate of Analysis & Batch List / Report COA | | | | ✅ |  |  |  |
| 25 | Program (include) | R3TR PROG | ZQMI_COA_TOP | Include data | | | | ✅ |  | ✅ |  |
| 26 | Program (include) | R3TR PROG | ZQMI_COA_F01 | Include logic | | | | ✅ |  | ✅ |  |
| 27 | Program (include) | R3TR PROG | ZQMI_COA_F02 | Include screen | | | | ✅ |  | ✅ |  |
| 28 | Program (include) | R3TR PROG | ZQMI_COA_ALV | Include report ALV | | | | ✅ | ✅ |  |  |
| 29 | Tcode | R3TR TRAN | ZQM002 | Print Cert. of Analysis & Batch List | | | | ✅ |  |  |  |
| 30 | Tcode | R3TR TRAN | ZQM003 | Report COA | | | | ✅ |  |  |  |
| 31 | Smart Form | R3TR SSFO | ZQMF_COA | Form COA domestik + Batch List | | | | ✅ |  | ✅ |  |
| 32 | Smart Form | R3TR SSFO | ZQMF_COA_EXPORT | Form COA export | | | | ✅ |  |  |  |
| 33 | Smart Style | R3TR SSST | ZQMF_COA | Style form COA | | | | ✅ |  | ✅ |  |
| 34 | Variant | LIMU VARX | ZQMI_COA REPORT | Variant ZQM003 | | | | ✅ |  |  |  |
| 35 | Program source | LIMU REPS | ZQMI_PENDING_BARRIER | Revisi barrier setelah CR 1 naik ke QA | | | | ✅ |  |  |  |
| 36 | Variant | LIMU VARX | ZQMI_PENDING_BARRIER PENDING | Variant ZQM004 (pos 47, diikat 1 Des 16:35) | | | | ✅ |  |  |  |

## Rekap per object type

| Object Type | 1 Barrier | 2 Tabel | 3 Master Data | 4 Print & Report | 5 Fix ZQM003 | 6 Revisi QA | 8 Fix ALV | Total |
|---|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Program | 1 | | 3 | 5 | 1 | 4 | 2 | 16 |
| Program source / text (LIMU REPS/REPT) | | | 2 | 1 | | | | 3 |
| Tcode | 1 | | 2 | 2 | | | | 5 |
| Table | | 7 | | | | | | 7 |
| Table definition (LIMU TABD) | | 7 | | | | | | 7 |
| Smart Form | | | | 2 | | 1 | | 3 |
| Smart Style | | | | 1 | | 1 | | 2 |
| Variant | | | | 2 | | | | 2 |
| **Total** | **2** | **14** | **7** | **13** | **1** | **6** | **2** | **45** |

## Kebutuhan CR revisi

### CR 5: TRDK924971, fix ZQM003 New Value (issue 26032-05, GLPI #0020385)
| Kebutuhan | Objek | Status |
|---|---|---|
| ZQM003 menampilkan New Value milik DO lain (smoke test QA 3 Des, DO 0085051549). ZLOG_COA dibaca dengan kunci VBELN + PRUEFLOS + MIC + KUNNR, sama dengan ZQM002 | ZQMI_COA_ALV | DEV ✅, QA ✅ (regresi 45 DO + uji GUI OK), PRD menunggu CR 4 |

### CR 6: TRDK924975, revisi dari Tim QA (issue 26032-06)
| No | Kebutuhan | Peminta | Objek | Status 3 Des |
|:-:|---|---|---|---|
| 1 | Daftar MIC ZQM002 urut per item DO (sebelumnya ikut abjad material), sekaligus fix label material roll setelah rata-rata barrier | User / Tim QA | ZQMI_COA_TOP, ZQMI_COA_F01 | Sandbox ✅ (regresi 23 DO identik) |
| 2 | Validasi value kosong & out limit sudah di tombol Print screen 0100, sama dengan screen 0200, supaya screen 0200 hanya berisi data OK | QA manager | ZQMI_COA_F02 | Sandbox ✅ (24/24 DO, uji GUI OK) |
| 3 | COA domestik: tanggal di atas tanda tangan "Surabaya, dd Bulan yyyy" (nama hari dihapus) | Tim QA | SSFO ZQMF_COA | Sandbox ✅ (render PDF) |
| 4 | Judul "CERTIFICATE OF ANALYSIS" 14pt, subjudul tetap 12pt (domestik + export) | Tim QA | SSST ZQMF_COA (paragraf T1) | Sandbox ✅ (OTF 62 MIC: hanya judul berubah) |
| 5 | Batch List kolom Expired Date dan header export Shelf Life = ZZEXPIREDLIVE, format "365 Days"; header memakai nilai terkecil antar batch | User / Tim QA | ZQMI_COA_TOP, ZQMI_COA_F01, ZMAP_COA_BATCH | Sandbox ✅ (uji logika 6 batch), uji GUI belum |
| 6 | Batch List: Total Roll selalu 1 per baris, Total Weight Per Pallet dikosongkan | Tim QA | ZQMI_COA_F01 | Sandbox ✅ (uji 6 batch) |

Keenam objek sudah dipasang user di DEV 3 Des 15:36 dan tervalidasi (lihat PEMBAGIAN_CR_COA_20261201.md). File yang dipasang:
| Objek | File (outputs/) |
|---|---|
| ZQMI_COA_TOP | `ZQMI_COA_TOP_shelflife_patch.abap` (berisi kebutuhan 1 + 5) |
| ZQMI_COA_F01 | `ZQMI_COA_F01_totroll_patch.abap` (berisi kebutuhan 1 + 5 + 6) |
| ZQMI_COA_F02 | `ZQMI_COA_F02_outlim_patch.abap` |
| ZMAP_COA_BATCH | `ZMAP_COA_BATCH_shelflife_patch.abap` |
| SSFO ZQMF_COA | `ZQMF_COA_surabaya_candidate.xml` (node %CODE2) |
| SSST ZQMF_COA | SMARTSTYLES → Paragraph Formats → T1 → Font size 14 pt |

ZQMF_COA_EXPORT tidak masuk CR 6: form-nya tidak diubah, dan judulnya ikut membesar lewat style.

### CR 7: TRDK924977, revisi ZQM004 input manual (Tim QA, 4 Des)
| No | Kebutuhan | Peminta | Objek | Status 5 Des |
|:-:|---|---|---|---|
| 1 | Input manual value 1/2/3 tidak langsung mengubah Last Value dan Status; baru ter-update setelah Submit berhasil. Preview upload tidak berubah | Tim QA (Aisyah) | ZQMI_PENDING_BARRIER | Sandbox ✅ (GENERATE_OK), DEV terpasang (source = patch), uji GUI belum |

### CR 8: TRDK924981, fix lebar kolom ALV ZQM001A/B (issue 26032-08, GLPI #0020431)
| Kebutuhan | Objek | Status 7 Des |
|---|---|---|
| Kolom ALV ZQM001A lebih pendek dari field ZMAP_COA, isi terpotong (contoh Method Testing MVTR/O2TR di PRD). OUTPUTLEN: MATNR 18, LOWER/UPPER_LIMIT dan UOM 20, METHOD dan MAPPING 43 | ZMAP_COA_MIC | Sandbox ✅, DEV ✅ (source = patch, tanpa inaktif), released |
| Kolom Label ZQM001B (FIELD_LABEL) 30 → 40, sama dengan ZMAP_COA_GRP_COL/HDR_COL | ZMAP_COA_BATCH | Sandbox ✅, DEV ✅, released |

## Catatan
- Variant `ZQMI_PENDING_BARRIER` `PENDING` sudah diikat ke CR 4 (`TRDK924627` pos 47, `LIMU VARX`, 1 Des 16:35) agar ikut ter-transport ke PRD.
- ZLOG_BARRIER tidak perlu CR: sudah ada di QA dan PRD.
- Tcode ZQM001 tidak ikut transport (dipecah menjadi ZQM001A/ZQM001B).
- ZMAP_GLOBAL juga tercatat di request TRD_P00023 (TRST-BASIS); perlu dikonfirmasi ke Basis.
- ZMAP_COA_BATCH ditambahkan ke TRDK924976 (pos 6) 3 Des atas perintah user; sebelumnya hanya di CR 3 (released).
- Detail pembagian dan langkah: `PEMBAGIAN_CR_COA_20261201.md`.
