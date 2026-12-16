# Rekap Dry Run 15 Des 2026 — Bagian Objek Z / Test Lead ABAP (`OI-17D-02`)

**Proyek:** PoC S/4HANA 1909 Trias, metode New Implementation Pola B (`ADB` client `130`, company code `9999`, plant `1000` dan `2000`; `ECC TRP` hanya baca).
**Disusun:** 16 Des 2026 (berdasarkan uji `15 Des` dan verifikasi live read-only `ADB 130` `16 Des 11:30 WIB`).
**Tujuan:** Menutup tagihan `OI-17D-02` (bagian Test Lead ABAP / objek Z) dan merangkum kesiapan custom code menjelang uji resmi `17 Des 2026` (`DEC-S125`).
**Rujukan:** `KEPUTUSAN_GO_UJI_17DES` (`DEC-S125` s.d. `DEC-S131`), `GO_NOGO_UJI_17Des2026_v1.1.md`, `DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.md`, dan `KESIAPAN_DRY_RUN_15Des2026.md` (14 Des, Item #13). *(Dokumen ini memakai role, tanpa menyebut user ID pribadi SAP.)*

---

## 1. Ringkasan Eksekusi Dry Run 15 Des (Bagian Objek Z)

| Objek Z / T-Code | Modul / Paket (`ADB 130`) | Status Dry Run 15 Des & Cek Live 16 Des | Bukti & Rincian Teknis | Tag Bukti |
|---|---|---|---|---|
| **`ZSDF_INV_LOCAL`** + **`ZSDF_INV_LOCL`** (`ZD00`, billing `0090000002`) | SD Billing / `$ZSDF_INV` | **PASS — Item #13 naik KUNING → HIJAU untuk `ZD00` (tertutup untuk uji `17 Des` via workaround `DCPFM = 'X'`)** | `ZZKMK` aktif, FM `/1BCDWB/SF00000002` ter-generate, syntax `0 error / 18 warning`, ATC `1909` = `34` (`3 P1 / 3 P2 / 28 P3`). `TNAPR V3/1 ZD00` live menunjuk `ZSDF_INV_LOCAL / ENTRY / ZSDF_INV_LOCL` (`ZE00` dan `ZUNS` masih standar `RLB_INVOICE / LB_BIL_INVOICE`). `VF02` output `ZD00` & `VF03` preview `smart.pdf 1/1` cocok (`DPP 21,000,000`, `PPN 2,310,000`, `Total 23,310,000`), `NAST V3 VSTAT = '0'`, `ZCONV_FLW` = `0`, `ZNAST` = `0`. | `[Fakta, Tinggi]` |
| **`ZSDF_INV_LOCAL_UNS`** / **`ZSDF_INV_LOCL_UNS`** (`ZUNS`, CoCode `9800`) | SD Billing / Belum ada di ADB | **Deferred pasca-17 Des** (`OI-17D-18`) | Disepakati tidak wajib untuk uji `17 Des` dan dikerjakan setelahnya mengikuti pola ECC (`DEC` backlog ABAP `18 Des`). | `[Fakta, Tinggi]` |
| **`ZPP001`** / **`ZPP001_WO_VAL`** (`ZPPI_SR_PROCESS`) | PP Slitting / `$ZPP001` | **Siap uji teknis (uji transaksi end-to-end belum dijalankan)** | Layar `1000` OK `0` dump; remediasi P1 `16 Des`: syntax `0 error / 17 warning`, ATC `1909` turun dari `28 P1` menjadi **`0 P1 / 170 P2 / 111 P3`** (`281` temuan). Mapping live: `ZTMAP_SLOCRR` = **`1.273` baris** (`1000`: `269`, `2000`: `1.004`), `ZTMAP_MATRECYCLE` = **`40` baris** (termasuk `SRAANI`, `SRP-I`). | `[Fakta, Tinggi]` |
| **`ZPP003P`** (`ZPPC_UPLOAD_SLITROLL_BAPI`) | PP Upload Slitting / `$TMP` | **Versi pilot tersedia 16 Des** (`OI-17D-17`, `OI-17D-35`) | Terdaftar di `TSTC` & `TADIR` (`CREATED_ON = 20210106` jam server); *internal batch number assignment* (`TCUBN-AUTBN = 1`) diaktifkan `16 Des 11:05` (`DEC-S132`, di luar `G1`/`G4`). Target *Definition of Done*: `24 Des 2026`. | `[Fakta, Tinggi]` |
| **`ZQM015`**, **`ZJR_EXEC`**, **`ZSMS`** | QM / PP-JR / `$ZQM015_PILOT`, `$TMP` | **Terdaftar di `ADB 130` (belum ada log uji G1–G4 di sisi ABAP)** | Ditemukan di `TSTC Z*` (`ADB 130`); belum ada bukti eksekusi fungsional `G1`/`G4` yang diterima di sisi ABAP maupun email proyek sampai `16 Des 11:30 WIB`. | `[Fakta, Tinggi]` |
| Sisa 7 T-code daftar padanan (`ZST001`, `ZPP002`, `ZPP041C`, `ZPP060C`, `ZQA32A`, `ZVLMOVE1`, `ZQM004P`) | Kriteria 10 (`OI-17D-10`) | **Belum terdaftar di `TSTC` `ADB 130`** | Kriteria 10 mengukur tabel padanan 9 T-code Z dan gap tertulis (`8` berpadanan standar, `1` gap `ZQM004P`), diverifikasi paling lambat `23 Des 2026` (`DEC-S126`). | `[Fakta, Tinggi]` |

---

## 1A. Rekonsiliasi Butir Non-Hijau `KESIAPAN_DRY_RUN_15Des2026.md` (14 Des) vs Status Live 16 Des

Dari 15 butir pada checklist kesiapan dry run `14 Des` (`10 HIJAU`, `4 KUNING`, `1 MERAH`), hanya **Item #13** yang berada di wilayah ABAP; empat butir lain adalah milik Functional / Basis / FICO:

| No Checklist (14 Des) | Butir | Pemilik Role | Status 14 Des | Status Terkini 16 Des & ID Log |
|---|---|---|---|---|
| **#11** | Data uji batch `UT-PP-01` (`SRAANI` vs `POCD4J0001`) | Test Lead Functional | KUNING | Terbuka di `OI-17D-20` (koreksi dokumen skrip ke `POCD4S0001` ditagih `16 Des`). |
| **#12** | Stok awal `JRAANI` `561` | Lead MM / Key User Gudang | KUNING | Terbuka di `OI-17D-21` (posting `561` bertanggal `15.11.2023` ditagih `16 Des`). |
| **#13** | **Form faktur Z (`ZSDF_INV_LOCAL` / `ZSDF_INV_LOCL`)** | **Lead ABAP** | **KUNING** | **HIJAU / TERTUTUP untuk uji `17 Des` (`ZD00`)**: `TNAPR V3/1 ZD00` live = `ZSDF_INV_LOCAL`/`ZSDF_INV_LOCL`, `VF03` preview `0090000002` **PASS** pasca-`DCPFM = 'X'` pada `30` user dialog (`DEF-17D-01` workaround aktif; `ZE00`/`ZUNS` masih standar, `_UNS` `9800` deferred di `OI-17D-18`). |
| **#14** | `PRE-01` backup dan snapshot | Lead Basis | KUNING | Terbuka di `OI-17D-01` & `OI-17D-23` (**Sev1**, backup error `[447]`, rerun ditagih `16 Des`). |
| **#15** | `ST-PP-07` `CK11N` `SRAANI` dan `KEKO` | Lead FICO | MERAH | **SIAP UJI (`DEC-S131`)**: `KEKO` `2000 PPC1 01.11.2023` status `FR`, `MBEW 30.585/KG`; skrip tinggal disesuaikan (`OI-17D-15`, `OI-17D-19`). |

---

## 2. Daftar Defect & Open Item Bagian Objek Z / ABAP

| ID Log | Klasifikasi & Uraian | Usulan Severity | Status Saat Ini | Tindak Lanjut & Tenggat |
|---|---|---|---|---|
| **`DEF-17D-01`** | **[Defect Z]** Short dump `CONVT_NO_NUMBER` di `ZSDF_INV_LOCAL_F01` baris `1722` (`FORM F_COLLECT_DATA`) saat print preview faktur `ZD00` bila `USR01-DCPFM` kosong (`1.234.567,89`), karena program menjumlah dari teks hasil `WRITE`. | `Sev3` | **Open (workaround aktif)** | Workaround `DCPFM = 'X'` pada `30` user dialog ADB aktif (`DEC-S123`); uji ulang `VF03` **PASS**. Fix kode permanen (Opsi A numerik / Opsi B normalisasi) masuk rencana custom code **`18 Des 2026`**. `[Fakta, Tinggi]` |
| **`DEF-17D-02`** | **[Defect Z]** Kolom `Nama Barang` untuk `SRAANI` (`SLITT ROLL PLE6-18`) pada form faktur terpotong menjadi `"18"` karena logika `SPLIT` teks karakteristik batch di `ADD_NAMA_BARANG`. | `Sev3` | **Open** | Perbaikan kode masuk rencana custom code **`18 Des 2026`**. `[Fakta, Tinggi]` |
| **`OI-17D-34`** | **[Data, kosmetik]** Rekening bank `T012K` CoCode `9999` kosong dan bitmap TTD `SE78` belum ada di ADB (bagian bank & TTD kosong wajar saat preview PoC). | `Sev4` | **Open** | Backlog pasca-`17 Des` (house bank oleh Lead FICO; bitmap TTD oleh Lead ABAP). `[Fakta, Sedang]` |
| **`OI-17D-18`** | **[Gap Z]** Varian `ZSDF_INV_LOCAL_UNS` / `ZSDF_INV_LOCL_UNS` (output `ZUNS`, CoCode `9800`) belum ada di ADB. | `Sev3` | **Open** | Jadwal dan PIC ditetapkan di rencana custom code **`18 Des 2026`**. `[Fakta, Tinggi]` |
| **`OI-17D-17`** | **[Gap Z]** Custom code di `ADB 130` masih di paket lokal (`$TMP`, `$ZPP001`, `$ZSDF_INV`, `$ZQM015_PILOT`), belum ber-transport, dan paket bukti (*ATC*, unit test, DoD) belum lengkap. | `Sev2` | **Open** | Rencana per objek (PIC, tanggal, DoD) **`18 Des 2026`**; DoD `ZPP003P` **`24 Des`**; evaluasi scope **`30 Des`**; SteerCo 2 **`8 Jan 2027`**. `[Fakta, Tinggi]` |
| **`OI-17D-35`** | **[Config, sudah dieksekusi]** *Internal batch number assignment* (`TCUBN-AUTBN = 1`) diaktifkan `16 Des 11:05` untuk pilot `ZPP003P` (di luar `G1`/`G4`). Dampak uji: batch kosong akan diberi nomor otomatis (`Risk 38`). | `Sev3` | **Open** | Ratifikasi Sponsor, uji ulang pilot batch Lead ABAP, dan briefing penguji **`17 Des 2026`** untuk tetap mengisi batch manual sesuai skrip. `[Fakta, Tinggi]` |

---

## 3. Pantauan `ST22` (`SNAP`) `15–16 Des` (Jam Server `05–06.01.2021`)

- Hasil query read-only `SNAP` (`SEQNO = '000'`, `DATUM >= '20210105'`):
  - **4 kejadian `CONVT_NO_NUMBER`** di `ZSDF_INV_LOCAL` / `ZSDF_INV_LOCAL_F01` baris `1722` pada tanggal server `20210105` (`16:36:54`, `16:51:51`, `16:58:00`, `16:58:17`) — seluruhnya tercatat sebagai `DEF-17D-01` dan sudah tertutup workaround `DCPFM = 'X'` pada `30` user dialog. `[Fakta, Tinggi]`
  - **0 short dump objek Z lain** (`ZPP*`, `ZQM*`, `ZJR*`, `ZSMS`) pada periode dry run `15–16 Des` (`43` baris lain hanya dump tooling RFC internal `SAPLSDTX` / `SAPLSIFP`). `[Fakta, Tinggi]`

---

## 4. Batas Cakupan & Kesiapan Uji Resmi `17 Des 2026`

1. **Batas Cakupan Dry Run (`OI-17D-02`):** Rekap ini menutup **bagian objek Z / Test Lead ABAP**. Log hasil eksekusi 24 skrip fungsional `G1` dan `G4` per skrip belum diterima di sisi ABAP maupun email proyek sampai `16 Des 11:30 WIB` dan dilengkapi oleh Test Lead Functional. `[Fakta, Tinggi]`
2. **Peran Uji `17 Des` (`DEC-S127` / `OI-17D-13`, `OI-17D-07`):** Test Lead ABAP siap menjadi **saksi independen** dan memaraf lembar eksekusi skrip fungsional `G1`/`G4` serta mengonfirmasi severity akhir saat triage di hari yang sama. AI mendampingi, tidak menilai dan tidak menandatangani. `[Fakta, Tinggi]`
3. **Kesiapan Pasca-17 Des:** Rencana custom code (`18 Des`: `OI-17D-17`, `OI-17D-18`, `OI-17D-26`) dan verifikasi tabel padanan 9 T-code Z (`23 Des`: `OI-17D-10`, `DEC-S126`) siap dijalankan sesuai jadwal. `[Fakta, Tinggi]`

---

## 5. Peringatan Risiko Pelaksanaan Uji `17 Des`

- **Backup `PRE-01` (`OI-17D-01`, `Sev1`) belum sukses:** Selama Lead Basis belum menulis ID backup sukses sebelum uji dimulai, transaksi di `ADB 130` berjalan tanpa titik pemulihan; patuhi mode aman (skrip tampil dulu, skrip tulis terakhir, catat nomor dokumen + cara rollback, jangan reset `PRE-01`).
- **Logon Ulang & Format Tanggal (`DEC-S123`, `DEC-S128`):** Penguji wajib logon ulang agar sesi memakai `DCPFM = 'X'` sebelum cetak `ZD00`, dan wajib mengetik manual tanggal dokumen serta tanggal posting **`20.11.2023`** (`15.11.2023` untuk stok awal `561`).
- **Batch Manual (`OI-17D-35` / Risk 38):** Karena `TCUBN-AUTBN = 1` aktif, field batch yang dikosongkan akan terisi otomatis; penguji tetap mengisi batch manual sesuai skrip.
- **Mode Preview vs Cetak Aktual Faktur:** *Print Preview* aman (`ZCONV_FLW`/`ZNAST` tetap `0`), sedangkan cetak aktual (`OUTPUTDONE`) akan menulis `ZNAST`/`ZCONV_FLW` dan memanggil `ZLDR` bila `ZSIGN-SIGN` terisi.
