# Mapping Header COA Export per Customer (PRD) — 1 Des 2026

Sumber: `02_Batch_List___Header_COA.xlsx` sheet **Map Header** (permintaan mbak Alfa).
KUNNR: KNA1 **Production AIX**, baca saja (RFC_READ_TABLE), 1 Des 2026.

## 1. KUNNR PRD

Header umum export (semua customer): Customer Name, PO Number, PI Number, Product, Quantity.

| Customer (Excel) | KUNNR PRD | Nama KNA1 PRD | Negara | Tambahan |
|---|---|---|---|---|
| NAVIS INDUSTRIES | 1800000002 | NAVIS INDUSTRIES | US | Container Number |
| PRIMAPLAS | 1800000005 | PRIMAPLAS PTY LTD. | AU | Container Number |
| PRIMAPLAS | 1141100319 | PRIMAPLAS LTD | NZ | Container Number |
| PRIMAPLAS | 1141100353 | PRIMAPLAS PRIVATE LIMITED | SG | Container Number |
| AMCOR FLEXIBLES PHILIPPINES CORP. | 1141100551 | AMCOR FLEXIBLES PHILIPPINES CORP. | PH | Delivery Date |
| UPM RAFLATAC (CHINA) CO., LTD | 1141100081 | UPM RAFLATAC (CHINA) CO., LTD | CN | Thickness, Grammage |
| SCRIMCO, INC. | 1141100044 | SCRIMCO, INC. | US | Container Number |
| UPM RAFLATAC SDN BHD | 1141100082 | UPM RAFLATAC SDN BHD | MY | Raw Material Code |
| ABIC CORPORATION | 1800000006 | ABIC CORPORATION | JP | Container Number |
| P & C PACKAGE INC. | 1141100071 | P & C PACKAGE INC. | KR | LC Number |
| DURA PRINTING MATERIALS TRADING (LL | 1141100443 | DURA PRINTING MATERIALS TRADING (LL | AE | Width, Date Good(s) Shipped |
| YENOM PTE. LTD. | 1141100208 | YENOM PTE. LTD. | SG | #Part |
| WOO SUNG MULTI - FILM CO., LTD. | 1141100079 | WOO SUNG MULTI - FILM CO., LTD. | KR | LC Number |
| HUHTAMAKI (VIETNAM) LIMITED | 1141100239 | HUHTAMAKI (VIETNAM) LIMITED | VN | Width, Manufacturer |
| AMCOR FLEXIBLES PHETCHABURI, CO., L | 1141100236 | AMCOR FLEXIBLES PHETCHABURI, CO., L | TH | Width |
| FLEXO MANUFACTURING CORPORATION | 1141100131 | FLEXO MANUFACTURING CORPORATION | PH | Shelf Life |

KUNNR ganda yang tidak dipakai (tidak ada di DO `ZELF` PRD sebagai KUNAG/KUNNR):
- 1600000055 NAVIS INDUSTRIES (ZOTH). Yang dipakai DO export: 1800000002 (ZAGE).
- 1600000054 SCRIMCO, INC. (ZOTH). Yang dipakai DO export: 1141100044 (ZETP).

Perlu konfirmasi: "PRIMAPLAS" di Excel dianggap ketiga KUNNR (AU, NZ, SG), sama seperti mapping Batch List EXP-01.

## 2. Group (ZMAP_COA_HDR_COL / ZMAP_COA_HDR_CST)

Setiap group berisi 5 field utama (urutan 01–05) + field tambahan (urutan 06 dst). Customer tanpa group = EXP-G.

| Group | Field tambahan (urutan cetak) | KUNNR PRD |
|---|---|---|
| EXP-G | (5 utama saja) | customer export lain |
| EXP-CONT | Container Number | 1800000002, 1800000005, 1141100319, 1141100353, 1141100044, 1800000006 |
| EXP-DDAT | Delivery Date | 1141100551 |
| EXP-THK-GRM | Thickness, Grammage | 1141100081 |
| EXP-RAW | Raw Material Code | 1141100082 |
| EXP-LC | LC Number | 1141100071, 1141100079 |
| EXP-WID-SHP | Width, Date Goods Shipped | 1141100443 |
| EXP-PART | #Part | 1141100208 |
| EXP-WID-MFR | Width, Manufacturer | 1141100239 |
| EXP-WID | Width | 1141100236 |
| EXP-LIF | Shelf Life | 1141100131 |

Data PRD siap upload: `node scripts/load_coa_hdr_map.mjs --print-prd` (68 baris field + 16 customer).

Sandbox-new (1 Des): 12 dari 16 KUNNR PRD ada di KNA1 sandbox dengan nomor sama dan sudah di-assign (`node scripts/load_coa_hdr_map.mjs --force`). Tidak ada di sandbox: 1141100319 Primaplas NZ, 1141100353 Primaplas SG, 1141100443 Dura Printing, 1141100551 Amcor Philippines, sehingga EXP-DDAT dan EXP-WID-SHP belum punya customer di sandbox. Cek lookup per customer: 12/12 sesuai Excel, 1141100066 (tanpa group) = EXP-G.

## 3. Implementasi (sandbox-new, 1 Des 2026)

Keputusan user (permintaan mbak Alfa): tabel sendiri, format ikut ZMAP_COA_GRP_COL/CST, maintain di ZQM001, **INDX(ZC) tidak dipakai lagi**.

Perilaku ZQM002 (DO `ZELF`):
- Popup header export tetap muncul. Centangan dan label awal diambil dari mapping group customer (Sold-To, fallback Ship-To). User masih bisa ubah centangan per cetak, tapi **tidak disimpan**.
- Label (judul) di popup, COA, dan header Batch List mengikuti `FIELD_LABEL`. Smart Form memotong label di 30 karakter, popup di 25.
- Field tambahan dicetak sesuai urutan `SEQ_NO`. 5 field utama tetap di slot form (Customer, PO, PI, Product, Quantity).
- Field dengan `ACTIVE` kosong = tidak dicentang.
- Group tanpa field aktif → EXP-G. Tabel kosong → 5 field utama (perilaku lama).
- Isi nilai tetap dari program (PO dari VBAK/VBKD, PI dari teks Z101, dst.), tidak di-mapping.

ZQM001 (`ZMAP_COA`): pilihan baru **Mapping COA Header Export** → `ZMAP_COA_BATCH` mode H (layar group / field / customer sama dengan Batch List, kolom Size disembunyikan, maks 16 field).

Uji sandbox (external PERFORM ke ZQMI_COA, data dikembalikan dengan ROLLBACK): 10/10 lolos — group dengan 2 tambahan, customer tanpa group, KUNNR asing, reset label antar customer, urutan & label dari mapping, field non-aktif, group kosong → EXP-G, group Shelf Life, tabel kosong → 5 utama, data utuh setelah rollback. Syntax RC 0 dan readback identik untuk 4 program. Uji layar ZQM001 dan popup ZQM002 di SAP GUI belum dilakukan.

Backup sebelum patch: `outputs/*_sandbox-new_backup_before_hdrmap_20261201.abap`. Source: `src/exp_hdr_map_sbx/`.

Sisa record lama INDX(ZC) `COAEXP_*` (tidak dibaca lagi): sandbox 1 (1141100082), DEV 1 (1141100081, TRST-AISYAH 1 Des).

## 4. Daftar objek untuk transport

| # | Tipe | Objek | Status | Keterangan |
|---|---|---|---|---|
| 1 | TABL | `ZMAP_COA_HDR_COL` | **Baru** | Field header per group (COA_GRP + FIELD_NAME key; FIELD_LABEL, SEQ_NO, COL_SIZE, ACTIVE, AENAM/AEDAT/AEZET). Struktur sama dengan ZMAP_COA_GRP_COL |
| 2 | TABL | `ZMAP_COA_HDR_CST` | **Baru** | Customer → group (KUNNR key; COA_GRP, AENAM/AEDAT/AEZET) |
| 3 | PROG | `ZQMI_COA_TOP` | Ubah | Hapus tipe TY_EXP_HDR_FLAGS (INDX); tambah TY_EXP_FLD, GT_EXP_FLD, GV_EXP_GRP |
| 4 | PROG | `ZQMI_COA_F01` | Ubah | Hapus LOAD/SAVE_EXP_HDR_FLAGS (INDX); baru LOAD_EXP_HDR_MAP, INIT_EXP_FLD, GET_EXP_FLAG_VALUE, GET_EXP_MAIN; PREPARE_EXPORT_HEADER & GET_EXP_HDR_LINES ikut mapping |
| 5 | PROG | `ZMAP_COA_BATCH` | Ubah | Parameter P_MODE (B/H), tabel dinamis sesuai mode, katalog 16 field header |
| 6 | PROG | `ZMAP_COA` | Ubah | Radio button RB_HDR + text element "Mapping COA Header Export"; SUBMIT ZMAP_COA_BATCH WITH P_MODE |
| 7 | Data | ZMAP_COA_HDR_COL / CST | Isi di PRD | 11 group (68 baris) + 16 customer, lewat ZQM001 setelah transport |

Urutan rilis: tabel (1–2) → program (3–6) → isi data (7). Smart Form `ZQMF_COA_EXPORT` tidak berubah. Tabel harus aktif sebelum ZQMI_COA_F01, karena F01 membaca ZMAP_COA_HDR_* secara statis.

## 5. DO uji print export (1 Des 2026)

Dicek dengan menjalankan GET_DATA (IT_DATA terisi). Belum dicek apakah ada value di luar limit, karena Print COA diblokir kalau ada.

Sandbox-new (client 130, patch mapping terpasang):

| DO | Customer | Group | Header tambahan yang diharapkan |
|---|---|---|---|
| 0085001674 | Primaplas Pty (1800000005) | EXP-CONT | Container Number |
| 0085001624 | UPM Raflatac China (1141100081) | EXP-THK-GRM | Thickness, Grammage |
| 0085001508 / 0085001499 | UPM Raflatac Sdn Bhd (1141100082) | EXP-RAW | Raw Material Code |
| 0085000738 | Yenom (1141100208) | EXP-PART | #Part |
| 0085000900 / 0085002131 | Amcor Phetchaburi (1141100236) | EXP-WID | Width |
| 0085004664 / 0085004567 | DNP (1141100066) / Brilloworld (1141100002) | EXP-G | (5 utama) |

Tidak ada DO sandbox yang menghasilkan data untuk EXP-LC (P & C, Woo Sung), EXP-LIF (Flexo), dan EXP-WID-MFR (Huhtamaki VN). Untuk mengujinya, pindahkan sementara customer DO yang jalan (mis. 1141100066) ke group itu di ZQM001.

DEV (client 130, patch **belum** di-deploy, popup masih versi INDX):

| DO | Customer | Group setelah deploy | Baris IT_DATA |
|---|---|---|---|
| 0085006235 | Navis (1800000002) | EXP-CONT | 11 |
| 0085006276 | Huhtamaki VN (1141100239) | EXP-WID-MFR | 14 |
| 0085006277 / 0085006287 | UPM Raflatac China (1141100081) | EXP-THK-GRM | 14 / 11 |
| 0085006279 | Amcor Phetchaburi (1141100236) | EXP-WID | 10 |
| 0085006131 | DNP (1141100066) | EXP-G | 11 |

## 6. Cek DEV setelah deploy user (1 Des 2026)

- 4 program (ZQMI_COA_TOP, ZQMI_COA_F01, ZMAP_COA_BATCH, ZMAP_COA) identik dengan `src/exp_hdr_map_sbx/`; RS_SYNTAX_CHECK ZQMI_COA / ZMAP_COA_BATCH / ZMAP_COA RC 0; tidak ada versi inaktif (kecuali text element ZMAP_COA_MIC milik TRSTDEV, di luar perubahan ini). Text element RB_HDR "Mapping COA Header Export" ada.
- Tabel ZMAP_COA_HDR_COL/CST aktif, struktur sama dengan sandbox, tetapi **belum punya paket dan belum masuk CR**. Diperbaiki (permintaan user): `RS_CORR_INSERT` → TADIR paket `ZTRD`, masuk task **TRDK924627** di bawah CR **TRDK924626** ("AB - Enhancement Program for COA Automation Project"). Program sudah ada di task yang sama sebelumnya.
- Data mapping DEV client 130 kosong → diisi `node scripts/load_coa_hdr_map.mjs --server "Development AIX"`: 11 group / 68 baris, 12 customer (4 KUNNR tidak ada di KNA1 DEV: 1141100319, 1141100353, 1141100443, 1141100551). Delivery class tabel A, jadi data tidak ikut transport; di PRD diisi lewat ZQM001.
- Uji DEV: lookup 12/12 sesuai Excel, 1141100066 = EXP-G; skenario T1–T10 (urutan, label, non-aktif, group kosong, tabel kosong, rollback) lolos.
- Isi tabel DEV vs sandbox (dibandingkan baris per baris, 1 Des): COL 68 = 68, CST 12 = 12, isi sama; hanya stempel AENAM/AEDAT/AEZET beda. Tidak perlu salin ulang.
- CR TRDK924626: tabel baru tampil di node **Table** (`R3TR TABL`) tanpa **Table Definition** (`LIMU TABD`). Ini normal: `R3TR TABL` sudah membawa definisi lengkap (field, key, technical settings). `LIMU TABD` hanya muncul bila tabel yang sudah ada diubah lagi (seperti ZMAP_COA_GRP_COL/CST).

## 7. Diskusi lanjutan (belum diputuskan / belum dikerjakan)

Semua di bawah **ditunda sampai setelah go-live 3 Des** (keputusan user: "jangan dulu").

### 7.1 Header domestik pakai mapping

Pembanding Smart Form (versi sandbox 30 Nov): `ZQMF_COA_EXPORT` adalah kloning `ZQMF_COA`; bedanya **hanya blok header**. Domestik: `%TEMPLATE1` 5 baris tetap (Customer, Delivery Number, Product, Quantity + teks "kg", Width + teks "mm"), posisi di tengah bingkai (kolom 54/77, patch 13 Okt). Export: `%TEMPLATE_MAIN_01..05` + `%TEMPLATE_EXTRA_01..11` dengan kondisi label. Judul, tabel MIC, roll, tanda tangan sama.

**Opsi A – satu Smart Form** (domestik ikut `ZQMF_COA_EXPORT`)
- Plus: perubahan badan form cukup sekali.
- Concern: tampilan COA domestik berubah (posisi, kg/mm); tipe parameter harus disamakan (pernah dump `CALL_FUNCTION_CONFLICT_LENG`, PRODUCT CHAR30 vs CHAR80, 13 Okt); error form mengenai semua COA; UAT domestik ulang; nama form menyesatkan → lebih rapi isi dinamis dipindah ke `ZQMF_COA` dan `ZQMF_COA_EXPORT` dipensiunkan, simpan form lama untuk rollback.

**Opsi B – tetap dua form, `ZQMF_COA` dibuat dinamis** (disarankan)
- Baris header domestik diberi kondisi + label dari mapping (pola sama dengan export 27 Nov), tata letak dan teks kg/mm tetap → dengan DOM-G default, COA domestik tampil sama.
- Mapping di tabel `ZMAP_COA_HDR_*` yang sama; DOM-G default domestik; katalog tambah `DELIVERY_NUMBER`; cabang domestik `F_PRINT` kirim label/nilai; `GET_DOM_HDR_LINES` (header Batch List domestik) ikut mapping.
- Plus: error hanya mengenai domestik, rollback cukup `ZQMF_COA`, tampilan bisa tetap.
- Minus: perubahan badan form tetap dipasang di 2 form.

**Keputusan yang dibutuhkan (Opsi B):**
1. Satu customer hanya satu group (key KUNNR). Customer yang punya DO domestik dan export (mis. Amcor Indonesia) → program cek jenis group vs jenis DO (DOM-xxx hanya non-ZELF, kalau tidak cocok pakai default jenis DO), atau tabel customer dipisah.
2. Popup untuk domestik: saran tanpa popup, langsung ikut mapping.
3. Field domestik: hanya field yang datanya ada di SAP (tanpa isian manual) → tidak perlu popup.
4. Satuan kg/mm: di label ("Quantity (kg)") atau di nilai ("12.345 kg").

### 7.2 Label popup export bisa diedit saat print

Permintaan user 1 Des (lihat screenshot popup Export COA Header, DO Primaplas). Usulan, **belum dikerjakan, menunggu go user**:
- `ZQMI_COA_TOP`: `SELECTION-SCREEN COMMENT 4(25) GV_Lxxx` → `PARAMETERS P_Lxxx TYPE C LENGTH 30 LOWER CASE` (30 = batas label Smart Form); kolom nilai bergeser sedikit, lebar popup tetap.
- `ZQMI_COA_F01`: label diisi dari mapping setiap popup dibuka (edit tidak terbawa ke cetak berikut); saat cetak label diambil dari kolom popup (utama + tambahan); label dikosongkan tapi field dicentang → kembali ke label mapping.
- Label hasil edit **tidak disimpan**; mapping tetap acuan (label yang sering diubah sebaiknya dibetulkan di ZQM001).
- Header Batch List: pakai label hasil edit bila popup sudah dibuka di sesi yang sama; tanpa popup = label mapping.
- Urutan baris di popup tetap 16 baris tetap; urutan mapping hanya untuk hasil cetak.
- Smart Form tidak berubah.

### 7.3 Lain-lain
- ABAP-Git (project COA automation): objek baru belum di-push; MCP ABAP-Git gagal konek di sesi Linux (`cmd`), token tidak tersimpan → butuh token dari user atau user push sendiri.
- Primaplas = 3 KUNNR (AU/NZ/SG) masih perlu konfirmasi.
- Sisa record lama `INDX(ZC) COAEXP_*` (sandbox 1, DEV 1) dibiarkan, tidak dibaca lagi.
- Uji GUI (popup ZQM002, layar ZQM001 mode Header) belum dilakukan.
