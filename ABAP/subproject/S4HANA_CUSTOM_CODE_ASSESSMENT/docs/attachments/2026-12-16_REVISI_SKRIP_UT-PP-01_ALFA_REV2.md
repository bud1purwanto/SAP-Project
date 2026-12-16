# Skrip UT-PP-01 revisi 2: Process order SRAANI (G4)

Revisi 2, 16.12.2026 sore, oleh Alfa (Test Lead Functional). Mengganti revisi 1 (REVISI_SKRIP_UT-PP-01_Alfa_16Des2026.md) dan baris UT-PP-01 di skrip_uji_PoC_v2.xlsx sheet G4_PP. Dasar: DEC-S141 (PM 14:00), siklus asap E20000900012 (GR 5000000013), jawaban William 14:12.

## 1. Perubahan dari revisi 1

| No | Bagian | Revisi 1 | Revisi 2 | Sumber |
|---|---|---|---|---|
| 1 | Langkah 6, jumlah GR | 1 ROL (= 1 KG) | **152,010 KG (= 1 ROL)**, diketik `152.010` | DEC-S141; XU058 menolak 1 KG |
| 2 | Langkah 1, cara buat order | COR1 manual | **Order dibuat tim ABAP** seperti E20000900012 (terkait SO 3 item 10, stok E). COR1 manual tidak punya kolom sales order | Cek COR1 16 Des 14:25; permintaan ke William 14:15 |
| 3 | Pre-check | P1 s.d. P5 | Tambah **P6 (order terkait SO 3/10)** dan **P7 (format angka)** | Siklus asap 16 Des |
| 4 | Isu terbuka | XU033 terbuka | XU033 selesai (T160M, PM 13:14); DEF-17D-03 Closed sesudah paraf Alfa. XU058 dijawab dengan entri 152,010 KG | PM 13:30, 14:00, 14:20 |
| 5 | Acuan nilai GR | 30.585 IDR/KG (MBEW) | **3.913.649 IDR** = 152,010 KG x 25.746 IDR/KG (harga EBEW SO 3/10, stok E dinilai per item SO, sama seperti ECC). Menunggu penetapan Mbak Yunita | PM 14:20, OI-17D-55 |

## 2. Data uji

| Item | Nilai |
|---|---|
| Order | **E20000900013**, tipe ZPE2, SRAANI plant 2000, 1 ROL, production version 0001, tanggal 20.11.2023, SO 3 item 10 |
| Komponen | JRAANI batch POCD4J0001, sloc F005 |
| Hasil | SRAANI batch **POCD4S0001** (cadangan POCKB40001, POCW3B0001), sloc 2304, stok E |
| Tanggal | Document date dan posting date **20.11.2023**, diketik manual (DEC-S121, DEC-S128) |

## 3. Pre-check (tampilan saja, sebelum langkah 2)

| No | Cek | Cara | Syarat lanjut |
|---|---|---|---|
| P1 | Order ada | SE16N AUFK, AUFNR E20000900013 | 1 baris, tipe ZPE2 |
| P2 | Production version | SE16N MKAL, SRAANI plant 2000 | 0001 tidak terkunci, berlaku s.d. 31.12.9999 |
| P3 | Stok komponen | MMBE JRAANI plant 2000 | POCD4J0001 sloc F005 cukup untuk jumlah GI (lihat langkah 4) |
| P4 | Format angka user | Ketik angka uji di MIGO, lihat hasilnya | Titik = desimal, koma = ribuan (contoh `152.010` tampil 152.010) |
| P5 | **Bukan anggota combination** | Setelah langkah 2: SE16N AFPO, AUFNR E20000900013, lihat MILL_OC_AUFNR_U; lalu SE16N AFPO, MILL_OC_AUFNR_U = E20000900013 | Keduanya kosong atau 0 baris |
| P6 | **Order terkait sales order** | SE16N AFPO, AUFNR E20000900013 | Special procurement E, Sales Order 3, item 10, unit ROL |
| P7 | Stok batch hasil | MSC3N atau SE16N MCH1, SRAANI POCD4S0001 | Batch ada, kelas ZZSRBOPP |

Bila P5 tidak kosong: hentikan, jangan GI (MIGO menolak "does not contain any selectable items"), catat ke OI-17D-42, lapor PM.
Bila P6 tidak terkait SO 3/10: hentikan, lapor PM dan William; GR akan masuk stok bebas, bukan stok E.

## 4. Langkah

| No | T-code | Input | Hasil diharapkan |
|---|---|---|---|
| 1 | (tim ABAP) | Order E20000900013 dibuat seperti E20000900012 (SO 3/10, 1 ROL, versi 0001, 20.11.2023). Penguji cukup menjalankan pre-check P1 dan P6 | Order ada, status CRTD |
| 2 | COR2 | Order E20000900013. Pilih radio "Order entered" (bukan Collective order), Release, Save dengan ikon Save (jangan Ctrl+S) | Status REL |
| 3 | SE16N | Pre-check P5 | MILL_OC_AUFNR_U kosong |
| 4 | MIGO | Goods Issue, Order E20000900013, mvt 261. Tanggal 20112023. Baris JRAANI batch POCD4J0001 sloc F005, jumlah **sesuai konfirmasi Mbak Yunita dan Alfa sebelum 09:00** (siklus asap memakai 1 KG). Tutup panel detail, lalu centang Item OK. Check, Post | Dokumen 49xxxxxxxx |
| 5 | COR6N | Order, phase 0020 (F4), yield 1 ROL, execution dan posting date 20.11.2023. Peringatan tanggal masa depan diterima. Save | Nomor konfirmasi; tidak ada goods movement otomatis |
| 6 | MIGO | Goods Receipt, reference **Order**, E20000900013, mvt 101. Tanggal 20112023. Tab Quantity: ketik **`152.010`** KG; **cek layar menampilkan 152.010, bukan 152,010**. Tab Where: sloc 2304. Tab Batch: POCD4S0001. Item OK, Check (hanya 2 peringatan: tanggal masa depan dan batch sudah pernah di stok E), Post | Dokumen 50xxxxxxxx, 152,010 KG stok khusus E (SO 3/10) |
| 7 | COR3, MB51 | Status order; dokumen 261 dan 101 untuk order | Status DLV atau PDLV; dua dokumen tercatat |

## 5. Kriteria lulus
1. E20000900013 ada dengan tipe ZPE2, terkait SO 3/10, dan berhasil di-release.
2. P5 kosong sebelum GI.
3. GI 261, konfirmasi, dan GR 101 terposting dengan tanggal 20.11.2023.
4. GR 101 sebesar 152,010 KG (= 1 ROL) masuk stok E, tanpa error XU033 atau XU058.
5. Nilai GR dicocokkan dengan acuan Mbak Yunita. Usulan: 3.913.649 IDR = 152,010 KG x 25.746 IDR/KG (EBEW SO 3/10), sama dengan GR siklus asap 5000000013 (FI 5000000008). Bila belum ditetapkan, ikut ECC.
6. Nomor dokumen dicatat di kolom Bukti; beda dengan ECC dicatat di DEFECT_OPENITEM_LOG_UJI_17Des2026_v1.xlsx.

## 6. Bukti siklus asap (16 Des, order E20000900012)

| Langkah | Hasil |
|---|---|
| Release | REL tersimpan |
| GI 261 JRAANI POCD4J0001 1 KG | 4900000030 |
| Konfirmasi COR6N | No. 114 |
| GR 101 SRAANI POCD4S0001 152,010 KG | **5000000013**, stok E SO 3/10, nilai 3.913.649 IDR (FI 5000000008); read-back PM 14:20 (WA/T34_SMOKE/10_MIGO_GR101_posted_5000000013.png) |

## 7. Catatan untuk penguji
- Lewat remote (noVNC), tombol titik dan koma kadang tidak terkirim. Isian `152.010` pernah terbaca 152010 KG (seratus lima puluh dua ribu). Selalu cocokkan angka di tab Quantity sebelum Check.
- Di level material, 1 ROL SRAANI = 1 KG; di batch POCD4S0001, 1 ROL = 152,010 KG. Karena itu jumlah GR diketik dalam KG.
- SE16N kadang mencentang Maintain entries otomatis (TVSWZ, INOB). Pastikan kotak itu kosong sebelum Execute.

## 8. Isu terbuka
- Jumlah GI JRAANI: menunggu konfirmasi Mbak Yunita dan Alfa sebelum 09:00.
- Acuan nilai GR (usul 3.913.649 IDR): menunggu penetapan Mbak Yunita sebelum 17:00.
- E20000900013: dibuat tim ABAP dengan program aktif sekarang (tenggat 17:00 hari ini), lalu dicek PM di AFPO.
