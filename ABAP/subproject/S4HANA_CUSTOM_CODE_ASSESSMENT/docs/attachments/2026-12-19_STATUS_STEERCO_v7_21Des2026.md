<!-- Pendamping teks dari STATUS_STEERCO_v7_21Des2026.html; sumber otoritatif tetap HTML/PDF -->

# Status SteerCo 1 v7: PoC S/4HANA 1909 Trias

Rapat Senin 21 Des 2026, pukul 13:30 sampai 14:30 WIB (60 menit) · ADB client 130, company code 9999, plant 1000 dan 2000 · Pola B selective rebuild · Data per Sabtu 19 Des 2026 siang · v7 menggantikan v6 (data 19 Des siang; v7 menambah kotak Activate+ dan dua keputusan Sponsor 19 Des)

Peserta (role): Project Sponsor (ketua, penanda tangan gate), anggota bisnis SteerCo, Test Lead Functional, Lead FICO, Lead functional non-FICO, Lead ABAP, Test Lead ABAP, Lead Basis, PMO/AI (sekretaris dan notulen)

ACTIVATE+ · KOTAK DOKUMEN

**1 · Fase Activate**: Semua fase (laporan lintas fase). Posisi yang dilaporkan: Prepare (Q-Gate 1 interim) dan uji PoC di sandbox (Realize)

**2 · Akselerator**: AK-01 (halaman nilai per keputusan), AK-13 (satu sumber jejak: DEC, defect, log)

**3 · Gate terkait**: Tiap SteerCo; Q-Gate 1 sesi interim pada SteerCo 1, Senin 21 Des 2026 pukul 13:30 WIB

**4 · Ukuran yang dilaporkan**: Ukuran AK: persen DEC yang punya cek nilai (belum diukur); KPI vs baseline (belum diukur); persen defect tertaut ke requirement dan test (belum diukur); jumlah jejak yatim dan sumber ganda (belum diukur). Ukuran uji yang dilaporkan dokumen ini mengikuti Kriteria Go/No-Go v1.1 (bagian 3)

**5 · Status penggunaan**: CAMPURAN (warisan paling ketat dari AK-01 dan AK-13); isi memuat data proyek Trias

**6 · Lingkup deployment**: ON-PREMISE (isi hanya berlaku untuk PoC 1909 di sandbox)

**7 · Asal-usul (teks)**: Deloitte, Vision to Value: nilai dilacak sebelum, selama, sesudah [S9]; Accenture, value-led business case [S37]; KPMG, Powered Enterprise: KPI per proses [S11]; Deloitte, Ascend dengan Digital PMO [S10]; EY, Intelligent Delivery Platform [S17]; rancangan Trias (format paket SteerCo, rumus RAG, tag bukti)

**8 · Rujukan keputusan**: DEC-S156 (durasi rapat), DEC-S162, DEC-S166, DEC-S167, DEC-S168, DEC-S169, DEC-S170, DEC-S171; Kerangka Activate+ v2; accelerators\_plus\_index.md

**9 · Template asal**: accelerators/Prepare/PM\_41.pptx, PM\_39.ppt, PM\_35.pptx (SAP, status report dan SteerCo); accelerators\_plus/Lintas\_Fase/AK01\_RegisterNilai\_SteerCo\_ActivatePlus\_v1.pptx; accelerators\_plus/Lintas\_Fase/AK13\_SatuSumberJejakProyek\_ActivatePlus\_v1.xlsx

Dua penanda: status penggunaan CAMPURAN lingkup deployment ON-PREMISE

Template asal: accelerators/Prepare/PM\_41.pptx (SAP) + AK-01 dan AK-13 (Activate+)

Dokumen mewarisi status paling ketat dari AK yang tercantum. Rujukan aturan: arahan Project Sponsor 19 Des 2026 12:22; Kerangka Activate+ v2 bab 5.

**Perubahan v7 terhadap v6 (19 Des 2026).** (1) Ditambah kotak Activate+ dan dua penanda. (2) Durasi rapat 60 menit, keputusan Project Sponsor 19 Des (mengubah DEC-S156 yang menyebut 30 menit). (3) Project Sponsor menyetujui rekomendasi Lanjut bersyarat dengan pengecualian K1 yang akan ia tandatangani sendiri di SteerCo 1; tanda tangan tidak didelegasikan (DEC-S170, menunggu tanda tangan). (4) Nomor DEC baru dipakai: DEC-S169 (lingkup uji WAJIB PoC), DEC-S170, DEC-S171. Angka, status RAG, dan isi lain tidak diubah dari v6; tenggat rencana custom code Rabu 23 Des tetap. Briefing lingkup uji: BRIEFING\_LINGKUP\_UJI\_PoC\_123\_SKRIP\_v1 (folder PMO).

## 1Agenda 60 menit

| Jam (WIB) | Menit | Acara | Bagian | Penyaji (role) |
| --- | --- | --- | --- | --- |
| 13:30 | 5 | Pembukaan, kuorum (Project Sponsor dan minimal satu anggota bisnis), tujuan rapat | 1 | Project Sponsor |
| 13:35 | 10 | Ringkasan eksekutif dan hasil uji 17 Des | 2, 3 | PMO/AI; Test Lead Functional |
| 13:45 | 7 | Status backup, freeze, dan triage | 4 | Lead Basis; Test Lead Functional |
| 13:52 | 5 | Keputusan sejak sesi keputusan terakhir (DEC-S119 sampai DEC-S168) | 5 | PMO/AI |
| 13:57 | 8 | Status RAG per workstream dan koreksi custom code | 6 | PMO/AI; Lead ABAP |
| 14:05 | 5 | Risiko teratas | 10 | PMO/AI |
| 14:10 | 15 | Rekomendasi Lanjut bersyarat, empat syarat, dan usulan keputusan (termasuk informasi Activate+ v2) | 7, 8, 12 | PMO/AI; Project Sponsor memutus |
| 14:25 | 5 | Tanda tangan gate interim dan langkah menuju 8 Jan | 9, 11 | Project Sponsor |

Catatan: DEC-S156 semula menjadwalkan rapat 30 menit; Project Sponsor memutuskan durasi 60 menit pada 19 Des 2026 (mengubah DEC-S156; tercatat di RAID pada DEC-S156 dan DEC-S169) untuk memuat ratifikasi dan keputusan lingkup uji. Keputusan mendesak tertulis di antara sesi (DEC-S139 sampai DEC-S161) diratifikasi di rapat ini.

## 2Ringkasan eksekutif (BLUF)

**Rekomendasi PMO: LANJUT BERSYARAT, bukan TAHAN** (disetujui Project Sponsor sebagai rekomendasi, DEC-S168, 19 Des 2026). Uji resmi 17 Des berjalan tanpa Gagal dan tanpa defect Sev1 atau Sev2 dari eksekusinya, backup PRE-01 sukses, dan keputusan tercatat rapi. TAHAN membuang momentum tanpa mengurangi risiko yang berarti. [Penilaian, Tinggi; paket status uji draf Test Lead Functional, Defect Log, RAID]

**14**Lulus

**4**Lulus dengan catatan

**0**Gagal

**0**Sev1 dan Sev2 dari eksekusi 17 Des

**8 Jan**SteerCo 2, Go/No-Go PoC

- **Tanda tangan gate interim tetap dilakukan Project Sponsor sendiri di forum.** Q-Gate tidak mengizinkan delegasi ke AI; PMO/AI hanya menyiapkan bahan. [Fakta, Tinggi; KEPUTUSAN\_QGATE1 K1 syarat 4]
- **Empat syarat lanjut:** (1) triage selesai dan freeze DEC-S150 dicabut paling lambat 22 Des; (2) lingkup uji ditetapkan ulang; (3) rencana custom code per objek, objek dipindah ke paket transportable; (4) tiap sprint berikutnya menghasilkan satu catatan pelajaran dan satu runbook cara manual.
- **Lingkup uji sudah diputuskan Project Sponsor (19 Des 12:10), untuk dicatat di forum:** 123 skrip dibagi dua. Kelompok WAJIB PoC berisi core saja (sekitar 35 sampai 45 skrip, satu jalur end-to-end per proses inti), sisanya ke Realize; aturan A2 dihitung dari kelompok WAJIB lewat DEC pengecualian.
- **Peringatan kejujuran angka:** bila dinilai hari ini terhadap Kriteria v1.1, hasilnya setara No-Go karena baris 1, 6, 7, 8, 9, 10 belum terpenuhi. Sebagian besar berarti bukti belum ada, bukan bukti gagal. Go/No-Go PoC belum dinilai; forumnya SteerCo 2. [Inferensi, Sedang; DEC-S160]
- **Catatan aturan gagal Q-Gate:** menurut K1 aturan gagal butir 2, bila satu syarat keras S2 sampai S5 belum lunas pada sesi gate, putusan default adalah TAHAN. Pilihan Lanjut bersyarat memerlukan syarat itu lunas di rapat atau pengecualian eksplisit Project Sponsor yang dicatat sebagai DEC (bagian 9). [Fakta, Tinggi; KEPUTUSAN\_QGATE1 bagian 4] **Keputusan Project Sponsor 19 Des:** menyetujui rekomendasi Lanjut bersyarat dengan pengecualian K1 yang akan ia tandatangani sendiri di SteerCo 1 (Senin 21 Des 2026, pukul 13:30 WIB); tanda tangan tidak didelegasikan. Pengecualian belum berlaku sebelum ditandatangani (DEC-S170). [Fakta, Tinggi; DEC-S170]

## 3Hasil uji 17 Des

Skrip uji resmi 17 Des milik Test Lead Functional: 19 terjadwal, 18 dijalankan, **14 Lulus, 4 Lulus dengan catatan, 0 Gagal**, 1 N/A (UT-ES-01). Ini status draf triage, bukan status final; status final ditetapkan Test Lead Functional. [Fakta, Tinggi; paket bukti Test Lead Functional v2, 18 Des]

| Ukuran | Angka | Tag |
| --- | --- | --- |
| Eksekusi skrip terjadwal | 18 dari 19 = 94,7%; dengan UT-ES-01 N/A (DEC-S152): 18 dari 18 = 100%. Kedua angka ditampilkan; ambang kriteria baris 3 adalah 95%. | [Fakta, Tinggi] |
| Bila lima skrip lain berstatus resmi (PRE-01, ST-FND-01, UT-FND-01, ST-PP-05, ST-PP-07) | 23 dari 24 = 95,8% walau UT-ES-01 dihitung tidak dijalankan | [Inferensi, Tinggi] |
| Lulus dengan catatan (4) | ST-PP-02 (T399X 213 lawan paket 205; yatim tidak bisa dipakai, dampak uji 0), ST-PP-06 (tanpa snapshot PRE-01, DEC-S154), UT-PP-01 (activity konfirmasi 0, OI-17D-64), UT-PP-03 (lima dump ST22 berasal dari pembacaan RFC, bukan transaksi uji) | [Fakta, Tinggi] |
| Dokumen SAP terposting | 4: release order E20000900013, GI 261 4900000031, konfirmasi 140, GR 101 5000000014 (FI 5000000009) | [Fakta, Tinggi] |
| Rekonsiliasi nilai GR MM-FI | 152,010 KG = 3.913.649 IDR, selisih 0 terhadap acuan DEC-S145; stok E sales order 3/10: 305,020 KG senilai 7.853.044 IDR | [Fakta, Tinggi; RFC baca saja 19 Des] |
| AFFW dan ST22 | AFFW 0 baris (18 Des); ST22 pada jalur uji 0 dump dari transaksi | [Fakta, Tinggi] |

### Defect Log (kriteria baris 4 menghitung DEF saja)

Posisi 19 Des: 73 baris (70 OI, 3 DEF). **DEF: Sev1 0; Sev2 1 (DEF-17D-03, config, sudah diperbaiki, Siap ditutup menunggu Test Lead); Sev3 2 terbuka (form faktur Z, DEF-17D-01 dan DEF-17D-02).** Temuan activity COR6N 0 dicatat sebagai OI-17D-64 (usulan Sev3; klasifikasi final oleh Test Lead Functional; bila menjadi DEF, Sev3 menjadi 3, ambang maksimal 10). Seluruh log memuat 1 baris Sev1 dan 14 baris Sev2 yang hampir semuanya open item kesiapan (misalnya OI backup PRE-01 yang Siap ditutup), bukan defect eksekusi 17 Des; 17 baris Siap ditutup menunggu Test Lead. [Fakta, Tinggi; Defect Log xlsx 19 Des]

Skrip di luar daftar Test Lead Functional belum berstatus resmi (lima skrip di atas). Buku skrip memuat 123 skrip; yang berstatus draf resmi baru 18. Lihat bagian 8 untuk lingkup uji. ST-PP-07 tanpa lembar bertanda tangan berstatus Tertahan, bukan Lulus (DEC-S145).

## 4Status backup, freeze, dan triage

| Topik | Posisi 19 Des | Tag |
| --- | --- | --- |
| **Backup** | PRE-01 selesai sukses (Complete Data Backup, 17 Des 08:22 sampai 09:02 jam server). Backup selesai SEBELUM dokumen uji diposting (13:03 dan 15:25), jadi belum memuat bukti uji. Belum ada: ID backup numerik, hasil SHA-256 arsip NAS, bukti tujuh syarat DEC-S147 (pernyataan apa yang dihapus sebelum backup berhasil), dan backup POST-01 (target 21 Des). Ruang storage backup sekitar 60 GB (Risk 35). | [Fakta, Tinggi untuk isi tangkapan layar; belum terbukti untuk bukti tertulis Lead Basis] |
| **Freeze** | DEC-S150 tetap berlaku, tanpa tanggal kedaluwarsa. Baseline ZPP003P (versi 7) dan ZW4\_BATCH\_LUW\_TEST (versi 3) tidak berubah per 19 Des 11:00; tidak ada order, batch, atau objek Z baru; T459K 047 tidak berubah. Satu perubahan lingkungan: rdisp/gui\_auto\_logout di RZ11 (3.600 menjadi 0), diratifikasi bersyarat (DEC-S157), dikembalikan satu hari kerja sesudah triage selesai. ADB sempat tidak terjangkau 19 Des 10:52 sampai 10:55 WIB (Risk 50). | [Fakta, Tinggi; RFC baca saja. Batas: table logging ADB tidak aktif, perubahan di luar tabel yang dibaca tidak bisa dibuktikan tidak ada] |
| **Triage** | BELUM dinyatakan selesai. Yang menyatakan: Test Lead Functional, di grup; target Senin 21 Des 12:00. Bila tidak tercapai, freeze berlanjut dan butir yang kurang ditulis. Keputusan PM yang ditunggu triage (K1, K3, K4, K5) sudah ditetapkan di DEC-S152 sampai S155. | [Fakta, Tinggi; DEC-S159] |

| Kode | Kriteria triage selesai (DEC-S159) | Bukti |
| --- | --- | --- |
| T1 | Ke-24 skrip uji 17 Des berstatus final (termasuk lima skrip di luar daftar Test Lead Functional) | Lembar eksekusi |
| T2 | Setiap temuan hari uji punya baris log dengan klasifikasi dan severity terkonfirmasi | Defect Log |
| T3 | Setiap baris Siap ditutup diputuskan: ditutup atau dibuka lagi | Defect Log |
| T4 | Lembar eksekusi diparaf Test Lead Functional dan penandatangan DEC-S107; saksi sesuai DEC-S127 | Lembar bertanda tangan |
| T5 | Bukti uji tersimpan di luar SAP; daftar dokumen SAP terposting tertulis | Folder bukti |
| T6 | Catatan integritas freeze dan baca ulang baseline TRDIR oleh pihak independen | Catatan triage |

**Urutan perubahan sesudah freeze dicabut** (satu per satu, masing-masing dengan "AKAN AKTIF" dan "SUDAH AKTIF"): 0 backup POST-01 dan snapshot B0; 1 T459K 047 (tiga field, delapan prasyarat); 2 T006 ROL dan KG ikut ECC (DEC-S142); 3 ZPP003P uji ulang versi 7 bersaksi, pindah paket ZADB, ATC; 4 perapian order dan batch pilot; 5 pengembalian RZ11. **Ditahan sampai rapat memutuskan:** batch status management (DEC-S135), geser periode MM, client siklus 2, aktivasi actual costing, T320 gerbang B. [Fakta, Tinggi; DEC-S156, S159]

## 5Keputusan sejak sesi keputusan terakhir

Ringkas; teks lengkap ada di Decision Log RAID. "Delegasi" berarti diputuskan agen delegasi atas pendelegasian tertulis Project Sponsor dan dapat dibatalkan Project Sponsor dengan satu kalimat di grup.

| DEC | Isi ringkas | Status |
| --- | --- | --- |
| S119 | Test Lead PoC: Lead functional non-FICO (uji fungsional) dan Lead ABAP (uji objek Z) | Disetujui Sponsor 14 Des |
| S120 s.d. S124 | Eksekusi item CO/FI oleh PMO/AI dengan default ikut ECC; periode PoC 2023/11; SRP-I dan costing SRAANI opsi B; decimal notation 34 user penguji; standard cost SRAANI 30.585 IDR/KG | Disetujui Sponsor 15 sampai 16 Des |
| S125, S138 | Uji resmi 17 Des (G1, G4) = GO sebagai izin memulai uji; Go/No-Go PoC tetap di SteerCo 2 | Disetujui Sponsor 16 Des |
| S126 s.d. S131 | Pengecualian eksplisit Kriteria baris 10 (ditunda) dan baris 13 serta aturan A1; tanggal posting seragam; FIN check periode 03 sampai 12; status CO/FI HIJAU; kesiapan ST-PP-07 | Delegasi 16 Des (S129 disetujui Sponsor) |
| S132 s.d. S137 | Internal batch number assignment; paket objek custom code Must; teknik batch ZPP003P; batch status management; baseline data company code 9999; reset data tidak sebelum backup PRE-01 sukses | Disetujui Sponsor 16 Des |
| S139 s.d. S151 | Keputusan delegasi 16 Des: T160M XU 033, TVTY 0003, GR SRAANI satu roll, T006, aturan menutup baris log, tipe order uji, acuan nilai GR stok E, aktivasi koreksi ZPPC, izin bersyarat hapus salinan backup catalog, baseline ZPP003P, freeze DEC-S150, KK-M20-04 | Delegasi; **ratifikasi diminta** |
| S152 s.d. S161 | Keputusan delegasi 19 Des: UT-ES-01 N/A; selisih T001L diterima; ST-PP-06 pembanding ECC; activity 0 jadi open item (MARM tidak diubah); SteerCo 1 dijadwal ulang; RZ11 diratifikasi bersyarat; T459K 047 ikut ECC sesudah triage; kriteria triage T1 sampai T6; Go/No-Go belum dinilai; aturan baca RFC aman | Delegasi; **ratifikasi diminta** |
| S162 s.d. S167 | Activate+ v2 (lihat bagian 8, informasi) | Disetujui Sponsor 19 Des 11:52 |
| S168 | SteerCo 1 Senin 21 Des 13:30; rekomendasi Lanjut bersyarat dengan empat syarat; tanda tangan gate oleh Sponsor di forum | Disetujui Sponsor 19 Des 12:08 |
| S169 | Lingkup uji PoC: prinsip kelompok WAJIB (core) saja, sisanya ke Realize; A2 dihitung dari kelompok WAJIB lewat DEC pengecualian. Draf usulan PMO: 45 WAJIB, 74 REALIZE, 4 dikeluarkan atau N/A; daftar WAJIB masih draf untuk review tim. Basis WAJIB: 7 dari 45 resmi (15,6%) | Prinsip disetujui Sponsor 19 Des 12:10; daftar final paling lambat SteerCo 1 |
| S170 | Niat pengecualian aturan K1 untuk SteerCo 1 agar dapat memutuskan Lanjut bersyarat; Project Sponsor menandatangani sendiri di forum | Niat dinyatakan Sponsor 19 Des 12:25; menunggu tanda tangan; belum berlaku |
| S171 | Test Lead ABAP: pemegang peran tetap; bila berhalangan, saksi pengganti dari luar tim ABAP (independensi DEC-S127); usulan Lead ABAP lain sebagai pendamping ditarik | Disetujui Sponsor 19 Des 12:25 |

## 6Status RAG per workstream

RAG adalah penilaian PMO/AI atas sistem dan bukti, bukan nilai tim. Angka config dan master data di baris pertama masih data 15 Des karena belum ada rekap baru. [Penilaian, Sedang]

| Workstream | RAG | Alasan singkat | Owner (role) |
| --- | --- | --- | --- |
| Config | AMBER | 666 dari 689 baris loadable termuat (97%), 66% dari 1.004 baris total; 315 baris manual atau desain ulang belum diverifikasi; daftar gap 177 item CO/FI dijanjikan 23 Des [Fakta, Tinggi; data 15 Des] | PMO/AI; Lead per modul |
| Master data | AMBER | Opsi A sekitar 78% atau lebih; bukti master data minimal (baris 9) dijanjikan 23 Des [Fakta, Sedang] | Lead Data |
| CO/FI | AMBER | Nilai GR cocok (selisih 0) dan costing SRAANI di-release sama ECC; namun valuasi stok sales order (T459K 047) belum sama ECC dan menunggu triage, activity konfirmasi 0 menunggu uji ulang (OI-17D-64). Turun dari HIJAU (DEC-S130) sampai dua butir itu tertutup [Penilaian, Sedang] | Lead FICO (review) |
| Custom code | AMBER | Ada kemajuan nyata tetapi belum terkelola: semua objek di paket lokal, belum ada transport, ATC, atau paket bukti; definition of done ZPP003P bergeser sampai paling lambat 6 Jan 2027 (DEC-S161). Naik dari MERAH di v5 karena koreksi fakta di bawah, tetap di bawah syarat 3 [Penilaian, Sedang] | Lead ABAP; Test Lead ABAP |
| Uji resmi | AMBER | Hasil eksekusi baik (0 Gagal) tetapi triage belum selesai, lima skrip belum resmi, saksi independen belum hadir, string test BS18 sampai BS20 belum dijadwalkan [Fakta, Tinggi] | Test Lead Functional |
| Infrastruktur dan backup | AMBER | PRE-01 sukses; bukti tertulis, POST-01, dan ruang backup belum; RZ11 menunggu pengembalian; masa pakai sandbox berakhir sekitar Februari [Fakta, Sedang] | Lead Basis |
| Tata kelola dan gate | AMBER | SteerCo 1 belum terlaksana (posisi sementara setara TAHAN, DEC-S156); syarat keras S2 sampai S5 menunggu tindakan Sponsor [Fakta, Tinggi] | Project Sponsor |
| Kesiapan Go/No-Go (8 Jan) | MERAH | Terhadap Kriteria v1.1: baris 1, 6, 7, 8, 9, 10 BELUM; baris 2, 3, 5, 13 menunggu bukti; baris 4 sesuai arah; baris 12 terpenuhi [Inferensi, Sedang; DEC-S160] | Penandatangan proses |

**Koreksi custom code terhadap v5.** v5 menulis "0 objek Z baru sejak 1 Des". Pernyataan itu keliru karena jam server ADB berjalan mundur (07.01.2021 = 17 Des 2026). Fakta yang benar: **ada 141 objek milik user ABAP tim di ADB** (TADIR, sejak tanggal server 10.12.2020) [Fakta, Tinggi untuk keberadaan; Sedang untuk angka 141, belum dicek ulang]. **ZPP003P (ZPPC\_UPLOAD\_SLITROLL\_BAPI) versi 7 adalah baseline beku** (DEC-S149), dibaca ulang 19 Des, tidak berubah [Fakta, Tinggi]. **Form faktur ZSDF\_INV\_LOCAL aktif tetapi berada di paket lokal**, dengan dua defect Sev3 terbuka; 12 salinan rujukan berakhiran \_ECC6 menunggu keputusan hapus atau kecualikan. Per 16 Des tidak ada transport untuk objek ini [Fakta, Tinggi; RFC 16 Des, belum dibaca ulang sesudah freeze].

## 7Rekomendasi: Lanjut bersyarat, empat syarat

Bila Lanjut bersyarat dipilih, usulan PMO: client dan kalender posting siklus 2 dibuka hanya sesudah syarat 1 lunas; urutan perubahan 0 sampai 5 (bagian 4) dijalankan satu per satu; item yang ditahan DEC-S156 dilepas satu per satu dengan "AKAN AKTIF" dan "SUDAH AKTIF". [Penilaian, Sedang]

| No | Syarat | Pemilik (role) | Tenggat | Ukuran selesai |
| --- | --- | --- | --- | --- |
| 1 | **Triage selesai dan freeze DEC-S150 dicabut** | Test Lead Functional (pernyataan triage); Project Sponsor (pencabutan freeze); PMO/AI mencatat jam | Triage Sen 21 Des 12:00; freeze dicabut paling lambat Sel 22 Des | T1 sampai T6 terpenuhi atau daftar kurang tertulis; 17 baris Siap ditutup diputuskan; jam tercatat di RAID; POST-01 dan snapshot B0 ada sebelum perubahan pertama |
| 2 | **Lingkup uji ditetapkan ulang** | Project Sponsor (keputusan); Test Lead Functional dan PMO/AI (daftar) | Keputusan 19 Des; daftar final tercatat paling lambat Sel 22 Des (usulan) | Daftar WAJIB PoC final (sekitar 35 sampai 45 skrip, satu jalur end-to-end per proses inti); sisanya ke Realize; A2 dihitung dari WAJIB lewat DEC pengecualian; teks Kriteria v1.1 tidak diubah; jadwal tertulis string test dan smoke G5, G6 |
| 3 | **Rencana custom code per objek; objek dipindah ke paket transportable** | Lead ABAP; Test Lead ABAP | Rencana per objek Rab 23 Des (usulan); ZPP003P ke ZADB, ATC, transport: tiga hari kerja sesudah freeze dicabut, paling lambat 6 Jan 2027; evaluasi scope ABAP 30 Des | Setiap objek dari 141 punya klasifikasi (Must, Should, hapus), PIC, tanggal, dan definition of done; ZPP003P di paket transportable, ATC lulus, ada transport; 12 salinan \_ECC6 diputuskan |
| 4 | **Satu catatan pelajaran dan satu runbook cara manual per sprint** | Lead tiap sprint; PMO/AI menyediakan format | Akhir tiap sprint, mulai sprint berikutnya (mingguan, selaras status Rabu 23 Des, 30 Des, 6 Jan) [Asumsi, Sedang] | Satu catatan pelajaran dan satu runbook yang bisa diulang fresh graduate tanpa AI, tersimpan di folder bukti; pola mengikuti bagian "Cara manual" di berkas tindak lanjut |

## 8Keputusan yang diminta di forum

| No | Butir | Status | Yang diminta dari forum |
| --- | --- | --- | --- |
| 1 | **Lingkup uji dan aturan A2** | Keputusan Sponsor 19 Des 12:10 | Dicatat di forum. 123 skrip menjadi dua kelompok: WAJIB PoC (core: O2C, P2P, produksi dengan order combination, costing, WM, QM, PM; sekitar 35 sampai 45 skrip) dan sisanya ke Realize. A2 dihitung dari WAJIB lewat DEC pengecualian. Hitungan draf (DEC-S169): 45 WAJIB, 74 REALIZE, 4 dikeluarkan atau N/A; basis WAJIB A2: 7 dari 45 resmi (15,6%). Daftar WAJIB berstatus draf untuk review tim; daftar final paling lambat SteerCo 1. Rujukan: LINGKUP\_UJI\_WAJIB\_PoC\_v1 dan BRIEFING\_LINGKUP\_UJI\_PoC\_123\_SKRIP\_v1 (folder PMO). |
| 2 | **Ratifikasi DEC-S139 sampai S161 dan aturan hitung** | Usulan | Ratifikasi keputusan delegasi. Aturan hitung: R1 (N/A keluar dari penyebut, dua angka tampil), R2 (Lulus dengan catatan dihitung Lulus bila hasil harapan tercapai dan catatan berpemilik dan bertenggat), R3 (P1 berlabel Lulus dengan catatan disorot; ST-PP-02 direkomendasikan dihitung Lulus karena tipe order yatim tidak bisa dipakai). Kriteria baris 7 dan 8: DEC pengecualian dengan baseline B0 dan baseline data DEC-S136, tanpa mengubah teks kriteria. |
| 3 | **Paraf DEC-S115 sampai S118 dan blok verifikasi Kriteria v1.1** | Usulan | Paraf S115 (credit management tidak dibawa), S116 (order type PM MO01 masuk PoC), S117 (LD00 standar Fase 1), S118 (sumber sopir dan kendaraan surat jalan), keputusan Lead logistik 14 Des. Blok verifikasi dan konfirmasi A3 (Sev3 di atas 10 menjadi Go bersyarat) di file Kriteria v1.1 (OI-17D-29, OI-17D-30). Hanya tulisan Project Sponsor yang sah. |
| 4 | **Soal orang** | Usulan | (a) Lead ABAP sebagai Test Lead ABAP pendamping, karena Test Lead ABAP belum menjawab di grup sejak 16 Des 16:55 (Risk 49). Catatan independensi: DEC-S127 menuntut saksi independen dari pemilik program, jadi pendampingan perlu pengecualian tertulis atau dibatasi pada objek yang bukan buatannya. (b) Lead Basis memprioritaskan bukti backup (ID, SHA-256, S1 sampai S7, POST-01) sebelum IDES di harddisk eksternal. **Pembaruan 19 Des 12:25 (DEC-S171):** usulan (a) ditarik; pemegang peran Test Lead ABAP tetap, dan bila berhalangan saksi pengganti diambil dari luar tim ABAP. |
| 5 | **Activate+ v2 (DEC-S162 sampai S167)** | Informasi | Tanpa keputusan. 13 akselerator AK-01 sampai AK-13 disetujui; data histori Pola B untuk AK-11 mulai satu tahun fiskal ditambah saldo pembuka (angka final menunggu usulan Lead FICO dan Lead MM); third-party support dipakai dan Cloud ALM tidak diasumsikan tersedia [Verifikasi]; Signavio Process Insights tidak dibeli untuk PoC; nama tetap "Activate+" untuk pemakaian internal; kebijakan merek: tanpa nama, logo, atau warna khas firma lain. |

## 9Lembar tanda tangan gate interim

|  |  |
| --- | --- |
| **Gate** | Q-Gate 1, sesi interim, SteerCo 1, Senin 21 Des 2026 pukul 13:30 WIB. Status gate (K1): **Tidak lulus (interim)**; izin melanjutkan PoC adalah keputusan terpisah di bawah ini. |
| **Dasar** | Paket STATUS\_STEERCO\_v7; DEC-S168; DEC-S170; Kriteria Go/No-Go v1.1; KEPUTUSAN\_QGATE1\_K1-K7. Tanda tangan tidak dapat didelegasikan ke AI. |

### Putusan sesi (Project Sponsor memilih satu)

|  |  |  |
| --- | --- | --- |
|  | **LANJUT** | Siklus 2 dibuka sesuai entry criteria, tanpa syarat tambahan. |
|  | **LANJUT BERSYARAT** | Rekomendasi PMO (DEC-S168): empat syarat bagian 7, dengan tenggat dan pemilik seperti tertulis, atau diubah: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_ |
|  | **TAHAN** | Client dan kalender posting siklus 2 tidak dibuka; aksi tak terbalik ditahan; tutup siklus 1 dan pemenuhan syarat tetap berjalan (DEC-S156). |

### Posisi syarat keras Q-Gate 1 (diisi dan dikonfirmasi Sponsor di rapat)

| No | Syarat keras | Posisi per 19 Des | Lunas di rapat? |
| --- | --- | --- | --- |
| S2 | Kriteria Go/No-Go v1.1 terverifikasi, ditulis Sponsor sendiri | Teks disetujui 14 Des (DEC-S114); blok verifikasi dan konfirmasi A3 masih kosong (OI-17D-29) [Fakta, Tinggi] | Ya Tidak |
| S3 | Nama penandatangan bisnis lima proses dan susunan SteerCo; kesediaan tertulis minimal 3 dari 5 termasuk produksi dan costing | Tidak terbukti lunas di berkas PMO yang dibaca; lembar draf 10 Des berkolom nama kosong [Verifikasi oleh Sponsor] | Ya Tidak |
| S4 | Test Lead dan PM internal ditunjuk tertulis | Test Lead: DEC-S119 (14 Des). PM internal: tidak terbukti di berkas yang dibaca [Verifikasi oleh Sponsor] | Ya Tidak |
| S5 | Transition plan v0.1 dengan opsi release, diparaf PM internal dan Lead Basis | Draf v0.1 ada (10 Des); paraf tidak terbukti [Verifikasi oleh Sponsor] | Ya Tidak |

**Aturan gagal K1 butir 2:** bila satu syarat keras S2 sampai S5 belum lunas pada sesi gate, putusan default adalah TAHAN. Bila Lanjut atau Lanjut bersyarat dipilih sementara ada yang belum lunas, itu pengecualian eksplisit atas aturan tersebut; Project Sponsor menulis alasannya dan PMO/AI mencatatnya sebagai DEC. Pengecualian dan alasan: \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_  
**Status 19 Des (DEC-S170):** Project Sponsor menyetujui rekomendasi Lanjut bersyarat dan menyatakan niat memberi pengecualian ini. Pengecualian belum berlaku sampai Project Sponsor menandatanganinya sendiri di SteerCo 1; tanda tangan tidak didelegasikan ke AI, dan baris di atas ditulis Project Sponsor dengan tangannya.

### Keputusan yang dicatat bersama putusan sesi

| Butir | Setuju / Ubah / Tolak |
| --- | --- |
| Ratifikasi DEC-S139 sampai S161 dan DEC-S168; lingkup uji WAJIB PoC dicatat | Setuju  Ubah  Tolak |
| Aturan hitung R1, R2, R3; perlakuan kriteria baris 7 dan 8 | Setuju  Ubah  Tolak |
| Paraf DEC-S115 sampai S118; blok verifikasi Kriteria v1.1 dan konfirmasi A3 | Setuju  Ubah  Tolak |
| Soal orang (bagian 8 butir 4) | Setuju  Ubah  Tolak |

**Project Sponsor (penanda tangan gate)**

Paraf dan tanda tangan

Tanggal dan jam: \_\_\_\_ Des 2026, \_\_\_\_ : \_\_\_\_ WIB

**Saksi 1 (role): anggota bisnis SteerCo**

Paraf

Role dan nama diisi di forum

**Saksi 2 (role): sekretaris SteerCo (PM internal) atau Test Lead Functional**

Paraf

Role dan nama diisi di forum

Lembar ini belum berlaku sampai ditandatangani Project Sponsor. Kuorum: Project Sponsor dan minimal satu anggota bisnis (K4). Notulen satu halaman dan semua keputusan masuk Decision Log pada hari rapat.

## 10Risiko teratas

Skor = dampak x probabilitas dari Risk List RAID. [Fakta register] Mitigasi adalah usulan ringkas; teks lengkap di RAID.

| Risk | Skor | Risiko | Mitigasi dan pemilik (role) |
| --- | --- | --- | --- |
| 46 | 3,5 | Skrip terjadwal yang dijalankan resmi tetap jauh di bawah 95% sampai SteerCo 2 (A2); buku skrip 123, resmi baru 18 | Keputusan lingkup uji WAJIB PoC dan DEC pengecualian A2; jadwal tertulis string test 22 Des (Test Lead Functional). Turun bila daftar final tercatat [Penilaian, Sedang] |
| 4 | 2,8 | Ratusan objek Z di custom code belum terkelola (paket lokal, tanpa transport, ATC, atau paket bukti) | Rencana per objek dan pemindahan ke paket transportable (syarat 3); Lead ABAP |
| 30 | 2,8 | Keputusan SteerCo diambil sebelum rapat sehingga forum menjadi seremonial | Rapat 60 menit dengan notulen; keputusan tertulis diratifikasi, bukan dianggap final; Project Sponsor |
| 36 | 2,5 | Titik pulih: PRE-01 sukses, tetapi backup sesudah uji (POST-01) dan bukti tertulis belum ada | ID backup, SHA-256, S1 sampai S7, POST-01 (Lead Basis, 21 Des 10:00) |
| 35 | 2,4 | Ruang storage backup sekitar 60 GB; backup berikutnya bisa gagal | Rencana ruang dan retensi sebelum POST-01; Lead Basis |
| 42 | 2,1 | Valuasi stok sales order (T459K 047) di ADB beda dari ECC | DEC-S158: ikut ECC sesudah triage dengan delapan prasyarat; Lead FICO |
| 45 | 2,0 | Pilihan Lanjut bersyarat atau TAHAN tanpa dasar forum | Rapat 21 Des; notulen paling lambat 22 Des; Project Sponsor |
| 48 | 1,8 | Dump ST22 dari pembacaan RFC AI pada jam uji | Aturan baca RFC aman dan log panggilan di tiap runtime AI, 22 Des (semua Lead) |

## 11Langkah menuju 8 Jan 2027

| Tanggal | Kegiatan | Pemilik (role) |
| --- | --- | --- |
| Sen 21 Des | 10:00 bukti backup dan hasil resmi lima skrip; 12:00 pernyataan triage; 13:30 SteerCo 1; notulen dan Decision Log hari itu | Lead Basis; Lead FICO; Test Lead Functional; Project Sponsor; PMO/AI |
| Sel 22 Des | Freeze dicabut bila syarat 1 lunas; jadwal tertulis string test BS18 sampai BS20 dan smoke G5, G6; syarat KK-M20-04 (S1, S2); aturan baca RFC aman terpasang | Project Sponsor; Test Lead Functional; Lead FICO; Lead Basis |
| Rab 23 Des | Rencana custom code per objek; tabel padanan 9 T-code Z; daftar gap 177 item CO/FI; bukti master data minimal; rencana uji ulang activity; status mingguan 1; paraf susulan Test Lead ABAP | Lead ABAP; Lead FICO; PMO/AI |
| Kam 24 Des | Uji ulang sales order baru (T459K 047) bila prasyarat terpenuhi | Lead SD, PP, FICO |
| 28 sampai 30 Des | Jendela string test bila dijadwalkan; evaluasi scope ABAP 30 Des; status mingguan 2 (30 Des) | Test Lead Functional; Lead ABAP; PMO/AI |
| 4 sampai 6 Jan | Lembar sign-off per proses; paket bukti SteerCo 2; ZPP003P definition of done paling lambat 6 Jan; status mingguan 3 (6 Jan) | Penandatangan DEC-S107; Lead ABAP; PMO/AI |
| Jum 8 Jan | SteerCo 2: Go/No-Go PoC sandbox (internal), dalam rapat dengan notulen; bila syarat keras belum lunas, Sponsor memilih REDIRECT atau HENTI tanpa perpanjangan kedua (K1 butir 3) | Project Sponsor bersama SteerCo |

Realisme 8 Jan: lingkup WAJIB mengurangi risiko A2, tetapi baris 1, 6, 7, 8, 9, 10 tetap butuh bukti. Pilihan jadwal, change request kriteria, geser tanggal, atau REDIRECT hanya milik Project Sponsor. [Inferensi, Sedang]

## 12Catatan Lapis 3 (agency)

### Siapa memegang apa

PMO/AI mencatat, menyusun bahan, dan menyajikan bukti dengan tag keyakinan. PMO/AI tidak menandatangani gate, tidak menulis verifikasi kriteria, tidak menilai Lulus atau Gagal, tidak menyatakan triage selesai, tidak mencabut freeze, tidak menilai Go atau No-Go, dan tidak menulis ke SAP. Test Lead Functional memegang status skrip dan pernyataan triage; Lead FICO memegang valuasi; Lead Basis memegang parameter dan backup; Lead ABAP memegang program; penandatangan proses memegang Go atau No-Go; Project Sponsor memegang gate, lingkup uji, dan paraf, serta dapat membatalkan setiap keputusan delegasi dengan satu kalimat di grup.

Angka di dokumen ini menggambarkan sistem dan bukti, bukan nilai tim. Dua hal yang tidak bisa dibeli dengan kecepatan ada di tangan manusia: tanda tangan di forum, dan komitmen tim ABAP yang ditulis tim ABAP sendiri per objek. SteerCo 1 memberi kesempatan menjadikan 21 Des titik di mana tim memiliki rencananya, bukan sekadar menerima target. [Penilaian, Sedang]

Internal Trias. Memuat ide dari metode tertutup; jangan dikeluarkan tanpa tinjauan.

Dokumen ini bukan nasihat hukum. Role dipakai, bukan nama orang. Tidak ada alamat jaringan atau hostname di dalamnya.
