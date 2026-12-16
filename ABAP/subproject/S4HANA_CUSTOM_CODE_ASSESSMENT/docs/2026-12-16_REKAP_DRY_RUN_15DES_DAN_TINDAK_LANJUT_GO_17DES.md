# Rekap Dry Run 15 Des (Objek Z) & Tindak Lanjut Keputusan GO Uji Resmi 17 Des 2026

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-16 |
| Server acuan | `ADB` client `130` (verifikasi read-only 16 Des 2026; tanggal sistem `20210106`) |
| Sub-project | `S4HANA_CUSTOM_CODE_ASSESSMENT` |
| Tagihan hari ini | `OI-17D-02` — Rekap Dry Run 15 Des (bagian Test Lead ABAP / objek Z) |
| Lampiran arsip (16 Des) | [Kesiapan Dry Run (14 Des)](attachments/2026-12-14_KESIAPAN_DRY_RUN_15DES_YUDA.md) · [Keputusan GO 17 Des](attachments/2026-12-16_KEPUTUSAN_GO_UJI_17DES_YUDA.md) · [Go/No-Go v1.1](attachments/2026-12-16_GO_NOGO_UJI_17DES_v1.1.md) · [Defect Log (.md)](attachments/2026-12-16_DEFECT_OPENITEM_LOG_UJI_17DES_v1.md) · [Defect Log (.xlsx)](attachments/2026-12-16_DEFECT_OPENITEM_LOG_UJI_17DES_v1.xlsx) |
| Rekap siap share (`.md`) | [outputs/REKAP_DRY_RUN_15DES_ABAP_20261216.md](../outputs/REKAP_DRY_RUN_15DES_ABAP_20261216.md) |

---

## 1. Ringkasan Keputusan 16 Des 2026 (`DEC-S125` s.d. `DEC-S131`)

1. **`DEC-S125` (Project Sponsor):** Uji resmi 17 Des 2026 (`G1` dan `G4`) dinyatakan **GO** (uji tidak ditahan). Backup sukses, reset data `9999`, dan rekap dry run tetap dikejar dan dicatat di Defect & Open Item Log. Penilaian Go/No-Go PoC terhadap 13 kriteria dilakukan di SteerCo 2 (**8 Jan 2027**).
2. **`DEC-S126` (Kriteria 10 — Custom Code):** Tetap di daftar **No-Go** tanpa pengecualian. Yang dinilai di SteerCo 2 adalah **tabel padanan 9 T-code Z** dan gap tertulis (bukan remediasi penuh). Verifikasi tabel draf di `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6 dilakukan paling lambat **23 Des 2026** oleh Lead ABAP dan Test Lead Functional.
3. **`DEC-S127` (Kriteria 13 & Aturan A1):** Pengecualian khusus PoC sandbox — penandatangan hasil uji mengikuti `DEC-S107` (Lead functional non-FICO untuk O2C, P2P, produksi, gudang; Lead FICO untuk costing) dengan **saksi independen** (`Test Lead ABAP` memaraf skrip fungsional `G1` & `G4`; `Test Lead Functional` menjadi saksi `ST-PP-07` & uji objek Z; PM menerima lembar; AI tidak menandatangani). Hasil berlabel `"Go/No-Go PoC sandbox (internal)"`.
4. **`DEC-S128` (Tanggal Posting Seragam):** Seluruh transaksi uji wajib diketik manual **`20.11.2023`** (baik *document date* maupun *posting date*); stok awal `561` bertanggal **`15.11.2023`**; costing `ST-PP-07` tampil *estimate released* `01.11.2023`–`30.11.2023`. Penolakan sistem akibat tanggal default (`2021`) atau Desember `2023` dicatat sebagai *script/execution error*, bukan defect.
5. **`DEC-S129` (FIN Check):** Period P03–P12/2026 tidak dijalankan sebelum 22 Des (diusulkan jadwal baru di SteerCo 2).
6. **`DEC-S130` & `DEC-S131` (CO/FI & `ST-PP-07`):** `ST-PP-07` dipertahankan **SIAP UJI** (acuan `30.585 IDR/KG`, jangan release ulang); status CO/FI naik bersyarat ke HIJAU setelah uji jika syarat S1–S3 terpenuhi.
7. **Update log `OI-17D-17` & `OI-17D-35` (16 Des 11:05 WIB, terkait `DEC-S132`–`DEC-S135`):** `ZPP003P` (`ZPPC_UPLOAD_SLITROLL_BAPI`) sudah tersedia sebagai versi pilot di `$TMP` ADB 130 (`CREATED_ON = 20210106`), dan *internal batch number assignment* (`TCUBN-AUTBN = 1`) diaktifkan mengikuti ECC (di luar `G1`/`G4`).

---

## 2. Matriks Kewajiban Lead ABAP / Test Lead ABAP per Tenggat

| Tenggat | ID Log | Kewajiban | Keterangan / PIC Terkait |
|---|---|---|---|
| **Hari ini (16 Des)** | `OI-17D-02` | **Kirim rekap dry run 15 Des bagian objek Z** ke grup | Tagihan bersama Test Lead Functional (Mbak Alfa pegang skrip G1/G4; Mas Budi pegang objek Z). Backup `PRE-01` oleh Lead Basis; koreksi skrip & `561` oleh Test Lead Functional. |
| **17 Des (Uji Resmi GO)** | `OI-17D-13`, `OI-17D-06` | **Saksi independen & paraf lembar eksekusi** skrip fungsional `G1` & `G4` | Sesuai `DEC-S127` (AI hanya mendampingi/mencatat, tidak menilai L/G dan tidak menandatangani). |
| **17 Des (Sesudah Uji)** | `OI-17D-07`, `DEF-17D-01`, `DEF-17D-02` | **Triage & konfirmasi severity akhir** bersama Test Lead Functional | Usulan awal log: `DEF-17D-01` = Sev3 (`Open (workaround aktif)`), `DEF-17D-02` = Sev3 (`Open`). Temuan baru mulai `DEF-17D-03` dan `OI-17D-36`. |
| **17 Des (Saat Uji)** | `DEC-S123`, `DEC-S128`, `OI-17D-35` | Pastikan kepatuhan uji di ADB 130 | Penguji logon ulang sebelum cetak `ZD00` (`USR01-DCPFM = 'X'` pada 30/30 user dialog); ketik tanggal `20.11.2023`; tetap ketik batch manual meski `TCUBN-AUTBN = 1`. |
| **18 Des 2026** | `OI-17D-17`, `OI-17D-18`, `OI-17D-26`, `DEF-17D-01`, `DEF-17D-02`, `OI-17D-34` | **Rencana custom code per objek** (PIC, target tanggal, *Definition of Done*) | Mencakup: (1) fix kode `ZSDF_INV_LOCAL_F01` Opsi A/B, (2) fix `Nama Barang` `"18"`, (3) bitmap TTD `SE78` (`OI-17D-34`), (4) varian `_UNS`/`ZUNS` CoCode `9800` (`OI-17D-18`), (5) exit validasi & substitusi FI untuk `G8` (`OI-17D-26`), (6) migrasi objek dari paket lokal (`$TMP`, `$ZPP001`, `$ZSDF_INV`, `$ZQM015_PILOT`) + bukti ATC, unit test, dan transport. |
| **23 Des 2026** | `OI-17D-10` (`DEC-S126`) | **Verifikasi tabel padanan 9 T-code Z** (`BS18`–`BS20`) | Di `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6 (`ZST001`, `ZPP002`, `ZPP003P`, `ZPP041C`, `ZPP001`, `ZPP060C`, `ZQA32A`, `ZVLMOVE1` berpadanan standar; `ZQM004P` gap) bersama Lead ABAP & Test Lead Functional. |
| **24 & 30 Des → 8 Jan 2027** | `OI-17D-17` | Target DoD `ZPP003P` (**24 Des**), evaluasi scope (**30 Des**), batas keras Go/No-Go di SteerCo 2 (**8 Jan 2027**) | Mengacu tindak lanjut `DEC-S133` s.d. `DEC-S135`. |

---

## 3. Rekap Dry Run 15 Des 2026 — Bagian Objek Z / Test Lead ABAP (`OI-17D-02`)

### A. Eksekusi End-to-End 15 Des di `ADB 130`
- **Form Faktur Lokal CoCode `9999` (`ZSDF_INV_LOCAL` + SmartForm `ZSDF_INV_LOCL`, output `ZD00`, billing `0090000002`):**
  - Port `$ZSDF_INV` aktif beserta `ZZKMK` (Generated FM `/1BCDWB/SF00000002`). Syntax check: **0 error / 18 warning**; ATC `S4HANA_READINESS_1909`: **34 temuan** (`3 P1`, `3 P2`, `28 P3`).
  - Uji `VF02` (pasang output `ZD00` medium `1`, `LOCL`, dispatch time `3`) dan `VF03` Print Preview (`LOCL`, diuji ulang setelah update `SPAD LOCL`): **PASS**.
  - Hasil cetak preview (`smart.pdf` 1/1): `Doc No. 90000002`, `SJ 85000000`, `PO POC-W3-SO02`, tanggal `30.11.2023`/`30.12.2023`, Qty `1,000.00`, Harga `21,000.00`, DPP `21,000,000`, PPN 11% `2,310,000`, Total `23,310,000`, `Print ke - 001`.
  - Verifikasi post-preview: `NAST V3` `0090000002` (`ZD00`, `ZUNS`) tetap `VSTAT = '0'`; tabel Z `ZCONV_FLW` = `0` baris, `ZNAST` = `0` baris.

### B. Defect & Open Item Teridentifikasi dari Uji Objek Z
1. **`DEF-17D-01` (Open — Workaround Aktif, usulan Sev3):** Short dump `CONVT_NO_NUMBER` di `ZSDF_INV_LOCAL_F01` baris `1722` (`FORM F_COLLECT_DATA`) saat `USR01-DCPFM` bernilai kosong (`1.234.567,89`). Terjadi 4 kali pada 15 Des (`20210105` jam server `16:36:54`, `16:51:51`, `16:58:00`, `16:58:17`). Workaround `SU3`/`SU10` `DCPFM = 'X'` pada 30 user dialog ADB membuat uji ulang **PASS** (`DEC-S123`). Perbaikan kode permanen (Opsi A numerik / Opsi B normalisasi berbasis `USR01-DCPFM` + `TRY/CATCH`) masuk rencana 18 Des.
2. **`DEF-17D-02` (Open, usulan Sev3):** Kolom `Nama Barang` untuk `SRAANI` (`SLITT ROLL PLE6-18`) terpotong menjadi `"18"` oleh logika `SPLIT` di `ADD_NAMA_BARANG` (baris `3125`–`3147`). Masuk rencana 18 Des.
3. **`OI-17D-34` (Open — Kosmetik PoC, Sev4):** `T012K` CoCode `9999` kosong dan bitmap TTD `SE78` (`ZTTD_BU_LUSSY_1`) belum ada di ADB, sehingga bagian bank & tanda tangan kosong wajar di PoC.
4. **`OI-17D-18` (Open — Backlog, Sev3):** Varian `ZSDF_INV_LOCAL_UNS` / `ZSDF_INV_LOCL_UNS` (output `ZUNS`, CoCode `9800`) belum ada di ADB; disepakati dikerjakan setelah 17 Des mengikuti ECC.

### C. Inventaris & Verifikasi `ST22` Objek Z Lain di `ADB 130` (Cek Live 16 Des)
- **`TSTC` transaksi `Z*` terdaftar (6 T-code):**
  - `ZPP001`, `ZPP001_WO_VAL` (`ZPPI_SR_PROCESS`, paket `$ZPP001`): aktif, layar `1000` dibuka tanpa dump, remediasi P1 `16 Des`: syntax `0 error` / `17 warning`, ATC `1909` turun dari `28 P1` menjadi **`0 P1`, `170 P2`, `111 P3`** (`281` temuan); mapping live terisi `ZTMAP_SLOCRR` = **`1.273` baris** (`Plant 1000`: `269`, `Plant 2000`: `1.004`) & `ZTMAP_MATRECYCLE` = **`40` baris** (termasuk `SRAANI`, `SRP-I`); uji transaksi end-to-end belum dijalankan.
  - `ZQM015` (`ZQMR_TRACEABILITY`, paket `$ZQM015_PILOT`), `ZJR_EXEC` (`ZPPI_JR_EXEC`), `ZSMS` (`ZSMS`): terdaftar di `ADB 130`.
  - `ZPP003P` (`ZPPC_UPLOAD_SLITROLL_BAPI`, paket `$TMP`): versi pilot masuk 16 Des (`CREATED_ON = 20210106`, `OI-17D-17`/`OI-17D-35`).
  - `T-code Z` lain pada daftar padanan 9 T-code (`ZST001`, `ZPP002`, `ZPP041C`, `ZPP060C`, `ZQA32A`, `ZVLMOVE1`, `ZQM004P`): belum terdaftar di `TSTC` `ADB 130`.
- **Cek `SNAP` (`ST22`) periode dry run 15–16 Des (tanggal server `20210105`–`20210106`):**
  - Total `47` entri `SEQNO='000'` pada `20210105`–`20210106`: **4** dump `DEF-17D-01` (`ZSDF_INV_LOCAL_F01` L1722 pada 15 Des), `43` dump tooling RFC internal (`SAPLSDTX`/`SAPLSIFP`), dan **0 short dump objek Z lain** (`ZPP*`, `ZQM*`, `ZJR*`, `ZSMS`).
- **Catatan batas cakupan:** Hasil eksekusi per skrip untuk 24 skrip fungsional `G1`/`G4` belum diterima di sisi ABAP maupun email proyek; rekap ini menutup bagian objek Z Test Lead ABAP, sedangkan rekap eksekusi skrip fungsional `G1`/`G4` dilengkapi dari Test Lead Functional.

---

## 4. Draft Pesan WA / Telegram Siap Kirim (Rekap Dry Run 15 Des — Bagian ABAP / `OI-17D-02`)

*(Catatan: sesuai aturan Defect Log, draft tidak menyebut user ID pribadi SAP.)*

```text
Pak Yuda dan tim, berikut rekap dry run 15 Des bagian objek Z / Test Lead ABAP (OI-17D-02):

1. Uji end-to-end objek Z yang dijalankan (15 Des di ADB 130):
- Faktur lokal CoCode 9999 (ZSDF_INV_LOCAL + SmartForm ZSDF_INV_LOCL, output ZD00, billing 0090000002): VF02 & VF03 Print Preview (LOCL) PASS setelah Decimal Notation user disetel ke 1,234,567.89 (X) dan logon ulang (NAST V3 VSTAT=0, ZCONV_FLW/ZNAST 0 baris).

2. Defect & keterbatasan yang tercatat:
- DEF-17D-01 (usulan Sev3, Open - workaround aktif): dump CONVT_NO_NUMBER di ZSDF_INV_LOCAL_F01 baris 1722 saat DCPFM kosong. Workaround SU10/SU3 DCPFM=X sudah aktif di 30 user dialog ADB (uji ulang PASS); fix kode permanen masuk backlog ABAP.
- DEF-17D-02 (usulan Sev3, Open): Nama Barang SRAANI pada faktur terpotong "18" (logika SPLIT karakter batch); masuk backlog ABAP.
- OI-17D-34 (Sev4, kosmetik PoC): T012K 9999 & bitmap TTD SE78 kosong, wajar untuk PoC.
- OI-17D-18 (Sev3): varian _UNS (ZUNS CoCode 9800) dikerjakan pasca-17 Des ikut ECC.

3. Cek objek Z lain & ST22 ADB 130 (cek live 16 Des):
- ZPP001 / ZPP001_WO_VAL: aktif ($ZPP001), layar 1000 OK 0 dump, ATC 1909 0 P1 / 170 P2 / 111 P3 (281 temuan), mapping live ZTMAP_SLOCRR (1.273 baris) & ZTMAP_MATRECYCLE (40 baris) sudah terisi; uji end-to-end belum dijalankan.
- TSTC Z* lain terdaftar di ADB: ZQM015, ZJR_EXEC, ZSMS, dan ZPP003P versi pilot ($TMP, masuk 16 Des).
- ST22 15-16 Des (jam server 05-06.01.2021): 0 short dump objek Z lain selain 4 kejadian DEF-17D-01 pada 15 Des yang sudah tertutup workaround.
- Catatan batas: rekap hasil eksekusi 24 skrip fungsional G1-G4 belum kami terima di sisi ABAP dan akan dilengkapi dari Mbak Alfa.

4. Kesiapan uji resmi 17 Des (GO, DEC-S125 s.d. DEC-S128):
- Siap menjalankan peran saksi independen & paraf lembar eksekusi skrip fungsional G1-G4 serta triage severity sesudah uji.
- Rencana custom code (18 Des) dan verifikasi tabel padanan 9 T-code Z (23 Des) siap ditindaklanjuti sesuai jadwal.

Mohon arahan bila ada tambahan untuk menutup OI-17D-02 bagian ABAP. Terima kasih.
```

### Draft WA Singkat (Rekomendasi — Langsung Copy-Paste)

```text
Pak Yuda dan tim, berikut rekap dry run 15 Des bagian objek Z / Test Lead ABAP (OI-17D-02):

1. Item #13 checklist kesiapan (Form Faktur Z — ZSDF_INV_LOCAL + ZSDF_INV_LOCL) naik dari KUNING ke HIJAU untuk uji 17 Des: TNAPR V3/1 ZD00 live sudah mengarah ke ZSDF_INV_LOCAL / ENTRY / ZSDF_INV_LOCL (ZE00 & ZUNS tetap standar RLB_INVOICE / LB_BIL_INVOICE). VF02 & VF03 Print Preview billing 0090000002 PASS (NAST VSTAT=0, ZCONV_FLW/ZNAST 0) setelah workaround DCPFM=X aktif di 30 user dialog ADB & logon ulang.
2. Defect & keterbatasan tercatat:
   - DEF-17D-01 (usulan Sev3, Open workaround aktif): dump CONVT_NO_NUMBER saat DCPFM kosong; fix permanen backlog ABAP.
   - DEF-17D-02 (usulan Sev3, Open): Nama Barang SRAANI terpotong "18"; backlog ABAP.
   - OI-17D-34 (Sev4 kosmetik): T012K 9999 & bitmap TTD kosong.
   - OI-17D-18 (Sev3): varian _UNS CoCode 9800 pasca-17 Des.
3. Objek Z lain & ST22 ADB 130 (cek live 16 Des):
   - ZPP001 siap uji teknis (ATC 0 P1 / 170 P2 / 111 P3, ZTMAP_SLOCRR 1.273 baris & ZTMAP_MATRECYCLE 40 baris terisi; uji end-to-end belum jalan).
   - ZQM015, ZJR_EXEC, ZSMS, dan ZPP003P pilot ($TMP) terdaftar; ST22 15-16 Des 0 dump Z lain selain 4 kejadian DEF-17D-01.
   - Log hasil 24 skrip fungsional G1-G4 belum kami terima dan dilengkapi Mbak Alfa.
4. Uji resmi 17 Des: siap saksi independen G1-G4 & triage; rencana custom code (18 Des) dan verifikasi tabel 9 T-code Z (23 Des) siap jalan sesuai jadwal.

Mohon info bila ada tambahan untuk OI-17D-02. Terima kasih.
```

---

## 5. Peringatan Risiko Data & Pelaksanaan Uji 17 Des

- **Backup `PRE-01` (`OI-17D-01`, Sev1) masih GAGAL `[447]`:** Selama Lead Basis belum mengonfirmasi ID backup sukses sebelum uji dimulai, seluruh perubahan data di `ADB 130` berjalan **tanpa titik pemulihan**. Patuhi mode aman: jalankan skrip baca lebih dulu, skrip tulis paling akhir, catat nomor dokumen + cara rollback, dan jangan jalankan reset `PRE-01` tanpa backup.
- **Kepatuhan `DCPFM = 'X'` & Relogon (`DEC-S123`):** Pastikan seluruh penguji yang sudah pernah login sebelum `SU10` Basis telah melakukan **logon ulang** agar sesi aktif memakai `DCPFM = 'X'`; jika tidak, cetak faktur `ZD00` tetap akan dump `CONVT_NO_NUMBER`.
- **Ketik Manual Tanggal `20.11.2023` (`DEC-S128` / `OI-17D-27`):** Baik *document date* maupun *posting date* transaksi uji wajib diketik manual `20.11.2023` (`15.11.2023` untuk stok awal `561`). Jangan gunakan tanggal default sistem (`05/06.01.2021`) atau Desember `2023`.
- **Internal Batch Number Aktif (`OI-17D-35`, Risk 38):** `TCUBN-AUTBN = 1` aktif sejak 16 Des 11:05 WIB, sehingga field batch yang dibiarkan kosong akan terisi nomor batch otomatis. Penguji wajib mengetik batch manual sesuai skrip.
- **Mode Preview vs Cetak Aktual `ZSDF_INV_LOCAL`:** Uji *Print Preview* tidak menulis `ZCONV_FLW` maupun `ZNAST`, tetapi eksekusi cetak aktual jalur `OUTPUTDONE` akan menulis counter `ZNAST` / `ZCONV_FLW` dan memanggil printer `ZLDR` bila field `ZSIGN-SIGN` terisi.
