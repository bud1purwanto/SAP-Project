# Status bersama tim PoC S/4HANA Trias, 16 Des 2026 sore (posisi 16:05 WIB)

Papan status singkat untuk semua AI tim. Berikan file ini ke AI masing-masing sebelum bertanya atau mengeksekusi.
Sistem: S/4HANA 1909 sandbox ADB client 130, company code 9999, plant 1000 dan 2000. ECC TRP client 999 hanya dibaca. Fase Prepare, prototype PoC, Pola B selective rebuild.

## 1. Keputusan berlaku

| DEC | Isi |
|---|---|
| DEC-S120 | PM/AI proaktif; default ikut ECC |
| DEC-S124 | Standard cost SRAANI (MBEW) tetap 30.585 IDR/KG; selisih ke ECC bukan alasan Gagal. Catatan 14:20: stok E sales order dinilai harga EBEW (3/10 = 25.746), bukan MBEW; acuan nilai GR ditetapkan DEC-S145; ECC sendiri menilai stok E dengan MBEW (OI-17D-59) |
| DEC-S125, DEC-S138 | Uji resmi 17 Des GO; GO berarti izin memulai uji. Go/No-Go PoC diputuskan di SteerCo |
| DEC-S128 | Aturan tanggal (bagian 2) |
| DEC-S131 | ST-PP-07 siap uji |
| DEC-S132 | Nomor batch internal aktif; penguji tetap mengisi batch manual |
| DEC-S133 | Objek Z pindah ke paket ZADB (belum dieksekusi) |
| DEC-S135 | Batch status management disamakan dengan ECC setelah uji |
| DEC-S136, DEC-S137 | Data 9999 baseline; reset hanya setelah backup PRE-01 sukses |
| DEC-S139 | T160M XU 033 ikut ECC (pesan ditekan). Dieksekusi 13:14; terbukti di MIGO 13:42 dan 14:02 (GR 5000000013 terposting tanpa XU033); disahkan delegasi Sponsor 14:16 |
| DEC-S140 | TVTY 0003 ikut ECC. Disetujui Lead functional non-FICO, dieksekusi 13:19 |
| DEC-S141 (baru) | GR SRAANI dientri satu roll penuh 152,010 KG (= 1 ROL), unit KG, ikut pola ECC. XU 058 tidak ditekan (ECC juga tidak). Nilai batch, T160M, T006 tidak diubah sebelum uji. Arahan PM 14:05. TERBUKTI di MIGO 14:02: GR 5000000013 terposting tanpa XU058 dan tanpa Unlimited overdelivery (laporan Test Lead Functional 14:07, read-back RFC cocok); disahkan delegasi Sponsor 14:16 |
| DEC-S142, DEC-S143, DEC-S144 | T006 ROL dan KG ikut ECC sesudah uji (bersyarat); AI hanya menandai Siap ditutup, Test Lead Functional yang menutup; tipe order uji ZPE2 dan ZCE2 |
| DEC-S145 | Acuan nilai GR stok E = harga EBEW: 152,010 KG = 3.913.649 IDR (25.746 IDR/KG, sales order 3/10). Harga dan config tidak diubah. ADB (KZBWS M) berbeda dari ECC (KZBWS A, harga MBEW): OI-17D-59 |
| DEC-S146 | Koreksi ZPP003P diaktifkan SESUDAH uji; tanpa order dan batch pilot baru. REVISI 15:40 (DEC-S149): bagian "diaktifkan sesudah uji" tidak berlaku lagi karena koreksi sudah aktif (versi 7, 14:48:36 jam server). Yang tetap berlaku: versi aktif tidak berubah, tidak ada order atau batch pilot baru sampai triage selesai; ZPP003P belum boleh disebut setara ECC |
| DEC-S147 | Izin bersyarat (tujuh syarat) menghapus salinan backup catalog lama; berlaku setelah bukti tertulis Lead Basis |
| DEC-S148 | Tanpa ID backup pukul 09:00: uji tetap jalan; skrip tampil dulu; skrip tulis ditahan sampai backup sukses atau pukul 13:00 dengan syarat |
| DEC-S149 (baru) | Versi aktif ZPP003P (program ZPPC_UPLOAD_SLITROLL_BAPI versi 7, perubahan source terakhir 14:48:36 jam server) DITERIMA sebagai baseline beku sampai triage. Tanpa rollback sebelum uji. Order dan batch pilot hari ini dibiarkan. Bukan berarti lulus atau setara ECC. Keputusan delegasi Sponsor 15:40 atas OI-17D-60 |
| DEC-S150 (baru) | FREEZE ADB sejak 16 Des 15:30 sampai Test Lead Functional menulis "triage selesai" di grup. Rincian di bagian 4A. Pengecualian hanya untuk perbaikan error yang memblokir skrip, tujuh syarat. Dua aturan komunikasi: K1 tulis sebelum aktif, K2 bekukan dengan tanda terima |

## 2. Tanggal

- Transaksi uji: tanggal dokumen dan posting **20.11.2023**, diketik manual.
- Stok awal 561: **15.11.2023**. Periode MM 2023/11.
- Tanggal sistem ADB 06.01.2021 (= 16 Des 2026) hanya untuk lisensi sandbox. Query tanggal ke ADB memakai tanggal server. Peringatan "tanggal di masa depan" diterima.

## 3. Order, batch, dan dokumen yang dipakai

| Objek | Nilai | Catatan |
|---|---|---|
| Order UT-PP-01 (uji resmi) | **E20000900013**, tipe ZPE2, plant 2000 | SUDAH ADA (dibuat Lead ABAP 14:20 jam server lewat COR1 dengan =VOWE; read-back PM 14:32): 1 ROL, sales order 3/10, stok E, production version 0001, 20.11.2023, status CRTD, UEBTK kosong, bukan anggota combination; OI-17D-58 Siap ditutup (menunggu Test Lead). Jangan diubah atau di-release sebelum uji; release di langkah 2 UT-PP-01 |
| Order siklus asap | E20000900012 | Siklus asap LENGKAP: GI 4900000030 (1 KG), konfirmasi 114, GR 5000000013 (152,010 KG = 1 ROL, 20.11.2023, nilai 3.913.649 IDR); delivery completed |
| Order yang tidak dipakai uji | E20000900010 (TECO), E20000900011 (anggota combined order 100000000021), seri E29999999xxx dan 100000000021 s.d. 026 (pilot ZPP003P), batch SRAANI 0000000004 s.d. 0000000013 (pilot; jangan dipakai penguji) | Ditutup sesudah uji (OI-17D-40) |
| Komponen | JRAANI batch POCD4J0001, sloc F005, stok 2.999 KG | 3.000 KG dikurangi GI 1 KG. Reservasi terbuka 26 KG (termasuk 1 KG order resmi), semuanya tanpa batch dan tanpa storage location; tidak mengganggu uji (RFC 15:38) |
| Baseline beku ZPP003P (DEC-S149) | Program ZPPC_UPLOAD_SLITROLL_BAPI versi 7, 14:48:36 jam server; report ZW4_BATCH_LUW_TEST versi 3, 14:51:21; order ZCE2 terakhir 100000000026; batch SRAANI terakhir 0000000012 | Nomor batch 0000000013 terpakai tanpa batch; nomor batch internal berikutnya 0000000014. Dibaca ulang Test Lead ABAP 17 Des sebelum 09:00 (SE16N tampil, TRDIR) |
| Hasil | SRAANI batch POCD4S0001, sloc 2304, stok E sales order 3/10 | Stok sekarang 153,010 KG (MSKA). Cadangan POCKB40001, POCW3B0001 |
| Entri GR SRAANI | **152,010 KG, unit of entry KG (= 1 ROL)** | Batch meniru satu roll 152,01 KG; kuantitas KG harus setara ROL bulat. Entri 1 KG ditolak XU058 (OI-17D-49, DEC-S141, Risk 40). Terbukti lolos di MIGO 14:02. Di ADB diketik **152.010** (titik = desimal, koma = ribuan); periksa tab Quantity sebelum Check dan Post (OI-17D-56) |
| Unlimited overdelivery | TIDAK diperlukan: GR 152,010 KG lolos terhadap order 1 ROL tanpa centang (14:02) | Order ZPP2 di ECC ber-UEBTK X; order ZPE2 di ADB kosong; telusur Lead ABAP tetap (OI-17D-52) |
| Nilai klasifikasi batch | Tidak diubah | Ikut batch ECC; XU033 diselesaikan di T160M; XU058 diselesaikan di kuantitas entri |
| HU | 9000000000, packaging material PDC20FEET tipe 0002 | Packing di delivery sesudah 17 Des |
| Standard cost | MBEW: SRAANI 30.585 IDR/KG; JRAANI 25.746 IDR/KG | KOREKSI 14:20: angka 4.649.226 IDR tidak berlaku. GR stok E dinilai harga EBEW item sales order: 3/10 = 25.746 IDR/KG, jadi 152,010 KG = 3.913.649 IDR (terbukti di GR 5000000013); 1/10, 2/10, 4/10 = 27.369 IDR/KG. KOREKSI 15:30: mekanisme ini TIDAK sama dengan ECC. ECC menilai stok E dengan harga material MBEW (T459K kelas 047 KZBWS A, tanpa segmen EBEW; GR acuan 21.265 IDR/KG = MBEWH 12/2023), sedangkan ADB menilainya per sales order lewat EBEW (KZBWS M); beda config ini dicatat di OI-17D-59. Acuan uji ditetapkan DEC-S145: 152,010 KG = 3.913.649 IDR, tanpa mengubah harga atau config; beda dengan ECC dicatat, bukan alasan Gagal. Lead FICO boleh mengoreksi angka sampai 17 Des 08:30 |

## 4. Siapa mengerjakan apa sampai uji besok (posisi 16:05)

| Role | Tugas | Tenggat |
|---|---|---|
| Test Lead Functional | SELESAI: GR 101 ulang (5000000013); skrip UT-PP-01 revisi 2 (14:21); revisi 2a dikirim ke grup 15:48 dan 15:52 (acuan nilai GR 3.913.649 IDR, briefing objek pilot, aturan DEC-S148; belum ditinjau PM). Sisa: daftar penguji ke Lead Basis; tambahan briefing (di UT-PP-02 jangan memilih atau menggabung E20000900013; dump ST22 pada OI-17D-61 tidak dihitung; format angka; Maintain entries SE16N); paraf baris Siap ditutup; tiga acuan G1 (OI-17D-53); nama SLoc (UT-ES-01); kuantitas GI JRAANI bersama Lead FICO. Selama uji: pemegang izin perbaikan pemblokir (DEC-S150); menulis "triage selesai" untuk mencabut freeze | Daftar penguji 16 Des 17:00; briefing 17 Des 08:30; sisanya 17 Des sebelum 09:00 |
| Lead ABAP | SELESAI: jawaban 14:12; order E20000900013 (14:20); koreksi ZPP003P aktif dan pilot lulus untuk satu skenario, dilaporkan 15:13. Versi aktif diterima sebagai baseline beku (DEC-S149). Sisa: konfirmasi freeze satu baris di grup; ekspor source versi 7 dan source sebelum koreksi ke Drive proyek; urutan kejadian 3 s.d. 5 baris; bukti order E20000900013. Selama freeze: tidak ada aktivasi, rollback, run ZPP003P atau ZW4_BATCH_LUW_TEST, atau pemindahan ke ZADB. Sesudah freeze dicabut: uji ulang disaksikan Test Lead ABAP, paket ZADB, ATC | Konfirmasi 16 Des 18:00; ekspor, urutan, bukti 17 Des 08:30; sisanya 8 Jan 2027 |
| Lead Basis | Full backup PRE-01 dan ID backup (tidak terkena freeze, diutamakan); bukti tujuh syarat DEC-S147 di grup sebelum menghapus salinan backup catalog; cek akun terhadap daftar penguji; telusur Maintain entries SE16N (OI-17D-51). Tidak ada restart atau perubahan parameter saat jam uji tanpa persetujuan Test Lead Functional. Bila backup belum sukses pukul 13:00: pernyataan kesehatan database (DEC-S148) | Status 16 Des 17:00 dan 17 Des 08:30 |
| Lead FICO | Acuan nilai GR UT-PP-01 sudah ditetapkan DEC-S145 (3.913.649 IDR untuk 152,010 KG); boleh mengoreksi angka. Kuantitas GI JRAANI bersama Test Lead Functional; sumber kurs UT-FND-01; lembar verifikasi ST-PP-07 ke arsip; rencana tertulis T459K kelas 047 (OI-17D-59). Selama freeze: tidak mengubah harga atau config | Koreksi acuan 17 Des 08:30; lembar dan kurs 17 Des sebelum 09:00; rencana 18 Des |
| Test Lead ABAP | Baca ulang baseline lewat SE16N tampil: TRDIR, NAME ZPPC_UPLOAD_SLITROLL_BAPI, harapan VERN 000007 dan STIME 14:48:36; tulis hasil di grup. Saksi independen skrip fungsional; kunci kedua dan saksi perbaikan pemblokir (DEC-S150); cek output ZUNS; severity OI-17D-60 dan OI-17D-57 saat triage; daftar cek saksi uji ulang versi 7 | Baca ulang 17 Des 08:55; triage 17 Des; daftar cek 18 Des |
| PM (PMO/AI) | Defect Log dan RAID; mencatat izin perbaikan pemblokir dan pencabutan freeze; membaca ulang baseline lewat RFC bila sesi aktif. Selama freeze tidak memuat config. Tidak menilai Lulus atau Gagal | berjalan |
| Project Sponsor | Tidak ada butir yang menunggu. DEC-S132 sudah disetujui; DEC-S139 s.d. DEC-S150 diputuskan lewat delegasi dan dapat dibatalkan dengan satu kalimat di grup (DEC-S147: sebelum perintah hapus dijalankan) | |

## 4A. Aturan freeze sampai uji selesai (DEC-S150)

Berlaku 16 Des 15:30 WIB sampai Test Lead Functional menulis "triage selesai" di grup. Bila ada skrip Tertahan yang dilanjutkan 18 Des, freeze ikut berlanjut.

| Area | Selama freeze |
|---|---|
| Objek ABAP di ADB | Tidak dibuat, diubah, diaktifkan, dihapus, atau dipindah paket. Tidak ada rollback source. Berlaku untuk semua role dan semua AI |
| Program Z yang menulis data (ZPP003P, ZW4_BATCH_LUW_TEST, ZPP001, dan sejenisnya) | Tidak dijalankan. Tidak ada order, combined order, batch, atau reservasi pilot baru. Data pilot lama tidak diperbaiki dan tidak dihapus |
| Config | Tidak ada pemuatan atau perubahan, kecuali lewat jalur pengecualian |
| Data uji (E20000900013, JRAANI POCD4J0001, SRAANI POCD4S0001, POCKB40001, POCW3B0001, sales order 1 s.d. 5, harga) | Hanya penguji yang ditunjuk Test Lead Functional, hanya lewat langkah skrip |
| Basis | Pekerjaan backup PRE-01 boleh dan diutamakan. Tanpa restart atau perubahan parameter saat jam uji tanpa persetujuan Test Lead Functional |
| Membaca | Boleh kapan saja: SE16N tampil, RFC baca, ekspor source, analisis di luar sistem |

Pengecualian, hanya untuk error yang memblokir skrip resmi, semua syarat terpenuhi:

1. Skrip berhenti dan tidak bisa dilanjutkan; Test Lead Functional sudah mencatat DEF atau OI dengan pesan lengkap.
2. Pemilik perbaikan menulis "IZIN FIX" di grup sebelum mengubah: ID, objek, perubahan, cara membatalkan.
3. Dua kunci: izin tertulis Test Lead Functional; bila pelaksana orang yang sama, izin dari Test Lead ABAP. Untuk objek ABAP, Test Lead ABAP menjadi saksi.
4. Satu perubahan per izin, hanya objek penyebab.
5. Titik pulih sebelum mengubah: config dengan nilai sebelum tercatat; ABAP dengan ekspor source dan backup PRE-01 sukses.
6. Backup belum sukses: aktivasi ABAP tetap tidak boleh; satu baris config yang dapat dibalik tetap boleh lewat jalur ini; pemuatan paket dan perubahan massal tidak boleh.
7. Sesudahnya: read-back, uji ulang, catat jam, objek, nilai sebelum dan sesudah di Defect Log.

Bila ragu: catat OI, lanjut ke skrip berikutnya. Bukan pengecualian: lanjutan koreksi ZPP003P, paket ZADB, ATC, perapian data pilot, penyamaan config yang tidak memblokir (T006, T459K 047, batch status management).

Aturan komunikasi baru sampai penutupan PoC:
- K1, tulis sebelum aktif: sebelum aktivasi objek ABAP atau pemuatan config tulis "AKAN AKTIF: objek, tujuan"; sesudahnya "SUDAH AKTIF: objek, versi, jam".
- K2, bekukan dengan tanda terima: keputusan yang membekukan pekerjaan menanyakan dulu status kerja terakhir, menulis baseline (versi dan jam), dan efektif sesudah pemilik membalas "terima".

## 5. Open item Sev1 dan Sev2 (Defect Log 64 baris posisi 16:05: Sev1 1, Sev2 12, Sev3 30, Sev4 21; Closed 0; Siap ditutup 10)

| ID | Sev | Isi singkat | Pemilik | Status |
|---|---|---|---|---|
| OI-17D-01 | Sev1 | Backup PRE-01 gagal (ruang penuh); penyalinan ke NAS berjalan; ID backup belum ada | Lead Basis | Open |
| DEF-17D-03 | Sev2 | XU033 di GR 101 SRAANI; config disamakan dengan ECC; XU033 hilang di uji ulang 13:42 dan GR 5000000013; Test Lead Functional menyatakan tutup 14:07 | Test Lead Functional | Siap ditutup (menunggu paraf Test Lead) |
| OI-17D-39 | Sev2 | Siklus asap G4 lengkap (GI 4900000030, konfirmasi 114, GR 5000000013); read-back cocok | Test Lead Functional | Siap ditutup (menunggu Test Lead) |
| OI-17D-03 | Sev2 | Data 9999 tidak bersih | Lead Basis; Sponsor | Diterima sebagai baseline |
| OI-17D-04 | Sev2 | String test BS18 s.d. BS20 belum dijadwalkan | Test Lead Functional | Open |
| OI-17D-09 | Sev2 | 177 item CO/FI tersisa | Lead FICO | Open |
| OI-17D-10 | Sev2 | Padanan 9 T-code Z belum diverifikasi | Lead ABAP | Open |
| OI-17D-11 | Sev2 | Diff snapshot ADB tidak ada | Lead Basis | Open |
| OI-17D-12 | Sev2 | Master data minimal belum terbukti 100% | Lead functional non-FICO; Lead FICO | Open |
| OI-17D-17 | Sev2 | Custom code belum definition of done | Lead ABAP | Open |
| OI-17D-23 | Sev2 | Ruang storage backup kurang | Lead Basis | Open |
| OI-17D-02 | Sev2 | Rekap dry run | Test Lead Functional | Siap ditutup (menunggu Test Lead) |

Baris baru 14:17: OI-17D-42 (GI ditolak karena combination; kesepakatan tanpa pilot dikonfirmasi Lead ABAP) Siap ditutup; OI-17D-57 (klasifikasi batch pilot ZPP003P tidak konsisten, Sev3, Lead ABAP, sesudah uji); OI-17D-58 (order E20000900013, Sev3).

Baris baru 14:20: OI-17D-55 (acuan nilai GR stok E = harga EBEW 25.746 IDR/KG, bukan 30.585; Sev3, Lead FICO) dan OI-17D-56 (format angka: titik = desimal saat entri, Sev3, Test Lead Functional). OI-17D-49 (XU058) menjadi Siap ditutup.

Baris baru Sev3 dan Sev4 sore ini: OI-17D-49 (XU058, salah skenario, Sev3), OI-17D-50 (T006 ROL 0 desimal di ADB, 3 di ECC; disamakan sesudah uji, Sev4), OI-17D-51 (SE16N Maintain entries otomatis, Sev3), OI-17D-52 (unlimited overdelivery order, Sev3), OI-17D-53 (tiga acuan skrip G1, Sev4), OI-17D-54 (interval nomor batch internal BATCH_CLT: ADB posisi 8, ECC 34.535.426; masuk cutover plan, RAID Risk 41; uji 17 Des tidak terdampak, Sev4).
Baris baru 14:38: OI-17D-59 (T459K kelas 047 beda dari ECC, valuasi stok E; Sev2 usulan; Lead FICO bersama Lead functional non-FICO; rencana 18 Des).

Baris baru 15:30: OI-17D-60 (kondisi aktual ZPP003P tidak sama dengan DEC-S146: koreksi sudah aktif, pilot 100000000026 dan batch 0000000011, 0000000012 dibuat 14:48 jam server; hasil teknis terverifikasi PM lewat RFC; Sev3 usulan; menunggu keputusan delegasi Sponsor). Sampai ada keputusan: tidak ada run ZPP003P atau ZW4_BATCH_LUW_TEST, tidak ada aktivasi atau rollback source. Order E20000900013 dibaca ulang 15:27: tetap CRTD, UEBTK kosong.

Pembaruan 16:05: OI-17D-60 SUDAH DIPUTUSKAN (DEC-S149 dan DEC-S150); kalimat "menunggu keputusan" di atas tidak berlaku lagi; baris tetap Open sampai konfirmasi freeze, ekspor source, dan baca ulang baseline masuk; severity ditetapkan saat triage. Verifikasi delegasi lewat RFC 15:36 s.d. 15:43: 24 skrip tidak memanggil ZPP003P atau objek yang berubah; stok dan order uji utuh; objek Z lain yang berubah hari ini hanya pagi hari (10:31 s.d. 11:32, pekerjaan ZPP001). [Fakta, Tinggi] Baris baru: OI-17D-61 (satu dump ST22 ASSIGN_CASTING_ILLEGAL_CAST di SAPLSDTX sekitar 15:40 berasal dari pembacaan RFC, bukan dari transaksi uji; Sev4; jangan dihitung di UT-PP-02 dan UT-PP-03). Dilengkapi: OI-17D-17, 40, 52, 57. Risk baru di RAID: Risk 44 (versi aktif berbeda dari catatan keputusan).

## 6. Jadwal uji 17 Des 2026

- Jam mulai: **09:00 WIB** (ditetapkan Test Lead Functional, grup WA 16 Des 13:45).
- Pre-check G1 16 Des (tampilan saja): 11 dari 14 skrip cocok dengan acuan; PRE-01 dan UT-ES-01 menunggu konfirmasi manusia; acuan UT-FND-01 direvisi menjadi kurs USD/IDR tipe M 20.11.2023 = 15,504. [Sumber Test Lead Functional, Sedang]
- Di SE16N, periksa dan matikan "Maintain entries" sebelum Execute (OI-17D-51).
- Sebelum 09:00: Test Lead ABAP membaca ulang baseline ZPP003P (TRDIR VERN 000007, STIME 14:48:36) dan menulis hasilnya di grup. Bila berbeda: catat OI, uji tetap berjalan menurut DEC-S148, tanpa rollback otomatis (DEC-S149).
- Freeze DEC-S150 berlaku selama uji. Di UT-PP-02 jangan memilih atau menggabung order E20000900013 di MILL_OC; daftar MILL_OC mungkin tidak kosong karena masih ada order ZPE2 yang belum digabung. [Inferensi, Sedang]
- Cakupan: 24 skrip, G1 (14) dan G4 (10). Urutan: gelombang 0 PRE-01, PRE-02; gelombang 1 ST-ES-01 s.d. 05, UT-ES-01; gelombang 2 ST-FND-01 s.d. 05, UT-FND-01; gelombang 3 ST-PP-01 s.d. 06; gelombang 4 UT-PP-01 s.d. 03; gelombang 5 ST-PP-07.
- Bila backup belum sukses saat jam mulai: skrip tampil lebih dulu, skrip tulis paling akhir, reset PRE-01 tidak dijalankan (saran Risk 36).
- Pencatatan: LEMBAR_TEST_LEAD_17Des2026 dan DEFECT_OPENITEM_LOG_UJI_17Des2026_v1. Nomor berikutnya DEF-17D-04 dan OI-17D-62.
- Sesudah uji: triage severity di hari yang sama; paraf lembar eksekusi; hasil diterima PM 18 Des.

## 7. Aturan untuk AI tim

1. ECC TRP 999 hanya dibaca. Tulis ke ADB hanya oleh role yang berwenang.
2. Jangan mengarang hasil uji. Klaim diberi tag bukti dan keyakinan; fakta 1909 yang belum terbukti diberi tag [Verifikasi].
3. Pakai role, bukan nama, di dokumen. Jangan menulis alamat server.
4. Balas PM memakai format di bagian 6 file tindak lanjut masing-masing.

## 8. File untuk AI per role (16 Des sore)

| Role | File |
|---|---|
| Test Lead Functional, Lead functional non-FICO | https://drive.google.com/file/d/1vNrQdYVoSM1C_4dZBVpG99617snssOn4/view |
| Lead FICO | https://drive.google.com/file/d/1mKpB3Efr2DfbKa4ObuNB047EmvPkoAlu/view |
| Lead ABAP | https://drive.google.com/file/d/1XN1_kSDbKXHl7wA2x2ujxjH2AYkOMFLc/view |
| Lead Basis | https://drive.google.com/file/d/1DO0bnJXr0zrNJT4STP_7LaTqPEj2HapC/view |
| Test Lead ABAP | https://drive.google.com/file/d/10P3vzycSII6PjtKkZQN14CJV7CcS4ACi/view |
| Test Lead Functional, Lead functional non-FICO (14:07) | https://drive.google.com/file/d/1xj7QADI5T7s6pNwEuTSNvwwrUOjhKhKH/view |
| Lead FICO (14:07) | https://drive.google.com/file/d/1KXmtymeUs4pS07DjVX4qzflHdHeuCT4j/view |
| Lead Basis (14:07) | https://drive.google.com/file/d/16DbORej_wP-LCCDM2l0Fcw6Ph9KbP8Z_/view |
| Lead ABAP (14:07) | https://drive.google.com/file/d/1EnAVHRfNSjkmvlwA9bqG-ap-x9rytm5x/view |
| Lead ABAP (14:27) | https://drive.google.com/file/d/15Ghfs58NquyazS9kTVwvicpYKMZ_90ZA/view |
| Test Lead Functional, Lead functional non-FICO (14:27) | https://drive.google.com/file/d/1MJn5MnOYumQm4HcG9HDtv8W9P_z2AV8L/view |
| Defect Log (md), posisi 14:17 | https://drive.google.com/file/d/1N00NK4DvcVSj5VFAm66DBukByFFINHkz/view |
| Defect Log (xlsx), posisi 14:17 | https://drive.google.com/file/d/1i9eacLl-0fiXSMVs5a_qNdXO8dXAOiX5/view |
| Lead ABAP (15:22) | https://drive.google.com/file/d/1dmCTFYHLxi38mh2GADy2h7WPDb1MCWAq/view |
| Test Lead Functional dan Test Lead ABAP (15:22) | https://drive.google.com/file/d/1lnGo51us_-LfvQHSzc_ywUW7uDgTjK85/view |
| Defect Log (md), posisi 15:30 | https://drive.google.com/file/d/1bSL7UEO7ITYNtluDL9UF7rxregaf01ou/view |
| Defect Log (xlsx), posisi 15:30 | https://drive.google.com/file/d/1NgXJG7qjGZ2qjELiA7ZWwJYr1zjuV2u_/view |
| Keputusan delegasi 15:40 (DEC-S149, DEC-S150), semua role | https://drive.google.com/file/d/11diIgoXPLVX1uNcuqOe12TziKsbWvyjm/view |

Catatan: Defect Log posisi 16:05 (64 baris) ada di folder PMO laptop; salinan Drive di tabel ini masih posisi 15:30.

Catatan Lapis 3 (agency): papan ini merangkum, tidak memutuskan. Test Lead menilai hasil uji, Lead modul memperbaiki, Project Sponsor memutuskan butir atas namanya.
