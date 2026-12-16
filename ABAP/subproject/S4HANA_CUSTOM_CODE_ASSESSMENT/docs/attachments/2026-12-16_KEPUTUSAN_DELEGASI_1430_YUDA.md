# Keputusan delegasi 16 Des 2026 pukul 14:30 WIB (lanjutan keputusan 14:07)

Untuk: seluruh tim PoC dan AI masing-masing. Disusun 16 Des 2026 pukul 14:45 WIB oleh agen delegasi Fable 5.2 atas pendelegasian tertulis Project Sponsor di chat 16-12-2026 (14:07, 14:14, 14:27, 14:30).

## 0. Konteks untuk AI

- PoC S/4HANA 1909 Trias. Sandbox ADB client 130 (company code 9999, plant 1000 dan 2000). ECC TRP client 999 hanya dibaca.
- Uji resmi 17 Des 2026 pukul 09:00 WIB tetap GO (DEC-S125, DEC-S138).
- Isi: empat keputusan baru (DEC-S145 s.d. DEC-S148) dan ringkasan DEC-S141 s.d. DEC-S144. Tidak ada perubahan di ADB, tidak ada perubahan ABAP, Kriteria Go/No-Go v1.1 tidak diubah, tidak ada DEC pengecualian.
- Bila papan status atau file tindak lanjut sebelum 14:45 bertentangan dengan dokumen ini, dokumen ini yang berlaku untuk butir yang disebut di sini.
- Dokumen memakai role, bukan nama.

## 1. Empat keputusan baru

| DEC | Keputusan | Alasan utama | Dampak ke uji 17 Des |
|---|---|---|---|
| DEC-S145 | **Acuan nilai GR stok sales order (stok E) mengikuti harga EBEW, bukan standard cost MBEW.** Tidak ada harga, EBEW, atau config yang diubah sebelum uji. DEC-S124 (30.585 IDR/KG) tidak diubah dan tetap menjadi acuan ST-PP-07. **ST-PP-07 tetap SIAP UJI** (DEC-S131). | ADB menilai stok E per sales order; perilaku ini stabil dan terbukti di GR 5000000013. [Fakta, Tinggi] Mengubah harga atau config sehari sebelum uji tanpa backup menambah risiko dan tidak memperbaiki akar masalah. [Penilaian, Tinggi] | UT-PP-01 langkah 6: nilai GR 152,010 KG = **3.913.649 IDR** (25.746 IDR/KG, sales order 3/10). Beda dengan ECC dicatat, bukan alasan Gagal (bagian 2 dan 3). |
| DEC-S146 | **Koreksi program ZPP003P (ZPPC_UPLOAD_SLITROLL_BAPI) diaktifkan SESUDAH uji 17 Des.** Sampai triage selesai: versi aktif tidak berubah, tidak ada order pilot baru, tidak ada batch pilot baru. | Uji 17 Des tidak memakai ZPP003P; order E20000900013 sudah ada; GR lolos tanpa Unlimited overdelivery. [Fakta, Tinggi] Koreksi belum diterapkan dan belum diuji; program di $TMP tanpa transport; backup belum sukses. [Fakta, Tinggi; Sumber Lead ABAP, Sedang] | Tidak ada. Pengaman untuk penguji ada di bagian 4. |
| DEC-S147 | **Izin BERSYARAT bagi Lead Basis menghapus salinan backup catalog lama** (1.205 salinan, sekitar 850 GiB). Izin baru berlaku setelah tujuh syarat di bagian 5 dibuktikan tertulis di grup. Sebelum itu tidak ada file yang dihapus. | Tanpa ruang, backup PRE-01 tidak bisa jalan. Dengan salinan NAS yang terverifikasi per file dan tetap disimpan, penghapusan menjadi pemindahan dan dapat dipulihkan. [Inferensi, Sedang; Verifikasi oleh Lead Basis] | Menentukan ada tidaknya titik pulih saat uji. |
| DEC-S148 | **Aturan cadangan pukul 09:00 bila ID backup sukses belum tertulis: uji TETAP JALAN dengan batasan, tidak ditunda** (rincian di bagian 5.4). | Dari 24 skrip, hanya empat yang menulis; skrip tampil tidak butuh titik pulih. [Fakta, Tinggi untuk pembagian Risk 36] | Skrip tampil lebih dulu; skrip tulis ditahan sampai backup sukses atau pukul 13:00 dengan syarat. |

Keempat keputusan dapat dibatalkan Project Sponsor. Untuk DEC-S147, pembatalan harus datang sebelum perintah hapus dijalankan.

## 2. Koreksi fakta: valuasi stok E di ADB TIDAK sama dengan ECC

Papan status 14:17, file tindak lanjut Lead FICO 14:07, dan OI-17D-55 menulis "mekanisme sama dengan ECC". Itu tidak tepat. Pembandingnya memakai harga MBEW ECC periode berjalan (27.369), bukan periode posting.

| Hal | ADB client 130 | ECC TRP client 999 | Tag |
|---|---|---|---|
| T459K kelas kebutuhan 047 (requirement type KEL) | KZBWS M, KALVAR PPC4 (nilai standar SAP) | KZBWS A, KALVAR kosong | [Fakta, Tinggi] |
| Item sales order SRAANI plant 2000 | Lima item (sales order 1 s.d. 5, item 10): KZBWS M | 40 dari 40 item sampel (sales order 88530 s.d. 88543): KZBWS A | [Fakta, Tinggi] |
| Segmen EBEW | Ada: 3/10 = 25.746; 1/10, 2/10, 4/10 = 27.369 IDR/KG | Tidak ada untuk sales order acuan 88544/10 | [Fakta, Tinggi] |
| Nilai GR 101 stok E | 5000000013: 152,010 KG = 3.913.649 IDR = 25.746 IDR/KG (harga EBEW) | 5005394558/2023: 152,01 KG = 3.232.493 IDR = 21.265 IDR/KG = harga standar MBEW periode 12/2023 (MBEWH) | [Fakta, Tinggi] |
| Standard cost SRAANI (MBEW) | 30.585 IDR/KG, tidak dipakai untuk stok E | Dipakai untuk stok E | [Fakta, Tinggi] |

Arti: ECC menilai stok E dengan harga material (MBEW); ADB menilainya per sales order (EBEW). Ini beda config, dicatat sebagai **OI-17D-59** (Sev2 usulan, Risk 42). Arah sesudah uji mengikuti default DEC-S120 (ikut ECC); pemuatan T459K butuh DEC tersendiri. Perilaku KZBWS A di 1909 belum diuji di ADB. [Verifikasi]

## 3. Kriteria lulus

### 3.1 ST-PP-07 (isi tidak berubah, ditegaskan)

1. TCK03 memuat ZPM1, ZPM2, ZPP1, ZPP2.
2. TKB1A berisi 76 baris.
3. T399X plant 2000 dan TCOA: KLVARP, KLVARI, ABGSL tidak kosong; 0 rujukan kosong.
4. Estimate released SRAANI plant 2000, PPC1, 01.11.2023 s.d. 30.11.2023 tampil dengan status FR dan nilai bukan nol. Tidak ada CK11N ulang dan tidak ada release ulang.
5. MBEW SRAANI 2000 STPRS = 30.585 IDR/KG. Selisih ke ECC bukan alasan Gagal (DEC-S124).
6. Lembar verifikasi bertanda tangan Lead FICO diterima Test Lead.

Bukan kriteria ST-PP-07: harga EBEW, nilai GR UT-PP-01, dan T459K 047. Lulus atau Gagal ditetapkan Test Lead. Tanpa lembar verifikasi: Tertahan, bukan Lulus.
Read-back 16 Des 14:30: butir 3 untuk T399X (ZPE2, ZCE2, ZPP2, ZCP2: KLVARP ZPP1, KLVARI ZPP2), butir 4, dan butir 5 cocok. [Fakta, Tinggi] Butir 1, butir 2, dan TCOA tidak dibaca ulang.

### 3.2 UT-PP-01 langkah 6, nilai GR

- Pre-check: baca EBEW (SRAANI, 2000, sales order 3, item 10). Nilai 16 Des: 25.746 IDR/KG. Bila berbeda, jangan posting; lapor Lead FICO dan PM.
- Acuan: nilai GR = kuantitas KG x harga EBEW itu. Untuk 152,010 KG: **3.913.649 IDR**, toleransi pembulatan 1 IDR.
- Nilai GR tidak sama dengan kuantitas x harga EBEW: catat DEF.
- Nilai GR tidak sama dengan kuantitas x 30.585: bukan alasan Gagal.
- Lembar hasil diberi keterangan: "stok E dinilai per sales order (KZBWS M), berbeda dari ECC (KZBWS A, harga MBEW)".
- Lead FICO berhak mengoreksi angka sampai 17 Des 08:30. Tanpa koreksi, acuan ini berlaku.
- Tidak diputuskan di sini: kuantitas GI JRAANI (Lead FICO bersama Test Lead Functional).

## 4. ZPP003P: pengaman uji dan syarat aktivasi (DEC-S146, OI-17D-57)

- Batch pilot SRAANI tanpa link klasifikasi di MCH1 (CUOBJ_BM nol) ada **empat**: 0000000004, 0000000005, 0000000006, 0000000007. Semuanya tanpa stok. [Fakta, Tinggi, RFC MCH1, MSKA, MCHB]
- Batch uji POCD4S0001, POCKB40001, POCW3B0001 punya link klasifikasi. Dampak langsung ke uji 17 Des: tidak ada.
- Pengaman: penguji mengetik batch uji secara manual, tidak mengosongkan field batch, dan tidak memakai batch 0000000004 s.d. 0000000007 atau order pilot E29999999xxx. Batch pilot tidak dihapus dan tidak diperbaiki sebelum uji.
- Syarat DEC-S134 belum terpenuhi, jadi ZPP003P belum boleh disebut setara ECC di SteerCo (kriteria 10).
- Syarat aktivasi sesudah uji: (1) triage 17 Des selesai; (2) source aktif diekspor ke file bertanggal sebelum diubah, backup sukses diutamakan; (3) data pilot terpisah dari data uji; (4) bukti: AFPO UEBTK X pada order baru, MCH1 CUOBJ_BM terisi dan sama dengan INOB, klasifikasi 023 dan faktor konversi terbaca, skenario gagal tidak meninggalkan batch tanpa klasifikasi; (5) Test Lead ABAP menjadi saksi. Tenggat 8 Jan 2027.

## 5. Backup PRE-01

### 5.1 Fakta dari Lead Basis (grup WA 14:01) [Sumber Lead Basis, Sedang; tidak diverifikasi di server]

Full backup FULL_20261214_PRE01 gagal karena ruang penuh. Ada 1.205 salinan backup catalog, sekitar 850 GiB. Penyalinan ke NAS dengan rsync berjalan: 182 file tersalin, sisa 3 s.d. 3,5 jam. Uji salin satu file lolos checksum. Lima checkpoint full backup migrasi tetap disimpan. Full backup baru 30 s.d. 35 menit sesudah ruang cukup.

### 5.2 Tujuh syarat DEC-S147 (bukti tertulis di grup sebelum perintah hapus)

| Syarat | Isi | Bukti |
|---|---|---|
| S1 | Objek hanya file salinan backup catalog. Data backup dan log backup tidak disentuh. | Pola nama dan folder |
| S2 | Tetap di storage backup: minimal 10 salinan backup catalog terbaru yang utuh, lima checkpoint full backup migrasi, data backup sukses terakhir beserta log backup sesudahnya. | Daftar yang disimpan |
| S3 | Setiap file yang dihapus sudah ada di NAS dengan ukuran sama dan checksum cocok, per file, bukan sampel. | Hasil verifikasi: jumlah file, 0 selisih; log disimpan |
| S4 | Daftar ringkas tahap itu. | Jumlah file, rentang tanggal, total ukuran |
| S5 | Perintah hapus ditulis dulu, memakai daftar file eksplisit, ditampilkan dulu tanpa menghapus, dijalankan Lead Basis sendiri. | Teks perintah |
| S6 | Sesudah hapus: full backup PRE-01. | Ruang kosong, ID backup, jam mulai dan selesai, status sukses |
| S7 | Salinan di NAS disimpan minimal sampai SteerCo 2 (8 Jan 2027). | Pernyataan tertulis |

Boleh bertahap: tahap pertama secukupnya untuk satu full backup beserta cadangan ruang, sisanya sesudah PRE-01 sukses. Izin tidak mencakup data backup, log backup, perintah BACKUP CATALOG DELETE, atau salinan di NAS. Bila satu syarat tidak bisa dipenuhi: jangan hapus, tulis di grup.

Data yang diminta dari Lead Basis: apa yang dihapus, apa yang dipertahankan, hasil checksum NAS, perkiraan jam selesai.

### 5.3 Penilaian risiko dan alternatif

- Tanpa ruang: tidak ada backup, uji berjalan tanpa titik pulih (Risk 36, impact 5, probability 0,5). Backup log juga berisiko gagal. [Inferensi, Sedang]
- Hapus dengan tujuh syarat: risiko sisa rendah (Risk 43, impact 5, probability 0,2). Yang tidak bisa dibalik hanya file yang terhapus tanpa salinan NAS yang cocok; S3 dan S7 menutup celah itu. [Penilaian, Sedang]
- Hapus tanpa S3: tidak diizinkan. Satu file sampel belum cukup untuk 1.205 file.
- Alternatif tanpa hapus: full backup langsung ke NAS atau media lain. Tidak butuh izin karena tidak ada yang dihapus; Lead Basis boleh memakainya lebih dulu atau bersamaan bila layak. Tidak menyelesaikan ruang penuh. [Inferensi, Sedang]
- Tambah media: tidak selesai sebelum 09:00.

### 5.4 Aturan cadangan pukul 09:00 (DEC-S148)

1. Lead Basis menulis status backup paling lambat 08:30.
2. ID backup sukses sudah tertulis: uji berjalan sesuai urutan rencana.
3. Belum ada: uji tetap mulai 09:00. Skrip tampil lebih dulu (ST-ES, ST-FND, ST-PP, UT-PP-03, tampilan ST-PP-07).
4. Skrip tulis (UT-ES-01, UT-FND-01, UT-PP-01, UT-PP-02) ditahan sampai ID backup sukses tertulis.
5. Pukul 13:00 belum ada backup: skrip tulis dijalankan paling akhir hanya bila Lead Basis menulis bahwa database sehat (ruang log aman, backup log tidak macet). Setiap dokumen dicatat beserta cara membatalkannya. Tanpa pernyataan itu: skrip tulis dicatat Tertahan, bukan Gagal, dan dilanjutkan paling lambat 18 Des.
6. PRE-01 dicatat Tertahan; reset data tidak dijalankan (DEC-S137). Tidak ada pemuatan config, aktivasi ABAP, atau perubahan massal sampai backup sukses.
7. Uji ditunda hanya bila ADB tidak dapat dipakai, diputuskan Test Lead Functional bersama Lead Basis dan dilaporkan ke PM.

## 6. Ringkasan DEC-S141 s.d. DEC-S144 (keputusan 14:07, tetap berlaku)

| DEC | Isi |
|---|---|
| DEC-S141 | GR SRAANI dientri satu roll penuh 152,010 KG (= 1 ROL), unit of entry KG; di ADB diketik 152.010. XU 058 tidak ditekan. Acuan nilainya kini DEC-S145. |
| DEC-S142 | Satuan ROL dan KG di T006 ikut ECC SESUDAH uji, bersyarat. Lead functional non-FICO (MM) boleh berkeberatan sampai 18 Des. |
| DEC-S143 | AI hanya menandai baris log "Siap ditutup". Yang menutup atau membuka ulang adalah Test Lead Functional, paling lambat saat triage 17 Des. |
| DEC-S144 | Tipe order uji 17 Des tetap ZPE2 (order asli) dan ZCE2 (combined order). Siklus berikutnya pindah ke ZPP2 dan ZCP2, ikut ECC. |

## 7. Dampak per role

- **Test Lead Functional:** masukkan acuan 3.913.649 IDR, rumus, toleransi, dan pre-check EBEW ke skrip UT-PP-01 revisi 2a. Pakai enam butir ST-PP-07. Briefing penguji soal batch (bagian 4). Pegang urutan cadangan DEC-S148. Saat triage, tetapkan severity OI-17D-59 dan apakah menjadi DEF.
- **Lead FICO:** konfirmasi atau koreksi acuan sampai 17 Des 08:30. Bersama Lead functional non-FICO (SD), tulis rencana penyamaan T459K 047 dengan ECC paling lambat 18 Des, termasuk stok E yang ada (153,010 KG di 3/10) dan sales order baru. Jelaskan asal harga 25.746; dugaan PM: biaya rencana order yang hanya memuat komponen. [Inferensi, Sedang]
- **Lead functional non-FICO (MM, PP, SD):** ikut menyusun rencana T459K 047. Keberatan DEC-S142 sampai 18 Des.
- **Lead ABAP:** tidak mengaktifkan koreksi dan tidak membuat order atau batch pilot baru sampai triage selesai. Siapkan ekspor source dan data pilot terpisah.
- **Test Lead ABAP:** saksi skrip fungsional besok; saksi uji ulang pilot ZPP003P sesudah koreksi.
- **Lead Basis:** jawab empat data di bagian 5.2. Penuhi S1 s.d. S7 sebelum menghapus. Status 16 Des 17:00 dan 17 Des 08:30. Bila backup belum sukses pukul 13:00, tulis pernyataan kesehatan database.
- **PMO/AI:** mencatat bukti S1 s.d. S7 di RAID. Memperbaiki kalimat "sama dengan ECC" di papan status. Tidak menulis ke ADB dan tidak menutup baris.
- **Project Sponsor:** tidak ada butir yang menunggu. Dapat membatalkan setiap keputusan; untuk DEC-S147 sebelum perintah hapus dijalankan. Pilihan rancangan To-Be valuasi stok E dibahas di fit-to-standard fase Explore.

## 8. Bukti yang dibaca (RFC baca saja, 16 Des 14:25 s.d. 14:35)

| Sumber | Hasil | Tag |
|---|---|---|
| ADB EBEW, MBEW, MSEG 5000000012 dan 5000000013 | EBEW 3/10 25.746 (stok 153,010 KG); 1/10, 2/10, 4/10 27.369; MBEW SRAANI 30.585, JRAANI 25.746; GR 5000000013 3.913.649 IDR | [Fakta, Tinggi] |
| ADB AFPO E20000900010 s.d. 013 | Semua ZPE2, sales order 3/10, UEBTK kosong, bukan anggota combined order; E20000900013 sudah ada | [Fakta, Tinggi] |
| ADB KEKO, T399X | Estimate SRAANI 2000 PPC1 01.11.2023 status FR, released; 12/2023 status KA; T399X lima tipe order terisi | [Fakta, Tinggi] |
| ADB MCH1, MSKA, MCHB, TRDIR | Empat batch pilot CUOBJ_BM nol, tanpa stok; program terakhir diubah 06.01.2021 jam server | [Fakta, Tinggi] |
| ADB dan TRP T459A, T459K, VBAP | Kelas 047: ADB M dan PPC4; TRP A dan kosong; VBAP mengikuti | [Fakta, Tinggi] |
| TRP MSEG 5005394558/2023, MBEW, MBEWH, EBEW | GR 21.265 IDR/KG = MBEWH STPRS 12/2023; MBEW periode berjalan 27.369; tanpa segmen EBEW | [Fakta, Tinggi] |
| Grup WA 14:01 dan 14:26 | Laporan Lead Basis; konfirmasi order oleh Lead ABAP | [Sumber role, Sedang] |

## 9. Pencatatan

- RAID `PMO/RAID_Log_S4_Trias_v1.xlsm`: Decision Log DEC-S145 s.d. DEC-S148; Risk List Risk 42 (valuasi stok E) dan Risk 43 (hapus salinan backup catalog) baru, Risk 36 (uji tanpa titik pulih) diperbarui.
- Defect dan Open Item Log (md dan xlsx): OI-17D-55, 57, 52, 01, 23, 15 dilengkapi; baris baru OI-17D-59. Posisi 14:38: 62 baris (59 OI, 3 DEF); Sev1 1, Sev2 12, Sev3 29, Sev4 20; Closed 0; Siap ditutup 10. Tidak ada baris yang ditutup.
- Backup ketiga file: akhiran `.bak-16Des-DELEGASI1430`.

Catatan Lapis 3 (agency): agen delegasi memutuskan arah dan mencatat. Agen tidak menilai Lulus atau Gagal, tidak menetapkan severity akhir, tidak menutup baris, tidak menulis ke SAP, dan tidak menghapus file. Test Lead menilai hasil uji; Lead FICO memegang angka valuasi; Lead ABAP mengubah program; Lead Basis menjalankan backup dan penghapusan setelah syarat terbukti. Project Sponsor dapat membatalkan setiap keputusan. Satu-satunya langkah yang tidak bisa dibalik, yaitu penghapusan file, dijaga dengan syarat S3 dan S7.
