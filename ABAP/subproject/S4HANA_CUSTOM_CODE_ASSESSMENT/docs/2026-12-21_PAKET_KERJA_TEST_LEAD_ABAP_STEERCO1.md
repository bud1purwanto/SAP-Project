# Paket Kerja Test Lead ABAP & Draf Awal SteerCo 1 — 21 Des 2026

> **Disusun:** 2026-12-21 ~09:15 WIB (read-only dokumen & hasil verifikasi `ADB 130` `21 Des 09:00 WIB`; `0` write/aktivasi/RFC baru).  
> **Role:** Test Lead ABAP (Budi Purwanto) — tetap sesuai `DEC-S119`/`DEC-S171`; bila berhalangan, saksi pengganti dari luar tim ABAP.  
> **Status Freeze:** **`DEC-S150` MASIH BERLAKU** di `ADB client 130` sampai Test Lead Functional menulis *"triage selesai"* di grup.  
> **Sumber Arsip 19 Des 2026:**  
> - [KEPUTUSAN_DELEGASI_19Des2026.md](attachments/2026-12-19_KEPUTUSAN_DELEGASI_19Des2026.md) (`DEC-S152` s.d. `DEC-S161`)  
> - [STATUS_BERSAMA_19Des2026.md](attachments/2026-12-19_STATUS_BERSAMA_19Des2026.md)  
> - [STATUS_STEERCO_v7_21Des2026.md](attachments/2026-12-19_STATUS_STEERCO_v7_21Des2026.md) (`DEC-S168`–`DEC-S171`)  
> - [LINGKUP_UJI_WAJIB_PoC_19Des2026.md](attachments/2026-12-19_LINGKUP_UJI_WAJIB_PoC_19Des2026.md) & [xlsx](attachments/2026-12-19_LINGKUP_UJI_WAJIB_PoC_v1.xlsx)  
> - [PANDUAN_WORKSTREAM_ABAP_ActivatePlus_v1.1.md](attachments/2026-12-19_PANDUAN_WORKSTREAM_ABAP_ActivatePlus_v1.1.md) & [Tracker AK-03 v1](attachments/2026-12-19_TRACKER_WORKSTREAM_ABAP_AK03_v1.xlsx)  
> - [DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.md](attachments/2026-12-19_DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.md)

---

## 1. Matriks Aksi & Tenggat Test Lead ABAP

| Tenggat | Tindakan | Status Aturan | Dasar | Bukti / Keluaran |
|---|---|---|---|---|
| **Sen 21 Des 10:00 WIB** | Konfirmasi ketersediaan Test Lead ABAP di grup WA (bila lewat `10:00`, Test Lead Functional menggantikan baca `TRDIR` sebagai saksi) | **DITETAPKAN** | `DEC-S159` TL-23, `DEC-S171` | Pesan 1 WA (Bagian 7.1) |
| **Sen 21 Des 10:00 WIB** *(catatan MD: 11:00)* | Review daftar skrip objek Z pada `LINGKUP_UJI_WAJIB_PoC_v1.xlsx` (sheet `Skrip_Regresi`, kolom `AC`/`AF`) | **DRAF / DITETAPKAN review** | `DEC-S169` | [LINGKUP_UJI_WAJIB_PoC_v1_REVIEW_TEST_LEAD_ABAP_20261221.xlsx](../outputs/LINGKUP_UJI_WAJIB_PoC_v1_REVIEW_TEST_LEAD_ABAP_20261221.xlsx) |
| **Sen 21 Des 12:00 WIB** | Kirim (1) hasil skrip bagian Test Lead ABAP (objek Z & form faktur), (2) verifikasi independen `TRDIR` (`ZPPC_UPLOAD_SLITROLL_BAPI` & `ZW4_BATCH_LUW_TEST`), (3) konfirmasi akses folder Drive baseline beku (`Ya`/`Tidak`), (4) status keterlibatan saksi `ST-PP-07`/`UT-FND-01` | **DITETAPKAN** | `DEC-S159`, `DEC-S149`, rekap `19 Des` | Pesan 2 WA (Bagian 7.2) + 2 screenshot `SE16N` tampil |
| **Sen 21 Des 13:30–14:30 WIB** | Hadir **SteerCo 1 (60 menit)** bersama Lead ABAP bawa draf awal rencana custom code per objek & koreksi fakta ATC `ZPP001`/`ZSDF_INV_LOCAL` | **DITETAPKAN** | `DEC-S156`, `DEC-S168` syarat 3, `STATUS_STEERCO_v7` | [TRACKER_WORKSTREAM_ABAP_AK03_v1_DRAF_AWAL_STEERCO1_20261221.xlsx](../outputs/TRACKER_WORKSTREAM_ABAP_AK03_v1_DRAF_AWAL_STEERCO1_20261221.xlsx) |
| **Sel 22 Des 2026** | Pasang aturan baca RFC aman (`OI-17D-61`, Risk 48) di konteks AI tim & aktifkan log panggilan RFC berjam | **DITETAPKAN** | `DEC-S161` TL-30 | Bagian 6 dokumen ini |
| **Rab 23 Des 2026** | Paraf susulan paket bukti & severity `OI-17D-57`/`OI-17D-60` (dan tinjauan saksi bila deviasi `DEC-S127`) | **DITETAPKAN** | `DEC-S159` TL-23, `OI-17D-07`, `OI-17D-60` | Paraf paket bukti & Defect Log |
| **Rab 23 Des 2026** | Verifikasi tabel padanan 9 T-code Z (`BS18`–`BS20`; `ZQM004P` 1 gap) bersama Lead ABAP & Test Lead Functional | **DITETAPKAN** | `DEC-S126`, `OI-17D-10` | `RENCANA_UJI_PoC` bagian 6 |
| **Rab 23 Des 2026** | Rencana custom code rinci per objek di tracker `AK-03` (Lead ABAP; PIC, level A–D, DoD, tanggal) | **USULAN** *(tunggu Sponsor)* | `DEC-S168` syarat 3, `OI-17D-17` | Tracker `AK-03` |
| **Kam 24 Des 2026** | Lead Basis kirim ekspor `ST03N` (min. 3 bulan CSV) dari `TRP`; Lead ABAP isi kolom Usage | **USULAN** *(tunggu Sponsor)* | Panduan Activate+ v1.1 tindakan 4 | CSV `ST03N` + kolom Usage `AK-03` |
| **Rab 30 Des 2026** | Skrip uji objek Z (`AK-05`) tertulis + evaluasi scope ABAP | **USULAN** *(tunggu Sponsor)* | Panduan Activate+ v1.1 tindakan 5 | Skrip `AK-05` bernomor versi ([draf checklist ZPP003P](2026-12-16_CHECKLIST_SAKSI_UJI_ULANG_ZPP003P.md)) |
| **Rab 6 Jan 2027** | `ZPP003P` v7 uji ulang bersaksi, pindah paket `ZADB`, ATC, transport (**3 hari kerja sesudah freeze dicabut, paling lambat 6 Jan**) | **DITETAPKAN** | `DEC-S159`, `DEC-S161` butir 4, `DEC-S133`, `DEC-S134` | DoD `ZPP003P` + transport `ZADB` |

> **Aturan Independensi (`DEC-S171`, `DEC-S127`):** Test Lead ABAP tetap dipegang Budi Purwanto. Bila berhalangan, saksi pengganti diambil dari **luar tim ABAP**. Pembuat program (Lead ABAP) **tidak** menguji dan **tidak** mendampingi penguji objeknya sendiri.

---

## 2. Hasil Skrip Bagian Test Lead ABAP (Objek Z & Form Faktur)

Status per objek berdasarkan bukti live read-only `ADB client 130` (`21 Des 2026 09:00 WIB`, tgl server `20210111`) dan arsip uji `15–17 Des`:

| Objek Z / Form | Entry Point / Paket | Status | Bukti & Catatan Ringkas |
|---|---|---|---|
| `ZSDF_INV_LOCAL` / SmartForm `ZSDF_INV_LOCL` (`ZD00`) | `VF03` / `$ZSDF_INV` | **Lulus dengan catatan** | Dry-run Print Preview `0090000002` PASS (`15 Des`, DPP `21.000.000` / PPN `2.310.000` / Total `23.310.000`, `NAST VSTAT=0`). ATC lokal `15 Des`: `3 P1 / 3 P2 / 28 P3 (34)`, syntax `0 error / 18 warning`. Catatan: `DEF-17D-01` (workaround `DCPFM='X'`), `DEF-17D-02` (nama barang `SRAANI` terpotong `"18"`), cetak aktual ditahan selama freeze. |
| `ZUNS` (`OI-17D-38` config vs `OI-17D-18` program `_UNS` CoCode `9800`) | `V3/ZDIN` / belum di ADB | **Tertahan (Pasca-17 Des)** | Config `T683S`, `T685`, `B008`, `NACH` di `ADB` terbukti **`SAMA DENGAN ECC`** (`OI-17D-38`). Program `ZSDF_INV_LOCAL_UNS` & SmartForm `ZSDF_INV_LOCL_UNS` belum diport sesuai kesepakatan (`OI-17D-18`). |
| `ZPP003P` (`ZPPC_UPLOAD_SLITROLL_BAPI` v7) | `ZPP003P` / `$TMP` | **Tertahan (Baseline beku)** | Baseline v7 (`06.01.2021 14:48:36`, `STATE A`) beku per `DEC-S149`/`DEC-S150`. Tidak ada rollback dan tidak ada run selama freeze. Uji ulang bersaksi + pindah `ZADB` + ATC dilakukan pasca-freeze (DoD paling lambat `6 Jan 2027`). |
| `ZPP001` (`ZPPI_SR_PROCESS` + `FUGR ZSPO1`) | `ZPP001` / `$ZPP001` | **Tertahan (Siap uji `F8` pasca-freeze)** | Remediasi ATC lokal `16 Des` selesai: **`0 P1 / 170 P2 / 111 P3 (281)`**, syntax `0 error / 17 warning`, `FUGR ZSPO1` PASS, `ZTMAP_MATRECYCLE` (`40`) & `ZTMAP_SLOCRR` (`1.273`) terisi, layar `1000` OK. Uji posting `F8` tunggu freeze dicabut + data `AFPO-LGORT` + keputusan `ZMMR_LABELROL` + `TADIR` `ZTMAP_*` (`OI-17D-37`). |
| `ZPPI_JR_EXEC` | Belum terverifikasi paket / `$TMP` | **Tertahan** | Objek Must (`DEC-S133`), belum ada skrip `AK-05` dan paket transportable `ZADB`. |
| `ZW4_BATCH_LUW_TEST` v3 | `$TMP` | **N/A** | Program uji sementara rollback batch `0000000013` (`06.01.2021 14:51:21`, `STATE A`, `OI-17D-60`); kandidat hapus pasca-triage. |

*Catatan tambahan audit `17 Des` (`UT-PP-01`):* Tidak ada exit/enhancement/BAdI/BTE/substitusi Z yang berjalan pada `MIGO` `261`/`101` maupun `COR6N` di `ADB 130` (`MODATTR`/`MODACT` hanya `ZPPE0001`/`PPCO0020` tab header `COR1`/`2`/`3`; `SXC_ATTR`/`SXCI`/`ENHO`/`ENHOBJ` = `0`).

---

## 3. Verifikasi Independen `TRDIR`, Status Saksi, & Akses Drive Baseline Beku

### 3.1 Hasil Verifikasi Independen `TRDIR` / `PROGDIR` (`ADB client 130`, `21 Des 2026 09:00 WIB`, tgl server `20210111`)
- **`ZPPC_UPLOAD_SLITROLL_BAPI`**: `VERN = 000007`, `SDATE/IDATE = 06.01.2021`, `STIME/ITIME = 14:48:36`, `STATE = A` — **COCOK** baseline `DEC-S149` dan pemeriksaan Lead ABAP `18 Des`.
- **`ZW4_BATCH_LUW_TEST`**: `VERN = 000003`, `SDATE/IDATE = 06.01.2021`, `STIME/ITIME = 14:51:21`, `STATE = A` — **COCOK** baseline dan pemeriksaan Lead ABAP `18 Des`.
- **Integritas freeze `17–21 Des` (`20210107`–`20210111`):** `0` perubahan program `Z*` (`6` baris `UDAT >= 20210107` semuanya report latihan lama `2022–2023`), `0` order `AUFK` baru, `0` batch `MCH1` baru, `DWINACTIV` tetap `13` entri lama (`12` Z + `1` `YDEMO1`), **`SNAP 20210111 = 0` dump**. (`20210108` / `18 Des` terdapat `2` dump bukan dari objek uji ABAP).
- **Verifikasi akhir `UT-PP-01` (`E20000900013`):** status `DLV` (`JEST I0012`, `AFPO WEMNG = 1.000 ROL`), `GR 101` `5000000014/2023` (`BUDAT 20.11.2023`, `17 Des 15:25:29`, `SRAANI` `2000`/`2304`/`POCD4S0001`, stok `E`, `152,010 KG`, **`3.913.649 IDR`** cocok `DEC-S145`).

> **Permintaan bukti visual PMO (`12:00 WIB`):** Baginda tetap perlu melampirkan **2 screenshot `SE16N` tampil (Detailed Display)** untuk `TRDIR` (`ZPPC_UPLOAD_SLITROLL_BAPI` dan `ZW4_BATCH_LUW_TEST`), menampilkan `VERN`, `SDATE`, `STIME`, `RMAND`, **tanpa** user/host dan **pastikan kotak *"Maintain entries"* TIDAK dicentang**. *(Atau instruksikan eksplisit jika ingin dijalankan via remote `pc.abap` VNC — PCR tidak disentuh.)*

### 3.2 Status Keterlibatan Saksi `ST-PP-07` / `UT-FND-01`
- Test Lead ABAP **tidak** menyaksikan secara langsung eksekusi `ST-PP-07` dan `UT-FND-01` pada `17 Des` (tindak lanjut tinjauan/paraf susulan bersama paket bukti paling lambat `Rab 23 Des 2026` sesuai `DEC-S159`).

### 3.3 Konfirmasi Akses Folder Drive Baseline Beku
- Link folder `00 Project Management` dan seluruh 8 berkas rekap `19 Des 2026` dapat diakses dan sudah diarsipkan ke `docs/attachments/`.
- Tautan langsung folder **`PAKET_BASELINE_BEKU_ZPP003P_V7_DRIVE_16Des2026`** (disebut di `OI-17D-62` pada `DEFECT_OPENITEM_LOG`) **tidak** disertakan di pesan rekap Sabtu; Baginda cek di browser (`Shared with me > SAP S4 HANA > MIGRATION ECC6 to S4HANA`) lalu isi **`[Ya / Tidak]`** pada Pesan 2 WA sebelum kirim.

---

## 4. Ringkasan Review `DEC-S169` (`LINGKUP_UJI_WAJIB_PoC_v1.xlsx`)

- **Komposisi 123 skrip standar** (`Skrip_Regresi` kolom `Y`): **`45 WAJIB PoC`**, **`74 REALIZE`**, **`1 N/A`** (`UT-ES-01`), **`3 DIKELUARKAN`** (`UT-CO-04`, `ST-SD-08`, `UT-SD-06`).
- **Alokasi jam saksi Test Lead ABAP (`col AL`):** `13` skrip `WAJIB PoC` (`ST-MM-07`, `ST-QM-03`, `UT-PM-02`, `ST-PP-07`, `ST-SD-06`, `STR-C-05`, `STR-C-06`, `STR-C-10`, `STR-C-13`, `STR-C-16`, `STR-18-B`, `WM-01`, `WM-02`) = total **`8,5` jam**.
- **Temuan utama:** **Belum ada satu pun skrip khusus objek Z Must (`ZPP003P`, `ZPP001`, `ZPPI_JR_EXEC`, `ZSDF_INV_LOCAL`/`ZD00`, `ZQM004P`) di buku 123 skrip.** Sesuai Panduan Activate+ ABAP v1.1, skrip uji objek Z dipisahkan ke berkas **`AK-05` khusus objek Z** (usulan tertulis `30 Des 2026`, DoD `ZPP003P <= 6 Jan 2027`).
- **10 baris yang diberi masukan pada [output xlsx](../outputs/LINGKUP_UJI_WAJIB_PoC_v1_REVIEW_TEST_LEAD_ABAP_20261221.xlsx) (`1047` rumus utuh):**
  - `REALIZE` terkait Z/output (`4` skrip): `UT-MM-04` (`ZBMBC`), `ST-SD-04` (routine `VOFM Z`), `ST-SD-07` (`NAST`), `UT-SD-05` (cetak output billing/delivery) — seluruhnya **Setuju `REALIZE`** dengan catatan diarahkan ke `AK-03`/`AK-05` khusus Z.
  - `WAJIB PoC` terkait batch/output/eksekusi `17 Des` (`6` skrip): `ST-MM-07`, `DU-13`, `STR-C-15`, `UT-PP-01`, `ST-PP-02`, `UT-PP-02` — seluruhnya **Setuju `WAJIB`**, dengan pengingat workaround `DCPFM='X'` bila menyentuh Print Preview `ZD00` dan konfirmasi `0` exit Z di `MIGO`/`COR6N`.

---

## 5. Draf Awal Rencana Custom Code Per Objek — SteerCo 1 (`13:30 WIB`)

Tracker kerja: [TRACKER_WORKSTREAM_ABAP_AK03_v1_DRAF_AWAL_STEERCO1_20261221.xlsx](../outputs/TRACKER_WORKSTREAM_ABAP_AK03_v1_DRAF_AWAL_STEERCO1_20261221.xlsx) (`617` rumus utuh).

> **Koreksi Fakta Penting untuk SteerCo 1:** Di tracker `AK-03` v1 PMO, kolom `Hasil ATC` untuk seluruh 9 baris tertulis *"Belum dijalankan"*. Faktanya, **ATC lokal `S4HANA_READINESS` di `ADB 130` sudah dijalankan** untuk **`ZA-002` (`ZPP001`: `0 P1 / 170 P2 / 111 P3`)** dan **`ZA-004` (`ZSDF_INV_LOCAL`: `3 P1 / 3 P2 / 28 P3`)**. Status tersebut sudah diperbarui di salinan draf awal SteerCo 1.

| ID | Objek | Prioritas | Paket Saat Ini | Hasil ATC Lokal ADB 130 | Status & Langkah Pasca-Freeze |
|---|---|---|---|---|---|
| `ZA-001` | `ZPPC_UPLOAD_SLITROLL_BAPI` (`ZPP003P`) | Must | `$TMP` (v7 beku) | Belum dijalankan | Baseline v7 cocok `DEC-S149`. Pasca-freeze: uji ulang bersaksi `AK-05`, pindah `ZADB`, ATC, transport (**DoD `<= 6 Jan 2027`**). |
| `ZA-002` | `ZPPI_SR_PROCESS` (`ZPP001`, `FUGR ZSPO1`) | Must | `$ZPP001` | **Sudah (`16 Des`): `0 P1 / 170 P2 / 111 P3` (281)**; syntax `0 error` | `ZSPO1` PASS, `ZTMAP_MATRECYCLE` (`40`) & `ZTMAP_SLOCRR` (`1.273`) terisi. Pasca-freeze: tunggu `AFPO-LGORT` + keputusan `ZMMR_LABELROL` + `TADIR` `ZTMAP_*` + pindah `ZADB` + `AK-05`. |
| `ZA-003` | `ZPPI_JR_EXEC` | Must | `$TMP` / lokal | Belum dijalankan | Pasca-freeze: cek `TADIR`, pindah `ZADB`, ATC, `AK-05`. |
| `ZA-004` | `ZSDF_INV_LOCAL` (`ZD00`) | Must | `$ZSDF_INV` | **Sudah (`15 Des`): `3 P1 / 3 P2 / 28 P3` (34)**; syntax `0 error` | Print Preview `0090000002` PASS (`DCPFM='X'`). `DEF-17D-01`/`DEF-17D-02` Sev3 terbuka. Pasca-freeze: remediate `3 P1`, pindah `ZADB`, `AK-05`. |
| `ZA-005` | `ZSDF_INV_LOCAL_UNS` (`ZUNS`, `9800`) | Belum ditetapkan | Belum ada di ADB | Belum dijalankan | Backlog pasca-17 Des (`OI-17D-18`); config `V3/ZDIN` sudah **`SAMA DENGAN ECC`** (`OI-17D-38`). |
| `ZA-006` | `ZTMAP_SLOCRR`, `ZTMAP_MATRECYCLE`, `ZTMAP_SLOC_JR_GR` | Must | Tanpa `TADIR` | N/A (tabel) | Perbaiki `TADIR` (`OI-17D-37`), masukkan `ZADB` bersama `ZPP001` (target `24 Des` di log). |
| `ZA-007` | `ZW4_BATCH_LUW_TEST` | Belum ditetapkan | `$TMP` (v3) | Belum dijalankan | Program uji sementara (`OI-17D-60`); kandidat hapus pasca-triage. |
| `ZA-008` | `ZSDF_SURAT_JALAN` | Later (Fase 2) | Belum ada | Belum dijalankan | Masuk Fase 2 (`DEC-S106`/`DEC-S118`); tidak menghambat PoC. |
| `ZA-009` | `ZQM004P` | Belum ditetapkan | Belum ada | Belum dijalankan | 1 gap di tabel padanan 9 T-code Z (`OI-17D-10`); verifikasi Lead ABAP + Test Lead Functional tenggat **`23 Des 2026`** (`DEC-S126`). |
| — | `12` salinan `*_ECC6` | Kandidat buang | `$TMP` | — | Putuskan hapus/kecualikan pasca-freeze bersama Lead ABAP. |

**Urutan perubahan pasca-freeze (`DEC-S159`):** `(0)` Backup `POST-01` & snapshot `B0` → `(1)` `T459K 047` → `(2)` `T006` `ROL`/`KG` → `(3)` `ZPP003P` v7 uji ulang bersaksi + pindah `ZADB` + ATC → `(4)` perapian order/batch pilot → `(5)` kembalikan `RZ11` ke `3.600`.

---

## 6. Aturan Baca RFC Aman (`DEC-S161` TL-30, Tenggat `22 Des 2026`)

Dipasang permanen di konteks kerja AI tim ABAP untuk mencegah terulangnya dump `SAPLSDTX` (`OI-17D-61`, Risk 48):
1. **Wajib cek struktur tabel (`read_table_structure`) sebelum menulis klausa `WHERE`** agar nama dan tipe field terverifikasi.
2. **`WHERE` sederhana dan pendek** (hindari kondisi kompleks/panjang; pecah batch bila perlu).
3. **Dilarang membaca `REPOSRC`, `T459A`, maupun tabel berisi field `RAWSTRING`/`STRING` (seperti `ENHHEADER`) lewat `RFC_READ_TABLE`.** Jika perlu `T459A`, gunakan `SE16N` tampil.
4. **Wajib memakai field kunci (key fields)** pada tabel besar (`MSEG`, `MKPF`, `BKPF`, `AUFK`, `CDHDR`, `SNAP`).
5. **Simpan log panggilan RFC berstempel waktu** di runtime AI masing-masing (di proyek ini tercatat di `CHECKPOINT.md` dan dokumen analisa).
6. **Dilarang melakukan pembacaan eksploratif saat jam uji berlangsung.**

---

## 7. Draft Pesan WA Siap Kirim (Formal, Tanpa `@`)

### 7.1 Pesan 1 — Kirim SEBELUM `10:00 WIB` *(Konfirmasi Ketersediaan & Review `DEC-S169`)*

```text
Selamat pagi Bapak Ibu,

Menindaklanjuti keputusan delegasi 19 Des 2026 (DEC-S159, DEC-S169, dan DEC-S171), berikut konfirmasi dari Test Lead ABAP:

1. Ketersediaan: Saya tersedia hari ini Senin 21 Des 2026 untuk menjalankan peran Test Lead ABAP (verifikasi independen TRDIR sebelum 12:00 WIB, hadir SteerCo 1 pukul 13:30 WIB, dan paraf susulan paket bukti paling lambat Rabu 23 Des 2026).

2. Review lingkup uji wajib PoC (DEC-S169, LINGKUP_UJI_WAJIB_PoC_v1.xlsx, sheet Skrip_Regresi):
   - Total 123 skrip standar (45 WAJIB PoC, 74 REALIZE, 1 N/A, 3 DIKELUARKAN) dengan alokasi saksi Test Lead ABAP 8,5 jam pada 13 skrip WAJIB PoC.
   - Empat skrip REALIZE terkait Z atau output (UT-MM-04, ST-SD-04, ST-SD-07, UT-SD-05): Setuju REALIZE, dengan catatan seluruh objek Z diarahkan ke jalur AK-03 dan skrip AK-05 khusus objek Z.
   - Skrip WAJIB terkait batch, output, dan uji 17 Des (ST-MM-07, DU-13, STR-C-15, UT-PP-01, ST-PP-02, UT-PP-02): Setuju WAJIB. Pengingat: bila menyentuh Print Preview ZD00, pastikan user sudah DCPFM='X' dan relogon (DEF-17D-01).
   - Catatan penting: dalam buku 123 skrip standar belum terdapat skrip khusus untuk objek Z Must (ZPP003P, ZPP001, ZPPI_JR_EXEC, ZSDF_INV_LOCAL, ZQM004P); pengujiannya masuk dokumen AK-05 khusus objek Z (usulan tertulis 30 Des 2026, DoD ZPP003P paling lambat 6 Jan 2027).

File hasil review kolom masukan dan catatan sudah saya siapkan dan akan saya sampaikan sebelum SteerCo 1. Laporan TRDIR dan status skrip bagian ABAP menyusul sebelum pukul 12:00 WIB.

Terima kasih.
```

### 7.2 Pesan 2 — Kirim SEBELUM `12:00 WIB` *(4 Tagihan Test Lead ABAP + Catatan `MIGO`/`COR6N`)*

*(Ganti tanda `[Ya / Tidak]` setelah cek akses folder Drive baseline beku, dan lampirkan 2 screenshot `SE16N` tampil `TRDIR` tanpa centang *"Maintain entries"*.)*

```text
Selamat siang Bapak Ibu,

Berikut laporan Test Lead ABAP sebelum pukul 12:00 WIB (seluruh pengecekan di ADB client 130 dilakukan baca-saja, tanpa perubahan data atau aktivasi; freeze DEC-S150 tetap dipatuhi):

1. Hasil skrip bagian Test Lead ABAP (objek Z dan form faktur):
   - ZSDF_INV_LOCAL / ZD00 (Print Preview VF03 0090000002): Lulus dengan catatan (workaround DCPFM='X'; DEF-17D-01 dan DEF-17D-02 Sev3 terbuka; paket lokal $ZSDF_INV; cetak aktual ditahan selama freeze).
   - ZUNS (OI-17D-38 dan OI-17D-18): Tertahan pasca-17 Des (config V3/ZDIN di ADB sama dengan ECC; program _UNS CoCode 9800 belum diport).
   - ZPP003P (ZPPC_UPLOAD_SLITROLL_BAPI v7): Tertahan, baseline beku sesuai DEC-S149 dan DEC-S150 (uji ulang bersaksi, pindah ZADB, dan ATC pasca-freeze, DoD paling lambat 6 Jan 2027).
   - ZPP001 (ZPPI_SR_PROCESS, $ZPP001): Tertahan, siap uji F8 pasca-freeze (ATC lokal 16 Des: 0 P1 / 170 P2 / 111 P3, FUGR ZSPO1 lulus, tabel mapping terisi 40 dan 1.273 baris; menunggu freeze dicabut, data AFPO-LGORT, keputusan ZMMR_LABELROL, dan TADIR ZTMAP_*).
   - ZPPI_JR_EXEC: Tertahan (menunggu paket ZADB dan skrip AK-05).
   - ZW4_BATCH_LUW_TEST v3: N/A (program uji sementara OI-17D-60, kandidat hapus pasca-triage).
   - Konfirmasi UT-PP-01: tidak ada exit, BAdI, atau enhancement Z pada MIGO 261/101 maupun COR6N; GR 5000000014/2023 tercatat 152,010 KG dan 3.913.649 IDR (sesuai DEC-S145).

2. Verifikasi independen TRDIR (ADB client 130, 21 Des 2026):
   - ZPPC_UPLOAD_SLITROLL_BAPI: VERN 000007, SDATE 06.01.2021, STIME 14:48:36, STATE A (sesuai baseline DEC-S149 dan cek Lead ABAP 18 Des).
   - ZW4_BATCH_LUW_TEST: VERN 000003, SDATE 06.01.2021, STIME 14:51:21, STATE A (sesuai baseline dan cek Lead ABAP 18 Des).
   - Tidak ada perubahan program Z, order AUFK, maupun batch MCH1 baru sejak 17 Des; DWINACTIV tetap 13 entri lama; ST22 hari ini (21 Des) 0 dump. Screenshot SE16N tampil (tanpa Maintain entries) terlampir.

3. Akses folder Drive baseline beku (PAKET_BASELINE_BEKU_ZPP003P_V7_DRIVE_16Des2026): [Ya / Tidak — mohon sesuaikan setelah cek di Drive]. Seluruh berkas rekap di folder 00 Project Management dapat saya akses.

4. Keterlibatan saksi ST-PP-07 dan UT-FND-01: saya tidak menyaksikan langsung eksekusi pada 17 Des; tinjauan dan paraf susulan paket bukti (termasuk severity OI-17D-57 dan OI-17D-60) saya selesaikan paling lambat Rabu 23 Des 2026 sesuai DEC-S159.

Terima kasih.
```

### 7.3 Tiga Poin Bicara SteerCo 1 (`13:30–14:30 WIB`)

1. **Koreksi status ATC:** Tracker AK-03 v1 mencatat *"Belum dijalankan"* pada seluruh 9 baris, padahal ATC lokal `ADB 130` sudah dijalankan untuk `ZPP001` (`0 P1 / 170 P2 / 111 P3`, syntax `0 error`) dan `ZSDF_INV_LOCAL` (`3 P1 / 3 P2 / 28 P3`, syntax `0 error`). Draf awal AK-03 sudah diperbarui.
2. **Draf awal rencana custom code (`DEC-S168` syarat 3):** 9 objek inti (`ZA-001`–`ZA-009`) + `12` salinan `*_ECC6` dipetakan. Seluruh perubahan, pemindahan ke `ZADB`, perbaikan `TADIR` `ZTMAP_*`, dan remediasi `3 P1` `ZSDF_INV_LOCAL` menunggu pencabutan freeze `DEC-S150` dan urutan `0`–`5` `DEC-S159`.
3. **Komitmen jadwal & tata kelola:** Paraf susulan + verifikasi tabel 9 T-code Z (`ZQM004P`) selesai **`Rab 23 Des 2026`**; aturan baca RFC aman (`DEC-S161` TL-30) aktif mulai **`Sel 22 Des 2026`**; DoD `ZPP003P` v7 paling lambat **`Rab 6 Jan 2027`** dengan saksi independen `DEC-S171`.

## Koreksi analisa ulang (21 Des 2026 09:25 WIB)
1. Independensi DEC-S127/S171: port ADB ZPP001 ($ZPP001, 14 Des) dan ZSDF_INV_LOCAL ($ZSDF_INV, 15 Des) dikerjakan dari sisi Test Lead ABAP (sesi AI Baginda). Test Lead ABAP = pembuat port, jadi tidak boleh menjadi penguji/saksi tunggal kedua objek ini. Status di Pesan 2 diganti "hasil uji pembuat (bukan uji independen)"; minta PM menunjuk saksi dari luar tim ABAP. ZPP003P (pembuat Lead ABAP) tetap diuji Test Lead ABAP.
2. Verifikasi TRDIR 09:02 lewat RFC baca saja; permintaan resmi = SE16N tampil. Bukti SE16N tetap wajib (belum ada sesi GUI ADB di :120, MCP SAP 502).
3. Test Lead ABAP tidak menyaksikan uji 17 Des: jangan menulis Lulus untuk skrip yang tidak disaksikan.
4. Pesan 1 dipangkas jadi konfirmasi ketersediaan saja (tenggat 10:00); review DEC-S169 dikirim terpisah/ke xlsx Drive.

## Bukti SE16N TRDIR (21 Des 2026 09:27 WIB, PCR :121, ADB 130, user TRSTABAP, Maintain entries OFF, baca saja)
| Program | VERN | UDAT | SDATE | STIME | Bukti |
|---|---|---|---|---|---|
| ZPPC_UPLOAD_SLITROLL_BAPI | 000007 | 06.01.2021 | 06.01.2021 | 144836 | outputs/se16n_trdir_20261221/01_TRDIR_ZPPC_UPLOAD_SLITROLL_BAPI.png |
| ZW4_BATCH_LUW_TEST | 000003 | 06.01.2021 | 06.01.2021 | 145121 | outputs/se16n_trdir_20261221/02_TRDIR_ZW4_BATCH_LUW_TEST.png |
Sesuai baseline DEC-S149. Logout /nex sesudahnya. Isi xlsx Drive belum (browser T3 terblokir AppArmor, konektor Drive perlu login ulang).


## Alternatif penyerahan review Drive

Koreksi AF81 pada salinan review memperjelas bahwa preview 15 Des adalah uji pembuat sesuai DEC-S171. Verifikasi mendapati 1047 formula utuh. Jika file PMO tetap dalam format Excel, salinan review dapat diserahkan terpisah untuk penggabungan berdasarkan ID skrip. Google Drive di sesi Codex menyediakan pembaruan per sel untuk Google Sheets jika tersambung dan akun memiliki akses edit.


## Review gabungan dari lampiran Alfa

Masukan ABAP untuk 10 ID skrip ditambahkan pada 20 sel AC dan AF yang sebelumnya kosong. Semua nilai lain dan 1047 formula terverifikasi utuh. [File gabungan](../outputs/DAFTAR_SKRIP_123_19Des2026_MasukanTLF_TLABAP_20261221.xlsx)
