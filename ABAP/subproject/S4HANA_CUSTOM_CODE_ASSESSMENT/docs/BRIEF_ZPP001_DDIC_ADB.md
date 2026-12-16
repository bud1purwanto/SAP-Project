# Design Brief — Pulihkan DDIC ZPP001 di ADB

| Atribut | Isi |
|---|---|
| Status | Lima struktur (`$ZPP001_DDIC`), ZPP001 resmi tanpa `_ECC6` (`$ZPP001`), `FUGR ZSPO1`/`ZPOPUP_TO_CONFIRM`, dan mapping W4 (`ZTMAP_MATRECYCLE` 40 baris, `ZTMAP_SLOCRR` 1.273 baris) aktif di ADB 130. Syntax `0 error`, ATC **0 P1 / 170 P2 / 111 P3 (total 281)**, smoke test `ZPOPUP_TO_CONFIRM` & `/nZPP001` layar `1000` PASS, `SNAP` `0` dump baru. |
| Tanggal | 2026-12-14 |
| Bukti | [Pemeriksaan ADB](2026-12-14_ANALISA_LIVE_ADB_ZPP001.md), [hasil ATC](2026-12-14_QG1-24_HASIL_AWAL_ATC_ADB.md), [definisi 91 komponen](../outputs/ZPP001_DDIC_TRD_20261214.csv) |
| Sumber | ECC DEV TRD 130, paket asal `ZTRD`. Dibandingkan read-only dengan TRS 130. |
| Target | S/4HANA PoC ADB 130. Package lokal `$ZPP001_DDIC` untuk assessment. Paket port resmi tetap mengikuti keputusan lead. |

## Tujuan

Pulihkan definisi DDIC yang dibutuhkan untuk kompilasi ZPP001. Cek kompilasi atas baseline yang disetujui dan ulangi ATC untuk menemukan blocker berikutnya.

## Peta objek

| Objek | Perubahan usulan | Bukti ECC DEV |
|---|---|---|
| `R3TR TABL ZHEADER` | Impor dan aktifkan struktur | 14 komponen |
| `R3TR TABL ZORDER00` | Impor dan aktifkan struktur | 27 komponen |
| `R3TR TABL ZCHAR00` | Impor dan aktifkan struktur | 27 komponen |
| `R3TR TABL ZINPUT00` | Impor dan aktifkan struktur | 21 komponen |
| `R3TR TABL ZSCHAR_INT` | Impor dan aktifkan struktur | 2 komponen |
| `ZPPI_SR_PROCESS_TOP_ECC6` | Kandidat perbaikan terpisah. Hapus deklarasi `V_ZZ01 LIKE ZZ01` dari TOP port bila source target terbaru juga membuktikan tidak ada penggunaan. Untuk TOP dengan nama resmi, terapkan pada objek hasil port yang disepakati. | Snapshot ECC hanya punya satu deklarasi dan tidak punya pemakaian. |

Kelima struktur bertipe `INTTAB` dengan `EXCLASS = 0` pada sumber. Definisi komponen TRD dan TRS identik. `ZHEADER` bergantung pada enam data element custom `ZVBELN_A1`–`A3` dan `ZPOSNR_A1`–`A3`. Periksa versi aktif di ADB sebelum impor. Pertahankan referensi data element dari ECC. Validasi panjang aktual tipe `MATNR` dan `MATNR_D` setelah aktivasi di S/4.

## Preseden proyek dan cek ADB

- 24 Nov: migrasi ZJR_EXEC mencatat aktivasi nyata 7 data element dan 9 tabel Z di ADB 130. Brief tool assessment hari itu juga menyepakati salinan DDIC sementara di `$TMP` untuk lingkup tool. [Checkpoint ZJR_EXEC](../../ZJR_EXEC/CHECKPOINT.md) · [Brief assessment](BRIEF_TOOL_DETEKSI_PERBAIKAN_S4.md#9-log-keputusan)
- 7 Des: rencana port ZPP001 merinci kelima struktur pada tahap DDIC dan mengusulkan paket transportable untuk port. DEC-S107 mencatat William dan Budi sebagai penandatangan custom code PoC. Paket tujuan ZPP001 masih perlu dikonfirmasi. [Rencana port](2026-12-07_RENCANA_PORT_ZPP001_ZPPI_SR_PROCESS.md#3-rencana-port-urutan-objek) · [Keputusan PoC](../CHECKPOINT.md#3-keputusan-baginda)
- 14 Des: pembacaan live ADB menemukan 0 entri untuk kelima struktur di `DD02L` dan `TADIR`. Keenam data element custom untuk `ZHEADER` sudah aktif. Data element `MATNR` dan `MATNR_D` aktif dengan panjang 40 di ADB, sedangkan komponen terkait di ECC panjang 18. Pertahankan referensi data element dan uji format material saat kompilasi/rekonsiliasi berikutnya.

## Build dan verifikasi

1. Pilih paket tujuan ADB dan jalur impor resmi, lalu cek versi aktif dan inaktif serta TADIR kelima struktur. Simpan definisi pra-perubahan bila objek muncul sejak pemeriksaan terakhir. Jika definisi target berbeda, tinjau selisih sebelum impor.
2. Ekspor objek DDIC ECC lewat KIT 02/abapGit. Impor dan aktifkan struktur di ADB lewat jalur tim yang disetujui. Cek semua komponen di SE11 terhadap manifest. Jika memakai SE11 untuk penyiapan, manifest mencantumkan urutan dan data element aktual. Report lokal `ZS4CCA_MKDDIC` memakai helper internal, paket tetap `$TMP`, dan mematikan opsi pemeriksaan otorisasi aktivasi. Gunakan jalur impor/SE11 yang menjalankan pemeriksaan standar.
3. Buka source TOP yang terbaru. Jika `ZZ01` menjadi blocker, terapkan perubahan deklarasi hanya setelah lingkup source disetujui. Ulangi syntax check di SE80 dan jalankan ATC `S4HANA_READINESS`. Simpan bukti beserta objek dan varian check.
4. Pemeriksaan ini berhenti pada metadata, syntax, dan ATC. Posting, reversal, dan data mapping W4 mengikuti rencana uji terpisah karena dapat mengubah stok dan status order.

## QA

| Pemeriksaan | Status |
|---|---|
| Definisi ECC DEV dibandingkan dengan TRS | PASS. 5 struktur, 91 komponen identik. |
| Paket offline abapGit | PASS untuk validasi lokal ZIP, XML, nama/kelas objek, urutan dan data element 91 komponen. [Paket offline](../outputs/ZPP001_DDIC_POC_ABAPGIT_20261214.zip) |
| Impor dan aktivasi | PASS. abapGit Standalone di ADB 130 PCR :120. Kelima objek tercatat di TADIR paket `$ZPP001_DDIC` dan aktif di DD02L. |
| Readback DD03L | PASS. 91 komponen cocok untuk nama, posisi, referensi data element dan tipe. S/4 memperpanjang 3 komponen `MATNR` dari 18 ke 40 dan 53 komponen `ATWRT` dari 30 ke 70. |
| Syntax check pasca-DDIC | FAIL. SE38 atas `ZPPI_SR_PROCESS_ECC6` menampilkan `Field "ZZ01" is unknown` di baris 243. Pembacaan live ketiga source hanya menemukan deklarasi `V_ZZ01 LIKE ZZ01` pada TOP. [Bukti syntax](../outputs/ZPP001_SYNTAX_ADB130_20261214.png) |
| ATC pasca-DDIC | FAIL pada prasyarat kompilasi. `S4HANA_READINESS` mode Immediate menghasilkan 3 P1 terkait syntax pada salinan program. [Bukti ATC ulang](../outputs/ZPP001_ATC_ADB130_AFTER_DDIC_20261214.png) |

## Persetujuan

Baginda menyatakan “silahkan dilnajut” pada 14 Desember setelah target ADB 130 dan pekerjaan aktivasi lima struktur diminta dikonfirmasi. Persetujuan diterapkan pada lima struktur baru untuk PoC. Paket ZIP hanya berisi struktur; perubahan source TOP, posting, dan perubahan data W4 berada di luar lingkup persetujuan ini.

Baginda kemudian menyatakan “sesuaikan saja” pada 14 Desember setelah pembahasan penggunaan salinan `_ECC6` dan nama asli untuk port resmi W4. Tindak lanjut assessment mencakup penonaktifan deklarasi `V_ZZ01` pada `ZPPI_SR_PROCESS_TOP_ECC6` di ADB 130, serta pemeriksaan syntax dan ATC. Source asli dan paket port resmi mengikuti rencana migrasi W4.

## Tindak lanjut source assessment

Perubahan disimpan melalui SE38 di ADB 130 dan hanya TOP yang diaktifkan. Baris 243 mempertahankan deklarasi lama sebagai komentar dan rantai `DATA:` dimulai ulang di baris 245. Syntax check dari report utama menampilkan 0 error dan 12 warning pada F01, termasuk literal dua karakter `'EN'` pada `SPRAS`. Run ATC sebelum aktivasi TOP tetap membaca versi aktif lama. `DWINACTIV` setelah aktivasi TOP hanya mencatat report utama dan F01. Editor Java mengubah satu tab di baris 546 menjadi spasi saat simpan. Format awal dipulihkan lewat RFC dan readback membuktikan hanya baris 243 dan 245 berubah. [Backup TOP](../outputs/ZPPI_SR_PROCESS_TOP_ECC6_ADB_before_zz01_20261214.abap) · [Bukti syntax check](../outputs/ZPP001_SYNTAX_ADB130_AFTER_ZZ01_20261214.png)

ATC `S4HANA_READINESS` selesai setelah aktivasi TOP. Ekspor asli memuat 318 temuan, terdiri dari 28 P1, 169 P2, dan 121 P3. [Ekspor ATC](../outputs/ZPP001_ATC_ADB130_AFTER_ZZ01_20261214.xlsx) · [Rincian QG1-24](2026-12-14_QG1-24_HASIL_AWAL_ATC_ADB.md)

## Port resmi tanpa akhiran `_ECC6` (`$ZPP001`)

Baginda mengarahkan penyesuaian ke nama resmi tanpa `_ECC6` setelah verifikasi dokumen migrasi memastikan akhiran `_ECC6` bukan syarat proyek. Metadata dynpro `2000`/`3000`, CUA, text pool, dan transaksi `ZPP001`/`ZPP001_WO_VAL` diekstrak dari ECC DEV `TRD` 130, dikemas lewat [script build abapGit](../scripts/build_zpp001_official_abapgit.py) menjadi [paket ZIP resmi](../outputs/ZPP001_OFFICIAL_POC_ABAPGIT_20261214.zip), lalu diimpor ke paket lokal `$ZPP001` via `ZABAPGIT_STANDALONE` di ADB 130.

- **Repository & aktivasi:** `TADIR` mencatat 5 objek di `$ZPP001` (`ZPPI_SR_PROCESS`, `ZPPI_SR_PROCESS_TOP`, `ZPPI_SR_PROCESS_F01`, `ZPP001`, `ZPP001_WO_VAL`); `TRDIR` mencatat `SUBC = '1'` untuk program utama dan `'I'` untuk `_TOP`/`_F01`; `DWINACTIV` mencatat **0 baris** untuk objek resmi (salinan lama `*_ECC6` di `$TMP` dibiarkan utuh tanpa hapus).
- **Layar, CUA & T-code:** `D020S` aktif untuk layar `1000` (`S`), `2000` (`M`), `3000` (`M`); `RS_CUA_INTERNAL_FETCH` memverifikasi 8 GUI status, 61 fungsi, dan 4 titlebar (`TADDCORE`, `TCONF`, `TLOG`, `TLOGC`); `TSTC`/`TSTCT` aktif untuk `ZPP001` (`Slitting Program`) dan `ZPP001_WO_VAL` (`Slitting Process`).
- **Readback & verifikasi GUI:** Perbandingan `read_program` terhadap baseline ECC DEV membuktikan **0 diff** pada `ZPPI_SR_PROCESS` (34 baris) dan `ZPPI_SR_PROCESS_F01` (16.605 baris), serta hanya baris 243 & 245 (`V_ZZ01`) pada `ZPPI_SR_PROCESS_TOP` (1.585 baris). Syntax check menampilkan **0 error dan 17 warning** (tambahan 5 warning konvensi `_TOP` untuk blok `AT SELECTION-SCREEN`). Selection screen `/nZPP001` (tanpa F8) tampil normal dengan 0 short dump di `SNAP` setelah `15:18:49`. ATC `S4HANA_READINESS` menghasilkan **318 temuan** (28 P1, 170 P2, 120 P3, 0 prerequisite missing).

[Bukti syntax resmi](../outputs/ZPP001_OFFICIAL_SYNTAX_ADB130_20261214.png) · [Bukti selection screen](../outputs/ZPP001_OFFICIAL_SELSCREEN_ADB130_20261214.png) · [Statistik ATC resmi](../outputs/ZPP001_OFFICIAL_ATC_STATS_ADB130_20261214.png) · [Ekspor ATC resmi](../outputs/ZPP001_OFFICIAL_ATC_ADB130_20261214.xlsx)

## Update 2026-12-16 — Remediasi P1, FUGR ZSPO1, Mapping W4 & Verifikasi

- **Remediasi 28 P1 ATC & `MCH1` enqueue di `ZPPI_SR_PROCESS_F01`:** Sebelum ubah, source live ADB dibackup ke [ZPPI_SR_PROCESS](../outputs/ZPPI_SR_PROCESS_ADB130_before_p1_remediation_20261216.abap), [TOP](../outputs/ZPPI_SR_PROCESS_TOP_ADB130_before_p1_remediation_20261216.abap), dan [F01](../outputs/ZPPI_SR_PROCESS_F01_ADB130_before_p1_remediation_20261216.abap). Perbaikan dikemas lewat [script build abapGit](../scripts/build_zpp001_remediated_abapgit.py) menjadi [paket ZIP remediated](../outputs/ZPP001_OFFICIAL_REMEDIATED_ABAPGIT_20261216.zip): 9× `BAPI_OBJCL_CHANGE` (`OBJECTKEY_LONG`), 10× `BAPI2017_GM_ITEM_CREATE` (`MATERIAL_LONG`, termasuk `L10920`), 17× `#EC CI_USAGE_OK[2438131]`, serta `V_PESAN(150)` dan `LV_GARG_OFF` (`CHECKING_LOCK_MATNR`) untuk kunci `MCH1` S/4 40-char. ATC ulang menghasilkan **0 P1 / 170 P2 / 111 P3 (total 281)** ([Statistik ATC 0 P1](../outputs/ZPP001_OFFICIAL_REMEDIATED_ATC_STATS_ADB130_20261216.png)); SE38 syntax check `ZPPI_SR_PROCESS` **0 error, 17 warning** ([bukti syntax](../outputs/ZPP001_OFFICIAL_REMEDIATED_SYNTAX_ADB130_20261216.png)).
- **Port `FUGR ZSPO1` / `ZPOPUP_TO_CONFIRM`:** Diimpor ke `$ZPP001` lengkap dengan dynpro `0500/0600/0700` (`D020S`), CUA `POPU`/`CANC`/`000`, dan tombol ketiga `'Normal'(200)` pada `LZSPO1U01`. SE38 syntax `SAPLZSPO1` **0 error, 1 warning** (`LZSPO1F01:390` legacy `P_TEXT-TEXTZEILE`, [bukti syntax ZSPO1](../outputs/SAPLZSPO1_SYNTAX_ADB130_20261216.png)). Uji `SE37` `ZPOPUP_TO_CONFIRM` menampilkan modal `0500` dengan tombol `Normal` ([screenshot modal](../outputs/ZPOPUP_TO_CONFIRM_TEST_ADB130_20261216.png)) dan mengembalikan `ANSWER = 'A'` saat diklik ([hasil `SE37`](../outputs/ZPOPUP_TO_CONFIRM_RESULT_ADB130_20261216.png); klik `JOIN` → `'2'`).
- **Tabel mapping W4 via `ZPPR_ZPP001_LOAD_MAP`:** Report ABAP 7.31 di `$ZPP001` (`CL_GUI_FRONTEND_SERVICES=>FILE_OPEN_DIALOG` + `GUI_UPLOAD` → `Z_POC_CUST_LOAD`) memuat [ZTMAP_MATRECYCLE](../outputs/ZTMAP_MATRECYCLE_TRD_RSRPI_20261216.tsv) (**40 baris**) dan [ZTMAP_SLOCRR](../outputs/ZTMAP_SLOCRR_TRQ_1000_2000_20261216.tsv) (**1.273 baris**) ke ADB 130 dengan `RC = 0, SAVED = 'X', REJ = 0`.
- **Verifikasi akhir & prasyarat tersisa:** `TADIR` `$ZPP001` mencatat 7 objek aktif dan `DWINACTIV` **0 baris** untuk `$ZPP001` (objek `$TMP` `*_ECC6` lama tidak dihapus). `/nZPP001` layar `1000` (tanpa `F8`) normal ([bukti screen 1000](../outputs/ZPP001_SCREEN1000_ADB130_20261216.png)) dan `SNAP` mencatat **0 dump baru**. Sebelum uji posting `F8`, masih tersisa objek luar scope `ZMMR_LABELROL` (`TRDIR` 0 baris, `TOP:1547`) dan kesiapan data order PP (`MCHB` `JRAANI` sudah ada batch `POCD4J0001` `3000.000`, `MARA` `R-SRP-I` aktif, tetapi `AFPO-LGORT` pada order `SRAANI` `DWERK='2000'` masih kosong).
