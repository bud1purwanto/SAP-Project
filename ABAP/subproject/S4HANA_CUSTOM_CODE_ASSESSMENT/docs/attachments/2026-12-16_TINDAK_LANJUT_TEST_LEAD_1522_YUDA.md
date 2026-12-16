# Tindak lanjut untuk Test Lead Functional dan Test Lead ABAP, 16 Des 2026 pukul 15:22

Sistem: S/4HANA 1909 sandbox ADB client 130, company code 9999, plant 2000. ECC TRP client 999 hanya dibaca. Disusun PM (PMO/AI) 15:45 WIB. Melengkapi file 14:27 dan KEPUTUSAN_DELEGASI_16Des2026_1430.md.

## 1. Ringkasan

1. Lead ABAP melaporkan (grup WA 15:13) bahwa koreksi ZPP003P sudah aktif dan sudah diuji pilot. PM memverifikasi lewat RFC: benar. Ini berbeda dari DEC-S146; penyelarasan menunggu keputusan delegasi Sponsor (OI-17D-60).
2. Data uji 17 Des TIDAK terdampak: order E20000900013 utuh, batch uji utuh, stok tidak berubah. Uji tetap GO pukul 09:00 dan tidak memakai ZPP003P.
3. Yang berubah untuk penguji hanya daftar objek pilot yang harus dihindari (bagian 3).

## 2. Sudah dikerjakan beserta bukti

| No | Temuan | Bukti | Tag |
|---|---|---|---|
| 1 | E20000900013 tetap CRTD, tidak REL, UEBTK kosong, bukan anggota combined order, 1 ROL, sales order 3/10, 20.11.2023. | RFC ADB AUFK, AFPO, AFKO, JEST 15:35 | [Fakta, Tinggi] |
| 2 | Stok SRAANI 153,010 KG di batch POCD4S0001 (sales order 3/10); batch POCKB40001 dan POCW3B0001 tanpa stok; tidak berubah. | RFC ADB MSKA | [Fakta, Tinggi] |
| 3 | Objek pilot baru hari ini: order E29999999061 dan E29999999062, combined order 100000000025 dan 100000000026, batch SRAANI 0000000009 s.d. 0000000012. Nomor batch 0000000013 terpakai tanpa batch. Nomor batch internal berikutnya 0000000014. | RFC ADB AUFK, MCH1 | [Fakta, Tinggi; Inferensi, Sedang untuk nomor berikutnya] |
| 4 | Reservasi pilot JRAANI 4 KG; stok JRAANI 2.999 KG; cukup untuk uji. | RFC ADB RESB | [Fakta, Tinggi] |
| 5 | Order pilot ber-UEBTK X, order uji kosong. GR 152,010 KG terhadap order 1 ROL sudah terbukti lolos tanpa centang (14:02), jadi skrip UT-PP-01 tidak berubah. | RFC ADB AFPO | [Fakta, Tinggi] |
| 6 | Defect Log 63 baris: Sev1 1, Sev2 12, Sev3 30, Sev4 20; Closed 0; Siap ditutup 10. Baris baru OI-17D-60. | DEFECT_OPENITEM_LOG_UJI_17Des2026_v1 | [Fakta, Tinggi] |

## 3. Diminta dari penerima

| No | Role | Task | Output | Kriteria selesai | Tenggat |
|---|---|---|---|---|---|
| 1 | Test Lead Functional | Perbarui briefing penguji: batch diketik manual; jangan memakai batch 0000000004 s.d. 0000000013, order E29999999xxx, dan combined order 100000000021 s.d. 026; jangan menjalankan ZPP003P. | Satu butir di briefing | Tertulis di lembar briefing | 17 Des 08:30 |
| 2 | Test Lead Functional | Pre-check 17 Des sebelum skrip tulis: E20000900013 masih CRTD dan UEBTK kosong; EBEW 3/10 = 25.746 IDR/KG (DEC-S145). | Catatan di lembar Test Lead | Dua nilai tertulis beserta jam | 17 Des 09:00 |
| 3 | Test Lead ABAP | Baca HASIL_VALIDASI.md di paket Lead ABAP; siapkan daftar cek saksi uji ulang sesudah triage (bagian 4 keputusan 14:30 ditambah class lain, unit PAK, file gagal end-to-end). | Daftar cek satu halaman | Diterima PM | 18 Des 2026 |
| 4 | Test Lead ABAP dan Test Lead Functional | Saat triage 17 Des: tetapkan severity OI-17D-60 dan OI-17D-57. | Paraf di log | Tertulis | 17 Des (triage) |

## 4. DEC berlaku

| DEC | Isi |
|---|---|
| DEC-S125, DEC-S138 | Uji resmi 17 Des GO, mulai 09:00 WIB |
| DEC-S141 | GR SRAANI 152,010 KG (= 1 ROL), diketik 152.010 |
| DEC-S143 | AI hanya menandai Siap ditutup; Test Lead Functional yang menutup |
| DEC-S144 | Tipe order uji ZPE2 dan ZCE2 |
| DEC-S145 | Acuan nilai GR stok E = harga EBEW; 152,010 KG = 3.913.649 IDR; beda dengan ECC dicatat, bukan alasan Gagal |
| DEC-S146 | Koreksi ZPP003P sesudah uji. Kondisi aktual berbeda; menunggu keputusan delegasi Sponsor (OI-17D-60) |
| DEC-S148 | Tanpa ID backup pukul 09:00: skrip tampil dulu, skrip tulis ditahan sampai backup sukses atau 13:00 dengan syarat |

## 5. Aturan tanggal dan batasan

- Transaksi uji: tanggal dokumen dan posting 20.11.2023, diketik manual. Stok awal 561: 15.11.2023. Periode MM 2023/11.
- Tanggal sistem ADB (06.01.2021 = 16 Des 2026) hanya untuk lisensi sandbox.
- Format angka di ADB: titik = desimal, koma = ribuan.
- ECC TRP client 999 hanya dibaca. Jangan mengarang hasil uji. Pakai role, bukan nama. Jangan menulis alamat server.

## 6. Format jawaban

Balas di grup dengan mention PM, maksimal 5 baris: nomor task; hasil (nilai atau nomor dokumen); bukti (file atau tabel); tag [Fakta/Inferensi, Tinggi/Sedang/Rendah]; yang masih terbuka dan kapan selesai.

Catatan Lapis 3 (agency): PM mencatat dan memverifikasi lewat tabel. Test Lead menilai hasil uji dan menetapkan severity. Lead ABAP memegang program. Penyelarasan DEC-S146 diputuskan delegasi Sponsor.
