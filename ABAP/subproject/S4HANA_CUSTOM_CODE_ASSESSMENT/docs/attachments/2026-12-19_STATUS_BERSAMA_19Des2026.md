# Status bersama PoC S/4HANA, 19 Des 2026 (diperbarui sesudah keputusan delegasi)

Disusun PM (PMO/AI) 19 Des 2026, setelah token PM habis sejak 16 Des sore. Versi ini memperbarui versi pagi: semua butir "menunggu keputusan delegasi" kini diganti DEC yang berlaku. Dokumen keputusan resmi: `KEPUTUSAN_DELEGASI_19Des2026.md` (DEC-S152 s.d. DEC-S161, 19 Des 2026). Status keputusan delegasi: dapat dibatalkan Project Sponsor dengan satu kalimat di grup, dan diratifikasi di SteerCo 1. Bila ada beda antara berkas ini dan dokumen keputusan, dokumen keputusan yang berlaku.

## 1. Hasil uji 17 Des (diverifikasi PM dengan baca tabel)

19 skrip Test Lead Functional: 18 dijalankan, 14 Lulus, 4 Lulus dengan catatan, 0 Gagal, 0 Sev1 dan Sev2, 1 Sev3 (activity COR6N). GR 5000000014: 152,010 KG, 3.913.649 IDR, sama dengan acuan DEC-S145 (selisih 0); FI 5000000009; GI 4900000031 (JRAANI 1 KG); stok E 305,02 KG bernilai 7.853.044 IDR. Ini status draf triage, bukan status final. [Fakta, Tinggi]

## 2. Papan per role

| Role | Status | Diminta | Tenggat |
|---|---|---|---|
| Test Lead Functional | 14 Lulus, 4 Lulus dengan catatan (draf) | Pernyataan "triage selesai" menurut enam kriteria T1 s.d. T6 (DEC-S159); catat N/A UT-ES-01 (DEC-S152); kunci ST-ES-02 (DEC-S153); hitung TC51, TC53, TC55 dan kunci ST-PP-06 (DEC-S154); klasifikasi final OI-17D-64 (DEC-S155); paket status uji v3; jadwal tertulis string test BS18 s.d. BS20 dan smoke G5, G6; tutup atau buka lagi baris Siap ditutup (DEC-S161) | Sen 21 Des 12:00; jadwal string test Sel 22 Des |
| Lead FICO | Pre-check 10 butir sesuai; acuan GR terbukti | Hasil resmi ST-PP-05, ST-PP-07 (lembar bertanda tangan), UT-FND-01, ST-FND-01 ke Test Lead Functional; rencana uji ulang activity bersama Lead PP (DEC-S155); pre-check dan eksekusi T459K 047 sesudah "triage selesai" (DEC-S158); bukti S1 dan S2 KK-M20-04 | Sen 21 Des 10:00; Rab 23 Des; Sel 22 Des; T459K sesuai prasyarat |
| Lead functional non-FICO | MM: lihat DEC-S152 s.d. S153; SD dan PP: lihat DEC-S155, S158 | MM: keputusan 7 SLoc salinan di daftar perapian Realize, uji OX09 siklus 2 bila perlu; SD dan PP: persetujuan T459K 047, sales order baru, rencana uji ulang activity | 8 Jan 2027 (MM); Rab 23 Des (rencana uji ulang); 2 hari kerja sesudah perubahan 047 |
| Lead ABAP | Baseline ZPP003P utuh (v7, rollback v3) | Log pemanggil dump bila ada; padanan 9 T-code Z; usulan tanggal baru definition of done ZPP003P (digeser, paling lambat 6 Jan 2027) | 22, 23 Des; SteerCo 1 |
| Test Lead ABAP | Belum ada laporan sejak 16 Des | Konfirmasi ketersediaan; hasil skrip bagian ABAP; verifikasi independen TRDIR (bila belum tersedia Sen 10:00, Test Lead Functional menggantikan sebagai saksi, DEC-S159); paraf susulan | Sen 21 Des 10:00; paraf Rab 23 Des |
| Lead Basis | PRE-01 backup sukses | ID backup numerik; SHA-256 arsip NAS; bukti S1 s.d. S7 DEC-S147 (tidak ada penghapusan sebelum bukti tertulis); catatan perubahan RZ11 dan status ADB 19 Des pagi; backup POST-01; simpan snapshot B0 dengan checksum; kembalikan RZ11 ke 3.600 sesudah triage | Sen 21 Des 10:00; POST-01 target Sen 21 Des; RZ11 satu hari kerja sesudah "triage selesai" |
| PM | Keputusan delegasi tercatat di RAID dan log | Paket bukti SteerCo 1 nomor 2 s.d. 6; status tertulis tiap Rabu (23 Des, 30 Des, 6 Jan); persiapan snapshot B0 lewat RFC baca saja di luar jam uji; notulen dan Decision Log hari rapat | Sen 21 Des 12:00; tiap Rabu |
| Project Sponsor | Delegasi dilaksanakan | Konfirmasi jam SteerCo 1; tanda tangan lembar gate interim; pilihan Lanjut bersyarat atau TAHAN | Sen 21 Des 09:00 (konfirmasi jam) |

## 3. Keputusan yang berlaku (menggantikan "menunggu keputusan delegasi")

| Butir | DEC | Keputusan singkat |
|---|---|---|
| K1 (UT-ES-01) | DEC-S152 | N/A disetujui karena skrip bersyarat "bila belum ada" dan SLoc F005 dan 2304 sudah ada. Paket bukti menampilkan dua angka: 18 dari 19 = 94,7% dan 18 dari 18 = 100%. |
| K3 (T001L 1.607 lawan 1.594) | DEC-S153 | Selisih 13 baris diterima sebagai terjelaskan, bukan defect. Tidak ada penghapusan saat freeze. Tujuh SLoc salinan masuk daftar perapian Realize. |
| K4 (ST-PP-06 tanpa snapshot) | DEC-S154 | Pembanding ECC ditambah log muat diterima untuk siklus 1. Label tetap Lulus dengan catatan. Snapshot baseline B0 diambil sebelum perubahan config pertama sesudah freeze. |
| K5 (activity konfirmasi 0, konversi ROL ke KG) | DEC-S155 | Open item disetujui memakai OI-17D-64. MARM SRAANI tidak diubah karena sama dengan ECC. Uji ulang activity di siklus 2 meniru pola ECC. |
| SteerCo 1 | DEC-S156 | Belum ada bukti terlaksana. Dijadwal ulang sebagai rapat 30 menit, jadwal usulan Senin 21 Des 13:30 WIB (cadangan Selasa 22 Des), menunggu konfirmasi Project Sponsor. Tidak diganti keputusan sirkuler. Posisi sementara setara TAHAN. |
| RZ11 rdisp/gui_auto_logout 0 | DEC-S157 | Diratifikasi bersyarat sebagai perubahan lingkungan pendukung uji. Dikembalikan ke 3.600 paling lambat satu hari kerja sesudah "triage selesai". Jalur ringan "IZIN BASIS" untuk kejadian berikutnya. |
| T459K 047 M ke A | DEC-S158 | Disetujui ikut ECC (tiga field: KZBWS, KALVAR, BWST3), hanya sales order baru. Dieksekusi sesudah "triage selesai" dan delapan prasyarat. Tidak ada eksekusi sebelum itu. |
| Kriteria triage dan freeze | DEC-S159 | Freeze DEC-S150 tetap berlaku. Enam kriteria triage selesai T1 s.d. T6 (bagian 4). Yang menyatakan: Test Lead Functional. |
| Go/No-Go PoC | DEC-S160 | Belum dinilai. Forum tetap SteerCo 2, 8 Jan 2027. Tiga aturan hitung R1, R2, R3 dan perlakuan kriteria 7 dan 8 diajukan ke SteerCo 1. |
| KK-M20-04 dan butir lain | DEC-S161 | Perpanjangan satu kali sampai Sel 22 Des. Cara menutup baris log: AI hanya menandai Siap ditutup, Test Lead yang menutup. Aturan baca RFC aman berlaku untuk semua AI. Tenggat disesuaikan dengan freeze (bagian 6). Tagihan bukti backup ke Lead Basis. |

Freeze DEC-S150 tetap berlaku. Sampai SteerCo 1 memutuskan, tim tidak membuka client atau kalender posting siklus 2 dan tidak menjalankan aksi tak terbalik baru (aktivasi batch status management DEC-S135, aktivasi actual costing, T320 gerbang B, geser periode MM). Pekerjaan tutup siklus 1 dan pemenuhan syarat tetap berjalan.

## 4. Jadwal SteerCo 1 (usulan) dan kriteria triage selesai

**SteerCo 1 (DEC-S156, usulan).** Senin 21 Des 2026 pukul 13:30 WIB, 30 menit, cadangan Selasa 22 Des. Menunggu konfirmasi Project Sponsor di grup (tenggat konfirmasi Sen 21 Des 09:00). Agenda: tanda tangan lembar gate interim, Lanjut bersyarat atau TAHAN, ratifikasi DEC-S139 s.d. DEC-S161, aturan hitung N/A dan Lulus dengan catatan, perlakuan kriteria 7 dan 8, jadwal string test, realisme tanggal 8 Jan 2027.

**Enam kriteria triage selesai (DEC-S159).** Yang menyatakan "triage selesai": Test Lead Functional, di grup. PM mencatat jamnya di RAID. Target Sen 21 Des 12:00; bila tidak tercapai, freeze berlanjut dan Test Lead Functional menulis butir yang kurang.

| Kode | Kriteria | Bukti |
|---|---|---|
| T1 | Ke-24 skrip uji 17 Des berstatus final (Lulus, Lulus dengan catatan, Gagal, Tertahan, N/A), termasuk lima skrip di luar daftar Test Lead Functional: PRE-01, ST-FND-01, UT-FND-01, ST-PP-05, ST-PP-07 | Lembar eksekusi |
| T2 | Setiap temuan hari uji punya baris log dengan klasifikasi dan severity terkonfirmasi | Defect Log |
| T3 | Setiap baris Siap ditutup diputuskan: ditutup atau dibuka lagi | Defect Log |
| T4 | Lembar eksekusi diparaf Test Lead Functional dan penandatangan DEC-S107; saksi sesuai DEC-S127 | Lembar bertanda tangan |
| T5 | Bukti uji tersimpan di luar SAP dan daftar dokumen SAP yang terposting tertulis | Folder bukti; daftar 4 dokumen |
| T6 | Catatan integritas freeze: daftar perubahan selama freeze dan baca ulang baseline TRDIR oleh pihak independen | Catatan triage |

ST-PP-07 tanpa lembar bertanda tangan berstatus Tertahan, bukan Lulus (DEC-S145). Urutan perubahan sesudah freeze dicabut: (0) POST-01 dan snapshot B0; (1) T459K 047; (2) T006 ROL dan KG ikut ECC (DEC-S142); (3) ZPP003P uji ulang v7 bersaksi, pindah paket ZADB, ATC; (4) perapian order dan batch pilot; (5) pengembalian RZ11.

## 5. Open item baru dan terkait

- OI-17D-64: activity COR6N 0 pada konfirmasi 140. Dilengkapi dengan DEC-S155 (Defect Data, Sev3 usulan; klasifikasi final oleh Test Lead Functional saat triage). Tidak ada baris kedua.
- OI-17D-65 s.d. OI-17D-70 dibuka 19 Des, antara lain OI-17D-65 (selisih T001L, DEC-S153), OI-17D-67 (RZ11, DEC-S157), OI-17D-70 (To-Be valuasi stok sales order strategy group 26, DEC-S158).
- Siap ditutup, menunggu Test Lead (DEC-S161): DEF-17D-03 dan OI-17D-58 (sudah diparaf 17 Des); ditandai hari ini: OI-17D-01, OI-17D-22, OI-17D-45, OI-17D-61, OI-17D-63. PM tidak menutup baris.

## 6. Tenggat yang disesuaikan (DEC-S161) dan FIN check

- Jadwal tertulis string test (OI-17D-04) dan smoke G5, G6 (OI-17D-08): terlewat 18 Des, menjadi Sel 22 Des.
- Tetap 23 Des: tabel padanan 9 T-code Z, daftar gap CO/FI, bukti master data.
- ZPP003P definition of done: bergeser menjadi tiga hari kerja sesudah freeze dicabut, paling lambat 6 Jan 2027.
- FIN check P03 sampai P12 TIDAK dijalankan sebelum 22 Des dan tidak bertenggat 22 Des. DEC-S129 tetap; usulan jadwalnya dibahas di SteerCo 2. Butir FIN check P03 sampai P12 bertenggat 22 Des di berkas pagi dicabut.
- Syarat KK-M20-04 (S1 dokumen KR-07 memuat langkah RKEAGENV; S2 buka WW005 tanpa simpan dan baca ST22): satu kali perpanjangan sampai Sel 22 Des. Bila lewat, PM membuka kartu kembali.

## 7. OI-17D-61 (dump SAPLSDTX) dan aturan baca RFC aman

Diakui berasal dari pembacaan tabel lewat RFC_READ_TABLE. Atribusi lima dump 17 Des tidak dikejar sampai individu; tujuannya pencegahan. Aturan baca RFC aman (DEC-S161) untuk semua AI tim: cek nama field lewat struktur tabel sebelum menulis WHERE; WHERE sederhana; tidak membaca REPOSRC dan T459A; field kunci untuk tabel besar; tiap runtime AI menyimpan log panggilan RFC berjam; tidak ada pembacaan eksploratif saat jam uji. Pasang di konteks AI masing-masing paling lambat Sel 22 Des. Koreksi dokumen saat triage: jam dump role FICO memakai jam server 13:30:04, bukan 14:30.

## 8. Berkas tindak lanjut per role

TINDAK_LANJUT_TEST_LEAD_FUNCTIONAL_19Des2026.md, TINDAK_LANJUT_LEAD_FICO_19Des2026.md, TINDAK_LANJUT_LEAD_ABAP_19Des2026.md, TINDAK_LANJUT_TEST_LEAD_ABAP_19Des2026.md, TINDAK_LANJUT_LEAD_BASIS_19Des2026.md. Versi ini sudah memuat DEC yang berlaku. Setiap berkas memuat bagian Cara manual (jejak belajar) supaya fresh graduate dan tim senior bisa mengulang tanpa AI. Mohon berkas diberikan ke AI masing-masing.

## Catatan Lapis 3 (agency)

Papan ini mencatat dan menyebarkan. PM tidak mengubah keputusan delegasi, tidak menulis ke ADB, tidak menilai Lulus atau Gagal, tidak menyatakan triage selesai, tidak mencabut freeze, tidak menilai Go atau No-Go, dan tidak menyatakan SteerCo sudah berlangsung. Test Lead Functional memegang status skrip dan pernyataan triage; Lead FICO memegang valuasi; Lead Basis memegang parameter dan backup; Lead ABAP memegang program; penandatangan proses memegang Go atau No-Go; Project Sponsor memegang gate dan dapat membatalkan setiap keputusan dengan satu kalimat di grup.
