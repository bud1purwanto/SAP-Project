# Lembar Go/No-Go Uji Resmi 17 Des 2026, PoC S/4HANA 1909 Trias (ADB client 130), v1.1

Status: **GO untuk uji resmi 17 Des 2026**, diputuskan Project Sponsor 16 Des 2026 (RAID DEC-S125).

Disusun 16 Des 2026 sekitar 11:10 WIB oleh agen delegasi Fable 5.2 atas pendelegasian Project Sponsor. v1.1 menggantikan v1 (16 Des pagi, draf rekomendasi). Kriteria mengikuti `PMO/KRITERIA_GO_NOGO_PoC_v1.1_APPROVED.md` (DEC-S114); nomor dan teks kriteria tidak diubah. Lembar ini tidak menulis ke SAP. Verifikasi memakai RFC baca saja ke ADB client 130 pada 16 Des dan pembacaan grup WA proyek sampai pesan 11:10 WIB.

Konteks untuk AI tim: sandbox ADB client 130, company code 9999, plant 1000 dan 2000; ECC TRP client 999 hanya dibaca; role dipakai sebagai pengganti nama.

## 0. Perubahan terhadap v1

| No | Perubahan | Dasar |
|---|---|---|
| P1 | Status lembar: dari "GO bersyarat (rekomendasi)" menjadi **GO** | DEC-S125, keputusan Project Sponsor [Fakta, Tinggi] |
| P2 | Tiga syarat v1 (backup sukses, reset data 9999, rekap dry run) berubah dari gerbang menjadi tindakan yang dikejar dan dicatat di log | DEC-S125 [Fakta, Tinggi] |
| P3 | Enam keputusan delegasi dicatat: DEC-S126 sampai DEC-S131 | Pendelegasian Sponsor 16 Des 10:42 [Fakta, Tinggi] |
| P4 | Baris 13: dari BELUM menjadi MENUNGGU BUKTI, lewat pengecualian eksplisit DEC-S127 | DEC-S127 |
| P5 | Baris 10: koreksi fakta. Draf tabel padanan 9 T-code Z ada di `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6; v1 menulis "tidak ada" | Pembacaan file 16 Des [Fakta, Tinggi] |
| P6 | Semua baris yang belum terpenuhi dan semua blocker dirujuk ke Defect dan Open Item Log | DEC-S125 |
| P7 | DEC-S132 sampai DEC-S135 (tindak lanjut ZPP003P, 11:05 s.d. 11:10) dicatat sesi PMO/AI lain dan bukan keputusan lembar ini; dampaknya ke uji dirujuk lewat OI-17D-17 dan OI-17D-35 | RAID Decision Log [Fakta, Tinggi] |

## 1. Keputusan

### 1.1 Keputusan Project Sponsor

| DEC | Keputusan | Catatan |
|---|---|---|
| DEC-S125 | Uji resmi 17 Des 2026 (G1 dan G4) = **GO**. Semua defect dan kriteria yang belum terpenuhi dicatat di Defect dan Open Item Log untuk diperbaiki. | Catatan pencatat: GO ini dibaca sebagai izin memulai uji resmi. Penilaian Go/No-Go PoC terhadap 13 kriteria tetap di SteerCo 2, 8 Jan 2027. Mohon Sponsor mengoreksi bila maksudnya berbeda. |

### 1.2 Keputusan agen delegasi Fable 5.2 (atas pendelegasian Project Sponsor 16 Des 2026)

| DEC | Butir | Keputusan | Alasan utama | Keterbalikan |
|---|---|---|---|---|
| DEC-S126 | Kriteria 10 | Baris 10 **tetap di daftar No-Go**, tanpa perubahan kriteria dan tanpa pengecualian. "(ditunda)" berarti remediasi dan uji Z-code ditunda ke jalur W7. Yang dinilai baris 10 adalah tabel padanan 9 T-code Z (padanan standar atau gap tertulis) dan 0 skenario P1 yang tidak bisa jalan dengan T-code standar. Tidak dinilai pada uji 17 Des; dinilai di SteerCo 2. Lead ABAP dan Test Lead Functional memverifikasi tabel draf paling lambat 23 Des 2026. | Ambang baris 10 mengukur dokumen, bukan kode yang sudah diremediasi, jadi tetap bisa dipenuhi. Mengeluarkannya berarti mengubah kriteria APPROVED sesudah hasil parsial ada. [Fakta, Tinggi untuk teks kriteria; Inferensi, Tinggi untuk tafsir] | Tinggi |
| DEC-S127 | Kriteria 13 dan aturan A1 | **Pengecualian eksplisit** terbatas fase PoC sandbox (uji 17 Des sampai SteerCo 2), tanpa mengubah teks kriteria. (a) Penandatangan hasil uji mengikuti DEC-S107: Lead functional non-FICO (O2C, P2P, produksi, gudang) dan Lead FICO (costing). (b) Saksi independen: Test Lead ABAP untuk skrip fungsional G1 dan G4; Test Lead Functional untuk ST-PP-07 dan uji objek Z; PM menerima lembar; AI tidak menandatangani. (c) A1 tidak menahan penilaian; hasil berlabel "Go/No-Go PoC sandbox (internal)" dan tidak sah sebagai gate masuk Explore. (d) Baris 13 dan A1 berlaku penuh untuk gate Explore dan proyek nyata. (e) Pengecualian gugur bila Sponsor menunjuk manajer pemilik proses sebelum 8 Jan 2027. | Sponsor sudah menerima deviasi ini secara sadar pada 10 Des (DEC-S107), tetapi teks baris 13 dan A1 tidak memuatnya, sehingga hasil uji tidak bisa dinilai apa pun hasilnya. [Fakta, Tinggi] | Tinggi |
| DEC-S128 | Tanggal posting | Semua penguji mengetik manual tanggal dokumen dan tanggal posting **20.11.2023** untuk transaksi uji. Stok awal dan data persiapan (561) diposting **15.11.2023**. Costing ST-PP-07 memakai estimate released (01.11.2023 sampai 30.11.2023). Tidak ada tanggal Desember 2023 dan tidak ada tanggal default sistem. | 20.11.2023 sudah dipakai Lembar Test Lead, skrip PRE-02, DEC-S71, tanggal kebutuhan reservasi (RESB BDTER), dan 22 dari 30 dokumen material 2023 di ADB. Stok masuk 15.11 mendahului konsumsi 20.11. [Fakta, Tinggi] | Tinggi |
| DEC-S129 | FIN check P03 sampai P12 | **Tidak dijalankan sebelum 22 Des 2026.** Tenggat 19 dan 22 Des dicabut, termasuk untuk company code lain di permintaan yang sama. Hasil P01 dan P02 (selisih 0) diterima sebagai sampel PoC. Lead FICO mengusulkan jadwal baru di SteerCo 2; pelaksanaan sesudah closing Desember 2026. | Tidak ada kriteria atau skrip uji yang bergantung padanya; sekitar 3,5 sampai 4 jam beban di PRD pada minggu uji; periode 12/2026 belum ditutup sehingga hasil belum final. [Fakta, Tinggi untuk durasi dan sampel; Inferensi, Tinggi untuk kesimpulan] | Tinggi |
| DEC-S130 | Status CO/FI | **Naik bersyarat** dari AMBER ke HIJAU setelah uji 17 Des, hanya bila S1 sampai S3 terbukti; bila tidak, tetap AMBER. S1: ST-PP-07 Lulus menurut Test Lead dengan lembar verifikasi Lead FICO. S2: tidak ada defect Sev1 atau Sev2 terbuka di CO/FI dari uji. S3: kalimat status "struktur sama ECC, nilai berbeda" (30.585 released; 28.768 dengan opsi B; ECC 20.977) dan langkah lanjut DEC-S124 punya pemilik dan tanggal di log. | Alasan AMBER 15 Des sudah tertutup DEC-S122 dan DEC-S124, tetapi nilai 30.585 di-release sebelum struktur opsi B terpasang. HIJAU tanpa catatan mengulang kekeliruan "sama ECC". [Fakta, Tinggi untuk urutan waktu KEKO; pernyataan Lead FICO, Sedang untuk 28.768] | Tinggi |
| DEC-S131 | Status ST-PP-07 | Perubahan dari TERTAHAN ke **SIAP UJI dibenarkan dan dipertahankan**. Penanda [CK11N] tetap: Lulus hanya ditetapkan Test Lead saat uji dengan lembar verifikasi Lead FICO. Dua koreksi skrip sebelum uji: tanggal costing 01.10.2023 menjadi 01.11.2023, dan cara eksekusi = tampil estimate released (CK11N ulang ditolak CK092). | KEKO SRAANI 2000 PPC1 01.11.2023 status FR, MBEW 30.585/KG (RFC 16 Des); Lead FICO, pemilik butir, menyatakan butir hijau dan mengirim lembar verifikasi bertanda tangan. [Fakta, Tinggi] | Tinggi |

Defect dan Open Item Log: `PMO/DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.md` dan `.xlsx`.
Tautan Drive: md https://drive.google.com/file/d/1OBKd3boIBM0Mo1HpK4qyH-DxuBxBMepQ/view ; xlsx https://drive.google.com/file/d/1idW1-UXrQeH4uhWeOoelzdJHbCoqBC6K/view

## 2. Fakta terbaru yang dipakai (16 Des sekitar 11:10 WIB)

| Fakta | Sumber | Tag |
|---|---|---|
| Backup PRE-01 masih GAGAL (error 447); belum ada konfirmasi sukses dari Lead Basis | `MUAT/LOG_PEMUATAN_ADB.md` 16 Des 09:44 s.d. 09:46; grup WA sampai pesan 11:10 | [Fakta, Tinggi] |
| Rekap dry run 15 Des belum diterima | Grup WA sampai pesan 11:10 | [Fakta, Tinggi] |
| KEKO SRAANI 2000 PPC1 01.11.2023 status FR, release X; estimate JRAANI 11/2023 dan SRAANI/JRAANI 12/2023 status KA | RFC KEKO 16 Des | [Fakta, Tinggi] |
| Estimate SRAANI released dibuat 15:47:57 jam server, estimate JRAANI opsi B 19:41:54; dengan struktur opsi B nilai SRAANI 28.768/KG | RFC KEKO; pesan Lead FICO 16 Des 09:31 | [Fakta, Tinggi untuk waktu; pernyataan Lead FICO, Sedang untuk 28.768] |
| Lead FICO mengirim lembar verifikasi CK11N ST-PP-07 yang ia tanda tangani dan mengonfirmasi 177 sisa item CO/FI tidak memblokir uji | Pesan Lead FICO 16 Des 09:31 | [Fakta, Tinggi] |
| BKPF 9999 = 34 dokumen; dokumen material 2023 = 30; MBEW berstok = 4 material (2 di plant 1000, 2 di plant 2000) | RFC 16 Des | [Fakta, Tinggi] |
| Stok JRAANI POCD4J0001 plant 2000 F005 = 0; reservasi aktif JRAANI 7 baris, 9 KG, BDTER 20.11.2023 | RFC MCHB dan RESB 16 Des | [Fakta, Tinggi] |
| Periode MM 9999 = 2023/11, periode sebelumnya 2023/10, backposting diizinkan | RFC MARV 16 Des | [Fakta, Tinggi] |
| Decimal Notation 30 user dialog = X; dump ZSDF_INV_LOCAL tertutup lewat workaround | Log 16 Des 09:42; pesan Lead Basis 09:37 | [Fakta, Tinggi] |
| Draf tabel padanan 9 T-code Z ada (8 berpadanan standar, 1 gap), belum diverifikasi | `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6 | [Fakta, Tinggi] |
| ZPP003P tersedia di ADB 130 sebagai versi pilot (paket lokal $TMP). Internal batch number assignment diaktifkan 16 Des 11:05 (TCUBN-AUTBN 0 menjadi 1, ikut ECC, DEC-S132, rollback tersedia) oleh sesi PMO/AI lain atas arahan Sponsor | `MUAT/LOG_PEMUATAN_ADB.md` 16 Des 11:01 s.d. 11:10; `KORESPONDENSI_TIM/2026-12-16_WILLIAM/TINDAK_LANJUT_WILLIAM_16Des2026.md`; RFC TADIR dan TCUBN 16 Des | [Fakta, Tinggi] |

## 3. Lembar per kriteria

Definisi status sama dengan v1: TERPENUHI, BELUM, MENUNGGU BUKTI.

| No | Kriteria (ringkas) | Status v1 | Status v1.1 | Keputusan atau catatan 16 Des | ID log |
|---|---|---|---|---|---|
| 1 | String test BS18, BS19, BS20 | BELUM | **BELUM** | Di luar uji 17 Des. Test Lead Functional menulis jadwal paling lambat 18 Des. | OI-17D-04 |
| 2 | Order combination 13 langkah, 7 titik IK, AFFW 0, ST22 0 | MENUNGGU BUKTI | **MENUNGGU BUKTI** | UT-PP-02 dan UT-PP-03 dijalankan 17 Des. | OI-17D-05 |
| 3 | Skrip unit dan string | MENUNGGU BUKTI | **MENUNGGU BUKTI** | Menurut dokumen dry run, 23 skrip Siap dan ST-PP-07 kini SIAP UJI (DEC-S131); PRE-01 bergantung backup. Rekap dry run masih ditagih. | OI-17D-06, OI-17D-02 |
| 4 | Defect | MENUNGGU BUKTI | **MENUNGGU BUKTI** | Dua defect dikenal diberi usulan Sev3; Test Lead mengonfirmasi saat triage. | OI-17D-07, DEF-17D-01, DEF-17D-02 |
| 5 | Smoke per paket G1 sampai G6 | MENUNGGU BUKTI | **MENUNGGU BUKTI** | G5 dan G6 belum dijadwalkan. | OI-17D-08, OI-17D-15 |
| 6 | Muat dan manual | BELUM | **BELUM** | 177 sisa item CO/FI tidak memblokir uji (konfirmasi Lead FICO), tetapi harus terdaftar sebagai gap tertulis. | OI-17D-09, OI-17D-26 |
| 7 | Dampak template (diff snapshot) | BELUM | **BELUM** | Bergantung backup. | OI-17D-11, OI-17D-01 |
| 8 | Data 9999 bersih sebelum uji | BELUM | **BELUM** | Dikembalikan ke Sponsor: reset setelah backup sukses, atau pengecualian dengan baseline tercatat (lihat bagian 6). | OI-17D-03 |
| 9 | Master data minimal | BELUM | **BELUM** | Estimate JRAANI opsi B sengaja KA. Bukti DU-03 sampai DU-10 belum ada. | OI-17D-12, OI-17D-21 |
| 10 | Custom code (ditunda): padanan Z-code | BELUM | **BELUM** | DEC-S126: tetap di daftar No-Go; verifikasi tabel draf paling lambat 23 Des. ZPP003P versi pilot sudah ada di ADB (16 Des). | OI-17D-10, OI-17D-17, OI-17D-35 |
| 11 | Performa (indikatif) | BELUM | **BELUM** | Indikatif, tidak memblokir. Lead Basis mengukur saat uji. | OI-17D-16 |
| 12 | Gerbang keputusan | TERPENUHI | **TERPENUHI** | Cek baris DEC-S25 rev.1 masih terbuka sebagai administrasi. | OI-17D-32 |
| 13 | Persetujuan (penandatangan) | BELUM | **MENUNGGU BUKTI** | DEC-S127: penandatangan DEC-S107 dengan saksi independen; lembar ditandatangani sesudah uji. Manajer pemilik proses wajib sebelum gate Explore. | OI-17D-13, OI-17D-14 |

## 4. Ringkasan

| Status | v1 | v1.1 | Baris (v1.1) |
|---|---|---|---|
| TERPENUHI | 1 | 1 | 12 |
| MENUNGGU BUKTI | 4 | 5 | 2, 3, 4, 5, 13 |
| BELUM | 8 | 7 | 1, 6, 7, 8, 9, 10, 11 |
| Total | 13 | 13 | |

Uji tetap GO walau 7 baris BELUM. Sebagian besar BELUM berarti bukti belum ada, bukan bukti kegagalan; uji 17 Des menghasilkan bukti untuk baris 2 sampai 5 dan 13. Bila dinilai hari ini terhadap aturan keputusan v1.1, PoC setara No-Go karena baris 1, 6, 7, 8, 9, dan 10 masuk daftar No-Go. Penilaian itu baru dilakukan di SteerCo 2. [Fakta, Tinggi untuk hitungan; Inferensi, Sedang untuk "setara No-Go"]

## 5. Blocker v1 dan nasibnya

| Blocker v1 | Nasib di v1.1 | ID log | Pemilik (role) | Tenggat |
|---|---|---|---|---|
| B1 Backup PRE-01 gagal | Tidak lagi menahan uji (DEC-S125). Menjadi risiko No 36 dengan mitigasi. | OI-17D-01, OI-17D-23 | Lead Basis | 16 Des, sebelum jam mulai uji |
| B2 Rekap dry run belum diterima | Tetap ditagih hari ini | OI-17D-02 | Test Lead Functional; Test Lead ABAP | 16 Des |
| B3 Data 9999 belum bersih | Dikembalikan ke Sponsor (bagian 6) | OI-17D-03 | Lead Basis; Project Sponsor | 17 Des pagi (baseline); 18 Des (keputusan) |
| B4 Penandatangan manajer belum ada | Diselesaikan untuk PoC sandbox lewat DEC-S127 | OI-17D-13, OI-17D-14 | Project Sponsor | Sebelum gate Explore |
| B5 Tabel padanan dan gap muat | DEC-S126; verifikasi dan daftar gap 23 Des | OI-17D-10, OI-17D-09 | Lead ABAP; Lead FICO; Test Lead Functional | 23 Des |
| B6 Verifikasi ST-PP-07 | Lembar verifikasi sudah dikirim Lead FICO; penilaian saat uji (DEC-S131) | OI-17D-15, OI-17D-19 | Lead FICO; Test Lead Functional | 17 Des |

## 6. Yang dikembalikan ke Project Sponsor

Butir di bawah berada di luar empat hal yang didelegasikan, atau sulit dibalik tanpa backup. Agen delegasi tidak memutuskannya.

| No | Butir | Opsi | Rekomendasi |
|---|---|---|---|
| R1 | Kriteria 8: data 9999 harus nol sebelum uji, faktanya 34 dokumen FI, 30 dokumen material, 4 material berstok | (A) Reset DEC-S58 opsi A setelah backup sukses. (B) DEC pengecualian: baseline tercatat menjadi titik awal; ambang "setelah uji 0 duplikat, 0 yatim" tetap dinilai. | (B) untuk uji 17 Des. Reset OBR1 tanpa backup tidak bisa dibalik, dan data yang ada (order uji, billing 0090000002, estimate released) justru dibutuhkan skrip. [Inferensi, Sedang] |
| R2 | Mode aman bila backup belum sukses saat jam mulai | Lihat mitigasi Risk No 36: skrip baca dulu, skrip tulis terakhir, reset PRE-01 tidak dijalankan tanpa backup | Setujui sebagai aturan pelaksanaan. Ini saran, bukan syarat GO. |
| R3 | Tafsir cakupan DEC-S125 | GO = izin memulai uji resmi; Go/No-Go PoC tetap di SteerCo 2 | Konfirmasi tafsir ini. |
| R4 | Perluasan DEC-S129 ke company code lain | Ikut ditunda, atau tetap 22 Des | Ikut ditunda; alasannya sama dan beban PRD lebih besar. |
| R5 | Blok verifikasi di file Kriteria v1.1 APPROVED masih kosong | Sponsor mengisi tanda tangan dan konfirmasi A3 | Isi sebelum SteerCo 1 (OI-17D-29). |

## 7. Aturan pelaksanaan 17 Des

1. Tanggal dokumen dan tanggal posting: 20.11.2023, diketik manual. Stok awal 561: 15.11.2023. (DEC-S128)
2. ST-PP-07: tampil estimate released SRAANI 2000 PPC1 01.11.2023 dan read-back KEKO; nilai acuan 30.585 IDR/KG; selisih terhadap ECC 20.977 bukan alasan Gagal (DEC-S124); jangan release ulang.
3. Setiap temuan masuk Defect dan Open Item Log pada hari yang sama; Test Lead menetapkan severity saat triage.
4. Penguji logon ulang sebelum uji cetak faktur ZD00 (DEC-S123).
5. Bila backup belum sukses saat jam mulai: jalankan skrip tampil lebih dulu, skrip tulis paling akhir, catat nomor dokumen dan cara membatalkannya, dan jangan jalankan reset PRE-01. [Saran agen delegasi, menunggu konfirmasi R2]
6. Test Lead menjalankan atau menyaksikan setiap skrip dan memaraf hasilnya. AI hanya mendampingi.
7. Nomor batch internal sudah aktif sejak 16 Des 11:05 (DEC-S132, OI-17D-35). Penguji tetap mengisi batch manual sesuai skrip dan mencatat bila muncul batch otomatis yang tidak diharapkan (Risk 38).
8. Sampai backup sukses, perubahan config lain di ADB dibatasi pada yang dibutuhkan skrip uji, dengan rollback tercatat. [Saran agen delegasi]

## 8. Tabel klaim

| Klaim | Tag bukti | Keyakinan |
|---|---|---|
| Uji resmi 17 Des GO atas keputusan Project Sponsor | Fakta (DEC-S125) | Tinggi |
| Uji berjalan tanpa titik pemulihan bila backup belum sukses | Fakta (log DBACOCKPIT 16 Des) plus Inferensi | Tinggi |
| Perubahan status ST-PP-07 ke SIAP UJI didukung bukti sistem dan pernyataan pemilik butir | Fakta (RFC KEKO, MBEW; pesan Lead FICO) | Tinggi |
| Nilai released 30.585 belum memuat struktur opsi B | Fakta (urutan waktu KEKO) plus pernyataan Lead FICO | Sedang sampai Tinggi |
| Baris 10 bisa dipenuhi tanpa remediasi kode | Inferensi dari teks kriteria | Tinggi |
| Pengecualian baris 13 sejalan dengan maksud Sponsor 10 Des | Inferensi dari DEC-S107 | Tinggi |
| PoC setara No-Go bila dinilai hari ini | Inferensi dari aturan keputusan v1.1 | Sedang |

Sumber yang tidak diperiksa: isi PDF lembar verifikasi CK11N dari Lead FICO, Test_Plan_Log (sheet Defects kosong saat dicek), snapshot diff, dan baris DEC-S25 rev.1.

## Catatan Lapis 3 (agency)

Project Sponsor memutuskan GO. Agen delegasi memutuskan enam butir PMO dan governance atas pendelegasian tertulis, dan setiap keputusan itu bisa dibatalkan Sponsor lewat DEC baru. Test Lead memutuskan Lulus atau Gagal per skrip dan severity akhir; Lead Basis memutuskan kelayakan backup; Lead FICO memverifikasi ST-PP-07; penandatangan DEC-S107 menandatangani hasil per proses. AI tidak menandatangani, tidak menilai hasil uji, dan tidak menulis ke SAP untuk lembar ini.
