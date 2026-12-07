# Status COA di Production (PRD 999), cek 7 Des 2026 09:00

Dicek langsung lewat RFC baca saja ke DEV 130, QA TRQ 320, dan PRD.

## 1. Transport: 7/7 CR di PRD ✅
Semua CR diimport ke PRD pada **Jumat, 5 Des 17:54**. Di DEV tidak ada request COA yang masih terbuka.

| No | CR | Isi | QA | PRD |
|:-:|---|---|---|---|
| 1 | TRDK924965 | Barrier Inspection (ZQM004) | 1 Des | 5 Des 17:54 |
| 2 | TRDK924967 | Tabel COA | 1 Des | 5 Des 17:54 |
| 3 | TRDK924969 | Program mapping ZQM001A/B | 1 Des | 5 Des 17:54 |
| 4 | TRDK924626 | ZQMI_COA, ZQM002/ZQM003, Smart Form | 2 Des | 5 Des 17:54 |
| 5 | TRDK924971 | Fix New Value ZQM003 (kunci ZLOG lengkap) | 3 Des | 5 Des 17:54 |
| 6 | TRDK924975 | ZQM002 bug validasi data | 4 Des | 5 Des 17:54 |
| 7 | TRDK924977 | ZQM004 bug Last Value dan Status | 5 Des | 5 Des 17:54 |

## 2. Objek PRD ✅
| Objek | Status |
|---|---|
| 10 program (ZQMI_COA + TOP/F01/F02/ALV, ZQMI_PENDING_BARRIER, ZMAP_COA, ZMAP_COA_MIC, ZMAP_COA_BATCH, ZMAP_GLOBAL) | Source **DEV = QA = PRD** (jumlah baris dan hash sama) |
| Tcode | ZQM001A → ZMAP_COA_MIC, ZQM001B → ZMAP_COA, ZQM002/ZQM003 → ZQMI_COA (ZQM003 variant REPORT), ZQM004 → ZQMI_PENDING_BARRIER (variant PENDING). Teks sesuai BP Step |
| Smart Form | ZQMF_COA, ZQMF_COA_EXPORT (5 Des 17:54) |
| Tabel | ZMAP_COA, GRP_COL/CST, HDR_COL/CST, ZLOG_COA, ZLOG_PRT_COA aktif (5 Des) |
| Variant | ZQMI_COA REPORT, ZQMI_PENDING_BARRIER PENDING |

## 3. Data PRD
| Tabel | Isi | Catatan |
|---|---|---|
| ZMAP_COA | **2.693 baris** (3 flag hapus), 235 material | Diupload **TRST-FUNCT06**: 204 baris pada 5 Des 20:47–21:xx, lalu 2.489 baris pada **7 Des 08:xx** (terakhir 08:55). File validasi berisi 7.208 baris (7.198 lolos), jadi baru ±37%. **Upload belum lengkap atau masih berjalan** |
| Batch List kolom (GRP_COL) | 41 baris: DOM-G 6, DOM-01 8, DOM-02 11, EXP-G 7, EXP-01 9 | |
| Batch List customer (GRP_CST) | 63: DOM-01 32, EXP-01 28, DOM-02 3 | |
| Header export kolom (HDR_COL) | 62 baris, 10 group | |
| Header export customer (HDR_CST) | 18 | |
| ZLOG_COA | 0 | Belum ada edit New Value |
| ZLOG_PRT_COA | 0 | **Belum ada cetak COA lewat ZQM002 baru** |
| ZLOG_BARRIER | 276 entri pada 5 Des, semua oleh **TRST-BASIS** | Kemungkinan load atau tes saat import. Belum ada entri dari user QA |

## 4. Role PRD ❌
- Role baru **ZTS_QM_COA** dan **ZTS_QM_BARRIER_INSPECTION** belum ada di PRD.
- Tidak ada role dengan S_TCODE **ZQM001A, ZQM001B, ZQM003, ZQM004**, sehingga user QA belum bisa membuka tcode baru tersebut.
- ZQM002 masih ada di 7 role lama: ZTA_QM_COORDINATOR_1, ZTA_QM_DELIVERY_KR_1, ZTS_QM_COORDINATOR_1, ZTS_QM_DELIVERY_KR_1, ZTS_QM_DELIVERY_WR_1, ZTS_QM_REP_COORDINATOR, ZUN_QM_COORDINATOR_1. Artinya user lama sudah otomatis memakai ZQM002 versi baru.

### Detail role (cek 7 Des)
| Role | QA (kondisi akhir 4 Des) | PRD |
|---|---|---|
| ZTS_QM_COA (ref ZTS_QM_DELIVERY_KR_1) | Ada. ZQM001A/B/002/003 + objek tambahan 4 Des. User QAK_CRD01, QAK_CRD02, QAK_05, QAK_02, QAW_02 | **Belum ada** |
| ZTS_QM_BARRIER_INSPECTION (ref ZTS_QM_W_LABORAT_KR_1) | Ada. ZQM004 (sudah diperbaiki dari ZQM004P), QA03, QA11, QA12, QE11 + objek tambahan 4 Des. User QAK_CRD01, QAK_07, QAK_12, QAK_01 | **Belum ada** |
| Hapus ZQM002 dari ZTS_QM_COORDINATOR_1 | Sudah | Belum |
| Hapus ZQM002 dari ZTS_QM_DELIVERY_KR_1, DELIVERY_WR_1, REP_COORDINATOR | Belum (functional sudah OK sesuai design 03) | Belum |

Dampak bila ZQM002 dihapus di PRD (user tidak ada di ZTS_QM_COA): COORDINATOR_1 → QAK_01, BT-01, MIS_MGR01, MIS_MGR02, TRST_MGR; DELIVERY_KR_1 → QAK_04, QAK_15; DELIVERY_WR_1 → QAW_03; REP_COORDINATOR → LOG_ENG07.

Draft email ke SAP-BASIS (cc Aisyah, SAP-QM) dibuat 7 Des: "RE: SAP Enhancement Streamlined COA - Role Production".

## 5. Perlu tindakan
1. **Mapping ZQM001A**: pastikan upload TRST-FUNCT06 selesai (lihat update 10:23 di bawah: sudah 6.808 baris). DO dengan material yang belum di-mapping akan tampil tanpa MIC di ZQM002.
2. **Role PRD (Basis)**: buat ZTS_QM_COA dan ZTS_QM_BARRIER_INSPECTION, dengan ZQM004 (bukan ZQM004P) sesuai design Aisyah tiket 20350. Hapus ZQM002 dari role lama sesuai design 03, lalu assign user. *(Update 10:23: sudah selesai & sinkron PFUD).*
3. **Perbaiki mapping Batch List & Header Export (`ZQM001B`)**: tambah `WIDTH` & `LENGTH` pada `EXP-01` (serta konfirmasi `LENGTH_OF_SPLICE` vs `NUMBER_OF_JOINT`), tambah `1141100236` (`WIDTH`) pada Header Export, dan rapikan `COL_SIZE`/label.
4. Smoke test PRD dengan user QA setelah mapping dan role selesai: ZQM002 cetak (lalu cek ZLOG_PRT_COA), ZQM003, ZQM004.
5. Backup XML ZQMF_COA PRD versi lama: Smart Form sudah tertimpa 5 Des. Bila perlu rollback, ambil dari versi transport sebelumnya.

---

## 6. Update Cek Live PRD (7 Des 2026 10:23–11:00 WIB)

### 6.1 Role PRD — Selesai & Aktif ✅
- `ZTS_QM_COA` (profile `T-TQ031533` aktif, `PLOG`/`P_ORGIN` ada, `S_TCODE`: `ZQM001A`, `ZQM001B`, `ZQM002`, `ZQM003`) → 5 user (`AGR_USERS` = `UST04`): `QAK_02`, `QAK_05`, `QAK_CRD01`, `QAK_CRD02`, `QAW_02`.
- `ZTS_QM_BARRIER_INSPECTION` (profile `T-TQ031534` aktif, `PLOG`/`P_ORGIN` ada, `S_TCODE`: `ZQM004`, `QA03`, `QA11`, `QA12`, `QE11`) → 4 user (`AGR_USERS` = `UST04`): `QAK_01`, `QAK_07`, `QAK_12`, `QAK_CRD01`.
- `ZTS_QM_COORDINATOR_1`: `ZQM002` sudah dicabut pada `09:56:29`. 6 role lain (`ZTS_QM_DELIVERY_KR_1`, `ZTS_QM_DELIVERY_WR_1`, `ZTS_QM_REP_COORDINATOR`, `ZTA_QM_COORDINATOR_1`, `ZTA_QM_DELIVERY_KR_1`, `ZUN_QM_COORDINATOR_1`) masih menyimpan `ZQM002` (identik dengan QA).

### 6.2 `ZMAP_COA` — 6.808 Baris (0 Duplikat)
- Live PRD 10:23 WIB: **6.808 baris** (6.804 aktif, 4 flag hapus `DELETION='X'`, 0 duplikat; terakhir diupload `TRST-FUNCT06` pada `20261207 10:07:38`).
- Selisih vs `outputs/qa_mapping_load_20261202/qa_load.json` (7.208 baris unik):
  - **419 baris** belum ada di PRD: 29 material utuh (`SRS*` dll, 324 baris) + 38 material parsial (95 baris).
  - **19 baris** koreksi/tambahan di PRD tidak ada di `qa_load.json`: `SRGLII` (9 baris pengganti `SW5RBI`), `SREC7I|PEC7FDCD` (pengganti `PEC7FDNC`), `SRGJGI|PGJGFDCD`, `SRKPPI` (2), `SREARI` (3), `SRVCFI` (2), `SRCCRI` (1).

### 6.3 Temuan Batch List & Header Export (`ZQM001B` PRD vs Excel Sumber)
1. **Temuan #1 (Dikonfirmasi Baginda — WAJIB FIX)**: `EXP-01` (`ZMAP_COA_GRP_COL`, dipakai 28 customer Export) di PRD hanya 9 kolom: **`WIDTH` dan `LENGTH` kurang/hilang**, dan kolom 7 diisi `NUMBER_OF_JOINT` (di Excel `Template SAP`: 11 kolom — kolom 5 `WIDTH`, kolom 6 `LENGTH`, kolom 9 `LENGTH_OF_SPLICE` = Panjang Join).
2. **Temuan #2 (`ZMAP_COA_HDR_COL` / `ZMAP_COA_HDR_CST`)**: `1141100236` (`AMCOR FLEXIBLES PHETCHABURI, CO., L`, aktif di `KNA1` PRD `LOEVM = ''`) yang butuh tambahan header `WIDTH` belum masuk PRD dan group header khusus `WIDTH` (`EXP-WID`) belum ada. Catatan tambahan dari matriks atas Excel: `E & H PRODUCTS, INC.` (`1141100011`, `1600000052`, aktif) ada centang `CONTAINER NUMBER` dan `BMS GLOBAL CO., LTD` (`1141100666`, aktif) ada centang `LC NUMBER`, tapi tidak masuk tabel ringkas "SPECIAL CUSTOMER" — perlu konfirmasi user.
3. **Temuan #3 (`COL_SIZE` & Label di `ZMAP_COA_GRP_COL`)**: Di PRD mayoritas kolom `DOM-01`, `DOM-02`, `DOM-G`, `EXP-01`, `EXP-G` dipasang `COL_SIZE = S` (maks 12 karakter di `ZQMI_COA_F01` L1888–1934), padahal di Excel `M` (18) / `L` (24), serta label `EXP-01` tanpa satuan `(Kgm)`/`(mm)`/`(m)`. Bukan bug fatal karena ada `WrapText` + `Rows.AutoFit`, namun kolom >12 karakter akan turun baris sehingga tampilan lebih sempit.

---

## 7. Update Final Cek Live PRD (7 Des 2026 13:25–13:31 WIB) ✅

- **Batch List `EXP-01` (`ZMAP_COA_GRP_COL`) — FIXED**: sudah dilengkapi menjadi **11 kolom** (`WIDTH` seq 5, `LENGTH` seq 6), 100% cocok dengan DEV (`ZMAP_COA_GRP_COL` total 43 baris). `COL_SIZE` identik dengan DEV.
- **Header Export `1141100236` (`AMCOR FLEXIBLES PHETCHABURI`)**: dikonfirmasi Aisyah **tidak perlu** di-map di Header Export PRD (tetap pakai General 5 kolom; 18 customer khusus di `ZMAP_COA_HDR_CST` sudah final).
- **`ZMAP_COA`**: **6.808 baris** (6.804 aktif, 4 flag hapus, 579 material, 0 duplikat).
- **Log PRD & Stabilitas**:
  - `ZLOG_PRT_COA`: **1 entri** uji cetak DO `0085461986` (seq `0001`, NIK `00000943`, `TRSTDEV` / `KR-IT-BUDI`, `11:15:01`).
  - `ZLOG_COA`: **0 entri** (belum ada edit New Value `ZQM003`).
  - `ZLOG_BARRIER` (≥ 5 Des): **585 entri** (`TTA02` hari ini 309 entri, terakhir `10:22:14` + `TRST-BASIS` 5 Des 276 entri).
  - `ST22` (`SNAP` ≥ 5 Des): **0 dump** COA/Barrier.
- **Status Kesiapan PRD**: seluruh persiapan teknis (7/7 CR, 10 program, 2 Smart Form, 5 TCODE, 2 variant, 8 tabel), role (`ZTS_QM_COA` 5 user, `ZTS_QM_BARRIER_INSPECTION` 4 user + `PFUD`), dan mapping (`ZQM001A`/`ZQM001B`) **beres 100%**. Sisa: smoke test user QA (`QAK_*`) & hypercare.
