# QG1-24 — Status awal ATC ZPP001 di ADB

| Atribut | Nilai |
|---|---|
| Tanggal | 14 Desember 2026 |
| Tenggat hasil awal | 18 Desember 2026 |
| Sistem | S/4HANA 1909, ADB 130 |
| Scope | ZPP001 / `ZPPI_SR_PROCESS` inti dan pengecekan awal ZPP003P / `ZPPC_UPLOAD_SLITROLL`. |
| Metode | Probe repository dan katalog, dilanjutkan ATC Online Check lewat SE80 pada PCR :120. |

## Tabel per objek

| Objek (nama dan tipe) | Paket | Temuan per kategori | Total temuan ATC | Usage 12 bulan | Pengganti standar | Rekomendasi | Effort | Catatan dan pemilik |
|---|---|---|---|---|---|---|---|---|
| ZPP001 / `ZPPI_SR_PROCESS` (`TRAN`, `PROG` + TOP/F01) | `$TMP` untuk tiga salinan `_ECC6` | ATC atas salinan: 5 pesan Priority 1, terkait syntax dan DDIC. Detail di bawah. | 5 pesan pada Unresolved Findings | Belum ada bukti usage ECC dalam scope ADB | Belum terbukti setara untuk alur W4 | Adapt (R-A) | B, sementara ±14,5 hari-orang untuk inti + WO_VAL; estimasi port internal | Budi / Lead ABAP dan Functional PP. Lihat analisa live untuk detail. |
| ZPP003P / `ZPPC_UPLOAD_SLITROLL` (`TRAN`, `PROG`) | Tidak ditemukan di ADB | SE16N ADB tidak menemukan T-code atau program. | — (objek check belum tersedia) | Belum ada bukti usage ECC dalam scope ADB | Cakupan alur upload/combine/batch perlu validasi PP | Adapt, sementara dari analisa awal | S, sementara 6–9 hari-orang dari analisa awal | Review lanjutan saat William cuti. Lihat bukti live di bawah. |

## Ringkasan hasil awal

| Ukuran | Nilai |
|---|---|
| Objek pilot diprobe di repository ADB | 2 |
| Objek dengan output ATC | 1, salinan ZPP001. Kompilasi dibatalkan. |
| Objek tanpa temuan ATC | — |
| Rekomendasi ZPP001 | Adapt (sementara) |
| Objek pilot tanpa statistik usage ECC dalam paket ini | 2 |
| Objek belum dapat dinilai readiness | 1 objek yang dicoba karena kompilasi gagal. ZPP003P belum diperiksa. |
| Rekap seluruh paket Z | Belum dihasilkan |

## Log persiapan ATC

| Item | Isi |
|---|---|
| Sistem check dan client | ADB 130 (S/4HANA 1909, S4CORE 104 SP03) |
| Sistem checked | Lokal ADB. `SATC_AC_CONFIG` dan `SATC_AC_STATE` masing-masing mengembalikan 0 baris pada pembacaan. |
| Check variant | `S4HANA_READINESS` dan `S4HANA_READINESS_1909` ditemukan di `SCICHKV_HD`. Run ini menggunakan `S4HANA_READINESS`, mode Immediate, default Consider Baseline dan suppression pragma/pseudo-comment. |
| Versi katalog | Belum tervalidasi. `SYCM_SITEM` mengembalikan item, tetapi probe `SYCM_SAP_SIMPL` tidak mengembalikan metadata impor. Cek detail katalog di SYCM sebelum menilai cakupan. |
| Tanggal dan durasi ATC | 14 Des 2026 sekitar 11:38–11:40 WIB. Detail SAP menampilkan Found On 04.01.2021 11:36:49. |
| Object set | Satu report `ZPPI_SR_PROCESS_ECC6` (PROG, paket `$TMP`). T-code dan dynpro ZPP001 inti masih belum ada. |
| Berkas hasil | [Excel berisi lima pesan dan tujuh screenshot](../outputs/ATC_ZPP001_ADB130_20261214.xlsx) |

## Tindak lanjut untuk QG1-24

1. Budi dan Basis sepakati paket ekspor/import resmi ZPP001. Sertakan report/include, dynpro, GUI status dan struktur DDIC. Jalankan syntax check di ADB dan catat objek yang gagal diperiksa.
2. Validasi versi katalog di SYCM, jalankan ATC lokal dan simpan hasil serta log run. Uji teknis posting tetap memakai data uji ADB karena ada risiko dokumen GI/GR ganda saat retry.
3. Isi usage bila ekspor ST03N ECC tersedia dari Basis. Catat bulan yang tercakup dan jumlah pemanggilan. Ketiadaan data usage tidak mendukung keputusan decommission.

[Bukti live ZPP001](2026-12-14_ANALISA_LIVE_ADB_ZPP001.md) · [SAP Custom Code Migration Guide 1909](https://help.sap.com/doc/9dcbc5e47ba54a5cbb509afaa49dd5a1/201909.002/en-US/CustomCodeMigration_EndToEnd.pdf)

## Detail output ATC

| No. | Priority | Source | Baris | Pesan |
|---|---|---|---|---|
| 1 | 1 | ZPPI_SR_PROCESS_ECC6 | 0 | Syntax error in ZPPI_SR_PROCESS_ECC6. Judul check dan kolom Check Message tampil Unavailable. |
| 2 | 1 | ZPPI_SR_PROCESS_TOP_ECC6 | 118 | Compilation was canceled |
| 3 | 1 | ZPPI_SR_PROCESS_TOP_ECC6 | 118 | Type "ZORDER00" is unknown. |
| 4 | 1 | ZPPI_SR_PROCESS_TOP_ECC6 | 21 | The ABAP Dictionary structure or table "ZORDER00" is either not active or does not exist. |
| 5 | 1 | ZPPI_SR_PROCESS_TOP_ECC6 | 20 | The ABAP Dictionary structure or table "ZHEADER" is either not active or does not exist. |

Lima pesan berhubungan dengan kompilasi. Status readiness belum dapat dinilai. Lengkapi DDIC dan paket ZPP001 inti, jalankan syntax check, lalu ulangi ATC. [SAP Help untuk variant ATC lokal](https://help.sap.com/saphelp_snc700_ehp04/helpdata/en/ea/edb182328d4ffab7df496c1dae06b3/content.htm?no_cache=true)


## Pengecekan lanjutan ZPP003P di ADB 130

PCR :120 dan MCP SAP read-only mengonfirmasi 0 entri `TSTC` untuk `ZPP003P*` dan 0 entri `TRDIR` untuk `ZPPC_UPLOAD_SLITROLL*`. Tiga dependensi `ZBDCREX3`, `ZTPPI_PLANNINGDATA_AGS`, dan `ZINCL_AGS_SQL` juga belum ditemukan di TRDIR. **ATC ZPP003P belum bisa dijalankan karena objek check belum tersedia.** [Excel pengecekan ZPP003P dan screenshot PCR :120](../outputs/ATC_ZPP003P_ADB130_20261214.xlsx)

Snapshot ECC Alfa memuat empat source. Review awal mengonfirmasi BDC COR1/MILL_OC/MSC1, penggunaan rentang order terkecil hingga terbesar di MILL_OC, serta Native SQL pada integrasi AGS. ADB punya T-code standar COR1, MILL_OC, MSC1 dan MSC1N, field `AFPO-MILL_OC_AUFNR_U`, serta sampel field AUFK `ZWIDTH`, `ZLENGTH`, `ZVBELN1`, `ZPOSNR1`. Keberadaan metadata ini masih memerlukan uji susunan layar BDC, konfigurasi, dan master data.

Rekomendasi awal tetap Adapt. Siapkan ekspor KIT 02/abapGit ECC terbaru beserta dependensi yang disepakati. Setelah tersedia di ADB, jalankan syntax check dan `S4HANA_READINESS`. Untuk uji fungsional, gunakan data uji karena upload dapat membuat order, batch, dan mengirim data ke AGS.

## Rencana kerja Budi dan William

Persiapan perbaikan blocker kompilasi ZPP001 tersedia dalam [Brief DDIC ADB](BRIEF_ZPP001_DDIC_ADB.md). Manifest lima struktur dan 91 komponen sudah diverifikasi pada ECC DEV dan TRS.

- **Sebelum uji resmi 17 Des.** Sesuai DEC-S107, Budi review skrip G1/G4 sebagai Test Lead PoC. Jika skrip membutuhkan ZPP003P/ZPP001, tandai langkah yang tertahan dan catat penyebab. Jika Functional PP menyetujui alur manual, catat cakupan bukti uji manual secara eksplisit. Konfirmasi dengan William siapa menangani tiap program dan sepakati scope inti, varian, label, dan AGS TTE.
- **Untuk SteerCo 18 Des.** Sampaikan hasil awal dua program beserta bukti di atas, status usage ECC, status katalog `SYCM`, dan cakupan yang masih terbuka. ZPP001 memiliki lima pesan P1 akibat kompilasi. ZPP003P belum diperiksa ATC. Rekap paket Z belum tersedia. Minta Basis ekspor `ST03N` TRP untuk bulan yang tersedia hingga cakupan 12 bulan, catat periode aktual, lalu lengkapi dengan `SM37` dan where-used. `SUSG` mengagregasi data `SCMON`. Pakai data yang memang tersedia dan tahan keputusan decommission bila bukti kurang. [SAP Help Usage Data Collection](https://help.sap.com/docs/sap_netweaver_as_abap_for_soh_740/ba879a6e2ea04d9bb94c7ccd7cdac446/ca200f7002394c809d90873e19e5ac84.html)
- **ZPP003P.** Kunci baseline ECC dan paket KIT 02. Minta Functional PP siapkan UoM dan production version plant 2000. Buktikan API menjaga nomor order eksternal, referensi SO, field ZFILM, dan 19 karakteristik batch sebelum memutuskan penggantian BDC. Uji rekaman `MILL_OC` pada order target dan pastikan AGS memakai konfigurasi uji yang disetujui bila masuk scope.
- **ZPP001.** Cocokkan salinan `_ECC6` dengan ekspor resmi. Lengkapi DDIC, dynpro, GUI status, text pool, T-code, dan data mapping W4. Setelah syntax check dan ATC, uji GI 261, GR 101/531, confirmation, TECO, reversal, serta retry tanpa dokumen ganda. Ukur pembacaan MKPF/MSEG di `ST05` dengan data representatif sebelum memutuskan perubahan query. Rekonsiliasi hasil stok dan dokumen akuntansi bersama PP/FI.
- **Tanggal.** Usulan awal 4 Jan 2027 untuk uji ZPP003P dan 12 Jan untuk W4 end-to-end masih bergantung pada scope, kapasitas paralel, dan kesiapan PP/Basis. Usulan W4 melewati batas hasil assessment 8 Jan. PM perlu menetapkan apakah 8 Jan hanya untuk hasil assessment atau juga mencakup W4, lalu putuskan pengurangan scope, penambahan kapasitas, atau perubahan tanggal jika W4 harus selesai saat itu. [Dasar estimasi dan asumsi](2026-12-14_REVIEW_S4_ZPP003P_ZPP001.md)

## Verifikasi lanjutan atas permintaan Pak Yuda

Dasar permintaan tetap dua lampiran 12 dan 14 Desember: koreksi analisa, usage dan ATC awal untuk dua T-code, rencana tindak lanjut, dan tanggal siap uji. Pencarian mailbox untuk pesan terkait dua T-code dan pengirim pada periode ini belum menemukan versi permintaan yang lebih baru. Tenggat 18 Desember berlaku untuk hasil awal assessment.

| Pekerjaan | Bukti dan status terbaru |
|---|---|
| Baseline ECC | Ekspor read-only dari DEV TRD 130 memuat tujuh source inti. Keempat source ZPP003P dan tiga source ZPP001 sepadan dengan snapshot Alfa setelah mengabaikan perbedaan kapitalisasi dan spasi akhir. Nomor dynpro dari DEV tercatat sebagai ZPP003P 1000 dan ZPP001 1000/2000/3000. [Manifest hash dan inventaris](../outputs/W4_SLITTING_TRD_20261214/manifest.json) |
| Paket migrasi | Ekspor ini berisi teks source. Masih perlu serialisasi KIT 02/abapGit atau padanannya untuk objek repository seperti definisi dynpro, CUA, text pool, transaksi, dan dependensi DDIC. Lingkup varian, AGS, dan label mengikuti keputusan lead. |
| ZPP003P di ADB | Pembacaan live menemukan 0 T-code dan 0 program upload. `ZBDCREX3`, `ZTPPI_PLANNINGDATA_AGS`, dan `ZINCL_AGS_SQL` juga belum ada. ATC lokal tertahan sebelum eksekusi. |
| ZPP001 di ADB | Tiga salinan `_ECC6` ada di `$TMP`. T-code dan kelima struktur masih belum tersedia. Bukti ATC terakhir tetap 5 P1 terkait kegagalan kompilasi. Definisi struktur dan data element yang dibutuhkan sudah diverifikasi. [Brief DDIC](BRIEF_ZPP001_DDIC_ADB.md) |
| Usage dan rekap Z | Ekspor usage ECC/ST03N dan rekap paket Z masih menunggu. Kedua program tetap kandidat Adapt. |

### Keputusan teknis ZPP003P

- Interface aktif `BAPI_PROCORD_CREATE` di ADB menerima `ORDERDATA` dengan `ORDER_NUMBER`, `SALES_ORDER`, `SALES_ORDER_ITEM`, dan `PROD_VERSION`. Signature tidak punya `EXTENSIONIN` dan struktur input tidak memuat field ZFILM yang dibutuhkan. Pertahankan COR1 untuk baseline PoC sampai jalur pengisian field custom dibuktikan.
- `BAPI_BATCH_CREATE` tersedia. Interface memiliki `BATCH` sebagai output dan `BATCHATTRIBUTES` dengan `VENDRBATCH`. Validasi pembuatan batch dan 19 karakteristik dalam uji ADB, termasuk retry dan kegagalan parsial. `MILL_OC` perlu uji dynpro dan verifikasi bahwa hanya order input yang tergabung.
- Pengujian ADB menunggu paket migrasi dan jalur write yang disetujui. Sintaks/ATC ulang dan uji fungsional belum dijalankan dalam verifikasi ini. Gunakan data uji dan kendalikan tujuan integrasi AGS karena upload dapat menyimpan order/batch dan mengirim data keluar SAP.

## Hasil ZPP001 setelah aktivasi DDIC di ADB 130

Kelima struktur sudah diimpor dengan abapGit Standalone lewat PCR :120 ke package lokal `$ZPP001_DDIC`. DD02L dan TADIR mengonfirmasi 5 objek aktif. Readback DD03L mengonfirmasi 91 komponen dan referensi data element sesuai ECC. Data element S/4 menyebabkan tiga komponen material melebar dari 18 ke 40 dan 53 komponen berbasis `ATWRT` dari 30 ke 70. [Brief dan paket DDIC](BRIEF_ZPP001_DDIC_ADB.md)

| Pemeriksaan | Hasil pasca-DDIC |
|---|---|
| SE38 syntax check | FAIL. Satu error yang ditampilkan, `Field "ZZ01" is unknown` pada baris 243. Pemeriksaan live tiga source salinan menemukan satu deklarasi `V_ZZ01 LIKE ZZ01` pada `ZPPI_SR_PROCESS_TOP_ECC6`. |
| ATC `S4HANA_READINESS` | 3 P1 pada `ZPPI_SR_PROCESS_ECC6` (hasil awal 5 P1). Semua pesan hasil ulang terkait syntax. Readiness belum dapat disimpulkan. |
| Langkah berikut | Tinjau penonaktifan deklarasi yang tidak dipakai pada TOP salinan, lalu ulangi syntax dan ATC. Perubahan source memerlukan persetujuan objek terpisah. |

[Bukti SE38](../outputs/ZPP001_SYNTAX_ADB130_20261214.png) · [Bukti ATC ulang](../outputs/ZPP001_ATC_ADB130_AFTER_DDIC_20261214.png)

## Hasil ZPP001 setelah koreksi deklarasi ZZ01

`ZPPI_SR_PROCESS_TOP_ECC6` aktif di ADB 130. Readback memastikan perubahan hanya di baris 243 dan 245 untuk menonaktifkan deklarasi `V_ZZ01 LIKE ZZ01`. Nama salinan `_ECC6` dipakai untuk assessment. Nama asli tetap menjadi acuan paket port resmi W4.

| Check `S4HANA_READINESS` | P1 | P2 | P3 | Total |
|---|---:|---:|---:|---:|
| Field length extensions | 11 | 169 | 37 | 217 |
| Usages of simplified objects | 17 | 0 | 0 | 17 |
| SELECT/OPEN CURSOR tanpa ORDER BY | 0 | 0 | 83 | 83 |
| Prasyarat check, referensi objek belum tersedia | 0 | 0 | 1 | 1 |
| **Total** | **28** | **169** | **121** | **318** |

Syntax check mencapai 0 error dan 12 warning. Sebelas P1 terkait tipe/panjang `MATNR` dan `CUOBN`. Tujuh belas P1 menunjuk 9 pemanggilan `BAPI_OBJCL_CHANGE`, 7 pemanggilan `BAPI_GOODSMVT_CREATE`, dan 1 pemanggilan `BAPI_PROCORDCONF_CREATE_TT` pada kategori perluasan panjang material. Untuk remediasi, telusuri tipe input dan panjang field di setiap call site. Uji alur W4 menunggu paket eksekusi dan penuntasan temuan. ATC ini hanya mencakup ZPP001 assessment. ZPP003P masih perlu impor.

[Ekspor asli 318 temuan](../outputs/ZPP001_ATC_ADB130_AFTER_ZZ01_20261214.xlsx) · [Statistik SAP GUI](../outputs/ZPP001_ATC_ADB130_STATS_AFTER_ZZ01_20261214.png) · [Bukti syntax](../outputs/ZPP001_SYNTAX_ADB130_AFTER_ZZ01_20261214.png)

## Hasil ZPP001 nama resmi di ADB 130 (`$ZPP001`)

Penyesuaian ke nama resmi tanpa `_ECC6` diimpor lewat [paket abapGit resmi](../outputs/ZPP001_OFFICIAL_POC_ABAPGIT_20261214.zip) ke paket lokal `$ZPP001`: `ZPPI_SR_PROCESS` (`SUBC=1`), `ZPPI_SR_PROCESS_TOP` (`SUBC=I`), `ZPPI_SR_PROCESS_F01` (`SUBC=I`), dynpro `1000`/`2000`/`3000` (`D020S`), 8 GUI status & 4 titlebar (`CUAD`), text pool, serta T-code `ZPP001` dan `ZPP001_WO_VAL`. Seluruh objek resmi aktif (`0` baris di `DWINACTIV`), sementara salinan lama `*_ECC6` di `$TMP` tidak dihapus.

| Check `S4HANA_READINESS` | P1 | P2 | P3 | Total |
|---|---:|---:|---:|---:|
| Field length extensions | 11 | 170 | 37 | 218 |
| Usages of simplified objects | 17 | 0 | 0 | 17 |
| SELECT/OPEN CURSOR tanpa ORDER BY | 0 | 0 | 83 | 83 |
| **Total** | **28** | **170** | **120** | **318** |

Syntax check menghasilkan **0 error dan 17 warning** (tambahan 5 warning konvensi `_TOP` pada `ZPPI_SR_PROCESS_TOP` baris 1050+ untuk event `AT SELECTION-SCREEN ON VALUE-REQUEST`). Pemanggilan `/nZPP001` (tanpa eksekusi `F8`) merender selection screen `1000` dengan normal dan 0 short dump baru pada `SNAP` (`UZEIT` terakhir sebelum uji tetap `151849`). Pada ATC, temuan `Prerequisites for the test` turun dari `1` menjadi `0`, dan `Field length extensions` P2 bertambah 1 (`Offset/Length-Access` `ATWRT` dari 6 ke 7), sementara rincian **28 P1** tetap identik (`CUOBN` 9×, `MATNR` 2×, `BAPI_OBJCL_CHANGE` 9×, `BAPI_GOODSMVT_CREATE` 7×, `BAPI_PROCORDCONF_CREATE_TT` 1×).

[Ekspor ATC resmi 318 temuan](../outputs/ZPP001_OFFICIAL_ATC_ADB130_20261214.xlsx) · [Statistik ATC resmi](../outputs/ZPP001_OFFICIAL_ATC_STATS_ADB130_20261214.png) · [Bukti syntax resmi](../outputs/ZPP001_OFFICIAL_SYNTAX_ADB130_20261214.png) · [Bukti selection screen](../outputs/ZPP001_OFFICIAL_SELSCREEN_ADB130_20261214.png)

## Update 2026-12-16 — Remediasi P1 ZPP001 (`0 P1`), Port `ZSPO1`, & Data Mapping W4 di ADB 130

Atas arahan Baginda, seluruh blocker ABAP pada paket resmi `$ZPP001` telah diperbaiki lewat [script build abapGit remediated](../scripts/build_zpp001_remediated_abapgit.py) dan diimpor via [paket ZIP remediated](../outputs/ZPP001_OFFICIAL_REMEDIATED_ABAPGIT_20261216.zip) setelah menyimpan [backup main](../outputs/ZPPI_SR_PROCESS_ADB130_before_p1_remediation_20261216.abap), [backup TOP](../outputs/ZPPI_SR_PROCESS_TOP_ADB130_before_p1_remediation_20261216.abap), dan [backup F01](../outputs/ZPPI_SR_PROCESS_F01_ADB130_before_p1_remediation_20261216.abap).

| Komponen | Hasil verifikasi 16 Des 2026 di ADB 130 |
|---|---|
| `ZPPI_SR_PROCESS_F01` (16.608 baris) | **28 P1 ATC → 0 P1**: 9× `BAPI_OBJCL_CHANGE` (`OBJECTKEY_LONG`), 10× `BAPI2017_GM_ITEM_CREATE` (`MATERIAL_LONG`, termasuk `L10920`), 17× `#EC CI_USAGE_OK[2438131]`, plus fix S/4 `MCH1` enqueue offset dinamis (`LV_GARG_OFF`) & `V_PESAN(150)` di `CHECKING_LOCK_MATNR`. |
| ATC `S4HANA_READINESS` (`ZPPI_SR_PROCESS`) | **0 P1 / 170 P2 / 111 P3 = 281 temuan** (turun dari 318 temuan; P2 `Field length extensions` 170, P3 `Field length extensions` 28 & `ORDER BY` 83). [Statistik ATC 0 P1](../outputs/ZPP001_OFFICIAL_REMEDIATED_ATC_STATS_ADB130_20261216.png) |
| SE38 Syntax Check | `ZPPI_SR_PROCESS`: **0 error, 17 warning** ([bukti syntax](../outputs/ZPP001_OFFICIAL_REMEDIATED_SYNTAX_ADB130_20261216.png)). `SAPLZSPO1`: **0 error, 1 warning** (`LZSPO1F01:390` legacy `P_TEXT-TEXTZEILE`) ([bukti syntax ZSPO1](../outputs/SAPLZSPO1_SYNTAX_ADB130_20261216.png)). |
| `FUGR ZSPO1` / `ZPOPUP_TO_CONFIRM` | Aktif di `$ZPP001` (`D020S` `0500/0600/0700` `TYPE='M'`, CUA `POPU`/`CANC`/`000`, `LZSPO1U01` 200 baris dengan `BUTTON_3 = 'Normal'(200)`). Smoke test `SE37`: tombol `Normal` tampil dan klik menghasilkan **`ANSWER = 'A'`** (uji `JOIN` → `'2'`). [Modal `0500`](../outputs/ZPOPUP_TO_CONFIRM_TEST_ADB130_20261216.png) · [Hasil `ANSWER='A'`](../outputs/ZPOPUP_TO_CONFIRM_RESULT_ADB130_20261216.png) |
| Tabel mapping W4 via `ZPPR_ZPP001_LOAD_MAP` | Wrapper ABAP 7.31 (`$ZPP001`) memanggil `CL_GUI_FRONTEND_SERVICES=>FILE_OPEN_DIALOG` + `GUI_UPLOAD` + `Z_POC_CUST_LOAD` (`IV_TEST='X'` lalu `'N'`). Readback ADB 130: `ZTMAP_MATRECYCLE` **40 baris** ([TSV](../outputs/ZTMAP_MATRECYCLE_TRD_RSRPI_20261216.tsv)) dan `ZTMAP_SLOCRR` **1.273 baris** ([TSV](../outputs/ZTMAP_SLOCRR_TRQ_1000_2000_20261216.tsv)). |
| Repository, layar `1000` & `SNAP` | `TADIR` `$ZPP001`: 7 objek; `DWINACTIV`: **0 baris** untuk `$ZPP001` (`*_ECC6` `$TMP` tetap utuh). `/nZPP001` layar `1000` (tanpa `F8`) normal ([bukti screen 1000](../outputs/ZPP001_SCREEN1000_ADB130_20261216.png)); `SNAP` `0` dump baru (`UNAME='TRSTABAP'` sejak `20210107` = 0). |

Sisa prasyarat di luar perbaikan ABAP inti ini sebelum uji posting `F8`:
- `ZMMR_LABELROL` belum ada di ADB (`TRDIR` 0 baris, dipanggil di `TOP:1547` hanya bila tombol Print Label dijalankan — scope terpisah).
- Kesiapan data uji PP untuk posting `F8`: `MCHB` `JRAANI` di ADB 130 sudah memiliki stok batch uji (`2000/F005` `POCD4J0001` `3000.000`) dan `MARA` `R-SRP-I` aktif, namun kolom `AFPO-LGORT` pada order `SRAANI` (`DWERK='2000'`, mis. `100000000021`/`E20000900010`) masih kosong.
- Koreksi teknis atas analisa Pak Yuda (ZPP003P & ZPP001) pada bagian *Verifikasi lanjutan atas permintaan Pak Yuda* di atas tetap berlaku, dengan pembaruan bahwa blocker ATC P1 dan dependensi `ZSPO1`/mapping ZPP001 kini sudah tuntas.
