# Keputusan delegasi 19 Des 2026 (DEC-S152 s.d. DEC-S161): pesan grup yang tertinggal 16 Des 16:55 s.d. 19 Des pagi

Untuk: seluruh tim PoC dan AI masing-masing. Disusun 19 Des 2026 pukul 10:45 s.d. 12:00 WIB oleh agen delegasi Fable 5.2 atas pendelegasian tertulis Project Sponsor di chat 19-12-2026 pukul 10:25.
Status: keputusan delegasi. Project Sponsor dapat membatalkan setiap butir dengan satu kalimat di grup. Dokumen ini belum dikirim ke grup WA dan belum diunggah ke Drive; tahap berikutnya yang melakukannya.

## 0. Konteks untuk AI

- PoC S/4HANA 1909 Trias. Sandbox ADB client 130 (company code 9999, plant 1000 dan 2000). ECC TRP client 999 hanya dibaca. Fase Prepare, Pola B.
- Project Sponsor (merangkap PM PoC) cuti 17 dan 18 Des; token AI PM habis 16 Des 17:23. Permintaan keputusan di grup sejak 16 Des 16:55 belum terjawab. Sumber: `00_KATALOG_WA_16Des1655_sd_19Des.md` dan `WA_DUMP_POC_20261219.txt` di folder ini.
- Uji resmi 17 Des (19 skrip milik Test Lead Functional): 18 dijalankan, 14 Lulus, 4 Lulus dengan catatan, 0 Gagal, 1 usul N/A. Ini status draf triage, bukan status final. [Sumber Test Lead Functional, paket v2 18 Des; Tinggi]
- Freeze DEC-S150 MASIH BERLAKU. Dokumen ini tidak mencabutnya.
- Dokumen ini tidak menulis ke ADB, tidak menyentuh ABAP, tidak mengubah Kriteria Go/No-Go v1.1, tidak menilai Lulus atau Gagal, dan tidak menutup baris Defect Log.
- Jam server ADB mundur: 07.01.2021 = 17 Des 2026, 09.01.2021 = 19 Des 2026. Jam server dianggap sama dengan WIB. [Inferensi, Sedang]
- Dokumen memakai role, bukan nama. Tidak ada alamat jaringan atau hostname.
- Bila papan status atau file tindak lanjut sebelum 19 Des 12:00 bertentangan dengan dokumen ini, dokumen ini yang berlaku untuk butir yang disebut di sini.

## 1. Ringkasan sepuluh keputusan

| DEC | Butir | Keputusan singkat |
|---|---|---|
| DEC-S152 | K1, UT-ES-01 | N/A disetujui. Skrip bersyarat "bila belum ada"; SLoc F005 dan 2304 sudah ada. Dua angka eksekusi tetap ditampilkan. |
| DEC-S153 | K3, T001L 1.607 lawan 1.594 | Selisih 13 baris diterima sebagai terjelaskan, bukan defect. Tidak ada penghapusan saat freeze. Tujuh SLoc salinan di plant 1000 dan 2000 masuk daftar perapian. |
| DEC-S154 | K4, ST-PP-06 tanpa snapshot | Pembanding ECC ditambah log muat diterima untuk siklus 1. Label tetap Lulus dengan catatan. Snapshot baseline B0 diambil sebelum perubahan config pertama sesudah freeze. |
| DEC-S155 | K5, activity konfirmasi 0 | Open item disetujui dan memakai baris OI-17D-64 yang sudah dibuka PM 19 Des. MARM SRAANI TIDAK diubah karena sama dengan ECC. Uji ulang activity di siklus 2 meniru pola ECC. |
| DEC-S156 | SteerCo 1 | Status: belum ada bukti terlaksana. Dijadwal ulang sebagai rapat, usulan Sen 21 Des 13:30 WIB. Tidak diganti keputusan sirkuler. Posisi sementara setara TAHAN. |
| DEC-S157 | RZ11 rdisp/gui_auto_logout | Diratifikasi bersyarat sebagai perubahan lingkungan pendukung uji. Dikembalikan ke 3.600 paling lambat satu hari kerja sesudah triage selesai. Jalur "IZIN BASIS" untuk kejadian berikutnya. |
| DEC-S158 | T459K 047 M ke A | Disetujui, ikut ECC. Dieksekusi sesudah triage selesai dan delapan prasyarat. Tiga field: KZBWS, KALVAR, BWST3. Hanya sales order baru. |
| DEC-S159 | Freeze dan triage | Freeze tetap. Enam kriteria triage selesai. Yang menyatakan: Test Lead Functional. Urutan perubahan sesudah freeze ditetapkan. |
| DEC-S160 | Go/No-Go PoC | Tidak dinilai oleh agen delegasi. Forum tetap SteerCo 2, 8 Jan 2027. Aturan hitung N/A dan Lulus dengan catatan diajukan ke SteerCo 1. |
| DEC-S161 | Butir lain | Cara menutup baris log, perpanjangan syarat KK-M20-04 sampai 22 Des, aturan baca RFC aman, penyesuaian tenggat, tagihan bukti backup. |

## 2. Bukti yang dibaca hari ini

RFC baca saja, 19 Des 2026. Empat percobaan pertama ke ADB (10:52 s.d. 10:55 WIB) gagal karena timeout koneksi; pembacaan berhasil mulai 10:56. Tidak ada pembacaan REPOSRC atau T459A. Tidak ada pesan error dari pembacaan yang berhasil.

| No | Sumber | Hasil | Tag |
|---|---|---|---|
| E1 | TRP T459K kelas 047 | KZBWS A, KALVAR kosong, KNTTP M, BWST3 X | [Fakta, Tinggi] |
| E2 | ADB T459K kelas 047 | KZBWS M, KALVAR PPC4, KNTTP M, BWST3 kosong | [Fakta, Tinggi] |
| E3 | TRP T001L plant 1000 dan 2000 | 1.594 baris | [Fakta, Tinggi] |
| E4 | ADB T001L | Total 1.607: plant 2000 = 875, plant 1000 = 726, plant 0001 = 4, plant 0003 = 2. F005 (Stnd JROPP6-005) dan 2304 (Slitting FG OPP) ada di plant 2000. Tiga belas SLoc bernama contoh SAP: 0001/0001, 0001/0088, 0001/0100, 0001/0200, 0003/0001, 0003/0088, 1000/0001, 1000/0100, 1000/0200, 2000/0001, 2000/0088, 2000/0100, 2000/0200 | [Fakta, Tinggi] |
| E5 | MARM SRAANI di TRP dan ADB | Sama di kedua sistem: KG 1/1; M2 819/50000 dengan KZWSO B; ROL 1/1 dengan KZWSO B (satuan khusus batch) | [Fakta, Tinggi] |
| E6 | TRP order asli acuan SRAANI (tipe ZPP2, 1 ROL, sales order 88544/10, UEBTK X) | AFKO IGMNG 0; dua phase di AFVC ber-RMZHL 0; AFRU 0 baris. Order asli ECC tidak punya konfirmasi sendiri | [Fakta, Tinggi] |
| E7 | TC50 dan TC57 | TRP: TC50 146 per plant, TC57 24 per plant (1000 dan 2000). ADB: TC50 146 (1000), 146 (2000), 146 (0001), 90 (0003); TC57 24 per plant | [Fakta, Tinggi] |
| E8 | ADB TRDIR | ZPPC_UPLOAD_SLITROLL_BAPI versi 000007, 06.01.2021 14:48:36; ZW4_BATCH_LUW_TEST versi 000003, 14:51:21. Sama dengan baseline DEC-S149 | [Fakta, Tinggi] |
| E9 | ADB AUFK, MCH1, TRDIR | Tidak ada order dibuat sejak 07.01.2021; tidak ada batch dibuat sejak 07.01.2021; tidak ada program Z ber-UDAT 07.01.2021 s.d. 09.01.2021 (enam baris yang kembali bertanggal 2022 dan 2023, program latihan bawaan image) | [Fakta, Tinggi] |
| E10 | ADB MKPF | 4900000031 (posting 20.11.2023, entri 07.01.2021 13:03:53) dan 5000000014 (entri 07.01.2021 15:25:29) ada; 4900000032 dan 5000000015 tidak ada | [Fakta, Tinggi] |
| E11 | ADB EBEW SRAANI plant 2000 | Sales order 3/10: stok 305,020 KG, nilai 7.853.044 IDR, harga 25.746 IDR/KG, price control S. Sales order 1, 2, 4: stok 0, harga 27.369 | [Fakta, Tinggi] |
| E12 | ADB AFPO E20000900013 | ZPE2, SRAANI, kuantitas 1, GR tercatat 1, UEBTK kosong, sales order 3/10, bukan anggota combination | [Fakta, Tinggi] |
| E13 | ADB AFFW | 0 baris | [Fakta, Tinggi] |
| E14 | Tangkapan layar RZ11 dari Lead Basis (17 Des 15:40) | rdisp/gui_auto_logout: Kernel Default 0, Default Profile 3600, Instance Profile 3600, Current Value 0, Dynamic Parameter Yes, System-Wide Parameter No, asal nilai Dynamic Switching, pesan "Change not permanent, will be lost at server restart" | [Fakta, Tinggi untuk isi gambar] |
| E15 | Tangkapan layar DBA Cockpit dari Lead Basis (17 Des 09:08) | Complete Data Backup, Finished successfully, 07.01.2021 08:22:00 s.d. 09:02:25, prefix FULL_20261217_PRE01_RE1 | [Fakta, Tinggi untuk isi gambar] |
| E16 | Buku skrip `UJI_PoC\skrip_uji_PoC_v2.xlsx` | UT-ES-01 (P2): "Buat SLoc produksi dan SLoc FG plant 2000 bila belum ada". ST-ES-02 (P2): "T001L jumlah baris = 1594; jika tidak ada jalankan UT-ES-01". ST-PP-06 (P3): "Selisih baris = 0 terhadap snapshot". ST-PP-02 (P1): "205 baris; 0 baris yatim". Dari 24 skrip: P1 15, P2 6, P3 3 | [Fakta, Tinggi] |
| E17 | `MUAT\LOG_PEMUATAN_ADB.md` | 27 Nov 10:16: "Simpan M06_PP (63 tabel, PP-PI tidak dimuat)". Tidak ada entri muat TC50, TC51, TC53, TC55, TC57. TC52 ditambah 1 baris pada 13 Des 03:23 (destination Z1 plant 2000) | [Fakta, Tinggi untuk isi log] |
| E18 | Lembar verifikasi CK11N ST-PP-07 revisi 17 Des 10:00 (PDF) | Kolom tanda tangan dan tanggal kosong pada teks PDF | [Fakta, Sedang: tanda tangan berupa gambar tidak terbaca dari teks] |
| E19 | Grup WA dan lampiran (katalog 19 Des) | Lihat katalog | [Fakta, Tinggi untuk yang terbaca] |

Batas: perubahan config di luar tabel yang dibaca tidak bisa dibuktikan tidak ada, karena table logging ADB tidak aktif. Nilai RZ11 saat ini tidak dibaca ulang (bukan tabel). Kesamaan isi T001L baris demi baris dengan ECC tidak diperiksa; yang cocok adalah jumlahnya.

## 3. DEC-S152: K1, UT-ES-01 N/A

**Konteks.** Test Lead Functional tidak menjalankan UT-ES-01 dan mengusulkan N/A. Dengan N/A, eksekusi 19 skrip miliknya menjadi 18 dari 18; tanpa N/A, 18 dari 19 = 94,7%, di bawah ambang 95% kriteria baris 3.

**Opsi.**
- A. Setujui N/A, tanpa OX09.
- B. Tolak N/A, jalankan OX09 membuat SLoc contoh berawalan UJI dengan IZIN FIX.
- C. Biarkan berstatus tidak dijalankan.

**Keputusan.** Opsi A. UT-ES-01 berstatus N/A untuk siklus 1. OX09 tidak dijalankan dan tidak ada SLoc contoh baru.

**Alasan.**
1. Skrip ini bersyarat menurut buku skrip sendiri: dijalankan hanya "bila belum ada" SLoc produksi dan SLoc FG. (E16) [Fakta, Tinggi]
2. Syaratnya tidak terpenuhi: F005 dan 2304 ada di plant 2000 (E4) dan dipakai posting uji resmi, GI 4900000031 dan GR 5000000014 (E10). [Fakta, Tinggi; SLoc pada dokumen: Sumber Test Lead Functional]
3. Opsi B menambah config di sistem yang sedang freeze, menambah selisih T001L, dan butuh persetujuan nama dari key user Gudang yang belum ada. Bukti baru yang didapat nol. [Penilaian, Tinggi]
4. Opsi C menyamakan skrip yang syaratnya tidak berlaku dengan skrip yang dilewati. [Penilaian, Tinggi]

**Aturan hitung (supaya angka tidak terlihat diatur).**
- N/A karena syarat skrip tidak berlaku keluar dari penyebut dan ditulis terpisah.
- Paket bukti menampilkan dua angka: 18 dari 19 = 94,7% dan 18 dari 18 = 100%.
- Untuk 24 skrip uji 17 Des: bila lima skrip di luar daftar Test Lead Functional berstatus resmi, hasilnya 23 dari 24 = 95,8% walau UT-ES-01 dihitung tidak dijalankan. [Inferensi, Tinggi]
- Teks Kriteria v1.1 tidak diubah. Tafsir ini dicatat sebagai DEC dan diratifikasi di SteerCo 1 (DEC-S160).

**Dampak per role.**
- Test Lead Functional: menulis "N/A, syarat skrip tidak terpenuhi, SLoc F005 dan 2304 sudah ada" dan rujukan bukti ST-ES-02 di lembar eksekusi; menampilkan dua angka di paket v3.
- Lead functional non-FICO (MM): tidak ada pekerjaan OX09 sekarang. Kemampuan membuat SLoc lewat OX09 diuji di siklus 2 bila ada kebutuhan SLoc baru yang nyata.
- Role lain: tidak ada.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-01 | Catat N/A UT-ES-01 dengan alasan dan bukti di lembar eksekusi dan paket v3 | Test Lead Functional | Sen 21 Des 12:00 |
| TL-02 | Masukkan "uji buat SLoc lewat OX09" ke daftar skrip siklus 2 bila ada kebutuhan SLoc baru | Lead functional non-FICO (MM) | Sebelum siklus 2 |

## 4. DEC-S153: K3, T001L 1.607 lawan 1.594

**Konteks.** Kriteria ST-ES-02 menulis T001L = 1.594 baris (angka paket). ADB berisi 1.607 baris.

**Opsi.**
- A. Terima selisih 13 baris sebagai terjelaskan; tidak ada penghapusan sekarang.
- B. Hapus 13 baris supaya angka sama dengan paket.
- C. Catat sebagai defect config.

**Keputusan.** Opsi A. Selisih 13 baris diterima sebagai terjelaskan dan bukan defect. Tidak ada penghapusan selama freeze. Label akhir ST-ES-02 ditetapkan Test Lead Functional.

**Alasan.**
1. Baris paket lengkap: ECC plant 1000 dan 2000 = 1.594 (E3); ADB plant 1000 dan 2000 = 1.601 = 1.594 ditambah 7. (E4) [Fakta, Tinggi untuk jumlah; Inferensi, Tinggi untuk "lengkap"]
2. Ketiga belas baris selisih teridentifikasi satu per satu dan semuanya bernama contoh SAP: 6 di plant contoh 0001 dan 0003, 7 di plant 1000 dan 2000. (E4) [Fakta, Tinggi]
3. Tujuh baris di plant 1000 dan 2000 kemungkinan ikut tersalin dari plant acuan saat plant dibuat. [Inferensi, Sedang]
4. Menghapus config saat freeze hanya untuk mencocokkan angka melanggar DEC-S150 dan tidak menambah bukti. [Penilaian, Tinggi]

**Catatan untuk label.** Kriteria tertulis "= 1594" tidak terpenuhi secara harfiah. Untuk pola yang sama, ST-PP-02 diberi label Lulus dengan catatan. Test Lead Functional menimbang label yang konsisten; agen delegasi tidak menetapkan label.

**Dampak per role.**
- Test Lead Functional: mengunci status ST-ES-02 dan melampirkan daftar 13 baris.
- Lead functional non-FICO (MM): memutuskan nasib 7 SLoc salinan di plant 1000 dan 2000 (hapus atau biarkan) sebagai butir perapian Realize. Sebelum menghapus: cek tidak ada stok dan tidak dipakai data master.
- PM: OI-17D-65 baru.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-03 | Kunci status ST-ES-02 dengan daftar 13 baris sebagai bukti | Test Lead Functional | Sen 21 Des 12:00 |
| TL-04 | Tulis keputusan hapus atau biarkan untuk 7 SLoc salinan (plant 1000: 0001, 0100, 0200; plant 2000: 0001, 0088, 0100, 0200) di daftar perapian Realize | Lead functional non-FICO (MM) | 8 Jan 2027 |

## 5. DEC-S154: K4, ST-PP-06 tanpa snapshot PRE-01

**Konteks.** ST-PP-06 (P3) membuktikan keluarga tabel PP-PI tidak berubah oleh muat, dengan membandingkan jumlah baris TC50, TC51, TC53, TC55, TC57 terhadap snapshot PRE-01. Snapshot itu tidak pernah dibuat. Test Lead Functional memakai ECC sebagai pembanding.

**Opsi.**
- A. Terima pembanding ECC ditambah log muat untuk siklus 1; label Lulus dengan catatan.
- B. Wajibkan snapshot PRE-01 lalu uji ulang.
- C. Nyatakan Lulus penuh.

**Keputusan.** Opsi A, dengan tiga tambahan:
1. Label ST-PP-06 tetap Lulus dengan catatan, tidak naik menjadi Lulus.
2. Test Lead Functional melengkapi hitungan TC51, TC53, TC55 di ADB dan ECC. Baru TC50 dan TC57 yang dibandingkan.
3. Snapshot baseline B0 diambil sebelum perubahan config pertama sesudah freeze. Snapshot PRE-01 lama tidak dikejar.

**Alasan.**
1. Jumlah baris ADB sama dengan ECC: TC50 146 per plant, TC57 24 per plant. (E7) [Fakta, Tinggi]
2. Log muat mencatat paket M06_PP disimpan tanpa keluarga PP-PI, dan tidak ada entri muat untuk kelima tabel. (E17) [Fakta, Tinggi untuk log; Inferensi, Tinggi untuk "tidak berubah oleh muat", dengan asumsi log lengkap]
3. Snapshot "sebelum muat" tidak bisa dibuat mundur. Satu-satunya jalan adalah memulihkan checkpoint backup migrasi ke sistem lain, terlalu mahal untuk skrip P3. [Penilaian, Tinggi]
4. Pembanding ECC menjawab "sama dengan ECC", bukan "tidak berubah oleh muat". Karena itu label tetap dengan catatan dan kriteria 7 (diff snapshot) tetap BELUM. [Penilaian, Tinggi]

**Isi snapshot B0.** Ekspor baca saja, bertanggal, dengan checksum, minimal: T399X, TCO11, TCORU, TCX00, T460A, T350W, QPAC (daftar PRE-01 langkah 2), ditambah TC50, TC51, TC52, TC53, TC55, TC57, T459K, T006, T160M, TVTY, TCUBN, T001L. T459A tidak dibaca lewat RFC (pernah memicu dump); bila perlu, Lead membacanya lewat SE16N tampil.

**Dampak per role.**
- Test Lead Functional: melengkapi tiga tabel, mengunci label.
- PM (PMO/AI): menyiapkan snapshot B0 lewat RFC baca saja di luar jam uji.
- Lead Basis: menyimpan B0 di luar SAP dengan checksum.
- SteerCo: memutuskan perlakuan kriteria 7 (DEC-S160).

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-05 | Hitung TC51, TC53, TC55 di ADB dan ECC; kunci label ST-PP-06 | Test Lead Functional | Sen 21 Des 12:00 |
| TL-06 | Ambil snapshot baseline B0 dan simpan dengan checksum | PM (PMO/AI) menyiapkan; Lead Basis menyimpan | Sebelum perubahan config pertama sesudah freeze |

## 6. DEC-S155: K5, activity konfirmasi 0 dan konversi ROL/KG SRAANI

**Konteks.** Pada UT-PP-01, konfirmasi COR6N menyimpan activity 0. Sebabnya: yield dikonfirmasi 1 ROL, MARM menulis 1 ROL = 1 KG, sedangkan recipe memakai 60 MIN per 3.125 KG, sehingga usulan activity 0,019 MIN dan tersimpan 0. Nilai GR tetap cocok (selisih 0). Test Lead Functional mengusulkan open item konversi ROL/KG dan uji ulang di siklus 2. [Sumber Lead FICO dan Test Lead Functional, 17 Des; Tinggi]

**Opsi.**
- A. Buka baris log; MARM tidak diubah; uji ulang di siklus 2 dengan desain yang meniru ECC.
- B. Ubah MARM ROL menjadi sekitar 152 KG sekarang.
- C. Batalkan konfirmasi 140 lewat CORS dan konfirmasi ulang dalam KG sekarang.
- D. Tidak mencatat.

**Keputusan.** Opsi A.
1. Open item disetujui. Temuan memakai baris OI-17D-64 yang dibuka PM pada 19 Des pukul 11:03 (klasifikasi dan severity usulan: Defect Data, Sev3; ditetapkan final oleh Test Lead Functional saat triage). Tidak dibuat baris kedua.
2. MARM SRAANI TIDAK diubah.
3. Konfirmasi 140 tidak dibatalkan. UT-PP-01 tetap Lulus dengan catatan (label oleh Test Lead Functional).
4. Sebelum menulis skrip uji ulang, Lead FICO dan Lead functional non-FICO (PP) membaca di ECC (baca saja) di order mana konfirmasi dan activity dicatat dan dengan satuan apa, lalu menulis rencana uji satu halaman.

**Alasan.**
1. MARM SRAANI di ADB sama dengan ECC: ROL 1/1 dengan penanda satuan khusus batch. Faktor nyata 152,01 KG per ROL ada di klasifikasi batch, bukan di MARM. (E5) [Fakta, Tinggi] Mengubah MARM berarti menyimpang dari ECC (DEC-S120) dan mengganggu proportion unit.
2. Di ECC, order asli acuan tidak punya konfirmasi sama sekali. (E6) [Fakta, Tinggi] Jadi konfirmasi di order asli, yang dilakukan UT-PP-01, bukan pola ECC. Dugaan: ECC mencatat konfirmasi dan activity di combined order. [Inferensi, Sedang; Verifikasi oleh Lead PP] Diagnosis PM di OI-17D-64 searah: konfirmasi ECC lain memakai yield nyata ratusan sampai ribuan KG dengan activity terisi. [Sumber PM 19 Des, Sedang; tidak dibaca ulang oleh agen delegasi]
3. Opsi C berarti posting di luar skrip saat freeze dan mengubah bukti uji resmi. [Penilaian, Tinggi]
4. Variance akan muncul saat settlement order siklus 1. Itu akibat data uji, bukan temuan baru. [Sumber Lead FICO, Sedang]

**Dampak per role.**
- Lead FICO dan Lead functional non-FICO (PP): rencana uji ulang satu halaman.
- Test Lead Functional: menetapkan klasifikasi final OI-17D-64 saat triage, termasuk apakah menjadi DEF. Fakta ECC di atas bisa mengubah klasifikasi dari Defect Data menjadi desain skrip.
- Lead ABAP: tidak ada perubahan program untuk butir ini.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-07 | Baca di ECC (baca saja): combined order yang memuat order acuan, AFRU-nya (yield, satuan, activity). Tulis rencana uji ulang satu halaman | Lead FICO; Lead functional non-FICO (PP) | Rab 23 Des |
| TL-08 | Tetapkan klasifikasi dan severity final OI-17D-64 (tetap OI atau menjadi DEF) | Test Lead Functional | Saat triage |
| TL-09 | Jalankan uji ulang activity | Lead FICO; Lead functional non-FICO (PP); saksi Test Lead | Siklus 2, sesudah SteerCo 1 memutuskan lanjut |

## 7. DEC-S156: SteerCo 1

**Konteks.** SteerCo 1 dijadwalkan 18 Des sebagai sesi gate interim. Katalog tidak menemukan undangan, notulen, hasil, atau pesan penundaan di grup. Project Sponsor cuti 17 dan 18 Des. [Fakta, Tinggi untuk ketiadaan bukti di grup; Inferensi, Sedang untuk "belum terlaksana"]

**Opsi.**
- A. Jadwal ulang sebagai rapat; keputusan mendesak diambil tertulis hari ini lalu diratifikasi di rapat.
- B. Ganti seluruhnya dengan keputusan sirkuler.
- C. Lewati, gabung ke SteerCo 2 pada 8 Jan 2027.

**Keputusan.** Opsi A.
1. Status SteerCo 1: BELUM ADA BUKTI TERLAKSANA. Dokumen ini tidak menyatakan SteerCo sudah berlangsung. Bila ternyata sudah, Project Sponsor mengoreksi dengan satu kalimat dan notulennya dicatat.
2. SteerCo 1 dijadwal ulang sebagai rapat 30 menit. Usulan default: Senin 21 Des 2026 pukul 13:30 WIB; cadangan Selasa 22 Des. Project Sponsor mengonfirmasi atau mengganti jamnya di grup.
3. SteerCo 1 tidak diganti keputusan sirkuler.
4. Keputusan DEC-S152 s.d. DEC-S161 berstatus "keputusan tertulis di antara sesi" dan diratifikasi di rapat itu, bersama DEC-S139 s.d. DEC-S151.
5. Posisi sementara sampai rapat terlaksana: setara TAHAN. Tim tidak membuka client atau kalender posting siklus 2 dan tidak menjalankan aksi tak terbalik baru. Pekerjaan tutup siklus 1 dan pemenuhan syarat tetap berjalan.

**Alasan.**
1. Keputusan Q-Gate 1 (K1 syarat 4) menuntut Project Sponsor menandatangani lembar gate interim di sesi. Tanda tangan gate, tulisan verifikasi kriteria, dan nama orang tidak bisa didelegasikan ke AI. [Fakta, Tinggi; KEPUTUSAN_QGATE1_K1-K7 bagian 5]
2. Risk 30 mencatat bahaya keputusan SteerCo yang diambil sebelum rapat; mitigasinya memutus di forum dengan notulen sebagai dasar. [Fakta, Tinggi]
3. K4 syarat 3 mengizinkan keputusan mendesak diambil tertulis di antara sesi lalu diratifikasi. Itu dasar sepuluh DEC hari ini. [Fakta, Tinggi]
4. Opsi C membiarkan pilihan Lanjut bersyarat atau TAHAN menggantung tiga minggu. [Penilaian, Tinggi]

**Paket bukti SteerCo 1.**
| No | Dokumen | Penyusun (role) |
|---|---|---|
| 1 | Paket status uji v3: 24 skrip, dua angka eksekusi, P1, P2, P3 | Test Lead Functional |
| 2 | Status SteerCo v6 (memperbarui v5 dengan hasil uji) | PM (PMO/AI) |
| 3 | Dokumen ini dan daftar DEC-S139 s.d. DEC-S161 untuk ratifikasi | PM (PMO/AI) |
| 4 | Defect Log posisi 19 Des dan RAID (risiko 30, 36, 45 s.d. 50) | PM (PMO/AI) |
| 5 | Lembar gate interim "Tidak lulus (interim)" dengan pilihan Lanjut bersyarat atau TAHAN, dan status syarat keras S2 s.d. S5 | PM (PMO/AI) menyusun; Project Sponsor menandatangani |
| 6 | Lembar posisi 13 kriteria (bagian 11 dokumen ini) | PM (PMO/AI) |

**Agenda yang diputuskan di rapat, bukan oleh agen delegasi.** Tanda tangan lembar gate interim; Lanjut bersyarat atau TAHAN; ratifikasi DEC delegasi; aturan hitung N/A dan Lulus dengan catatan; perlakuan kriteria 7 dan 8; jadwal string test dan realisme tanggal 8 Jan 2027; paraf DEC-S115 s.d. DEC-S118; blok verifikasi Kriteria v1.1.

**Dampak per role.** Semua role menahan pembukaan siklus 2 dan aksi tak terbalik (termasuk aktivasi batch status management DEC-S135, aktivasi actual costing, T320 gerbang B, geser periode MM) sampai rapat memutuskan.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-10 | Konfirmasi jam SteerCo 1 di grup (atau koreksi bila sudah terlaksana) | Project Sponsor | Sen 21 Des 09:00 |
| TL-11 | Siapkan paket bukti nomor 2 s.d. 6 | PM (PMO/AI) | Sen 21 Des 12:00 |
| TL-12 | Siapkan paket status uji v3 | Test Lead Functional | Sen 21 Des 12:00 |
| TL-13 | Tulis notulen satu halaman dan masukkan keputusan ke Decision Log | PM | Hari rapat |

## 8. DEC-S157: RZ11 rdisp/gui_auto_logout dari 3.600 menjadi 0 saat freeze

**Konteks.** 17 Des 15:27 Lead FICO melaporkan sesi SAP GUI penguji sering terputus. 15:40 Lead Basis mengubah nilai dinamis parameter dari 3.600 detik menjadi 0 lewat RZ11, tanpa restart, lalu mengumumkannya di grup dengan tangkapan layar. DEC-S150 mensyaratkan persetujuan tertulis Test Lead Functional untuk perubahan parameter saat jam uji; persetujuan itu tidak terlihat di grup sebelum 15:40. Test Lead Functional sendiri mencantumkan butir ini sebagai kebutuhan uji (ringkasan 16:05) dan menyatakannya selesai 18 Des. [Fakta, Tinggi untuk pesan; Inferensi, Sedang untuk ketiadaan izin di luar grup]

**Opsi.**
- A. Ratifikasi bersyarat; kembalikan ke 3.600 sesudah triage selesai.
- B. Kembalikan sekarang.
- C. Jadikan permanen lewat profil.
- D. Catat sebagai pelanggaran freeze.

**Keputusan.** Opsi A. Perubahan diratifikasi sebagai pengecualian freeze kategori "lingkungan pendukung uji".

Syarat:
1. Lingkup hanya nilai dinamis parameter ini. Tidak ada perubahan profil (RZ10) dan tidak ada restart untuk keperluan ini.
2. Nilai 0 berlaku sampai Test Lead Functional menulis "triage selesai". Paling lambat satu hari kerja sesudahnya, Lead Basis mengembalikan ke 3.600 lewat RZ11, atau menyatakan nilai sudah kembali karena restart, lalu menulis hasil baca Current Value di grup.
3. Lead Basis menulis satu baris catatan di grup: parameter, nilai sebelum, nilai sesudah, jam, pemohon, alasan, cara membalik, dan tangkapan layar Change History RZ11.
4. Bila sesi uji berikutnya butuh waktu idle lebih panjang, pakai nilai terbatas (misalnya 7.200 s.d. 14.400 detik), bukan 0, lewat jalur butir 5.
5. Jalur ringan "IZIN BASIS" untuk perubahan parameter atau lingkungan selama freeze: tulis "IZIN BASIS: parameter, nilai sebelum, nilai sesudah, alasan, cara membalik", tunggu jawaban "ok" Test Lead Functional, jalankan, lalu tulis hasil baca.

**Alasan.**
1. Perubahan tidak menyentuh config bisnis, data, atau ABAP. Dampak ke hasil uji nol; manfaatnya mengurangi sesi terputus saat posting. [Penilaian, Tinggi]
2. Perubahan dinamis, hilang sendiri saat restart, dan nilai profil tetap 3.600. (E14) [Fakta, Tinggi] Keterbalikan tinggi.
3. Lead Basis mengumumkan sendiri dengan bukti dalam 13 menit. Yang kurang hanya urutan: "ok" Test Lead Functional sebelum eksekusi. Ini celah urutan, bukan kesalahan orang; polanya sama dengan lesson 16 Des. [Penilaian, Tinggi]
4. Nilai 0 selamanya tidak sehat: sesi idle tidak pernah ditutup. Nilai yang direkomendasikan layar RZ11 adalah 3.600. (E14) [Fakta, Tinggi]
5. Opsi B mengganggu triage dan uji ulang lewat remote. Opsi C menambah perubahan profil dan restart. Opsi D tidak sebanding dengan dampaknya.

**Dampak per role.**
- Lead Basis: tiga hal tertulis (catatan, Change History, pengembalian). Juga memeriksa mengapa ADB tidak terjangkau 19 Des 10:52 s.d. 10:55 WIB dan apakah ada restart sejak 17 Des 15:40. Bila ada restart, nilai sudah kembali ke 3.600 dengan sendirinya.
- Test Lead Functional: pemegang "ok" untuk IZIN BASIS.
- PM: OI-17D-67 dan Risk 47.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-14 | Tulis catatan perubahan dan lampirkan Change History RZ11; laporkan status ADB 19 Des pagi dan ada tidaknya restart | Lead Basis | Sen 21 Des 10:00 |
| TL-15 | Kembalikan ke 3.600 dan tulis hasil baca Current Value | Lead Basis | Satu hari kerja sesudah "triage selesai" |

## 9. DEC-S158: T459K kelas 047 dari KZBWS M ke A (ikut ECC)

**Konteks.** ADB menilai stok sales order SRAANI per sales order (KZBWS M, harga EBEW). ECC menilainya dengan harga material (KZBWS A). Lead FICO dan Lead functional non-FICO (SD) mengusulkan penyamaan; rencana final 18 Des. Project Sponsor menulis 16 Des 17:22: "saya ikut rekomendasi" kedua Lead. Test Lead Functional bertanya: (a) cukup keputusan khusus PoC? (b) perlu open item terpisah? (c) siapa pemilik keputusan akhir?

**Opsi.**
- A. Setujui sekarang; eksekusi sesudah triage selesai dengan prasyarat.
- B. Eksekusi sekarang dengan IZIN FIX saat freeze.
- C. Tunda sampai SteerCo 1.
- D. Biarkan M selama PoC.

**Keputusan.** Opsi A. Perubahan T459K 047 di ADB DISETUJUI. Sasaran: tiga field penentu valuasi sama dengan ECC.

| Field | ADB sekarang | Sasaran (= ECC) |
|---|---|---|
| KZBWS | M | A |
| KALVAR | PPC4 | kosong |
| BWST3 | kosong | X |

Catatan: rencana final Lead FICO menyebut KZBWS dan KALVAR. BWST3 terbaca berbeda hari ini (E1, E2). Lead FICO mengonfirmasi BWST3 saat pre-check; field lain tidak diubah tanpa laporan.

Delapan prasyarat, berurutan:
1. Test Lead Functional sudah menulis "triage selesai". Sebelum itu tidak ada perubahan; butir ini bukan pemblokir skrip sehingga tidak layak IZIN FIX (DEC-S150 bagian 4.4).
2. Backup sesudah uji (POST-01) sukses dan ID-nya tertulis di grup. Backup PRE-01 selesai 09:02, sebelum dokumen uji diposting (13:03 dan 15:25), jadi belum memuat bukti uji. (E10, E15) Bila backup tidak bisa sukses dalam dua hari kerja: bukti uji diekspor ke luar SAP dan dikonfirmasi Test Lead Functional, lalu perubahan satu baris ini boleh jalan dengan nilai sebelum tercatat.
3. Snapshot baseline B0 memuat baris T459K 047 lengkap (DEC-S154).
4. Pre-check Lead FICO: bandingkan seluruh baris 047 dengan ECC; pastikan OVZG menerima perubahan selama stok sales order 3/10 masih ada. Bila ditolak: berhenti dan lapor; pengosongan stok butuh keputusan tersendiri.
5. Lead FICO menulis "AKAN AKTIF: T459K 047, tiga field, tujuan ikut ECC (DEC-S158)"; Lead functional non-FICO (SD) menjawab setuju.
6. Satu perubahan, dikerjakan Lead FICO lewat OVZG (hands-on). Bila client tertutup untuk customizing, Lead Basis membukanya lewat jalur IZIN BASIS atau PM memuat lewat loader dengan folder rollback.
7. Baca balik oleh pihak lain (Test Lead Functional lewat SE16N tampil, atau PM lewat RFC); catat jam, nilai sebelum dan sesudah di LOG_PEMUATAN_ADB dan OI-17D-59; tulis "SUDAH AKTIF".
8. Uji ulang dengan sales order baru. Sales order 1 s.d. 5 dan stok 305,020 KG di sales order 3/10 tidak disentuh, sebagai pembanding.

Harapan uji ulang: item sales order baru ber-KZBWS A; tidak ada segmen EBEW baru; nilai GR = kuantitas x harga MBEW 30.585 IDR/KG. Lead FICO menetapkan angka acuan sebelum posting. Perilaku KZBWS A di 1909 dengan Material Ledger berstatus [Verifikasi] sampai uji ini selesai.

Jawaban atas tiga pertanyaan:
- (a) Ya, ini keputusan untuk ADB PoC. Arah Realize: 047 dibangun A sejak awal (default ikut ECC, DEC-S120).
- (b) Ya, open item terpisah: OI-17D-70 "To-Be valuasi stok sales order strategy group 26", untuk fit-to-standard Explore.
- (c) Pemilik keputusan config PoC: Lead FICO, dengan persetujuan Lead functional non-FICO (SD) dan konsultasi PP. Pemilik keputusan To-Be: manajer pemilik proses costing pada gate Explore.

**Alasan.**
1. Beda config terbukti. (E1, E2) Bisnis tidak butuh nilai stok per sales order. [Sumber Lead SD, Sedang]
2. Tidak ada DEC yang meminta 047 berbeda; kemungkinan terlewat saat config PoC dibangun. [Inferensi Lead SD, Sedang]
3. Perubahan satu baris dan bisa dibalik. Yang tidak bisa dibalik hanya dokumen yang diposting sesudahnya; itu sebabnya ada prasyarat backup dan sales order baru. [Penilaian, Tinggi]
4. Opsi B melanggar freeze tanpa manfaat. Opsi C menunda tanpa menambah bukti, sedangkan arahan Project Sponsor sudah ada dan perubahan bisa dibalik. Opsi D membiarkan nilai stok dan HPP PoC berbeda dari ECC.

**Dampak per role.**
- Lead FICO: pre-check, eksekusi, angka acuan uji ulang.
- Lead functional non-FICO (SD): persetujuan, sales order baru.
- Lead functional non-FICO (PP): order dan GR uji ulang.
- Lead Basis: backup POST-01.
- Test Lead Functional: saksi, baca balik, penutupan OI-17D-59.
- Lead ABAP: tidak ada.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-16 | Backup POST-01 sukses, ID di grup | Lead Basis | Sebelum perubahan pertama sesudah freeze; target Sen 21 Des |
| TL-17 | Pre-check seluruh baris 047 dan uji terima OVZG | Lead FICO | Satu hari kerja sesudah "triage selesai" |
| TL-18 | Eksekusi perubahan dan baca balik | Lead FICO; baca balik Test Lead Functional atau PM | Satu hari kerja sesudah TL-16 dan TL-17 |
| TL-19 | Uji ulang sales order baru sampai GR; hasil di grup | Lead functional non-FICO (SD, PP); Lead FICO | Dua hari kerja sesudah TL-18 |
| TL-20 | Catat OI-17D-70 di backlog fit-to-standard | Lead FICO; PM | 8 Jan 2027 |

Rollback: kembalikan tiga field ke M, PPC4, kosong lewat OVZG. Dokumen yang sudah diposting untuk sales order baru tetap ada.

## 10. DEC-S159: status freeze DEC-S150 dan kriteria triage selesai

**Konteks.** Freeze berlaku sejak 16 Des 15:30 sampai Test Lead Functional menulis "triage selesai". Uji selesai 17 Des, tetapi triage tertahan karena K1, K3, K4, K5 belum diputuskan dan Test Lead ABAP tidak tersedia 17 dan 18 Des.

**Opsi.**
- A. Freeze tetap; tetapkan kriteria triage selesai dan pengganti saksi.
- B. Cabut freeze hari ini lewat keputusan Sponsor.
- C. Freeze tetap tanpa kriteria tertulis.

**Keputusan.** Opsi A.
1. Freeze DEC-S150 tetap berlaku. Tidak ada tanggal kedaluwarsa.
2. Yang menyatakan triage selesai: Test Lead Functional, dengan menulis "triage selesai" di grup. PM mencatat jamnya di RAID. Project Sponsor tetap dapat mencabut freeze dengan keputusannya sendiri.
3. Enam kriteria triage selesai:

| Kode | Kriteria | Bukti |
|---|---|---|
| T1 | Ke-24 skrip uji 17 Des berstatus final (Lulus, Lulus dengan catatan, Gagal, Tertahan, N/A), termasuk lima skrip di luar daftar Test Lead Functional: PRE-01, ST-FND-01, UT-FND-01, ST-PP-05, ST-PP-07 | Lembar eksekusi |
| T2 | Setiap temuan hari uji punya baris log dengan klasifikasi dan severity terkonfirmasi | Defect Log |
| T3 | Setiap baris "Siap ditutup" diputuskan: ditutup atau dibuka lagi | Defect Log |
| T4 | Lembar eksekusi diparaf Test Lead Functional dan penandatangan DEC-S107; saksi sesuai DEC-S127 | Lembar bertanda tangan |
| T5 | Bukti uji tersimpan di luar SAP dan daftar dokumen SAP yang terposting tertulis | Folder bukti; daftar 4 dokumen |
| T6 | Catatan integritas freeze: daftar perubahan selama freeze dan baca ulang baseline TRDIR oleh pihak independen | Catatan triage |

4. Keputusan PM yang ditunggu triage sudah diberikan (DEC-S152 s.d. DEC-S155). Tidak ada lagi butir triage yang menunggu PM.
5. Pengganti saksi bila Test Lead ABAP belum tersedia Sen 21 Des 10:00: (a) Test Lead Functional membaca TRDIR lewat SE16N tampil (dua program, VERN dan STIME); ia independen dari pemilik program. (b) Test Lead Functional menetapkan severity OI-17D-57 dan OI-17D-60 dengan masukan Lead ABAP dan menandainya "tanpa saksi independen". (c) Test Lead ABAP meninjau paket bukti dan memaraf susulan paling lambat Rab 23 Des. (d) Test Lead Functional menulis di lembar eksekusi siapa yang menyaksikan tiap skrip pada 17 Des. Bila Test Lead ABAP memang tidak menyaksikan, pendampingan Lead ABAP pada UT-PP-01 dicatat sebagai deviasi DEC-S127 yang diterima untuk PoC sandbox, dengan tinjauan susulan butir (c). Grup tidak memuat pesan Test Lead ABAP sejak 16 Des 16:55. [Fakta, Tinggi untuk grup; kehadiran di luar grup tidak diketahui]
6. T1 tanpa lembar ST-PP-07 bertanda tangan: ST-PP-07 berstatus Tertahan, bukan Lulus (aturan DEC-S145). Status final tetap bisa dikunci.
7. Target: Sen 21 Des 12:00. Bila tidak tercapai, freeze berlanjut dan Test Lead Functional menulis butir yang kurang.

Urutan perubahan sesudah freeze dicabut (satu per satu, masing-masing dengan "AKAN AKTIF" dan "SUDAH AKTIF"):

| Urut | Perubahan | Dasar | Catatan |
|---|---|---|---|
| 0 | Backup POST-01 dan snapshot B0 | DEC-S154, DEC-S158 | Sebelum perubahan apa pun |
| 1 | T459K 047 | DEC-S158 | Delapan prasyarat |
| 2 | T006 ROL dan KG ikut ECC | DEC-S142 | Lima syaratnya tetap; masa keberatan Lead MM lewat 18 Des tanpa keberatan di grup |
| 3 | ZPP003P: uji ulang versi 7 bersaksi, pindah paket ZADB, ATC | DEC-S133, DEC-S149 | Saksi Test Lead ABAP |
| 4 | Perapian order dan batch pilot | OI-17D-40 | Sesudah butir 3 |
| 5 | Pengembalian rdisp/gui_auto_logout | DEC-S157 | Lead Basis |
| Ditahan | Batch status management (DEC-S135), geser periode MM, client siklus 2, aktivasi actual costing, T320 gerbang B | DEC-S156 | Menunggu SteerCo 1 |

**Bukti integritas freeze per 19 Des 11:00.** Baseline program tidak berubah (E8). Tidak ada order, batch, atau perubahan program Z baru (E9). Dokumen material sejak uji hanya dua dokumen skrip (E10); konfirmasi 140 dan release order sesuai laporan Test Lead Functional. T459K 047 tidak berubah (E2). AFFW 0 (E13). Satu perubahan lingkungan: RZ11 (DEC-S157). [Fakta, Tinggi untuk yang dibaca; batas di bagian 2]

**Alasan.**
1. Freeze melindungi nilai bukti uji; mencabutnya sebelum status final berarti status dikunci di sistem yang sudah berubah. [Penilaian, Tinggi]
2. Kata "triage selesai" tanpa kriteria membuat Test Lead Functional menunggu PM dan PM menunggu Test Lead. [Fakta, Tinggi: lihat pesan 17 dan 18 Des]
3. Verifikasi independen tidak boleh bergantung pada satu orang. [Penilaian, Tinggi]

**Dampak per role.**
- Test Lead Functional: memegang daftar T1 s.d. T6 dan pernyataan.
- Lead FICO: hasil resmi ST-PP-05, ST-PP-07 (lembar bertanda tangan), UT-FND-01, ST-FND-01.
- Lead Basis: hasil resmi PRE-01 (ID backup).
- Lead ABAP: tetap tanpa aktivasi, tanpa run program Z yang menulis data.
- Test Lead ABAP: konfirmasi ketersediaan; tinjauan susulan.
- PM (PMO/AI): mencatat jam pencabutan; tidak memuat config.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-21 | Kirim hasil resmi lima skrip ke Test Lead Functional | Lead FICO (4 skrip); Lead Basis (PRE-01) | Sen 21 Des 10:00 |
| TL-22 | Penuhi T1 s.d. T6, tulis "triage selesai" atau daftar yang kurang | Test Lead Functional | Sen 21 Des 12:00 |
| TL-23 | Konfirmasi ketersediaan; baca TRDIR dan paraf susulan | Test Lead ABAP | Konfirmasi Sen 21 Des 10:00; paraf Rab 23 Des |
| TL-24 | Catat jam "triage selesai" di RAID | PM (PMO/AI) | Saat pernyataan |

## 11. DEC-S160: status Go/No-Go PoC dan jalan menuju 8 Jan 2027

**Konteks.** Kriteria v1.1 (13 baris) disetujui 14 Des (DEC-S114). DEC-S125 dan DEC-S138: GO 16 Des hanya izin memulai uji; Go/No-Go PoC dinilai di SteerCo 2, 8 Jan 2027, berlabel "Go/No-Go PoC sandbox (internal)" (DEC-S127). Keputusan Go atau No-Go milik penandatangan proses, bukan PM, bukan AI.

**Opsi.**
- A. Tidak menilai sekarang; forum tetap SteerCo 2; aturan hitung diajukan ke SteerCo 1; posisi sementara dan rencana kerja ditulis.
- B. Agen delegasi menyatakan Go bersyarat berdasarkan hasil 17 Des.
- C. Go/No-Go diputuskan sirkuler sebelum 8 Jan.

**Keputusan.** Opsi A.
1. Status Go/No-Go PoC: BELUM DINILAI. Agen delegasi tidak menyatakan Go, Go bersyarat, atau No-Go.
2. Forum tetap SteerCo 2, Jumat 8 Jan 2027, dalam rapat dengan notulen. Tidak sirkuler.
3. Tiga aturan hitung diajukan ke SteerCo 1 untuk diratifikasi sebelum hasil berikutnya masuk:
   - R1. N/A karena syarat skrip tidak berlaku keluar dari penyebut; dua angka tetap ditampilkan (DEC-S152).
   - R2. Lulus dengan catatan dihitung Lulus hanya bila hasil yang diharapkan skrip tercapai dan catatannya punya baris log berpemilik dan bertenggat; hitungan dengan dan tanpa butir itu tetap ditampilkan.
   - R3. Skrip P1 berlabel Lulus dengan catatan disorot tersendiri karena aturan A2 menuntut P1 100%. Saat ini: ST-PP-02 (T399X 213 lawan 205, 2 baris yatim PD, 4 baris yatim NW di TCO11). Rekomendasi: dihitung Lulus, karena tipe order yatim tidak ada di T003O sehingga tidak bisa dipakai dan dampak uji nol. Keputusannya di SteerCo 1.
4. Perlakuan kriteria 7 (diff snapshot) dan kriteria 8 (data bersih sebelum uji) diputuskan SteerCo 1; rekomendasi: DEC pengecualian dengan baseline B0 dan baseline data DEC-S136, tanpa mengubah teks kriteria.
5. PM mengirim status tertulis satu halaman tiap Rabu: 23 Des, 30 Des, 6 Jan.

**Posisi sementara 13 kriteria per 19 Des (bahan rapat, bukan putusan).**

| No | Kriteria | Posisi | Dasar |
|---|---|---|---|
| 1 | String test BS18 s.d. BS20 | BELUM | Belum dijadwalkan; jadwal tertulis lewat tenggat 18 Des (OI-17D-04) |
| 2 | Order combination, AFFW 0, ST22 0 | MENUNGGU BUKTI | UT-PP-02 Lulus; AFFW 0 (E13); dump 17 Des hanya dari RFC; 13 langkah dan 7 titik IK belum |
| 3 | Skrip unit dan string | MENUNGGU BUKTI | 19 skrip: 14 L, 4 LC, 1 N/A (draf); 5 skrip belum berstatus resmi; G2, G3, G5 s.d. G8 belum dijalankan |
| 4 | Defect | SESUAI ARAH | DEF: Sev1 0; Sev2 1 (DEF-17D-03, siap ditutup); Sev3 2 (DEF-17D-01, 02). Temuan activity 0 tercatat sebagai OI-17D-64; bila triage menjadikannya DEF, Sev3 menjadi 3 |
| 5 | Smoke per paket | MENUNGGU BUKTI | G1 dan G4 selesai draf; G5, G6 belum dijadwalkan |
| 6 | Muat dan manual | BELUM | 177 item CO/FI; daftar gap 23 Des |
| 7 | Diff snapshot | BELUM | Tidak ada snapshot; B0 sebagai baseline baru (DEC-S154) |
| 8 | Data bersih | BELUM | Baseline diterima (DEC-S136); cek duplikat dan yatim sesudah uji belum |
| 9 | Master data minimal | BELUM | Bukti 23 Des (OI-17D-12) |
| 10 | Padanan 9 T-code Z | BELUM | Verifikasi 23 Des (OI-17D-10) |
| 11 | Performa (indikatif) | BELUM | Data STAD belum dilaporkan |
| 12 | Gerbang keputusan | TERPENUHI | Tidak berubah |
| 13 | Persetujuan | MENUNGGU BUKTI | Paraf lembar eksekusi (T4) |

Bila dinilai hari ini terhadap aturan v1.1, hasilnya setara No-Go karena baris 1, 6, 7, 8, 9, 10 belum terpenuhi. Sebagian besar berarti bukti belum ada, bukan bukti gagal. [Inferensi, Sedang]

Perhatian khusus untuk Project Sponsor: buku skrip memuat 123 skrip. Yang berstatus draf resmi baru 18. Aturan A2 (skrip terjadwal dijalankan minimal 95%) berisiko memberi hasil No-Go pada 8 Jan apa pun mutu hasil uji, kecuali cakupan "skrip terjadwal" siklus 1 ditetapkan atau jadwal G5 s.d. G8 dikejar. Pilihan itu (jadwal, change request kriteria, geser tanggal, atau REDIRECT) hanya milik Project Sponsor. [Inferensi, Sedang; Risk 46]

**Rencana kerja menuju 8 Jan 2027 (usulan; dikonfirmasi SteerCo 1).**

| Tanggal | Kegiatan | Pemilik (role) |
|---|---|---|
| Sen 21 Des | Triage selesai; SteerCo 1; bukti backup; POST-01 | Test Lead Functional; Project Sponsor; Lead Basis |
| Sel 22 Des | Jadwal tertulis string test BS18 s.d. BS20 dan smoke G5, G6; syarat KK-M20-04; perubahan T459K 047 | Test Lead Functional; Lead FICO |
| Rab 23 Des | Tabel padanan 9 T-code Z; daftar gap 177 item CO/FI; bukti master data minimal; rencana uji ulang activity; status mingguan 1 | Lead ABAP dengan Test Lead Functional; Lead FICO; PM |
| Kam 24 Des | Hasil uji ulang sales order baru (047) | Lead SD, PP, FICO |
| 28 s.d. 30 Des | Jendela string test bila dijadwalkan; status mingguan 2 (30 Des) | Test Lead Functional; PM |
| 4 s.d. 6 Jan | Lembar sign-off per proses; paket bukti SteerCo 2; status mingguan 3 (6 Jan) | Penandatangan DEC-S107; PM |
| Jum 8 Jan | SteerCo 2: Go/No-Go PoC sandbox (internal) | Project Sponsor bersama SteerCo |

**Alasan.**
1. Kriteria baris 13 dan catatan Lapis 3 Kriteria v1.1: keputusan Go atau No-Go bukan milik PM atau AI. [Fakta, Tinggi]
2. Risk 30: keputusan di luar forum menjadikan SteerCo seremonial. [Fakta, Tinggi]
3. Aturan hitung yang ditetapkan sesudah hasil diketahui melemahkan nilai gate; karena itu aturan diajukan terbuka, dengan dua angka. [Penilaian, Tinggi]

**Dampak per role.** Test Lead Functional menulis jadwal G5, G6, G8. Para Lead menyiapkan bukti baris 6, 9, 10. PM menyusun lembar posisi dan status mingguan.

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-25 | Jadwal tertulis string test BS18 s.d. BS20 dan smoke G5, G6 | Test Lead Functional | Sel 22 Des |
| TL-26 | Status tertulis mingguan satu halaman | PM (PMO/AI) | 23 Des, 30 Des, 6 Jan |
| TL-27 | Ajukan R1, R2, R3 dan perlakuan kriteria 7, 8 di SteerCo 1 | PM | Hari rapat |

## 12. DEC-S161: butir lain dari katalog

**Keputusan.**

1. Cara menutup baris log (menjawab permintaan penutupan OI-17D-58 dan DEF-17D-03). AI hanya menandai "Siap ditutup". Test Lead yang menutup, dengan mengubah status di file xlsx atau menulis "TUTUP: ID" di grup; PMO menyalin status itu ke log. Penyalinan bukan keputusan. Aturan DEC-S143 tidak berubah.
   - Sudah diparaf Test Lead Functional 17 Des, tinggal ditutup olehnya: DEF-17D-03, OI-17D-58.
   - Ditandai Siap ditutup hari ini: OI-17D-01 (backup PRE-01 sukses, E15), OI-17D-22 (akun penguji terkonfirmasi), OI-17D-45 (satuan entri GR, terbukti di GR 5000000014), OI-17D-61 (dump berasal dari RFC), OI-17D-63 (GI JRAANI 1 KG ditetapkan dan terposting, E10).
2. KK-M20-04 (DEC-S151). Dua syarat bukti (S1 dokumen KR-07 memuat langkah RKEAGENV; S2 buka WW005 tanpa simpan dan baca ST22) belum terlihat di grup sampai 19 Des. Diberikan satu kali perpanjangan sampai Selasa 22 Des 2026. Bila lewat, PM membuka kartu kembali.
3. Aturan baca RFC aman untuk semua AI tim (OI-17D-61, Risk 48): cek nama field lewat struktur tabel sebelum menulis WHERE; WHERE sederhana; tidak membaca REPOSRC dan T459A; field kunci untuk tabel besar; tiap runtime AI menyimpan log panggilan RFC berjam; tidak ada pembacaan eksploratif saat jam uji. Atribusi dump 17 Des tidak dikejar sampai individu; bukti tidak cukup dan tujuannya pencegahan.
4. Tenggat.
   - Jadwal tertulis string test (OI-17D-04) dan smoke G5, G6 (OI-17D-08): terlewat 18 Des, menjadi 22 Des.
   - 23 Des tetap: tabel padanan 9 T-code Z, daftar gap CO/FI, bukti master data.
   - ZPP003P definition of done (24 Des) bergeser menjadi tiga hari kerja sesudah freeze dicabut, paling lambat 6 Jan 2027, karena freeze melarang perubahan ABAP.
   - FIN check P03 s.d. P12 tidak bertenggat 22 Des; DEC-S129 tetap (usulan jadwal di SteerCo 2).
5. Tagihan bukti backup ke Lead Basis: ID backup numerik PRE-01; hasil verifikasi SHA-256 arsip di NAS; bukti tujuh syarat DEC-S147, termasuk pernyataan apa saja yang sudah dihapus sebelum backup 17 Des berhasil. Sampai bukti tertulis, tidak ada penghapusan salinan backup catalog (lagi).
6. Koreksi dokumen saat triage: jam dump role FICO memakai jam server 13:30:04 (detail ST22 Lead ABAP), bukan 14:30; acuan TC20 total 47 baris dengan 6 parameter Trias; F4 kategori ZTRS dicek di CRC1.
7. Pertanyaan kapasitas disk untuk IDES bukan butir PoC dan tidak diputuskan di sini.

**Alasan singkat.** Butir 1 memutus lingkaran saling menunggu tanpa memindahkan wewenang. Butir 2 mengikuti aturan satu kali perpanjangan syarat kerja. Butir 3 mencegah dump ulang tanpa menyalahkan orang. Butir 4 menyesuaikan tenggat dengan freeze. Butir 5 menjaga satu-satunya langkah yang tidak bisa dibalik (hapus file).

**Tindak lanjut.**
| ID | Task | Pemilik (role) | Tenggat |
|---|---|---|---|
| TL-28 | Tutup atau buka lagi baris berstatus Siap ditutup | Test Lead Functional | Saat triage |
| TL-29 | Bukti S1 dan S2 KK-M20-04 di grup | Lead FICO (S2 boleh Lead Basis) | Sel 22 Des |
| TL-30 | Pasang aturan baca RFC aman di konteks AI masing-masing dan aktifkan log panggilan | Semua Lead pemilik AI; PM | Sel 22 Des |
| TL-31 | Kirim ID backup, hasil SHA-256, bukti S1 s.d. S7 | Lead Basis | Sen 21 Des 10:00 |
| TL-32 | Usulkan tanggal baru definition of done ZPP003P | Lead ABAP | SteerCo 1 |

## 13. Yang tetap harus dilihat Project Sponsor sendiri

| No | Butir | Mengapa tidak diputuskan agen delegasi |
|---|---|---|
| 1 | SteerCo 1: konfirmasi jam, tanda tangan lembar gate interim, pilihan Lanjut bersyarat atau TAHAN | Keputusan Q-Gate 1 menyatakan tanda tangan gate tidak bisa didelegasikan ke AI |
| 2 | Blok verifikasi dan paraf A3 di file Kriteria v1.1 (OI-17D-29); paraf DEC-S115 s.d. DEC-S118 (OI-17D-30) | Hanya tulisan Sponsor yang sah |
| 3 | Realisme Go/No-Go 8 Jan terhadap aturan A2 dan baris 1, 6 s.d. 10: jadwal, change request, geser tanggal, atau REDIRECT | Pilihan arah PoC, hanya milik Sponsor |
| 4 | Ketersediaan Test Lead ABAP | Menyangkut orang |
| 5 | Prioritas kerja Lead Basis: bukti backup dan PoC lebih dulu, atau IDES di harddisk eksternal | Inisiatif Sponsor sendiri |
| 6 | Bila SteerCo 1 ternyata sudah terlaksana 18 Des | Hanya Sponsor yang tahu; notulen perlu dicatat |

## 14. Pencatatan

- RAID `PMO\RAID_Log_S4_Trias_v1.xlsm`: Decision Log DEC-S152 s.d. DEC-S161; Risk List baru nomor 45 s.d. 50; Risk 30, 36, 42, 44 diperbarui. Backup `.bak-19Des-DELEGASI`.
- Defect dan Open Item Log (md dan xlsx): 6 baris baru (OI-17D-65 s.d. OI-17D-70); OI-17D-64 (dibuka PM 19 Des 11:03) dilengkapi dengan DEC-S155; 5 baris menjadi Siap ditutup; baris terkait dilengkapi. Tidak ada baris yang ditutup. Backup `.bak-19Des-DELEGASI`.
- Jejak belajar: `JEJAK_BELAJAR_KEPUTUSAN_19Des2026.md` di folder ini.

Catatan Lapis 3 (agency): agen delegasi memutuskan butir PMO dan governance atas nama Project Sponsor dan mencatatnya. Agen tidak menilai Lulus atau Gagal, tidak menetapkan severity akhir, tidak menutup baris, tidak menyatakan triage selesai, tidak mencabut freeze, tidak menilai Go atau No-Go, tidak menulis ke SAP, dan tidak menyatakan SteerCo sudah berlangsung. Test Lead Functional memegang status skrip dan pernyataan triage; Lead FICO memegang valuasi; Lead Basis memegang parameter dan backup; Lead ABAP memegang program; penandatangan proses memegang Go atau No-Go; Project Sponsor memegang gate dan dapat membatalkan setiap keputusan di dokumen ini dengan satu kalimat di grup.
