# Analisa live ADB 130 untuk ZPP001

| Atribut | Isi |
|---|---|
| Tanggal | 14 Desember 2026 |
| Modul | PP-PI / IS-MILL, W4 Slitting |
| Objek | ZPP001 / ZPPI_SR_PROCESS, inti |
| Server | MCP SAP `S4-HANA`, SID ADB, target client 130. S4CORE 104 SP03, SAP_BASIS 754 SP03. |
| Metode | Baca repository, source, DDIC, dan mapping. Diff terhadap snapshot ECC Alfa 24 Nov 2026. |
| Status | **Belum siap uji end-to-end.** Source ditemukan, paket eksekusi dan dependency belum lengkap. |

## 1. Source ADB dan asal salinan

| Objek ADB | TRDIR-SUBC | Baris ADB/ECC | Selisih terhadap snapshot ECC |
|---|---|---:|---|
| `ZPPI_SR_PROCESS_ECC6` | `1` (executable) | 34/34 | Dua referensi include diberi suffix `_ECC6`. Lima baris berubah kapitalisasi keyword/identifier. |
| `ZPPI_SR_PROCESS_TOP_ECC6` | `1` (executable) | 1.585/1.585 | Isi sama setelah mengabaikan spasi akhir baris. Deklarasi di baris 17 masih `REPORT ZPPI_SR_PROCESS`. Tipe objek TOP perlu dibereskan saat port. |
| `ZPPI_SR_PROCESS_F01_ECC6` | `I` (include) | 16.605/16.605 | Satu perubahan kapitalisasi komentar di baris 12.364. |

Tiga entri ada di `TADIR` sebagai `R3TR PROG`, paket `$TMP`, `SRCSYSTEM = ADB`. Tanggal buat dan ubah di `TRDIR` sama-sama `20201231`. Query `VRSD` dengan prefix nama program mengembalikan 0 entri. Diff menunjukkan source salinan sepadan dengan snapshot Alfa di luar penamaan include dan kapitalisasi. Tanggal repository belum bisa dipakai untuk menyimpulkan kapan salinan dibuat, oleh siapa di luar akun teknis, atau alat yang membentuknya. Contohnya, F01 memuat komentar perubahan bertanggal 19 Mei 2021.

Tidak ditemukan nama program asli `ZPPI_SR_PROCESS` di `TRDIR`, entri `ZPP001*` di `TSTC`, maupun dynpro `ZPPI_SR_PROCESS*` di `D020S`. Query prefix di `D010INC` juga kosong, walau referensi include terlihat di source. Status CUA dan text pool belum dicek langsung. Source pembanding dan cakupan layar tercatat dalam [rencana port 7 Des](2026-12-07_RENCANA_PORT_ZPP001_ZPPI_SR_PROCESS.md).

## 2. Dependency yang menghambat uji

| Area | Bukti live | Implikasi |
|---|---|---|
| DDIC | `DD02L` aktif tidak menemukan `ZHEADER`, `ZCHAR00`, `ZINPUT00`, `ZORDER00`, `ZSCHAR_INT`, atau `ZZ01`. | Lengkapi struktur yang dipakai. Putuskan perlakuan deklarasi `ZZ01` saat port. |
| Mapping | `ZTMAP_SLOCRR` dan `ZTMAP_MATRECYCLE` punya definisi aktif, tanpa entri TADIR dalam query. Baca kedua tabel untuk `MANDT = 130` menghasilkan 0 baris. | Siapkan data plant/prodline W4 untuk storage location dan skenario recycle/scrap. |
| Tabel lain dan lock | `ZMRTYB`, `ZCORER`, `ZTMAP_SLOC_JR_GR` terdaftar aktif di DDIC. `ZMRTYB` dan `ZCORER` tidak ditemukan di TADIR. `ZTLOCK` dan `EZGR` ada di `$TMP`. `ENQUEUE_EZGR` dan `DEQUEUE_EZGR` ada di TFDIR. | Rekonsiliasi paket dan objek transport. Untuk mapping `ZTMAP_SLOC_JR_GR`, penyiapan data mengikuti scope ZPP001N. |
| Popup dan label | `ZPOPUP_TO_CONFIRM` tidak ditemukan di TFDIR, `ZSPO1` tidak ditemukan di TADIR, dan `ZMMR_LABELROL` tidak ditemukan di TRDIR. | Lengkapi jalur popup. Sepakati apakah skenario cetak label ikut W4. |
| AUFK | `AUFK` dan `INCL_EEW_AUFK_PS` aktif. Pembacaan struktur berhasil, masing-masing menampilkan 150 dan 23 field. | Cek syntax program tetap diperlukan untuk menutup temuan lama tentang JOIN AUFK. |
| API dan reversal | BAPI GI/GR, cancellation, release, confirmation, TECO, serta `STATUS_CHANGE_INTERN` ditemukan di TFDIR. `CORS` dan dynpro SAPLCORU 5100/5150 ditemukan. | Uji BDC CORS dan pembatalan TECO dengan order gabungan. Keberadaan FM/layar belum menguji perilaku. |

## 3. Implikasi kode dan langkah Budi

- `VBUP` tidak ditemukan di tiga source yang dibaca langsung dari ADB. Temuan penggantian `VBUP` tidak masuk backlog ZPP001 inti berdasarkan baseline ini.
- Pembatalan mencari header material di `MKPF` dan item di `MSEG`. Uji dokumen multi-item dan hubungan reversal. F01 juga memakai `STATUS_CHANGE_INTERN` untuk cabut TECO serta menulis `ZCORER` pada lepas core. Uji kegagalan parsial dan retry supaya GI/GR atau reversal tidak tercatat ganda. [Review source 14 Des](2026-12-14_REVIEW_S4_ZPP003P_ZPP001.md)
- Urutan siap uji: konfirmasi cakupan inti dan label dengan William, rekonsiliasi DDIC/paket dan data mapping, siapkan program beserta dynpro/CUA/text pool, lalu syntax check dan ATC. Setelah itu, bandingkan output ECC dan ADB untuk GI 261, GR 101/531, confirmation, TECO, dan pembatalan.
- Gunakan data uji ADB 130. Pemeriksaan ini read-only. **Syntax check, ATC, dan uji posting belum dijalankan.** Tanggal siap uji menunggu prasyarat objek dan mapping serta jadwal tim.

## Bukti

Panggilan live pada 14 Des 2026: `CVERS`, `T000`, `TSTC`, `TRDIR`, `TADIR`, `VRSD`, `D020S`, `D010INC`, `DD02L`, `TFDIR`, pembacaan struktur AUFK dan append, serta probe maximum tiga baris pada kedua tabel mapping. Source lengkap tiga objek dibaca via `read_program` dan dibandingkan baris per baris tanpa spasi akhir. Source mentah tetap di SAP dan snapshot pembanding tetap di `src/alfa_20261124/`.
