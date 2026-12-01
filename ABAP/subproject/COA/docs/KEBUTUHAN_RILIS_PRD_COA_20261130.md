# Kebutuhan Rilis COA Automation ke Production (TRP 999)

Dibuat 30 Nov 2026. Dasar analisa:
- Source **DEV AIX (TRD 130)** yang aktif hari ini: ZQMI_COA (+ TOP 538, F01 6661, F02 1189, ALV 399 baris), ZMAP_COA, ZMAP_COA_MIC (1572), ZMAP_COA_BATCH (1653), Z_PROG_INFO.
- Cek **read-only** di DEV, QA (TRQ 320) dan PRD (TRP 999): TADIR, TFDIR, DD02L/DD03L/DD09L, TSTC, STXFADM, CABN, TQ30, TVLK, TTXID, TSP03D, AGR_1251, E070/E071. Tidak ada data yang diubah.
- Bukti: `outputs/prd_prep_20261130/` (script `cmp*.mjs`, `cmp.json`, salinan source DEV di `src_dev_20261130/`).
- Melengkapi [CHECKLIST_TRANSPORT_COA_QA_20261126.md](CHECKLIST_TRANSPORT_COA_QA_20261126.md). Isi checklist QA itu dikoreksi di sini bila source terbaru berbeda.

> ⚠️ **Risiko data:** begitu transport masuk PRD, TCODE **ZQM002 langsung berpindah dari ZQMI_CERTIFICATE ke ZQMI_COA** untuk semua user. Import hanya setelah UAT/EUT QA sign-off, mapping PRD sudah siap, dan user sudah diberi tahu. ZQMI_COA menulis ke tabel Z saja (ZLOG_COA, ZMAP_COA*, INDX(ZC)); tidak menulis ke tabel standar.

---

> **Pembagian CR (1 Des 2026):** urutan import 1 Barrier TRDK924965 → 2 Tabel (CR baru) → 3 Master data/program mapping (CR baru) → 4 Print & Report COA TRDK924626. Detail objek per CR: `PEMBAGIAN_CR_COA_20261201.md`.

## 0. Ringkasan

| Kelompok | Jumlah | Keterangan |
|:--|--:|:--|
| Objek baru wajib naik | 14 | Program 8, tabel 4, Smart Form 1, TCODE 2 (§2.1) |
| Objek PRD yang tertimpa | 4 | Smart Form + style ZQMF_COA, TCODE ZQM002, program menu ZMAP_GLOBAL (§2.2) |
| Objek di TR yang perlu diputuskan / dikeluarkan | 7 | §3 |
| Objek pendukung yang sudah ada di PRD dan identik | 14 | Tidak perlu transport (§4) |
| Tabel mapping yang harus diisi di PRD | 3 | ZMAP_COA lewat ZQM001A; ZMAP_COA_GRP_* dan ZMAP_COA_HDR_* lewat ZQM001B (§6) |
| Konfigurasi/master standar prasyarat | semua ada | Karakteristik batch, inspection type, delivery type, text ID, printer (§5) |

Status QA hari ini: **objek COA belum ada di QA** (TR belum diimport). Jalur: DEV → QA (UAT/EUT) → PRD.

---

## 1. Transport Request

| Item | Isi |
|:--|:--|
| Request | **TRDK924626** (owner TRSTDEV, target **TRQ**, status **D / modifiable**) |
| Task | TRDK924627 "AB - Enhancement Program for COA Automation Project" (25 Nov 2026) |
| Isi | Lihat §2 dan §3. Objek dicatat per R3TR, jadi versi yang ikut adalah versi aktif DEV **saat release**. Perubahan 26–27 Nov (aturan lot JR, beda dekade, header export INDX, Batch List 9001, Smart Form baris dinamis) ikut. |
| Ke PRD | Request yang sama diteruskan dari import queue TRQ ke **TRP** (STMS). Tidak perlu TR baru kecuali ada perbaikan setelah UAT. |

---

## 2. Objek yang wajib naik

### 2.1 Objek baru (belum ada di QA dan PRD)

| # | Tipe | Objek | Fungsi | Ada di TR? |
|--:|:--|:--|:--|:--|
| 1 | PROG | `ZQMI_COA` | Program utama COA (print ZQM002 + ALV ZQM003). Ikut: dynpro 0100, 0200, 1000, 9000 (popup header export), 9001 (popup Batch List), GUI status PF0100/PF0200, text element, selection text | ✅ |
| 2 | PROG (include) | `ZQMI_COA_TOP` | Deklarasi, selection screen, screen 9000/9001. Sejak 30 Nov: tipe lokal `TY_COA_DYN_ROLL`/`TY_COA_DYN_HDR` untuk Batch List | ✅ |
| 3 | PROG (include) | `ZQMI_COA_F01` | Logika utama: genealogi lot JR/SR, alias, TTA, header export INDX, Batch List Excel | ✅ |
| 4 | PROG (include) | `ZQMI_COA_F02` | Layar 0100/0200, edit value → ZLOG_COA, BDC QA12 | ✅ |
| 5 | PROG (include) | `ZQMI_COA_ALV` | Report ALV ZQM003 | ✅ |
| 6 | PROG | `ZMAP_COA` | Menu ZQM001B (Batch List / Header COA); pilihan MIC disembunyikan di ZQM001B (1 Des) | ✅ |
| 7 | PROG | `ZMAP_COA_MIC` | Maintain + upload mapping MIC → tabel ZMAP_COA (dynpro 0100, 1000) | ✅ |
| 8 | PROG | `ZMAP_COA_BATCH` | Maintain mapping kolom Batch List per group (dynpro 9000) | ✅ |
| 9 | TABL | `ZMAP_COA` | Mapping MIC per material/customer. **Client-independent** (tanpa MANDT), delivery class A, APPL0 | ✅ |
| 10 | TABL | `ZMAP_COA_GRP_COL` | Kolom Batch List per group (client-dependent) | ✅ |
| 11 | TABL | `ZMAP_COA_GRP_CST` | Customer → group Batch List (client-dependent) | ✅ |
| 12 | TABL | `ZLOG_COA` | Log edit value COA. **Client-independent**, APPL1 | ✅ |
| 13 | SSFO | `ZQMF_COA_EXPORT` | Form COA export (DO `ZELF`), versi 5 baris header dinamis `%TEMPLATE_MAIN_01..05` | ✅ |
| 14 | TRAN | `ZQM001A` → ZMAP_COA_MIC, `ZQM001B` → ZMAP_COA, `ZQM003` → ZQMI_COA | TCODE baru (1 Des: ZQM001 dipecah per otorisasi, ZQM001 tidak dibawa ke PRD). Catatan: di PRD sudah ada **tabel** bernama ZQM001 (2012), beda tipe objek, tidak bentrok | ✅ |

Struktur DDIC `ZQM_COA_DYN_ROLL` / `ZQM_COA_DYN_HDR` tidak perlu lagi sejak 30 Nov (lihat §3), dengan syarat versi sandbox 30 Nov sudah di-deploy ke DEV sebelum release.

### 2.2 Objek yang sudah ada di PRD dan akan tertimpa

| Tipe | Objek | PRD sekarang | Sesudah transport | Catatan |
|:--|:--|:--|:--|:--|
| SSFO + SSST | `ZQMF_COA` (+ style ZQMF_COA) | Versi 6 Apr 2019 (TRDK912399 "dynamic company name") | Versi DEV (halaman sertifikat dinamis) | Versi DEV sudah memuat TRDK912399. QA masih versi 2018 yang sama isinya. Interface versi 30 Nov = PRD |
| PROG (LIMU REPS/REPT) | `ZMAP_GLOBAL` (menu TCODE ZMAP) | Versi 17 Apr 2025: Type, Label, PG | Tambah opsi **COA** → `SUBMIT ZMAP_COA` | Opsi lama tidak berubah |
| TRAN | `ZQM002` | → `ZQMI_CERTIFICATE` | → `ZQMI_COA` | Program lama ZQMI_CERTIFICATE **tetap ada** di PRD, dipakai untuk rollback (§10) |

---

## 3. Isi TR yang perlu diputuskan sebelum release

| Objek di TRDK924627 | Temuan dari source DEV 30 Nov | Usulan |
|:--|:--|:--|
| `LIMU TABT ZQM_COA_CUST_COL` | Tabel ini **tidak dipakai** source terbaru. TABL-nya tidak ada di QA/PRD; TABT tanpa TABL bisa gagal import | **Sudah dilepas** dari task (30 Nov, dicek E071) |
| `ZQMF_COA_BATCH` (tidak di TR) | Tidak dipanggil lagi sejak 25 Nov (Batch List lewat Excel). Checklist QA §B menyebut wajib, sekarang **tidak wajib** | Tidak perlu ditambahkan |
| `ZQMF_COA_BATCH_POTRAIT/LANDSCAPE` | Disebut di README/arsitektur lama, tidak ada di DEV/QA/PRD | Abaikan (dokumen lama) |
| `PROG ZQMI_PENDING_BARRIER`, `TRAN ZQM004`, `VARX ZQMI_PENDING_BARRIER PENDING` | Tidak dipanggil langsung oleh ZQMI_COA, tapi hasil barrier masuk ke MIC COA (Skenario 3–5 EUT) | **Ikut rilis COA** (keputusan user 30 Nov) |
| `LIMU REPS/REPT ZMAP_GLOBAL` | Menu TCODE ZMAP. Versi DEV menambah radio `RB_COA` → `SUBMIT ZMAP_COA` (koreksi: sebelumnya ditulis tidak terkait COA). REPS = source, REPT = text element | **Ikut** (bagian COA) |
| `ZQM_COA_DYN_ROLL`, `ZQM_COA_DYN_HDR` (tidak di TR) | 30 Nov: Batch List Excel pakai tipe lokal di ZQMI_COA_TOP; parameter `GS_DYN_HDR`/`GT_DYN_ROLL`/`WA_DYN_ROLL` dibuang dari ZQMF_COA dan ZQMF_COA_EXPORT (tidak dipakai node mana pun). Where-used DEV hanya TOP/F01 | Tidak perlu ditransport, setelah versi sandbox 30 Nov di-deploy ke DEV |
| `LIMU VARX ZQMI_COAREPORT` | Varian `REPORT` ZQMI_COA. Varian `DO TESTING` tidak ada di TR (benar, jangan ikut) | Boleh ikut |

---

## 4. Objek pendukung yang sudah ada di PRD (tidak perlu transport)

Dicek 30 Nov. Struktur field (hash DD03L) dan source FM (hash) **sama persis** di DEV, QA, PRD.

| Tipe | Objek | Dipakai untuk |
|:--|:--|:--|
| FM (FG ZBARRIER) | `ZQM_GET_BATCH_JR_BY_SR` | Genealogi SR → JR |
| FM (FG ZBARRIER) | `ZQM_GET_BATCH_SR_BY_JR` | Genealogi JR → SR |
| FM (FG ZTRIAS) | `Z_GET_PRODUCTION_DATE` | Tanggal produksi batch |
| FM (FG ZABAP) | `ZBC_DOWNLOAD_TEMPLATE` | Download template upload ZQM001A (file tetap `ZQM001.xlsx`) |
| Struktur | `ZQMSAP` (28 field), `ZQM_GET_BATCH_SR` (14 field) | Tipe field di ZQMI_COA_TOP, hasil FM |
| Tabel | `ZBATCHISTORY` | Change grade (batch lama ↔ baru) |
| Tabel | `ZPALLETR`, `ZHMS` | Pallet ID / Lot Gudang Garam |
| Tabel | `ZMAP_TYPE` | Item category DO. Tidak ada entri `ZQMI_COA` di sistem mana pun → program pakai default `ZB` (sama seperti DEV) |
| Tabel | `ZPROGINFO` + include `Z_PROG_INFO` | Info program (tidak ada entri, tidak berdampak) |
| TRAN | `ZQM005` (ZQMI_PROP_SELECT), `ZEQM015` | Pembanding nilai saat uji |
| Standar | `INDX` cluster `ZC`, lock `ESINDX`, `E_TABLE` | Simpan centangan header export, lock edit mapping |

---

## 5. Konfigurasi & master standar yang dibutuhkan (sudah ada di PRD)

| Item | Nilai yang dipakai program | DEV | QA | PRD |
|:--|:--|:--:|:--:|:--:|
| Karakteristik batch (CABN, class type 023) | ZZCODE, ZZALIAS, ZZTYPE, ZZTHICKNESS, ZZGRAMMAGE, ZZCORE, ZZSPLICE-1/2/3, ZZEXPIREDLIVE, ZZNOMORROLL, ZZWIDTH, ZZLENGTH, ZZPRODLINE (14) | ✅ | ✅ | ✅ format & panjang sama |
| Inspection type (TQ30) | Z02, Z03 (JR), Z04 (SR) | ✅ | ✅ | ✅ |
| Delivery type (TVLK) | ZELF (export → ZQMF_COA_EXPORT), ZDLF (domestik) | ✅ | ✅ | ✅ |
| Text ID (TTXID) | VBBK / Z101 (teks header DO) | ✅ | ✅ | ✅ |
| Output device | `LOCL` (hard-coded di F01) | ✅ | — | ✅ |
| Movement type yang dibaca | 101/102, 261/262, 901/902, 531, 543, 601 (hanya SELECT MSEG) | standar | standar | standar |
| Parameter ID `ZCOA_DIR` | GET/SET PARAMETER folder simpan Excel | tidak terdaftar di TPARA | — | — |

`ZCOA_DIR` juga tidak terdaftar di DEV dan program jalan normal, jadi tidak ada aksi.

Kebutuhan client: **SAP GUI Windows + MS Excel** untuk tombol Batch List (OLE). Di GUI Java tidak jalan.

---

## 6. Mapping / isi tabel (tidak ikut transport, delivery class A)

Isi mapping disiapkan dan diisi tim setelah transport masuk PRD.

| Tabel | Isi | TCODE |
|:--|:--|:--|
| `ZMAP_COA` | Mapping MIC per material/customer | **ZQM001A** |
| `ZMAP_COA_GRP_COL` | Kolom Batch List per group | **ZQM001B** → pilih *Batch List* |
| `ZMAP_COA_GRP_CST` | Customer → group Batch List | **ZQM001B** → pilih *Batch List* |
| `ZLOG_COA` | Log edit value | Tidak diisi, terisi sendiri dari ZQM002 |
| `INDX(ZC)` | Centangan header export per customer | Tidak diisi, terisi sendiri saat cetak |

Pengingat:

- [ ] Mapping wajib diisi sebelum ZQM002 dipakai user. Tanpa mapping, COA tidak menampilkan MIC dan Batch List tidak punya kolom.
- [ ] Nomor customer (KUNNR) pakai nomor PRD; nomor DEV/QA berbeda.
- [ ] `ZMAP_COA` berlaku lintas client, jadi cukup diisi sekali.

---

## 7. Otorisasi PRD

Role PRD yang sudah punya ZQM002 (AGR_1251, S_TCODE): ZTA_QM_COORDINATOR_1, ZTA_QM_DELIVERY_KR_1, ZTS_QM_COORDINATOR_1, ZTS_QM_DELIVERY_KR_1, ZTS_QM_DELIVERY_WR_1, ZTS_QM_REP_COORDINATOR, ZUN_QM_COORDINATOR_1.

- [ ] Tambah **ZQM003** (ALV) ke role yang sama dengan ZQM002 (keputusan user 30 Nov: ZQM002 dan ZQM003 sama).
- [ ] **ZQM001A** (Mapping COA, role QA Staff) dan **ZQM001B** (Mapping Batch List & Header COA, role QA Delivery), ZQM004 role QA Lab. ZQM001 dipecah 1 Des karena beda otorisasi. Awal go-live dipegang **IT**; isi mapping tetap di-upload oleh user (keputusan user 30 Nov). Tentukan apakah upload dilakukan user dengan akses ZQM001 sendiri atau IT yang mengunggah file dari user. Menulis ke ZMAP_COA yang client-independent.
- [ ] Program tidak punya AUTHORITY-CHECK sendiri; kontrol akses hanya lewat S_TCODE.
- [ ] Perubahan role lewat PFCG di DEV → transport (urusan Basis/security).

---

## 8. Urutan cutover

- [ ] 1. UAT/EUT di QA (TRQ 320) lulus dan ada sign-off QA.
- [ ] 2. Deploy ke DEV versi sandbox 30 Nov: ZQMI_COA_TOP, ZQMI_COA_F01, Smart Form ZQMF_COA dan ZQMF_COA_EXPORT (interface tanpa DYN dan IT_ROLL).
- [x] 2b. `ZQM_COA_CUST_COL` sudah dilepas dari task (30 Nov). ZQMI_PENDING_BARRIER/ZQM004 ikut rilis (keputusan 30 Nov).
- [ ] 3. Pastikan versi aktif DEV = versi yang lolos UAT (tidak ada perubahan setelah import QA). Bila ada perbaikan setelah UAT → TR baru, import QA dulu.
- [ ] 4. Tim siapkan isi mapping PRD (§6).
- [ ] 5. Siapkan TR role (§7).
- [ ] 6. Jadwalkan import PRD di luar jam cetak COA; umumkan ke user ZQM002 bahwa layar berganti.
- [ ] 7. Import TRDK924626 (+ TR role) ke TRP. Log RC ≤ 4.
- [ ] 8. Cek PRD: SE38 ZQMI_COA aktif, SE11 4 tabel aktif, SMARTFORMS ZQMF_COA & ZQMF_COA_EXPORT aktif (FM ter-generate), SE93 ZQM002/ZQM003 → ZQMI_COA, ZQM001A → ZMAP_COA_MIC, ZQM001B → ZMAP_COA.
- [ ] 9. Tim isi mapping lewat ZQM001A (MIC), lalu ZQM001B (Batch List, Header COA).
- [ ] 10. Smoke test §9.

---

## 9. Smoke test PRD (baca saja, tanpa edit value)

- [ ] ZQM002 terbuka dengan layar ZQMI_COA (field nomor DO).
- [ ] 1 DO domestik (ZDLF) dan 1 DO export (ZELF) → print preview tidak dump (ST22 bersih). DO export memunculkan popup header 9000.
- [ ] Nilai MIC ZQM002 = ZQM005 untuk DO yang sama (pola uji QA).
- [ ] ZQM003 jalan untuk DO yang sama, nilai = ZQM002.
- [ ] Tombol Batch List di SAP GUI Windows → Excel terbuka, kolom sesuai group customer.
- [ ] Jangan simpan edit value (ZLOG_COA) saat smoke test kecuali diminta QA.

---

## 10. Rollback

| Masalah | Langkah |
|:--|:--|
| ZQMI_COA bermasalah di PRD | Kembalikan TCODE **ZQM002 → ZQMI_CERTIFICATE** (SE93 di DEV + TR darurat, atau prosedur Basis). Program lama tidak tersentuh transport ini |
| Smart Form ZQMF_COA | Sejak 30 Nov interface ZQMF_COA sama persis dengan PRD (FUPARAREF: COMPANYTXT, CUSTOMER, DELIVERY, PRODUCT, QUANTITY, WIDTH, IT_QAMV), jadi ZQMI_CERTIFICATE tetap jalan dengan form baru. Bila perlu layout lama, pakai backup XML PRD |
| Mapping salah | Perbaiki lewat ZQM001A / ZQM001B; tabel Z, tidak menyentuh data standar |
| Objek baru lain | Dibiarkan (tidak dipakai bila ZQM002 dikembalikan) |

- [ ] Sebelum import: download XML ZQMF_COA dari PRD sebagai backup (cadangan layout lama).

---

## 11. Hal terbuka

Keputusan user 30 Nov 2026:

1. ~~ZQMI_PENDING_BARRIER / ZQM004 ikut rilis COA atau dipisah?~~ **Ikut**: hasil barrier masuk ke MIC COA.
2. ~~Siapa key user yang memegang ZQM001 di PRD.~~ **IT** di awal; data mapping tetap di-upload user.
3. ~~Tanggal go-live PRD.~~ **Kamis, 3 Des 2026.**
4. Role ZQM003 = role ZQM002.

Masih terbuka: tanggal/jam import QA dan PRD dengan Basis, nama penanda tangan Berita Acara UAT, dan jam import PRD di luar jam cetak COA.
