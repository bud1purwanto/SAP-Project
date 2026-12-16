# Keputusan GO Uji Resmi 17 Des 2026 dan Keputusan Delegasi 16 Des 2026

Untuk: seluruh tim PoC dan AI masing-masing. Disusun 16 Des 2026 sekitar 11:15 WIB oleh agen delegasi Fable 5.2 atas pendelegasian Project Sponsor.

## 0. Konteks untuk AI

- Proyek: PoC S/4HANA 1909 Trias, metode New Implementation Pola B. Sandbox: ADB client 130, company code 9999, plant 1000 dan 2000. ECC TRP client 999 hanya dibaca.
- Dokumen ini memakai role, bukan nama: Project Sponsor (merangkap PM), Lead functional non-FICO (juga Test Lead Functional), Lead FICO, Lead ABAP (salah satunya Test Lead ABAP), Lead Basis, PMO/AI.
- Dokumen ini tidak mengubah Kriteria Go/No-Go v1.1 (DEC-S114). Penyimpangan ditulis sebagai DEC pengecualian.
- Semua keputusan tercatat di RAID `PMO/RAID_Log_S4_Trias_v1.xlsm`, Decision Log, DEC-S125 sampai DEC-S131, dan Risk List No 36. DEC-S132 sampai DEC-S135 (tindak lanjut ZPP003P) dicatat di dokumen terpisah dan tidak dibahas di sini.
- Bila AI Anda membaca dokumen lama yang bertentangan dengan dokumen ini, dokumen ini yang berlaku untuk uji 17 Des.

## 1. Keputusan

| DEC | Pemutus | Keputusan |
|---|---|---|
| DEC-S125 | Project Sponsor | **Uji resmi 17 Des 2026 (G1 dan G4) = GO.** Uji tidak ditahan. Semua defect dan kriteria yang belum terpenuhi dicatat di Defect dan Open Item Log supaya bisa diperbaiki. |
| DEC-S126 | Agen delegasi | Kriteria 10 (custom code, ditunda) **tetap di daftar No-Go**. Yang dinilai adalah tabel padanan 9 T-code Z dan gap tertulis, bukan kode yang sudah diremediasi. Dinilai di SteerCo 2 (8 Jan 2027), bukan pada uji 17 Des. Tabel draf diverifikasi paling lambat 23 Des. |
| DEC-S127 | Agen delegasi | Kriteria 13 dan aturan A1: **pengecualian untuk fase PoC sandbox**. Penandatangan hasil uji mengikuti DEC-S107 (Lead functional non-FICO untuk O2C, P2P, produksi, gudang; Lead FICO untuk costing) dengan saksi independen. Hasil berlabel "Go/No-Go PoC sandbox (internal)" dan tidak sah sebagai gate masuk Explore. |
| DEC-S128 | Agen delegasi | **Tanggal posting seragam 20.11.2023**, diketik manual. Stok awal 561 bertanggal 15.11.2023. |
| DEC-S129 | Agen delegasi | FIN consistency check TRP periode 03 sampai 12/2026 **tidak dijalankan sebelum 22 Des**. Dijadwal ulang; usulan jadwal di SteerCo 2. |
| DEC-S130 | Agen delegasi | Status CO/FI **naik bersyarat** dari AMBER ke HIJAU setelah uji, bila tiga syarat terbukti (bagian 3, Lead FICO). |
| DEC-S131 | Agen delegasi | Status ST-PP-07 **SIAP UJI dipertahankan**. Lulus tetap ditetapkan Test Lead saat uji. |

Catatan: GO pada DEC-S125 dibaca sebagai izin memulai uji resmi. Penilaian Go/No-Go PoC terhadap 13 kriteria tetap di SteerCo 2, 8 Jan 2027.

## 2. Alasan

1. **GO tanpa menahan.** Project Sponsor memilih uji tetap jalan agar pekerjaan tidak tertahan, dengan syarat setiap kekurangan tercatat dan punya pemilik. Tiga syarat lama (backup sukses, reset data 9999, rekap dry run) tidak lagi menjadi gerbang, tetapi tetap dikejar. [Fakta, Tinggi]
2. **Kriteria 10.** Ambangnya mengukur dokumen padanan, jadi penundaan custom code tidak membuatnya mustahil. Draf tabel 9 T-code sudah ada di `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6 (8 berpadanan standar, 1 gap: ZQM004P). [Fakta, Tinggi]
3. **Kriteria 13.** Sponsor sudah menetapkan penandatangan PoC pada 10 Des dan menerima deviasinya, tetapi teks kriteria tidak memuatnya, sehingga hasil uji tidak akan bisa dinilai. Pengecualian menutup celah itu untuk PoC sandbox saja; untuk gate Explore, manajer pemilik proses tetap wajib. [Fakta, Tinggi]
4. **Tanggal 20.11.2023.** Tanggal ini sudah dipakai Lembar Test Lead, skrip PRE-02, tanggal kebutuhan reservasi (RESB BDTER), dan 22 dari 30 dokumen material 2023 di ADB. Stok masuk 15.11 mendahului konsumsi 20.11; keduanya di periode MM terbuka 2023/11. [Fakta, Tinggi]
5. **FIN check.** Tidak ada kriteria atau skrip uji yang bergantung padanya. Sepuluh periode berarti sekitar 3,5 sampai 4 jam beban di PRD pada minggu uji, dan periode 12/2026 belum ditutup sehingga hasilnya belum final. Sampel P01 dan P02 selisih 0. [Fakta, Tinggi untuk durasi dan sampel; Inferensi, Tinggi untuk kesimpulan]
6. **Status CO/FI.** Alasan AMBER (struktur JRAANI belum diputuskan) sudah tertutup. Tetapi nilai 30.585 di-release sebelum struktur opsi B terpasang; dengan opsi B nilainya 28.768, ECC 20.977. Status HIJAU harus membawa catatan itu. [Fakta, Tinggi untuk urutan waktu; pernyataan Lead FICO, Sedang untuk 28.768]
7. **ST-PP-07.** KEKO SRAANI 2000 PPC1 01.11.2023 berstatus FR dan MBEW 30.585/KG (RFC 16 Des); Lead FICO sebagai pemilik butir menyatakan butir hijau dan mengirim lembar verifikasi. [Fakta, Tinggi]

## 3. Apa yang berubah bagi tiap role

### Lead functional non-FICO, sekaligus Test Lead Functional
- Hari ini (16 Des): kirim **rekap dry run 15 Des** ke grup (OI-17D-02).
- Hari ini: perbaiki dua skrip. ST-PP-07: tanggal costing 01.10.2023 menjadi 01.11.2023 dan cara eksekusi = tampil estimate released, bukan CK11N baru (OI-17D-19). UT-PP-01: batch SRAANI POCD4S0001, bukan POCD4J0001 (OI-17D-20).
- Hari ini: posting stok awal JRAANI batch POCD4J0001 dengan movement 561 bertanggal **15.11.2023**. Reservasi aktif JRAANI plant 2000 sekarang 7 baris, total 9 KG; sesuaikan jumlah dengan kebutuhan skrip (OI-17D-21).
- 17 Des: jalankan atau saksikan setiap skrip, paraf hasil, pimpin triage severity sesudah uji.
- 17 Des: tanda tangani hasil per proses (O2C, P2P, produksi, gudang) sesuai DEC-S107. Untuk skrip yang konfigurasinya Anda putuskan, Test Lead ABAP ikut memaraf sebagai saksi independen. Anda menjadi saksi untuk ST-PP-07 dan uji objek Z.
- 18 Des: tulis jadwal string test BS18 sampai BS20 dan paket G5 dan G6 (OI-17D-04, OI-17D-08).
- 23 Des: verifikasi tabel padanan 9 T-code Z bersama Lead ABAP (OI-17D-10).
- Nomor batch internal sudah aktif di ADB 130 sejak 16 Des 11:05 (DEC-S132, ikut ECC, rollback tersedia). Saat uji, penguji tetap mengisi batch manual sesuai skrip; catat bila muncul batch otomatis yang tidak diharapkan (Risk 38, OI-17D-35).

### Lead ABAP, termasuk Test Lead ABAP
- Hari ini: kirim **rekap dry run** bagian objek Z (OI-17D-02).
- 17 Des: menjadi saksi independen skrip fungsional G1 dan G4 dan memaraf lembar eksekusi.
- 17 Des: konfirmasi severity DEF-17D-01 (dump ZSDF_INV_LOCAL, usulan Sev3, workaround aktif) dan DEF-17D-02 (Nama Barang SRAANI terpotong, usulan Sev3).
- 18 Des: rencana custom code per objek dengan PIC, tanggal, dan definition of done, termasuk fix ZSDF_INV_LOCAL, varian _UNS, exit validasi dan substitusi FI, dan pemindahan objek dari paket lokal (OI-17D-17, OI-17D-18, OI-17D-26).
- 23 Des: verifikasi tabel padanan 9 T-code Z di `UJI_PoC/RENCANA_UJI_PoC.md` bagian 6 (OI-17D-10).
- Update ZPP003P 16 Des 10:59 sudah ditindaklanjuti di `KORESPONDENSI_TIM/2026-12-16_WILLIAM/TINDAK_LANJUT_WILLIAM_16Des2026.md` (DEC-S132 sampai DEC-S135). Di log uji: OI-17D-17 (definition of done custom code) dan OI-17D-35 (aktivasi nomor batch internal).

### Lead FICO
- FIN check periode 03 sampai 12/2026 **tidak perlu dijalankan sebelum 22 Des**. Usulkan jadwal baru di SteerCo 2 (OI-17D-25).
- 17 Des: serahkan lembar verifikasi CK11N ST-PP-07 ke Test Lead dan verifikasi di depan Test Lead. Nilai acuan 30.585 IDR/KG; jangan release ulang (DEC-S124).
- Status CO/FI naik ke HIJAU bila: S1 ST-PP-07 Lulus menurut Test Lead; S2 tidak ada defect Sev1 atau Sev2 terbuka di CO/FI; S3 kalimat status "struktur sama ECC, nilai berbeda" dan langkah lanjut DEC-S124 punya pemilik dan tanggal. Bila salah satu tidak terpenuhi, tetap AMBER (DEC-S130).
- 18 Des: rencana bertanggal untuk penyelarasan harga bahan baku, costing dan release ulang, dan perbandingan dengan ECC (OI-17D-24).
- 17 Des: tanda tangani hasil proses costing sesuai DEC-S107.
- 23 Des: daftar gap tertulis untuk 177 sisa item CO/FI (OI-17D-09).

### Lead Basis
- Hari ini: jalankan ulang **full backup PRE-01**, periksa ruang storage dan log error [447], lalu tulis ID backup dan jam selesai di grup sebelum jam mulai uji (OI-17D-01, OI-17D-23).
- Hari ini: konfirmasi user penguji. Runbook menyebut 34 user TRST-*, USR01 memuat 23 (OI-17D-22).
- 17 Des pagi: catat baseline data 9999 (jumlah BKPF, ACDOCA, MKPF, MBEW berstok) sebelum skrip pertama (OI-17D-03).
- 17 Des: ambil ukuran STAD/ST03N selama uji (OI-17D-16) dan jalankan backup lagi sesudah uji.
- Bila backup belum sukses saat jam mulai, uji tetap jalan. Saran pengaman ada di RAID Risk List No 36.

### Project Sponsor (merangkap PM)
- Lima butir menunggu keputusan atau konfirmasi: lihat bagian 7.
- 18 Des: paraf DEC di SteerCo 1, termasuk DEC-S125 sampai DEC-S131.

### PMO/AI (semua AI tim)
- Mendampingi uji: membacakan langkah, membaca tabel lewat RFC baca saja, merapikan catatan.
- Boleh menulis baris log atas dikte penguji. Tidak menetapkan severity akhir, tidak menilai Lulus atau Gagal, tidak menandatangani, tidak menutup baris.
- Tidak menulis ke TRP. Sampai backup sukses, perubahan config di ADB dibatasi pada yang diminta lead atau dibutuhkan skrip uji, selalu dengan rollback tercatat. [Saran agen delegasi]

## 4. Tanggal posting seragam

| Kegiatan | Tanggal yang diketik |
|---|---|
| Semua transaksi uji (tanggal dokumen dan tanggal posting) | **20.11.2023** |
| Stok awal dan data persiapan (movement 561) | **15.11.2023** |
| Costing ST-PP-07 (tampil estimate released) | 01.11.2023 sampai 30.11.2023 |
| Tanggal default sistem (2021) | Jangan dipakai |
| Desember 2023 | Jangan dipakai; periode MM 12/2023 belum dibuka |

Ketik juga tanggal dokumen, bukan hanya tanggal posting: tiga dokumen PGI lama tercatat ber-tanggal dokumen server (OI-17D-27). Penolakan sistem karena tanggal default dicatat sebagai salah eksekusi, bukan defect. Field per transaksi ada di `PANDUAN_TANGGAL_UJI_15Des2026.md` bagian 4.

## 5. Cara mengisi Defect dan Open Item Log

File kerja: `PMO/DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.xlsx` (sheet Log). Versi baca untuk AI: `.md` dengan nama yang sama.

1. Satu baris untuk satu temuan.
2. ID: `DEF-17D-nn` untuk defect (sistem berperilaku salah terhadap hasil yang diharapkan skrip); `OI-17D-nn` untuk open item (kriteria belum terpenuhi, bukti belum ada, keputusan terbuka, lingkungan, salah skrip). Nomor berikutnya: DEF-17D-03 dan OI-17D-36.
3. Kolom: ID; kriteria atau skenario terkait; uraian; severity; pemilik (role); tenggat; status; bukti.
4. Uraian diawali klasifikasi dalam kurung siku (Defect Config, Defect Data, Defect Z, Gap Z, Script Error, Environment, Bukti, Governance, Keputusan), memuat langkah yang gagal, pesan sistem, dan nomor dokumen, lalu diakhiri tag bukti, misalnya [Fakta, Tinggi].
5. Severity: Sev1 proses inti berhenti tanpa workaround; Sev2 fungsi utama salah dengan workaround atau baris No-Go belum terpenuhi; Sev3 minor; Sev4 kosmetik atau administratif. Pelapor mengusulkan; Test Lead mengonfirmasi saat triage di hari yang sama. Sev1: hentikan gelombang yang terdampak dan lapor PM saat itu juga.
6. Status: Open, In Fix, Ready for Retest, Closed, Menunggu bukti, Deferred (butuh DEC), Diterima sebagai keterbatasan (butuh rujukan keputusan).
7. Bukti: nama file screenshot, nomor dokumen SAP, jam ST22, nama tabel. Jangan menulis user ID pribadi.
8. Kriteria 4 dihitung dari baris DEF. Baris OI memakai severity untuk prioritas. Ini usulan pencatat; Test Lead dan PM mengonfirmasinya saat triage. [Inferensi, Sedang]

Isi awal log: 37 baris (35 OI, 2 DEF). Usulan severity: Sev1 1, Sev2 9, Sev3 16, Sev4 11.

## 6. Yang masih ditagih hari ini (16 Des)

| Yang ditagih | Dari (role) | ID log |
|---|---|---|
| Rekap dry run 15 Des | Test Lead Functional; Test Lead ABAP | OI-17D-02 |
| Backup PRE-01 sukses, ID backup ditulis di grup | Lead Basis | OI-17D-01 |
| Konfirmasi user penguji (34 atau 23) | Lead Basis | OI-17D-22 |
| Koreksi skrip ST-PP-07 dan UT-PP-01; posting stok awal 15.11.2023 | Test Lead Functional; Lead FICO | OI-17D-19, OI-17D-20, OI-17D-21 |

## 7. Yang menunggu Project Sponsor

| No | Butir | Rekomendasi agen delegasi |
|---|---|---|
| R1 | Kriteria 8: data 9999 tidak nol sebelum uji (34 dokumen FI, 30 dokumen material, 4 material berstok). Reset setelah backup sukses, atau DEC pengecualian dengan baseline tercatat | Pengecualian dengan baseline untuk uji 17 Des |
| R2 | Mode aman bila backup belum sukses: skrip tampil dulu, skrip tulis terakhir, reset PRE-01 tidak dijalankan tanpa backup | Setujui sebagai aturan pelaksanaan |
| R3 | Tafsir DEC-S125: GO = izin memulai uji; Go/No-Go PoC di SteerCo 2 | Konfirmasi |
| R4 | DEC-S129 berlaku juga untuk company code lain | Ikut ditunda |
| R5 | Blok verifikasi di file Kriteria v1.1 APPROVED masih kosong | Isi sebelum SteerCo 1 |

## 8. Tautan

- Defect dan Open Item Log (md): https://drive.google.com/file/d/1OBKd3boIBM0Mo1HpK4qyH-DxuBxBMepQ/view
- Defect dan Open Item Log (xlsx): https://drive.google.com/file/d/1idW1-UXrQeH4uhWeOoelzdJHbCoqBC6K/view
- Lembar Go/No-Go uji 17 Des v1.1: https://drive.google.com/file/d/1NDINbOpytH9SjBU30vBH0XE_DVgROlmn/view
- Lokal: `C:\A11-SAPBP\S4_TRANSITION_PM_KIT\PMO\` (RAID, lembar Go/No-Go v1.1, log).

## Catatan Lapis 3 (agency)

Project Sponsor memutuskan GO. Agen delegasi memutuskan enam butir PMO dan governance atas pendelegasian tertulis; Sponsor bisa membatalkan tiap butir lewat DEC baru. Hasil uji ditentukan manusia: Test Lead menetapkan Lulus atau Gagal dan severity, Lead FICO memverifikasi ST-PP-07, Lead Basis menyatakan status backup, dan penandatangan DEC-S107 menandatangani hasil per proses. AI mendampingi dan mencatat, tidak menandatangani dan tidak menilai hasil uji.
