# Panduan Workstream ABAP, Activate+ v1.1

_PoC migrasi SAP ECC 6 ke S/4HANA 1909, PT Trias Sentosa. Untuk Lead ABAP dan Test Lead ABAP._

Draf AI, 19 Des 2026 (v1.1: rujukan template AK-06 sampai AK-13 dikoreksi) | Sandbox ADB client 130 (S/4HANA 1909) | Sumber ECC: TRP client 999, hanya baca | Pola B selective rebuild | Role, bukan nama orang

## Mulai di sini

1. SAP Activate adalah urutan kerja enam fase (Discover, Prepare, Explore, Realize, Deploy, Run), dan setiap fase ditutup pemeriksaan bernama Q-Gate oleh orang lain. [Fakta, Tinggi]
2. Bagi ABAP, tiap fase menjawab satu pertanyaan tentang kode Z: apa yang kita punya, mana yang kita bawa dan kenapa, bagaimana membangunnya bersih, bagaimana sampai ke produksi, dan bagaimana menjaganya. [Penilaian, Sedang]
3. Cara Anda menulis kode tidak berubah; yang berubah adalah jejaknya: tiap objek Z punya satu baris register, satu label level, satu hasil ATC, satu skrip uji, dan satu transport. [Penilaian, Tinggi]
4. Activate+ hanya menambah template dan ukuran di atas Activate; tidak ada fase atau gate baru (DEC-S162). [Fakta, Tinggi]
5. Yang memeriksa selalu orang lain, jadi bukti harus bisa dibaca tanpa bertanya kepada Anda (independensi, DEC-S127). [Penilaian, Tinggi]

### Posisi sekarang, 19 Des 2026

- **Fase dan gate**: Prepare, dikerjakan sebagai PoC di sandbox ADB client 130 (Pola B). Q-Gate 1 berstatus interim. SteerCo 1 dijadwalkan Senin 21 Des 2026 pukul 13:30 WIB; rekomendasi PMO adalah lanjut bersyarat dan Project Sponsor memutuskan serta menandatangani lembar gate sendiri di forum (DEC-S168). [Fakta, Tinggi]
- **Freeze DEC-S150**: Tetap berlaku, tanpa tanggal kedaluwarsa. Selama freeze: objek ABAP tidak dibuat, diubah, diaktifkan, dihapus, atau dipindah paket; program Z yang menulis data tidak dijalankan; membaca boleh kapan saja. Syarat 1 DEC-S168: triage selesai dan freeze dicabut paling lambat 22 Des 2026. [Fakta, Tinggi; DEC-S150, DEC-S159, DEC-S168]
- **Kondisi objek ABAP**: Ada 141 objek ABAP buatan user tim di ADB (TADIR, sejak tanggal server 10.12.2020). Jam server ADB mundur, jadi 06.01.2021 sama dengan 16 Des 2026; jangan menyimpulkan "tidak ada aktivitas" dari filter tanggal kalender nyata. ZPP003P (program ZPPC_UPLOAD_SLITROLL_BAPI) versi 7 adalah baseline beku (DEC-S149). Objek masih di paket lokal; belum ada transport, hasil ATC, unit test, dan paket bukti (DEC-S133, OI-17D-17). [Fakta, Tinggi untuk keberadaan; Sedang untuk angka 141, belum dicek ulang]
- **Batas waktu**: SteerCo 2 Jumat 8 Jan 2027 adalah batas keras; trial ADB diperkirakan berakhir 25 Jan sampai 2 Feb 2027 (DEC-S109, Risk R-BAS-01). [Fakta, Tinggi; perkiraan trial Sedang]

### Lima tindakan dua minggu ke depan

| No | Tindakan | Pemilik (role) | Tenggat | Status | Dasar |
|---|---|---|---|---|---|
| 1 | Test Lead ABAP menulis ketersediaannya di grup. Bila tidak tersedia, saksi pengganti diambil dari luar tim ABAP. Test Lead ABAP memaraf susulan severity OI-17D-57 dan OI-17D-60 dan membaca ulang baseline TRDIR. | Test Lead ABAP | 21 Des 2026 pukul 10:00 (ketersediaan); 23 Des 2026 (paraf susulan) | DITETAPKAN | DEC-S159, OI-17D-07, OI-17D-60 |
| 2 | Lead ABAP menyusun rencana custom code per objek di tracker (PIC role, level awal, definition of done, tanggal), mulai dari objek Must. Pekerjaan membaca dan menulis dokumen, tidak menyentuh ADB, jadi tidak melanggar freeze. | Lead ABAP | 23 Des 2026 (tenggat 18 Des di OI-17D-17 sudah lewat) | USULAN, belum diputuskan Sponsor | DEC-S168 syarat 3, OI-17D-17 |
| 3 | Lead ABAP bersama Test Lead Functional memverifikasi tabel padanan 9 T-code Z BS18 sampai BS20 (RENCANA_UJI_PoC bagian 6): 8 berpadanan standar dan 1 gap (ZQM004P) masih draf AI. | Lead ABAP; Test Lead Functional | 23 Des 2026 | DITETAPKAN | DEC-S126, OI-17D-10 |
| 4 | Lead Basis menyerahkan ekspor ST03N (transaction profile, minimal 3 bulan, CSV) dari TRP. Lead ABAP mengisi kolom Usage di tracker. SCMON tidak ada di TRP, jadi ST03N adalah sumber usage. | Lead Basis; Lead ABAP | 24 Des 2026 | USULAN, belum diputuskan Sponsor | skill s4-custom-code-remediation, SI_verification_summary |
| 5 | Siapkan uji ulang ZPP003P yang bersaksi: Test Lead ABAP menulis skrip uji objek Z (AK-05), Lead ABAP menyiapkan transport ke paket ZADB dan menjalankan ATC. Eksekusi hanya sesudah freeze dicabut dan langkah 0 sampai 2 DEC-S159 selesai (backup POST-01 dan snapshot B0, T459K 047, T006). | Lead ABAP (pembuat); Test Lead ABAP (penguji independen) | Skrip uji tertulis 30 Des 2026 (USULAN); definition of done paling lambat 6 Jan 2027, tiga hari kerja sesudah freeze dicabut (DITETAPKAN) | DITETAPKAN untuk 6 Jan; USULAN untuk 30 Des | DEC-S159, DEC-S161 butir 4, DEC-S133, DEC-S134 |

Tenggat bertanda DITETAPKAN berasal dari DEC delegasi 16 sampai 19 Des yang diminta untuk diratifikasi di SteerCo 1. Bila SteerCo mengubahnya, ikuti hasil rapat. Tenggat bertanda USULAN adalah usul AI penyusun dokumen ini dan perlu diputuskan Project Sponsor.

## Kotak Activate+

- **Fase Activate**: Prepare (inventaris), Explore dan Realize (inti pekerjaan), Deploy dan Run (pengunci).
- **Akselerator Activate+ (AK)**: AK-03 Register kenapa tidak standar dengan level clean core (pemilik Lead ABAP). AK-05 Uji regresi dan parallel close, bagian skrip objek Z (pemilik Test Lead ABAP). AK-04 Mock dan latihan cutover terukur, bagian transport sukses per mock. AK-01 Register nilai (cek nilai pada tiap DEC). AK-11 Disiplin shell dan data selektif (`Lintas_Fase\AK11_DisiplinShellDataSelektif_ActivatePlus_v1.xlsx`, `.docx`, `.pptx`), AK-12 Discovery berbasis bukti sistem (`Discover\AK12_DiscoveryBuktiSistem_ActivatePlus_v1.xlsx` dan `.docx`), AK-13 Satu sumber jejak proyek (`Lintas_Fase\AK13_SatuSumberJejakProyek_ActivatePlus_v1.xlsx` dan `.docx`). Seluruh template AK-01 sampai AK-13 sudah ada di folder `accelerators_plus` (indeks: `accelerators_plus\accelerators_plus_index.md`, DEC-S162).
- **Gate**: Prepare: QG1-24 Custom Code Impact Analysis, QG1-25 Custom Code Action Plan, QG1-T04 Inventaris dan scope Z (item tambahan Trias). Explore: QG2-20 Custom Code Impact Plan. Realize: QG3-17 Custom Code. Deploy: Q-Gate Deploy (extensions frozen) dan Go/No-Go baris 10. Run: Transition to Support Organization.
- **Ukuran yang dilaporkan**: (1) Persen objek Z berlabel level A sampai D, target 100 persen sebelum Q-Gate Realize. (2) Objek level D baru di 1909, target 0. (3) Persen delta dengan alasan tertulis, target 100 persen. (4) Persen skrip P1 objek Z lulus (100 persen) dan persen skrip terjadwal yang dijalankan (minimal 95 persen), aturan A2. (5) Tingkat keberhasilan transport per mock.
- **Status penggunaan**: CAMPURAN (data Trias INTERNAL SAJA; definisi SAP dan metode umum boleh eksternal setelah penyamaran).
- **Lingkup deployment**: ON-PREMISE. Cloud ERP hanya referensi.

## Alur satu objek Z (12 langkah)

Aturan: TRP hanya dibaca. Selama freeze DEC-S150 langkah yang menulis ke ADB tidak dijalankan. Lead ABAP pembuat program tidak menguji dan tidak mendampingi penguji objeknya sendiri; saksi pengganti dari luar tim ABAP (DEC-S127).

1. **Daftarkan objek** (Lead ABAP). Tulis satu baris per objek di tracker: ID, nama, jenis, paket, entry point (T-code), modul, pemilik role. Baca dari ECC tanpa mengubah apa pun. Bukti: Baris tracker terisi.
2. **Ambil usage** (Lead ABAP; Lead Basis). Minta ekspor ST03N (transaction profile) dari Lead Basis. Isi kolom Usage. Sementara belum ada, tulis "usage sementara" dan sebut proksinya. Bukti: File CSV ekspor di folder bukti; kolom Usage.
3. **Jawab lima pertanyaan dan tulis alasan** (Lead ABAP menulis; Lead modul menandatangani alasan). Ada padanan standar? Cukup konfigurasi? Cukup extensibility yang dirilis? Memberi keunggulan atau memenuhi kewajiban regulasi? Apa levelnya? Tulis alasan minimal satu kalimat. Bukti: Kolom alasan dan kolom keunggulan atau kewajiban terisi.
4. **Putuskan** (Project Sponsor memutuskan objek yang dipertahankan). Pilih: Ganti standar, Balik ke standar, Pertahankan, Pertahankan dengan perbaikan, Bangun ulang bersih, Hapus (tidak diekspor), atau Tunda. Perbaikan minimal berlevel A cukup persetujuan Lead ABAP di register; Hapus, Tunda, Bangun ulang, dan objek berlevel C atau D butuh DEC. [Penilaian, Sedang] Bukti: Kolom Putusan dan DEC terkait.
5. **Beri label level A sampai D** (Lead ABAP). A: hanya API dan extensibility yang dirilis. B: API klasik yang stabil. C: objek internal SAP. D: tanpa API, modifikasi, atau akses langsung ke tabel atau kode SAP. Tulis dasar level. Label dari AI berstatus [Inferensi] sampai ATC jalan. Bukti: Kolom Level dan Dasar level.
6. **Pindahkan ke ADB** (Lead ABAP). Hanya objek yang disetujui dan hanya sesudah freeze dicabut. Ekspor abapGit dari TRP (KIT 02, baca saja), impor ke paket transportable ZADB. Tulis di grup sebelum mengaktifkan (K1) dan minta tanda terima freeze (K2). Bukti: Nomor transport, hash source, versi TRDIR.
7. **Jalankan ATC lokal** (Lead ABAP). Jalankan ATC di ADB dengan check variant kesiapan S/4HANA 1909. Catat jumlah temuan per prioritas, SAP Note, dan apakah ada quick fix. Bukti: Log ATC di folder bukti; kolom Temuan ATC.
8. **Remediasi di ADB** (Lead ABAP). Urutan: syntax error, ORDER BY, panjang MATNR, lalu data model per tabel. Quick fix satu per satu, review di comparison editor. Pseudo comment hanya untuk false positive dengan alasan dan reviewer. Ulangi ATC. AI boleh menyusun draf; tim ABAP yang mengaktifkan dan mentransport. Bukti: Source baru, catatan perubahan, ATC ulang.
9. **Unit test dan review kode** (Lead ABAP). Pisahkan logika ke class supaya bisa diuji dengan ABAP Unit; uji dengan data PoC. Minta review dari rekan ABAP selain pembuat, atau saran dari reviewer AI (hanya saran). Bukti: Hasil unit test, catatan review.
10. **Skrip regresi AK-05 dan uji independen** (Test Lead ABAP; saksi dari luar tim ABAP). Test Lead ABAP menulis satu skrip per skenario objek Z, dalam berkas bernomor versi, dan ID skrip masuk tracker. Test Lead ABAP menjalankan uji. Bila berhalangan, saksi pengganti diambil dari luar tim ABAP. Lead ABAP pembuat program tidak menguji dan tidak mendampingi penguji objeknya sendiri. Hasil resmi ditandatangani penguji manusia; AI tidak menandatangani. Bukti: Skrip bernomor versi, hasil per mock, paraf penguji manusia.
11. **Catat di Defect dan Open Item Log** (Test Lead (menutup); Lead ABAP (memperbaiki)). Satu baris per temuan dengan Sev dan pemilik role. Tulis ID-nya di tracker dan di skrip. Test Lead menutup baris; AI hanya menandai "Siap ditutup". Workaround tidak menutup defect; fix kode tetap dicatat. Bukti: ID defect di tracker.
12. **Kunci bukti dan status transport** (Lead ABAP; Lead Basis). Simpan bukti di luar SAP: tangkapan layar, nomor dokumen, hash source, log ATC, nomor transport. Perbarui status transport di tracker. Lead Basis merilis dan mengimpor transport. Ulangi langkah 7 dan 10 di setiap mock. Bukti: Folder bukti ber-checksum, tanpa alamat server.

## RACI ringkas

| Kegiatan | Lead ABAP | Test Lead ABAP | Test Lead Functional | Lead Functional terkait | Lead Basis | PM | Project Sponsor |
|---|---|---|---|---|---|---|---|
| Inventaris objek Z dan usage data | AR | I | I | C | R | I | I |
| Alasan tertulis kenapa tidak standar | C |  |  | AR |  | I | I |
| Putusan pertahankan, ganti standar, atau buang | R | I |  | C |  | C | A |
| Label level A sampai D dan hasil ATC | AR | C |  | I | C | I |  |
| Remediasi dan aktivasi objek di ADB | AR | I | I | C |  | I |  |
| Izin pengecualian freeze (DEC-S150) | R | R | A |  | C | I | I |
| Paket ZADB dan transport request (membuat dan mengisi) | AR |  |  |  | C | I |  |
| Rilis dan impor transport, status sistem dan backup | C | I |  |  | AR | I |  |
| Skrip uji objek Z (AK-05) | C | AR | C | C |  | I |  |
| Eksekusi uji objek Z dan saksi independen | X | AR | R | C |  | I |  |
| Tanda tangan hasil resmi uji | I | R | C | AR |  | I | I |
| Defect dan Open Item Log | R | R | A | C |  | R | I |
| Go/No-Go baris 10 (custom code), SteerCo 2 | C | C | C | R | I | R | A |

- R pelaksana. A penanggung jawab akhir (satu per baris). C dimintai masukan. I diberi tahu. X dilarang. AR berarti satu role memegang A dan R.
- Keputusan Project Sponsor 19 Des 2026 pukul 12:25: Test Lead ABAP tetap dipegang role yang ditetapkan DEC-S119. Bila ia berhalangan, saksi pengganti diambil dari luar tim ABAP (independensi DEC-S127). Lead ABAP pembuat program TIDAK menjadi penguji atau pendamping penguji objeknya sendiri.
- Penunjukan role pengganti Test Lead ABAP dilakukan PM. Contoh pengganti yang sudah dipakai dalam DEC-S159: Test Lead Functional membaca TRDIR lewat SE16N tampil dan menetapkan severity, dengan paraf susulan Test Lead ABAP.
- AI tidak pernah A, tidak menandatangani hasil, tidak menutup baris Defect Log, dan tidak mengaktifkan atau mentransport objek.
- Teks DEC-S119 menyebut "Lead ABAP untuk uji ABAP dan objek Z", padahal arahan 19 Des menyebut Test Lead ABAP. Redaksinya perlu diselaraskan oleh PMO (lihat keputusan terbuka). [Fakta, Tinggi]

## Keputusan terbuka

- Tenggat USULAN: rencana custom code per objek 23 Des 2026; ekspor ST03N 24 Des 2026; skrip uji objek Z 30 Des 2026.
- Redaksi DEC-S119: teks menyebut "Lead ABAP" untuk uji objek Z, arahan Sponsor 19 Des menyebut Test Lead ABAP. Perlu DEC koreksi redaksi agar sejalan dengan DEC-S127.
- Ambang "ATC bersih": briefing 15 Des menulis tanpa temuan prioritas 1 atau 2, DEC-S133 menulis "ATC bersih", panduan gate meminta temuan prioritas 1 dan 2 punya rencana. Putuskan satu ambang.
- Apakah level clean core A sampai D menjadi syarat gate Realize di 1909, atau cukup klasifikasi risiko. SAP menulis level untuk Cloud; penerapan on-premise adalah inferensi [Inferensi, Sedang].
- Checked system untuk remote ATC (TRD disarankan, TRP tidak) membutuhkan DEC; belum ditemukan di Decision Log [Verifikasi].
- Rekonsiliasi angka inventaris objek Z (2.443, 4.382, 12.544) dan penetapan scope efektif (DEC-S52 ditangguhkan).

## Masih [Verifikasi]

- Nama check variant ATC di ADB (S4HANA_READINESS_1909 atau S4HANA_READINESS) dan ketersediaan tcode ATC, SATC.
- Kesiapan abapGit, app Custom Code Migration, Fiori front-end, dan Simplification Database di ADB.
- Tcode SE09, SE10, SE21, STMS, SU53 dan menu ABAP Unit di SE80 untuk 1909 (tidak tercantum di kit).
- Apakah menjalankan ATC dan menyimpan Active Result di ADB selama freeze dihitung perubahan lingkungan; tanyakan ke Test Lead Functional sebelum menjalankan.
- Akses SAP Readiness Check di bawah third-party support (Open Issue 31, DEC-S164).
- Angka 141 objek ABAP di ADB (belum dicek ulang); isi file CCM_CONV.pdf dan DevelopmentInformation.pdf di kit belum dibaca.
- Template AK-06 sampai AK-13 sudah ada di kit (folder `accelerators_plus`, lihat `accelerators_plus_index.md`). Panduan ini terutama memakai AK-03, AK-04, AK-05, AK-10, AK-11, AK-12, dan AK-13; pemakaian oleh tim ABAP belum diuji [Verifikasi].

## Catatan Lapis 3

Yang hanya manusia putuskan: Lead ABAP memutuskan label level, alasan, dan teknik perbaikan. Project Sponsor memutuskan objek yang dipertahankan, tenggat USULAN, dan ambang gate. Penandatangan proses memutuskan Go atau No-Go. Test Lead ABAP (atau saksi pengganti dari luar tim ABAP) menandatangani hasil uji.

Yang AI kerjakan di dokumen ini: membaca kit, RAID Log, Defect Log, dan briefing ABAP; menyusun panduan, tracker, dan usulan tenggat. AI tidak menulis ke SAP mana pun, tidak membaca tabel sistem lewat RFC, tidak mengubah atau mengaktifkan objek ABAP, dan tidak mengirim pesan.

Yang belum dikerjakan: tracker hanya berisi baris CONTOH dari objek yang sudah tercatat di PMO; objek lain, level, dan hasil ATC menunggu Lead ABAP. Semua klaim [Verifikasi] perlu dicek di SAP for Me atau di ADB sebelum dijadikan syarat gate. [Penilaian, Sedang]

_Versi ringkas. Tabel per fase, cara manual, kesalahan umum, dan asal-usul ada di PANDUAN_WORKSTREAM_ABAP_ActivatePlus_v1.1.html dan .pdf._