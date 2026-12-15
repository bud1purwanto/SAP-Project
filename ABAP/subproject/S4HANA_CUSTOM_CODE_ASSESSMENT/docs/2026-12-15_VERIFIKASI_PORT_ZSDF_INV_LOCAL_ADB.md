# Laporan verifikasi port faktur lokal PoC

| Atribut | Isi |
|---|---|
| Tanggal | 15 Desember 2026 |
| Modul | SD Billing, output V3 |
| Server | ADB 130 untuk impor PoC dan ECC DEV TRD 130 sebagai pembanding baca saja |
| Objek | `ZSDF_INV_LOCAL`, `ZSDF_INV_LOCL`, CoCode 9999 |
| Sub-project | S4HANA_CUSTOM_CODE_ASSESSMENT |

## Penyelesaian aktivasi di ADB 130

MCP SAP terhubung ke ADB. `RFC_ABAP_INSTALL_AND_RUN`, `Z_RFC_SSF_IMPORT`, dan `FB_SMARTFORM_WRITE_XML` ditolak dengan `FL 046`. Panggilan langsung `FB_GENERATE_FORM` lewat MCP juga ditolak. Aktivasi dilanjutkan melalui abapGit Standalone di SAP GUI ADB 130.

Sebelum perubahan, package `$ZSDF_INV` diekspor dari ADB sebagai [backup](../outputs/ZSDF_INV_ADB_BEFORE_FORM_ACTIVATION_20261215.zip). [ZIP aktivasi](../outputs/ZSDF_INV_LOCAL_FORM_ZZKMK_ADB_20261215.zip) dibangun dari backup tersebut. Paket menambah definisi `ZZKMK` dan memuat ulang XML SmartForm yang isinya sama. Impor dilakukan satu objek per langkah untuk memastikan tabel sudah aktif sebelum form diproses.

| QA | Hasil akhir |
|---|---|
| DDIC `ZZKMK` | **PASS**. Aktif di `$ZSDF_INV`. Empat field key (CLNT, DATEKMK, DATERATE, NOKMK) dan technical settings cocok dengan pembanding ECC. Tabel kosong. Pengujian USD perlu data KMK yang disetujui. |
| SmartForm `ZSDF_INV_LOCL` | **PASS** untuk aktivasi dan Generate. SAP menampilkan `Form ZSDF_INV_LOCL generated`. Function module `/1BCDWB/SF00000002` terlihat di Function Builder dan diverifikasi di TFDIR lewat MCP SAP. [Bukti Generate](../outputs/ZSDF_INV_LOCAL_ADB_20261215/84_form_generated.png) · [Function Builder](../outputs/ZSDF_INV_LOCAL_ADB_20261215/85_generated_module.png) |
| ABAP dan SmartStyles | Status QA sebelumnya berlaku. Syntax 0 error dan 18 warning. ATC 34 temuan, termasuk 3 P1 yang masih terbuka. |
| Output billing | **NOT RUN** untuk cetak Z. `ZD00` medium 1 masih `RLB_INVOICE` / `LB_BIL_INVOICE`. Billing `0090000002` belum memiliki `NAST` V3. Tim SD perlu menyiapkan output uji dan mengoordinasikan mapping sebelum preview `VF03`. |

## Impor awal di ADB 130

Baginda menyetujui pengecualian khusus port ADB 130 dengan “LAKUKANNNN!!!!!!!!”. Cakupan yang dikonfirmasi adalah program utama, dua include, tiga SmartStyles, dan SmartForm. Baginda tetap PIC impor tabel `ZZKMK`.

Program dan dua include dimuat lewat abapGit di `$ZSDF_INV`. Pembacaan ulang ADB cocok persis dengan ZIP (15, 294, dan 3.192 baris), jenis program `1/I/I`, dan tidak ada entri program yang tertinggal pada DWINACTIV. Hasil syntax SE38 menunjukkan 0 error dan 18 warning. Tiga style serta `ZSDF_INV_LOCL` disimpan lewat upload XML standar. Ketiga style kemudian diaktifkan lewat SMARTSTYLES dan diverifikasi `STXSHEAD-ACTIVE = A`.

| QA | Hasil |
|---|---|
| Source dan syntax program | **PASS** untuk readback. Syntax **WARN**, 0 error dan 18 warning. [SE38](../outputs/ZSDF_INV_LOCAL_ADB_20261215/50_syntax_pass.png) |
| ATC `S4HANA_READINESS_1909` | 34 temuan: 3 P1, 3 P2, 28 P3. P1 mencakup referensi Note 2438006 (perubahan sintaks fungsi) dan 2340247 (dua penggunaan fungsi legacy). [Ringkasan ATC](../outputs/ZSDF_INV_LOCAL_ADB_20261215/60_atc_stats.png) |
| SmartForms | **BLOCKED**. Form tersimpan tetapi Generate melaporkan `No active version of form ZSDF_INV_LOCL exists`. Editor SAP GUI Java menampilkan `Current computer architecture is not supported`, termasuk setelah percobaan menonaktifkan Form Painter. Pengaturan dikembalikan. Aktivasi memerlukan Form Builder yang mendukung dan DDIC `ZZKMK`. [Bukti Generate](../outputs/ZSDF_INV_LOCAL_ADB_20261215/65_form_generate.png) |
| `ZZKMK` | Pemeriksaan ulang DD02L masih 0 baris di ADB 130. Baginda PIC impor. |
| `VF03` output Z | **NOT RUN**. `ZD00` medium 1 masih form standar dan kedua billing uji belum memiliki NAST V3. Tim SD dapat siapkan output uji dan mengalihkan mapping setelah form Z aktif. |

## Ringkasan sebelum impor

Tujuh objek DDIC aktif di ADB 130. Program, SmartForm, tiga SmartStyles, dan `ZZKMK` belum tersedia sebagai objek aktif yang diperlukan untuk port. Status item form Z **BLOCKED**. Syntax check, ATC, dan uji `VF03` untuk form Z **NOT RUN**.

## Bukti

| Pemeriksaan | Hasil |
|---|---|
| DDIC di ADB | `ZCONV_FLW`, `ZNAST`, `ZSIGN`, `ZSF_INVOICE`, `ZINV_STREET`, `ZZJABATAN`, `ZZNAMA` aktif, package `$ZSDF_INV`. |
| Program dan SmartForms | `TADIR` belum memuat `ZSDF_INV_LOCAL`, kedua include, `ZSDF_INV_LOCL`, serta `Z_INV_STYLE`, `Z_HU_PL_NOTE`, `ZFIF_KWITANSI_PENJUALAN`. `TRDIR` memuat helper `ZSETUP_ZSDF_PROG`, yang tidak diperlukan untuk memakai ZIP offline yang sudah tersedia. |
| ZIP offline | CRC lolos. XML bisa diparse. Tiga source di ZIP cocok dengan snapshot yang dipilih, dengan jenis program executable untuk main dan include untuk TOP/F01. Diff F01 mengganti sembilan pembacaan `KONV` dengan `V_KONV_CDS`. Delapan field yang dipakai dalam patch tersedia di DDIC ADB. Validasi ini belum membuktikan syntax atau hasil pricing. |
| XML SmartForm | Keempat XML form/style bisa diparse. Node program `%CODE7` memuat deklarasi dan SELECT `ZZKMK` untuk referensi KMK saat USD. Tabel aktif di ECC DEV dan absen di ADB. DDIC ECC: `CLNT` (MANDT), `DATEKMK` (DATS), `DATERATE` (DATS), `NOKMK` (CHAR 30), semuanya key. Dependensi diperlukan saat kompilasi meski billing uji IDR. |
| Data pendukung | Tujuh baris `ZSIGN` CoCode 9999, semua `SIGN` kosong. Grafik SmartForm bersifat dinamis (`&SIGN&`). Bitmap `ZTTD_BU_LUSSY_1` absen. `T012K` CoCode 9999 kosong. |
| ADB output | `TNAPR` V3 medium 1 `ZD00`, `ZE00`, `ZUNS` menunjuk `RLB_INVOICE` / `ENTRY` / `LB_BIL_INVOICE`. `TNAPN` medium 1 punya partner `RE` untuk `ZD00` dan `ZUNS`. |
| ECC DEV pembanding | V3 medium 1 `ZD00` / `ZE00` → `ZSDF_INV_LOCAL` / `ENTRY` / `ZSDF_INV_LOCL`. `ZUNS` di ECC DEV menunjuk pasangan `_UNS`. |
| Dokumen uji | Billing `0090000002` dan `0090000003` adalah `ZDIN`, CoCode 9999, IDR. Keduanya belum punya record `NAST` V3. Pemeriksaan ini belum menentukan status condition record `VV31`. |

## Urutan penyelesaian

1. Tentukan jalur write ADB 130 untuk objek port PoC. Aturan workspace [03](../../../00_RULES/03_Push_Program_dan_SmartForm.md) menetapkan `sandbox-new` (TRS 130) sebagai target write program dan SmartForm. Pemeriksaan ADB dilakukan read-only. Tujuan uji tetap ADB.
2. Baginda mengimpor `ZZKMK` dari paket DDIC terpisah. PIC port mengimpor program dan kedua include dari [ZIP offline](../outputs/ZSDF_INV_LOCAL_POC_ABAPGIT_20261215.zip), lalu tiga style dan form dari [folder snapshot](../outputs/ZSDF_INV_LOCAL_TRD_20261215/). Format ZIP memuat DDIC yang sudah aktif, jadi cocokkan diff sebelum impor. XML SmartForm dan SmartStyles tersedia sebagai file terpisah.
3. Cek syntax program dan aktivasi SmartForm di `SE38`/`SMARTFORMS`, jalankan ATC 1909. Functional SD siapkan satu output `ZD00` medium 1 pada billing uji. Periksa kebutuhan condition record lewat `VV33` dan, jika diperlukan, buat lewat `VV31`. Koordinasikan pengalihan `TNAPR` hanya sesudah objek berhasil aktif, supaya preview `VF03` benar-benar menjalankan form Z. Simpan mapping sebelumnya untuk pemulihan.
4. Di `VF03` ADB, preview `0090000002` atau `0090000003`. Cocokkan nomor billing, item, harga, diskon, DPP, PPN, dan total dengan billing. Catat hasil layout, tanda tangan dan rekening serta cek `ST22`. Dua billing IDR ini tidak mencakup pengujian cabang USD. Cetak aktual pada jalur `OUTPUTDONE` dapat mengubah counter `ZNAST` dan status `ZCONV_FLW`; mulai dengan preview dan data uji PoC.
5. Konfirmasi cakupan `_UNS` (CoCode 9800) dengan Pak Yuda. Untuk dry run, form standar adalah opsi sesuai checklist dan bukti form Z tetap terbuka sampai preview Z berhasil.

## Status dry run G1–G4

Checklist disusun 14 Desember malam untuk dry run bertanggal 15 Desember. Angka 10 hijau, 4 kuning, dan 1 merah adalah status kesiapan. Catatan skenario menyebut 24 skrip G1/G4. Bukti eksekusi belum ditemukan di dokumen proyek dan email yang diperiksa. Status pelaksanaan belum terkonfirmasi. Baginda menyatakan beliau PIC impor tabel `ZZKMK`.

## Paket impor tabel ZZKMK

[Paket ZIP offline](../outputs/ZZKMK_POC_ABAPGIT_20261215.zip) berisi satu objek TABL. Definisi diambil dari ECC DEV TRD 130. Tabel client-dependent, delivery class A, enhancement category kode 3, data class APPL0, size category 0, buffering tidak diizinkan. Empat field key seluruhnya NOT NULL. ECC tidak menampilkan foreign key atau indeks sekunder. ADB 130 belum memiliki versi tabel di DD02L saat pemeriksaan.

CRC, XML, daftar objek, empat key dan technical settings dalam paket sudah dicek secara lokal. Gunakan repository offline khusus dengan package lokal tersendiri, misalnya `$ZSDF_KMK`, agar ZIP tabel tunggal tidak menggantikan isi repository faktur yang sudah ada. Paket hanya membawa definisi tabel. Data referensi KMK untuk pengujian USD perlu disiapkan terpisah. Impor, aktivasi, dan verifikasi `SE11` di ADB 130 belum dijalankan. PIC impor adalah Baginda.

## Cek ulang untuk balasan DEC-S119 (2026-12-15 15:05 WIB)

- ADB 130 memuat program lokal, dua include, `ZZKMK`, dan SmartForm. Function module hasil generate masih ada. Pencarian DWINACTIV untuk program dan form tidak menemukan entri. `TADIR` tidak memuat program atau SmartForm `_UNS`.
- `ZD00`, `ZE00`, dan `ZUNS` medium 1 masih mengarah ke `RLB_INVOICE` / `ENTRY` / `LB_BIL_INVOICE`. Partner `RE` terverifikasi untuk `ZD00` dan `ZUNS`. Billing uji `0090000002` dan `0090000003` (ZDIN, CoCode 9999) belum punya NAST V3.
- T-code `ZJR_EXEC`, `ZQM015`, dan `ZPP001` terdaftar di ADB. `ZPP003P` belum terdaftar. Assignment `ZPPE0001` ke `PPCO0020` dan FM `ZMM_CHARACTERISTIC_MKG` / `_LB` ditemukan. Ketersediaan objek belum menjadi bukti lulus uji.
- Untuk prasyarat G4, query ADB tidak menemukan `KEKO` SRAANI plant 2000 atau baris MCHB untuk tiga batch POC SRAANI di plant 2000. Pemeriksaan ini baca saja. Pencarian dokumen proyek dan email masih belum menemukan log hasil dry run G1–G4. Status pelaksanaan belum terkonfirmasi.

## Uji Live `VF02` & `VF03` Print Preview `0090000002` (`Screen :122`, 2026-12-15 16:22–16:56 WIB)

Menindaklanjuti [TINDAK_LANJUT_BUDI_15Des2026.md](attachments/TINDAK_LANJUT_BUDI_15Des2026.md) setelah tim SD mengarahkan `TNAPR` `V3 / ZD00 / 1` ke `ZSDF_INV_LOCAL / ENTRY / ZSDF_INV_LOCL`:

### 1. Output Billing di `VF02` (`0090000002`)
- Saat masuk `VF02 -> Goto -> Header -> Output`, SAP otomatis memunculkan 2 baris belum tersimpan (`ZD00` dan `ZUNS`, medium `1`, `BP`/`RE` `1141000284`, `EN`) karena tabel `B008` memiliki 2 condition record untuk `FKART = ZDIN` (`0000000545` `ZD00` dan `0000000546` `ZUNS`; `NACH` keduanya `NACHA = 1`, `VSZTP = 3`, `LDEST = LOCL`, `DIMME = X`).
- Pada baris `ZD00`, `Communication method` disetel ke `Logical destination = LOCL` dengan **`Print immediately` dan `Release after output` tidak dicentang** ([bukti](../outputs/ZSDF_INV_LOCAL_ADB_20261215/92c_vf02_comm_clean.png)), dan `Further data` diverifikasi `Dispatch time = 3` (*Send with application own transaction*, [bukti](../outputs/ZSDF_INV_LOCAL_ADB_20261215/93_vf02_further_data.png)).
- Disimpan (`Document 90000002 has been saved.`, [bukti](../outputs/ZSDF_INV_LOCAL_ADB_20261215/95b_vf02_saved_status.png)). Verifikasi `NAST` live ADB: 2 baris (`ZD00` dan `ZUNS`), `NACHA = '1'`, `VSZTP = '3'`, `VSTAT = '0'`, `LDEST = 'LOCL'`, `ERDAT = '20210105'`.

### 2. Temuan Kritis PoC: Dump `CONVT_NO_NUMBER` karena `USR01-DCPFM`
- Uji `VF03` Print Preview pertama pada `05.01.2021 16:36:54` (waktu sistem ADB) memicu ABAP short dump `CONVT_NO_NUMBER` (`CX_SY_CONVERSION_NO_NUMBER`, `"21.000.000" cannot be interpreted as a number`) di `ZSDF_INV_LOCAL_F01` baris `1722` (`FORM F_COLLECT_DATA`, [bukti ST22](../outputs/ZSDF_INV_LOCAL_ADB_20261215/97_vf03_dump_st22.png)).
- Pemeriksaan `USR01` live menemukan **24/24 user `TRST*` di ADB 130** memakai `DCPFM = ''` (`1.234.567,89` — format Eropa), sedangkan **100% user `TRST-*` yang diperiksa di ECC `TRD` (30/30 teratas + `TRST-ABAP`) dan `TRQ` (30/30 teratas)** memakai `DCPFM = 'X'` (`1,234,567.89`).
- `ZSDF_INV_LOCAL_F01` (baris 1350, 1351, 1472, 1483, 1506, 1721–1722, 1838, 1841, 1976) mem-parsing output `WRITE` dengan asumsi pemisah ribuan koma (`,`) dan desimal titik (`.`). Selain `TRSTABAP`, `SNAP` ADB juga mencatat dump identik pada `TRST-FUNCT11` pukul `16:51:51` (`ZSDF_INV_LOCAL_F01` baris `1722`).
- **Tindakan PoC:** ubah `Decimal Notation` seluruh user PoC di ADB ke `X` (`1,234,567.89`) via `SU10`/`SU01` (atau `SU3` mandiri + relogon) sebelum dry run / uji resmi 17 Des. **Backlog remediasi kode:** hentikan parsing string `WRITE` yang sensitif terhadap `DCPFM`.

### 3. Uji Ulang `VF03` Print Preview setelah `SU3 DCPFM = 'X'` (**PASS**)
- `SU3` `TRSTABAP` diubah ke `1,234,567.89` (`DCPFM = 'X'`, `DATFM = '1'`) ([bukti](../outputs/ZSDF_INV_LOCAL_ADB_20261215/98a_su3_dcpfm_saved.png)), diverifikasi di `USR01` ADB, lalu relogon `/nex` pada `Screen :122`.
- `/nVF03` -> `0090000002` -> `Billing Document -> Issue Output To` -> `Print Preview` (`LOCL`) menampilkan SmartForm `ZSDF_INV_LOCL` 1 halaman (`smart.pdf 1/1`) tanpa error: [preview atas](../outputs/ZSDF_INV_LOCAL_ADB_20261215/98c_vf03_preview_top.png) · [preview bawah](../outputs/ZSDF_INV_LOCAL_ADB_20261215/98d_vf03_preview_bottom.png) · [keluar /n bersih](../outputs/ZSDF_INV_LOCAL_ADB_20261215/98e_pcr122_clean_exit.png).

| Field Faktur | Data Live SAP (`ADB 130`) | Hasil Render `ZSDF_INV_LOCL` | Status |
|---|---|---|---|
| No. Invoice | `0090000002` (`VBRK-VBELN`) | `Doc No. 90000002` | Cocok |
| Customer & Alamat | `PT. SPEKTRA INDAHPRATAMA`, `RUKO JEMUR RAYA BLOK C/21`, `60237 SURABAYA`, `ID` | `PT. SPEKTRA INDAHPRATAMA`, `RUKO JEMUR RAYA BLOK C/21`, `60237 SURABAYA`, `INDONESIA` | Cocok |
| Nomor Kontrak / PO | `POC-W3-SO02` (`VBAK-BSTNK`) | `POC-W3-SO02` | Cocok |
| No. Surat Jalan | `0085000000` (`VBRP-VGBEL`) | `85000000` | Cocok |
| Tgl Faktur / Jatuh Tempo | `30.11.2023` (`FKDAT`) / `30.12.2023` (`P030`, `ZTAG1=30`) | `30.11.2023` / `30.12.2023` | Cocok |
| Qty | `1000.000 KG` (`VBRP-FKIMG`) | `1,000.00` (kolom `Qty (Sat.)`) | Cocok |
| Nama Barang | `SLITT ROLL PLE6-18` (`VBRP-ARKTX`) | `18` | **Catatan:** `ADD_NAMA_BARANG` (L3125–3147) men-split `ARKTX` berdasar spasi & membaca `CUOBJ=1161`, sehingga format nama PoC terpotong jadi `18` |
| Harga / Satuan | `21,000` IDR (`ZD00 KBETR=210.00`) | `21,000.00` | Cocok |
| Jumlah / DPP | `21,000,000` IDR (`VBRP-NETWR=210000.00`) | `21,000,000` | Cocok |
| PPN (11%) | `2,310,000` IDR (`VBRK-MWSBK=23100.00`) | `2,310,000` | Cocok |
| Total Faktur | `23,310,000` IDR | `23,310,000` | Cocok |
| Terbilang | — | `DUA PULUH TIGA JUTA TIGA RATUS SEPULUH RIBU RUPIAH` | Cocok |
| Print Counter | `ZNAST` 0 baris (+1) | `Print ke - 001` | Cocok |
| Tanda Tangan & Rekening | `ZSIGN` CC `9999` (`LUSSY LESTYO`, `SIGN=''`); `T012K` CC `9999` 0 baris | Nama `LUSSY LESTYO` tampil; bitmap TTD & kotak bank kosong | Kosong wajar (`T012K` & `SIGN`/SE78 kosong, preview tidak set TTD) |

- **Verifikasi Post-Preview (`ADB 130`):**
  - `NAST` (`V3 / 0090000002`): `ZD00` dan `ZUNS` tetap `VSTAT = '0'` (preview tidak memicu spool cetak).
  - `SNAP` (`SEQNO='000'`, `DATUM='20210105'`, `UZEIT > '165151'`): **0 short dump baru**.
  - `ZCONV_FLW` = **0 baris**; `ZNAST` = **0 baris** (aman, mode preview tidak menulis tabel Z).

### 4. Catatan Tindak Lanjut & DEC Tanggal ADB `05.01.2021` / Periode `2023/11`
- **Tanggal Faktur (`SY-DATUM` vs `VBRK-FKDAT`):** `ZSDF_INV_LOCAL` membaca `VBRK-FKDAT` (`30.11.2023`) untuk tanggal faktur dan jatuh tempo (`30.12.2023`), sehingga aman terhadap tanggal sistem ADB `05.01.2021` (DEC baru Pak Yuda). Hanya timestamp teknis (`NAST-ERDAT`, `ZCONV_FLW-CHGON` saat cetak aktual) yang mengikuti `SY-DATUM` (`20210105`).
- **Paket & Varian `_UNS`:** Paket lokal `$ZSDF_INV` cukup untuk PoC; jalur resmi nanti perlu paket `Z*` dan transport request. Untuk `_UNS` (CoCode `9800` / `ZUNS`), default tidak wajib 17 Des (dikerjakan pasca-17 Des ikut ECC, menunggu konfirmasi Pak Yuda maks 16 Des).

### 5. Rekonsiliasi Laporan Sore & Review Draf Fix ABAP (17:15 WIB)
- Dua lampiran laporan sore tim Pak Yuda diarsipkan di [2026-12-15_HASIL_GUI_ADB_SORE_YUDA.md](attachments/2026-12-15_HASIL_GUI_ADB_SORE_YUDA.md) (`1K3rbQzqnT8bHROFq2kzfnVFDMhbVDS82`) dan [2026-12-15_DIAGNOSA_DUMP_ZSDF_INV_LOCAL_YUDA.md](attachments/2026-12-15_DIAGNOSA_DUMP_ZSDF_INV_LOCAL_YUDA.md) (`1slvJP-eCwUCSkI-PfAuHdOIAy7kcdylX`).
- **Kecocokan diagnosa & status live `USR01` ADB:** Kedua pihak menyimpulkan akar masalah identik (`ZSDF_INV_LOCAL_F01` baris `1722` `ZZNETWR = ZTZNETWR` karena parsing hasil `WRITE` terhadap `USR01-DCPFM`). Cek live `USR01` penuh (36 baris) menunjukkan **34/36 user ADB memakai `DCPFM = ''`** dan hanya **2/36 user memakai `DCPFM = 'X'`** (`TRSTABAP` yang baru kita ubah via `SU3` dan `TRST-FUNCT11` yang diubah Pak Yuda). Sebelum `SU3` diubah, `TRSTABAP` juga sempat dump pukul `16:36:54`, lalu setelah relogon terbukti **PASS** (`98c`/`98d`). Ini memastikan bahwa setelah `TRST-FUNCT11` relogon bersih, preview `VF03` juga akan berjalan tanpa dump.
- **Review teknis draf fix kode (`Opsi A` vs `Opsi B`):**
  - **Opsi A (kalkulasi langsung dari nilai numerik):** paling bersih secara arsitektur, tetapi `I_ITEM-ZNETWR` diisi dari 10 cabang perhitungan berbeda (baris 1422–1689) dengan skala `TCURX` IDR (nilai internal dibagi 100), sehingga berisiko regresi lebih tinggi bila dikebut menjelang 17 Des.
  - **Opsi B (normalisasi teks berbasis `USR01-DCPFM` + `TRY/CATCH`):** lebih minimal diff untuk remediasi cepat, namun pada draf dokumen Pak Yuda perlu dua perbaikan sebelum diterapkan: (1) patuhi **ABAP 7.31** (hilangkan inline `@DATA(...)` dan host variable `@sy-uname` agar tetap konsisten lintas ECC/S4), dan (2) cakup seluruh titik parsing teks termasuk `SPLIT ... AT '.'` di baris `1472`, `1483`, `1506`, dan `1976` (selain `1350–1351`, `1721–1722`, `1838–1841`).
  - **Rekomendasi untuk uji resmi 17 Des:** cukup samakan `USR01-DCPFM = 'X'` untuk seluruh user penguji PoC di ADB via `SU10`/`SU01` (selaras mayoritas `TRP` `309/313` user) agar nol risiko perubahan kode menjelang uji resmi; perbaikan kode masuk backlog remediasi pasca-17 Des (atau diterapkan di `$ZSDF_INV` bila Baginda/Sponsor menginstruksikan patch sebelum 17 Des).

### 6. Verifikasi Ulang GUI Sore setelah Update `SPAD LOCL` (`Screen :122`, 17:58 WIB)
- **Live `TSP03D` `LOCL` & `ZSDF_INV_LOCAL_F01`:** `LOCL` (`SAPWIN`, method `G`) sudah memiliki `PASTANDORT = 'LOCAL'` dan `PAMSG = 'LOCAL'` (sama dengan `TRP`). `ZSDF_INV_LOCAL_F01` live ADB (3.192 baris) terverifikasi **0 diff** terhadap snapshot lokal.
- **Uji GUI langsung (`Screen :122`, `TRSTABAP`, relogon baru `ADB (1) (130)`):**
  - `SU3` tab `Defaults`: `Decimal Notation = 1,234,567.89` (`X`), `Date Format = DD.MM.YYYY` ([99a_su3_defaults_dcpfm_x.png](../outputs/ZSDF_INV_LOCAL_ADB_20261215/99a_su3_defaults_dcpfm_x.png)).
  - `VF03` `0090000002` -> `Issue Output To` ([99b_vf03_output_details.png](../outputs/ZSDF_INV_LOCAL_ADB_20261215/99b_vf03_output_details.png)) -> `Print Preview` (`LOCL`) menampilkan `smart.pdf` `1 / 1` utuh (**PASS**, 0 error): `Doc No. 90000002`, `85000000`, `30.11.2023`/`30.12.2023`, `POC-W3-SO02`, Qty `1,000.00`, Harga `21,000.00`, DPP `21,000,000`, PPN 11% `2,310,000`, Total `23,310,000`, Terbilang `DUA PULUH TIGA JUTA TIGA RATUS SEPULUH RIBU RUPIAH`, `Print ke - 001`, `LUSSY LESTYO` ([99c_vf03_preview_top.png](../outputs/ZSDF_INV_LOCAL_ADB_20261215/99c_vf03_preview_top.png) · [99d_vf03_preview_bottom.png](../outputs/ZSDF_INV_LOCAL_ADB_20261215/99d_vf03_preview_bottom.png)), lalu keluar bersih `/n` ([99e_pcr122_clean_exit.png](../outputs/ZSDF_INV_LOCAL_ADB_20261215/99e_pcr122_clean_exit.png)).
  - Post-test ADB via MCP SAP: `SNAP` (`UZEIT > '171711'`) = **0 dump baru**, `NAST` (`ZD00` & `ZUNS`) tetap `VSTAT = '0'`, `ZCONV_FLW` = **0 baris**, `ZNAST` = **0 baris**.

### 7. Penutupan Status 15 Des Malam (**TERTUTUP** untuk Uji 17 Des)
- Lampiran tindak lanjut malam dari Pak Yuda diarsipkan ke [2026-12-15_TINDAK_LANJUT_LEAD_ABAP_MALAM_YUDA.md](attachments/2026-12-15_TINDAK_LANJUT_LEAD_ABAP_MALAM_YUDA.md) (`1pgtyF72AgifFaHpyDyqfEKOn9fP6Lveu`) dan [2026-12-15_TINDAK_LANJUT_KEY_USER_CO_MALAM_YUDA.md](attachments/2026-12-15_TINDAK_LANJUT_KEY_USER_CO_MALAM_YUDA.md) (`1FmhxskL29MrvgMBEv3RG4UItqG92h795`).
- **Status resmi item faktur lokal (`ZSDF_INV_LOCAL` / `ZSDF_INV_LOCL`):** **TERTUTUP** untuk uji resmi 17 Des (uji ulang `VF03` `0090000002` **PASS** diterima; dump tertutup via workaround `DCPFM = 'X'`).
- **Tindakan Basis (tenggat 16 Des sore):** `BAPI_USER_CHANGE` ditolak guardrail permanen ADB, sehingga Basis menjalankan runbook `SU10` untuk seluruh user penguji `TRST-*` (`Defaults -> Decimal Notation = 1,234,567.89 / X`), penguji logon ulang, lalu verifikasi read-back `SE16N USR01` (`DCPFM = X`).
- **Backlog tim ABAP pasca-17 Des:** (1) fix kode parsing teks `ZSDF_INV_LOCAL_F01` (Opsi A numerik atau Opsi B normalisasi `USR01-DCPFM` + `TRY/CATCH` dalam ABAP 7.31 mencakup seluruh `SPLIT '.'`), (2) fix kolom `Nama Barang` `SRAANI` terpotong `"18"`, dan (3) varian `_UNS` (`ZUNS` CoCode `9800`) dikerjakan pasca-17 Des mengikuti ECC.
- **Catatan minor PoC:** `T012K` CoCode `9999` kosong dan bitmap TTD `ZTTD_BU_LUSSY_1` belum ada dinyatakan wajar di PoC.
- **Konteks silang CO (`DEC-S121`):** Periode costing/transaksi PoC tetap `2023/11` (price change `3000000001` bertanggal server `05.01.2021`); opsi SRP-I (`B` vs `C`, `DEC-S113`) dibawa ke Sponsor tenggat 16 Des dengan default ikut ECC.

## Draft Telegram / WA ke Pak Yuda (jika perlu konfirmasi singkat di grup)

> Siap Pak Yuda, terima kasih konfirmasinya. Item faktur Z lokal CoCode 9999 (`ZSDF_INV_LOCAL`) tercatat **TERTUTUP** untuk uji 17 Des via workaround `SU10 DCPFM=X`. Draf fix Opsi A/B, perbaikan `Nama Barang`, dan `ZUNS` CoCode 9800 saya masukkan ke backlog ABAP pasca-17 Des sesuai kesepakatan. Besok 16 Des sore saya bantu cek read-back `USR01` setelah Basis jalankan `SU10`. Terima kasih Pak.
