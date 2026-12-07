# Rencana Port & Estimasi — ZPP001 (`ZPPI_SR_PROCESS`) ECC → S/4 ADB 130

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-07 |
| Konteks | W4 slitting SRAANI (pembagian Will / Bud). Bagian ini: **ZPP001** (rencana + estimasi saja, port belum dijalankan) |
| Sumber | ECC Production AIX (PRT) dan S/4 ADB (`S4-HANA`, client 130), dibaca read-only lewat gateway Hermes MCP SAP. Source ECC 4 program disalin dari PRD; ekstraksi 24 Nov di `S4HANA_MIGRATION/.../ekstraksi-abap/ZPP001-ZPPI_SR_PROCESS-*` identik dengan PRD |
| Spec as-built | `PP_Spec_ZPPI_SR_PROCESS_v2.md` **tidak ditemukan** di server (`find /data /home`). Rencana ini disusun dari source PRD + DDIC. Perlu dicocokkan ulang kalau spec v2 tersedia |
| Perubahan sistem | **Tidak ada.** Tidak ada objek yang dibuat/diubah di ADB/DEV/PRD |

## 1. Ruang lingkup: 4 program, ±42 ribu baris

| T-code | Program | Baris | Layar (D020S PRD) | Catatan |
|---|---|---|---|---|
| ZPP001, ZPP001_WO_VAL | `ZPPI_SR_PROCESS` (+ `_TOP`, `_F01`) | 18.224 | 1000 (sel), 2000, 3000 | Program inti. `_WO_VAL` = T-code yang sama dengan cabang `SY-TCODE` |
| ZPP001N | `ZPPI_SR_PROCESS_BC` (+ `_BC_TOP`, `_BC_F01`) | 18.392 | 0100, 1000, 2000, 3000 | Salinan ZPP001 (beda ±650 baris: filter status/AUART, layar 0100, cek `ZTMAP_SLOC_JR_GR`) |
| ZPP001L | `ZPPI_SR_EXEC` | 4.616 | 0100, 1000, 2000 | BDC `MILL_OC` + `CORS`, baca `ZMAP_TYPE`, `ZMAP_PRODLINE`, panggil `ZMM_CHARACTERISTIC_MKG` |
| ZPP001C | `ZPPI_CHANGE_CORETYPE` (+ `_I01`) | 679 | 1000, 1100, 1200 | Ganti core type, tanpa tabel Z |
| **Total** | | **41.911** | | |

Dependensi di luar program ZPP001: semua varian `SUBMIT ZMMR_LABELROL` (cetak label roll, ±11,7 ribu baris + 10 include, SmartForm/Zebra, `SXPG_COMMAND_EXECUTE`, 10 tabel Z label). Lihat §5 risiko R9.

## 2. Tabel & objek Z yang wajib ada di ADB sebelum port

Status ADB dicek di DD02L/DD03L/TADIR/TFDIR target `S4-HANA` (client 130). Isi data dihitung dengan `read_table` (batas 3.000 baris, PRD tanpa query berat).

### 2a. Tabel transparan dan struktur yang dipakai ZPP001 / N / L / C

| Objek | Jenis | Dipakai di | Struktur ECC (DD03L, `*` = key) | Di ADB | Data PRD | Data ADB 130 | Perlu isi data? |
|---|---|---|---|---|---|---|---|
| `ZTMAP_SLOCRR` | TRANSP, client-dep | ZPP001, N, L | *MANDT, *ZZNUMBER N5, *ZLINE C2, WERKS, ZDESC, ZNALGORT, ZWPLGORT, ZJRLGORT, ZWCLGORT, ZCXLGORT, ZSLLGORT, ZRRLGORT, ZGRSLLGORT (13 field) | **Ada**, struktur sama. **Tanpa TADIR** | 1.174 | 0 | **Ya** (mapping sloc GR slitting per prodline; tanpa ini muncul pesan "Sloc GR Slitting … tidak ditemukan") |
| `ZTMAP_SLOC_JR_GR` | TRANSP, client-dep | ZPP001N saja | *MANDT, *ZLINE C2, *ZSLOCJR C4, ZLDESC, ZSLOCDESC, ZDCODE, ZDCODESC, ZSLOCGIJR, ZSLOCGIDESC (9) | **Ada**, sama. **Tanpa TADIR** | 1.162 | 0 | **Ya** (kalau ZPP001N ikut) |
| `ZMRTYB` | TRANSP, **client-indep** | ZPP001, N | *CHARG, CPUDT, MATNR, ARBPL, CPUTM, AUFNR, MBLNR, SEQLOT, SEQROL, LOTNO, ROLNO, MOTHER, JRNO C18, CHARG2, RERUN, NOTES (16) | **Ada**, MATNR 18→**40** (otomatis). **Tanpa TADIR** | ≥3.000 | 0 | Tidak untuk uji (data transaksi roll Toyobo, dibaca hanya kalau `SY-TCODE <> 'ZTYB02'`). Migrasi data ikut cut-over |
| `ZTLOCK` | TRANSP, client-dep | ZPP001, N (lock object `EZGR`) | *MANDT, *LOOBJ C50, NOTE (3) | **Ada**, sama. TADIR `$TMP` | 0 | 0 | Tidak (hanya basis lock) |
| `ZCORER` | TRANSP, **client-indep** | ZPP001, N (baca + MODIFY) | *SEQNO N10, COREID, CHARG, WERKS, STATUS, DOCTYPE, DOCNO, POSNR, ERSDA, ERZET, ZUSER, SMBLN, REMARK (13) | **Ada**, sama. **Tanpa TADIR** | ≥3.000 | 0 | Tidak untuk uji (log core, ditulis program). Migrasi data ikut cut-over |
| `ZTMAP_MATRECYCLE` | TRANSP, client-dep | ZPP001, N | *MANDT, *WERKS, *FILMT C3, *RAR_A_MATNR, *MATNR, FGR_A_MATNR (6) | **Ada**, 3 field material 18→**40**. **Tanpa TADIR** | ≥3.000 | 0 | **Ya**, minimal baris untuk film/plant uji (dipakai saat GR recycle/scrap) |
| `ZMAP_TYPE` | TRANSP, **client-indep** | ZPP001L | *TCODE, *PROG, *TYPE, *OPT, *VALUE C30, TEXT1–5, CPUDT, CPUTM, USNAM, TERM1, AEDAT, PSOTM, AENAM, TERM2, DELETION (19) | **Ada**, VALUE 30→**70** di ADB (aman). **Tanpa TADIR** | 586 | 0 | **Ya** (kalau ZPP001L ikut), cukup baris `TCODE = ZPP001L` |
| `ZMAP_PRODLINE` | TRANSP, **client-indep** | ZPP001L | *BUKRS, *FTYPE C18, *MATNR, *ZLINE (4) | **Belum ada** (DTEL `ZLINE` sudah ada) | 2.152 | — | **Ya** (kalau ZPP001L ikut) |
| `ZHEADER` | INTTAB (struktur) | ZPP001, N | AUFNR, MATNR, CHARG, VBELN1–4, POSNR1–4, ARBPL, AUART, WERKS (14) | **Belum ada** (DTEL `ZVBELN_A*`/`ZPOSNR_A*` sudah ada) | — | — | Tidak |
| `ZCHAR00` | INTTAB | ZPP001, N | MATNR, CHARG, WERKS, LGORT, CUOBJ, CLASS, CHAR01–CHAR21 (27) | **Belum ada** | — | — | Tidak |
| `ZINPUT00` | INTTAB | ZPP001, N | AUFNR, MATNR, CHARG, CLASS, CHAR01–CHAR17 (21) | **Belum ada** | — | — | Tidak |
| `ZORDER00` | INTTAB | ZPP001, N | AUFNR, VBELN, POSNR, CHAR01–CHAR24 (27) | **Belum ada** | — | — | Tidak |
| `ZSCHAR_INT` | INTTAB | ZPP001, N | ATINN, ATNAM (2) | **Belum ada** | — | — | Tidak |
| `ZZ01` | TRANSP | ZPP001, N | 30 field, 30 DTEL Z (`ZBEGDT`, `ZINP01..10`, `ZVAL01..10`, …) | **Belum ada**, DTEL juga belum | 0 | — | Tidak. Hanya dideklarasikan (`DATA V_ZZ01 LIKE ZZ01`), **tidak dipakai**. Usul: hapus deklarasi saat port, tidak usah buat tabel |

Catatan: `ZBOXER` bukan tabel DDIC (internal table `LIKE ZHEADER`), jadi tidak perlu dibuat.

### 2b. Objek non-tabel

| Objek | Jenis | ECC (PRD) | Di ADB | Tindakan |
|---|---|---|---|---|
| `EZGR` | Lock object (tabel `ZTLOCK`) | ZTRD | **Ada** (`$TMP`), `ENQUEUE_EZGR` aktif | Pindah ke paket transportable |
| `ZPOPUP_TO_CONFIRM` | FM, FG `ZSPO1` (`LZSPO1U01`, 199 baris) | ZTRD | **Belum ada** | Buat FG `ZSPO1` + FM. Alternatif: ganti ke `POPUP_TO_CONFIRM` standar (diputuskan lead; bukan default) |
| `ZMM_CHARACTERISTIC_MKG` | FM, FG `ZMMCHAR` | ZTRD | **Ada** (`$TMP`) | Sudah direview di `2026-12-07_REVIEW_FG_ZMMCHAR_MKG_LB.md` (temuan M1/M2) |
| T-code ZPP001, ZPP001_WO_VAL, ZPP001N, ZPP001L, ZPP001C | TRAN | ZTRD | **Belum ada** | Buat setelah program aktif |
| GUI status | `PFST_01`, `SIGN`, `STCONF`, `STCONFCORE`, `ZSTDPOPUP`, `ZSTDPOPUP2` (+ `GUI_0100` N, `MAIN100/200` L, `ZBLANK`/`ZBUTTON_SCR_CHANGE` C) | ZTRD | Belum | Ikut upload program |
| `ZMMR_LABELROL` (+ `ZMMR_LABELROL_TYB_WIN`, SmartForm/Style TYB_WIN, FG `ZTRIAS` `Z_GET_PRODUCTION_DATE`) | Program cetak label | ZTRD | **Belum ada** | Di luar ZPP001, lihat R9 |
| Tabel Z label (`ZLABEL`, `ZLABELMAPIMAGE`, `ZLABELMAP_TYB_AL`, `ZMAPP_RTP`, `ZMAP_LABEL`, `ZMAP_LABEL_TYB`, `ZALIAS`, `ZBATCHISTORY`, `ZCONSTANT`) | Untuk `ZMMR_LABELROL` | ZTRD | **Belum ada** semua | Ikut paket label |

### 2c. Objek standar yang dipakai (sudah dicek ada di ADB 1909)

- FM: `BAPI_GOODSMVT_CREATE/CANCEL`, `BAPI_PROCORDCONF_CREATE_TT`, `BAPI_PROCORD_CREATE/RELEASE/COMPLETE_TECH`, `BAPI_OBJCL_CHANGE`, `VB_BATCH_GET_DETAIL`, `QMSP_MATERIAL_BATCH_CLASS_READ`, `/SAPMP/CE3_GET_CONFIG_SINGLE`, `VC_I_GET_CONFIGURATION_IBASE`, `ORDER_CHANGE_FOR_ACTIVITY`, `AIP9_STATUS_READ`, `CETA_USR01_READ`, `OIL_MONTH_GET_FIRST_LAST`, `CR_PERSONS_OF_WORKCENTER`, `ENQUEUE_EMMCH1E` → semua **ada**.
- Field `AFPO-MILL_OC_AUFNR_U` (order combination) → **ada** (C12).
- Dynpro BDC: `SAPLCORU` 5100/5150 (CORS), `SAPLMILL_OC` 0010/0100, `SAPLCOKO` 5115, `SAPLSTXX` 1100, `SAPLSPO1` 0300 → nomor layar **ada** di ADB. Isi field tetap harus diverifikasi dengan rekam ulang.

## 3. Rencana port (urutan objek)

| Tahap | Isi | Prasyarat |
|---|---|---|
| **0. Persiapan** | Pastikan spec v2; putuskan scope varian (N/L/C) dan label; buat paket transportable (mis. `ZPP_SLIT`) + TR; minta Basis/lead memperbaiki `INCL_EEW_AUFK_PS` di ADB (sejak 25 Nov membuat `SELECT … JOIN AUFK` gagal kompilasi) | Keputusan lead |
| **1. DDIC** | (a) Daftarkan 6 tabel yang sudah ada di DD tapi tanpa TADIR (`ZTMAP_SLOCRR`, `ZTMAP_SLOC_JR_GR`, `ZMRTYB`, `ZCORER`, `ZTMAP_MATRECYCLE`, `ZMAP_TYPE`) + `ZTLOCK`/`EZGR` ke paket. (b) Buat struktur `ZHEADER`, `ZCHAR00`, `ZINPUT00`, `ZORDER00`, `ZSCHAR_INT` (field MATNR via DTEL standar → otomatis 40). (c) Kalau ZPP001L ikut: tabel `ZMAP_PRODLINE` | Tahap 0 |
| **2. Data customizing** | Isi `ZTMAP_SLOCRR`, `ZTMAP_MATRECYCLE` (dan `ZTMAP_SLOC_JR_GR`, `ZMAP_TYPE`, `ZMAP_PRODLINE` bila varian ikut) dari PRD, difilter plant/prodline SRAANI. Perhatikan tabel client-independent (berlaku juga di client 100) | Tahap 1 |
| **3. FG/FM** | FG `ZSPO1` + `ZPOPUP_TO_CONFIRM`. FG `ZMMCHAR` sudah ada (perbaikan M1/M2 mengikuti keputusan review) | Tahap 1 |
| **4. Program inti** | Upload `ZPPI_SR_PROCESS_TOP` → `_F01` → `ZPPI_SR_PROCESS` (Reader Kit KIT 02 dari TRP), syntax check, perbaikan S/4 (§4). Hapus deklarasi `ZZ01` yang tidak dipakai | Tahap 1–3 |
| **5. Layar & GUI** | Dynpro 1000/2000/3000 + 6 GUI status + text pool; T-code ZPP001, ZPP001_WO_VAL | Tahap 4 |
| **6. BDC CORS** | Rekam ulang `CORS` (SAPLCORU 5100/5150) di ADB setelah uji standar CORS jalan, cocokkan field `BDCDATA` (pola sama dengan ZPP003P / ZBDCREX3) | Master recipe, PV, resource selesai |
| **7. Varian** | ZPP001N (salinan + selisih ±650 baris, layar 0100) → ZPP001C (kecil) → ZPP001L (BDC `MILL_OC` + `CORS` + `SAPLCOKO` 5115, rekam ulang) | Tahap 4–6 |
| **8. ATC** | Lihat §6 | Tahap 4–7 |
| **9. Uji unit** | Skenario W4 di client 130: tampil order, input batch JR, konfirmasi, GR SR, TECO combined/original, recycle/scrap; bandingkan hasil dengan ECC (dokumen material, karakteristik batch ZZJRBOPP/SR, status order) | Master data W4 lengkap |

## 4. Risiko S/4 dan temuan teknis

| # | Risiko / temuan | Bukti | Penanganan |
|---|---|---|---|
| R1 | **6 tabel Z ada di DD ADB tapi tanpa TADIR** (dibuat 15 Des 2020, tidak bisa ditransport), `ZTLOCK`/`EZGR`/FG `ZMMCHAR` di `$TMP` | TADIR ADB kosong | Daftarkan ke paket (SE03/SE11) sebelum port; konfirmasi ke lead/Basis |
| R2 | MATNR 40 | `ZMRTYB`, `ZTMAP_MATRECYCLE` sudah 40 di ADB. Kode hanya memakai offset awal (`MATNR+0(2)` = JR/SR, `MATNR+2(3)` = kode film) → aman. `CHAR18` di program = field karakteristik, bukan MATNR. `ZMRTYB-JRNO`, `ZMAP_PRODLINE-FTYPE`, `ZALIAS-MATNR` C18 tanpa DTEL MATNR | ATC "field length extension" untuk memastikan; `ZALIAS-MATNR` masuk scope label |
| R3 | Tabel obsolete / compatibility view | `MSEG` 19×, `MKPF` 1×, `MCHB` 6–7×, `MSKA` 2× per program inti; `ZPPI_SR_EXEC` `MSEG` 10× | Di 1909 dibaca lewat view `NSDM_V_*` (MATDOC) → jalan, tapi lambat untuk SELECT tanpa kunci. Ubah ke `MATDOC` hanya yang ditandai ATC/performa |
| R4 | Urutan hasil SELECT di HANA | `SELECT *` 33–34×, `BINARY SEARCH` 7×, `FOR ALL ENTRIES` 7–10× per program inti | ATC "search problematic statements" → tambahkan `SORT`/`ORDER BY` di titik yang ditandai |
| R5 | BDC layar 1909 | `CALL TRANSACTION 'CORS'` 2× per program (SAPLCORU 5100/5150), `MILL_OC` + `SAPLCOKO` 5115 di ZPP001L | Nomor dynpro ada; field/OK-code wajib direkam ulang. Opsi jangka panjang: ganti CORS ke `BAPI_PROCORDCONF_CREATE_TT` (sudah dipakai di program) — keputusan lead, bukan default |
| R6 | Kompilasi gagal karena DDIC standar ADB | `INCL_EEW_AUFK_PS` tidak konsisten (checkpoint 25 Nov), program memakai `AUFK` 15×, JOIN AUFK | Perbaikan oleh Basis/lead sebelum tahap 4 |
| R7 | Hardcode konfigurasi | Control key `ZP01/ZP02`, AUART prefix `Z`/`Y`, `ZCP2`, class `ZZSRSHEET`, `SY-TCODE` `ZTYB02`/`ZPP001_WO_VAL`, storage location dari mapping | Cocokkan dengan config ADB (order type ZPP2/ZCP2 sudah sama) |
| R8 | Tabel client-independent | `ZCORER`, `ZMRTYB`, `ZMAP_TYPE`, `ZMAP_PRODLINE` tanpa MANDT | Isi data di 130 terlihat juga dari client 100; hati-hati saat load |
| R9 | **Cetak label `SUBMIT ZMMR_LABELROL`** | Program + 10 include + SmartForm + 9 tabel Z + FG `ZTRIAS` belum ada di ADB | Tidak termasuk estimasi ZPP001. Pilihan: port terpisah (±5–7 hari) atau tunda; selama belum ada, tombol cetak akan dump `LOAD_PROGRAM_NOT_FOUND` |
| R10 | Duplikasi kode ZPP001 vs ZPP001N | 98% sama | Port ZPP001 dulu, ZPP001N diambil dari source ECC lalu fix yang sama diterapkan ulang |
| R11 | Spec v2 tidak ditemukan | — | Cocokkan rencana dengan spec saat tersedia |

## 5. Langkah ATC

Status per memory `s4-adb-via-gateway` dan `ANALISIS_LANDSCAPE_ATC.md`: Simplification DB ADB kosong, ATC central belum di-setup, tidak ada RFC ADB→ECC, tidak ada S-user. Jadi pakai **ATC lokal di ADB** setelah kode diunggah.

1. Upload kode ke ADB (paket tahap 0, belum diaktifkan bila syntax error).
2. Jalankan syntax check (SE38/ADT) → perbaiki error kompilasi dulu (termasuk R6).
3. ATC lokal di ADB dengan variant **`S4HANA_READINESS_1909`** (sudah terverifikasi ada di SCI). Yang efektif tanpa Simplification DB: syntax S/4, field length extension (R2), operasi DB/HANA (R3, R4). Tidak ada daftar simplification item resmi.
4. Tambahan SCI: Extended Program Check + performance (SELECT dalam LOOP, `SELECT *` lebar).
5. Triage: prioritas 1 & 2 wajib diperbaiki; prioritas 3 dicatat. Pengecualian (exemption) dicatat di dokumen, bukan di kode.
6. Ulangi ATC sampai prioritas 1/2 = 0; simpan hasil (screenshot/ekspor) di `outputs/` subproject.
7. Alat bantu konversi `ZS4CCA_MAIN` (subproject ini) bisa dipakai untuk simulasi hint/KONV, tapi status "TIDAK PERLU UBAH" belum bisa dipercaya selama R6 belum beres.

## 6. Estimasi effort (hari kerja, 1 ABAPer)

| Tahap | ZPP001 inti (+ _WO_VAL) | + ZPP001N | + ZPP001L | + ZPP001C |
|---|---|---|---|---|
| 0. Persiapan, paket, keputusan scope | 0,5 | | | |
| 1. DDIC (TADIR 6 tabel + 5 struktur, `ZMAP_PRODLINE`) | 1,5 | 0 | 0,5 | 0 |
| 2. Data customizing (filter SRAANI) | 1 | 0,5 | 0,5 | 0 |
| 3. FG `ZSPO1` | 0,5 | 0 | 0 | 0 |
| 4. Upload + perbaikan program | 4 | 1,5 | 2 | 0,5 |
| 5. Layar, GUI status, T-code | 1 | 0,5 | 0,5 | 0,5 |
| 6. Rekam ulang BDC | 1 | 0 | 1,5 | 0 |
| 8. ATC + perbaikan | 2 | 0,5 | 1 | 0 |
| 9. Uji unit + perbandingan ECC | 3 | 1 | 1,5 | 0,5 |
| **Subtotal** | **14,5** | **4** | **7,5** | **1,5** |

- **ZPP001 inti saja: ±14,5 hari (3 minggu).** Dengan semua varian N/L/C: **±27,5 hari (5,5 minggu)**.
- Tidak termasuk: cetak label `ZMMR_LABELROL` (±5–7 hari, R9), perbaikan DDIC standar `INCL_EEW_AUFK_PS` (R6, Basis), master data W4 (resource/BOM/recipe/PV, tim fungsional), dan perbaikan FG `ZMMCHAR`.
- Kontingensi yang disarankan 20% karena spec v2 belum dibaca dan BDC 1909 belum direkam.

## 7. Langkah berikutnya

1. Lead memutuskan scope varian (N/L/C) dan cetak label.
2. Basis/lead: perbaiki `INCL_EEW_AUFK_PS` dan tetapkan paket transportable + daftarkan tabel tanpa TADIR.
3. Mulai tahap 1 setelah master recipe/PV SRAANI selesai.
