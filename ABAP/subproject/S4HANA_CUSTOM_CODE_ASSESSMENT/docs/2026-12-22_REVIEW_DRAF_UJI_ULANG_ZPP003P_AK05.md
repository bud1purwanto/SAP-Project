# Review Test Lead ABAP: draf uji ulang ZPP003P v7 (22 Des 2026)

Status: DRAF review untuk Baginda. Dasar: 7 dokumen Drive William 22 Des, source V7_BEKU (SHA256 fed36cc5...29d6), include ZBDCREX3 dan ZW4_BATCH_LUW_TEST aktif di ADB 130 (dibaca saja). Temuan berasal dari pembacaan source, belum dari eksekusi.

**Usulan putusan:** struktur skrip disetujui, revisi butir 1 s.d. 5 dulu sebelum menjadi versi final.

## Wajib direvisi sebelum uji

| No | Area | Temuan (baris source v7) | Permintaan revisi |
|---|---|---|---|
| 1 | Combined order gagal | Baris 820-825: pesan "Combine order FAILED" hanya masuk header line IT_DISPLAY, lalu isi tabel yang disalin. ALV akan tetap menampilkan dua baris hijau "Process Order Created", tanpa pesan gagal. | ZUT-01A langkah 2: hijau saja tidak cukup. Lulus hanya bila kolom Combined dan Batch terisi di kedua baris. Catat sebagai defect. |
| 2 | COR1 gagal | Baris 494-551: bila order tidak terbentuk, hanya pesan tipe E dan I yang dianggap gagal. Bila yang ada hanya tipe S atau A (contoh 00 344 "No batch input data"), program menulis "Process Order Created" hijau dengan nomor order kosong, lalu lanjut ke MILL_OC. | Expected: nomor order wajib terisi dan terbaca di AUFK. Catat sebagai defect. |
| 3 | Titik gagal parsial | ZUT-02B hanya menguji gagal klasifikasi. Ada tiga titik: (a) COR1 order ke-2 gagal, order ke-1 sudah tersimpan; (b) MILL_OC gagal, dua order tersimpan tanpa combined; (c) batch gagal. | Tulis expected dan recovery untuk ketiganya. (a) dan (b) boleh walkthrough bila tidak bisa dipicu dengan aman. |
| 4 | Perilaku setelah satu batch gagal | Baris 829-853: program tidak berhenti, baris berikutnya tetap diproses dan di-commit. Draf baru menyebut baris sebelumnya. | Tambahkan ke expected ZUT-02B. |
| 5 | Unit KG | Baris 360 menerima KG, tetapi baris 444-445 selalu membuat 1 ROL. ALV menampilkan KG. | Untuk v7 larang KG di input uji dan catat sebagai keterbatasan; v8 harus menolak atau mengonversi. |

## Usulan fault case ZUT-02B (sebelumnya belum ada)

EXTRALENGTH = `ABC` pada order bernomor lebih besar. Guard baris 356-371 tidak memeriksa kolom ini, BDC tidak memakainya, dan ZZEXLENGTH bertipe NUM di ADB (CABN). Konversi ditolak di baris 1599-1605. Tidak perlu ubah config, class, atau master data.

Expected: dua order dan combined terbentuk, batch order pertama tersimpan, baris kedua merah tanpa batch. Batasan: gagal terjadi sebelum batch dibuat, jadi rollback setelah BAPI tetap dibuktikan oleh ZUT-02A. Run ini meninggalkan order di SO 3/10, sehingga perlu izin dan rencana recovery lebih dulu.

## Hasil per area yang diminta William

| Area | Hasil |
|---|---|
| Original order | Cukup, tambah butir 2. PV dipilih dari baris pertama layar (454), jadi pemeriksaan PV 0001 di langkah 3 wajib. |
| Combined order | Cukup, tambah butir 1. Program hanya mengecek link satu order (816-818); pengecekan dua link di langkah 4 wajib. |
| SO/item | Tertahan keputusan. v7 dikunci ke SO 3/10 yang menjadi pembanding resmi (DEC-S190). |
| Quantity | 1 ROL per order sesuai source. Lihat butir 5. |
| Batch classification | Cukup. Angka expected konsisten: 1160 mm x 8000 m = 9.280 m2; x 16,38 g = 152,01 kg; 40 m = 0,76 kg. |
| Rollback | ZUT-02A cukup untuk klasifikasi batch terisolasi, bukan rollback satu file. |
| Gagal parsial | Belum cukup. Lihat butir 3, 4, dan fault case. |
| Template TSV | 40 kolom di semua baris, isi sesuai skrip. Nomor order kosong ditolak program, jadi aman. |

## Koreksi dokumen lain

1. DoD D04 menulis enam karakteristik numerik, skrip berisi 12. Samakan.
2. Tracker ZA-002 dan turunannya (ZPP001) serta ZA-004 (ZSDF_INV_LOCAL) menulis penguji Test Lead ABAP. Keduanya diport dari sisi Test Lead ABAP, jadi penguji perlu orang lain (DEC-S171/S127). DEC-S185 baru menetapkan saksinya.
3. Dokumen v8, baris STR-C-12: "disaksikan Test Lead ABAP" bertentangan dengan DEC-S185.
4. Tracker ZA-002: ATC tertulis "Belum dijalankan". Catatan kita: ATC 16 Des 0 P1 setelah perbaikan.
5. Pesan error ALV memakai teks mentah T100 (1698-1703), jadi bisa muncul "&" tanpa nilai. Minor.

## Usulan sikap v8

Keputusan ada di PM. Usul: v8 sebagai target, jalur standar (COR1, MILL_OC, MSC1N/MSC2N) disetujui dari awal sebagai cadangan, batas v8 lulus 30 Des karena STR-C-08 tanggal 4 Jan. Butir 1, 2, dan 5 masuk lingkup v8. Coding menunggu persetujuan tertulis.

## Tidak diperiksa

OI-17D-64 dan OI-17D-10 dibaca, klaim source ECC-nya tidak diverifikasi ulang. Status T459K, T006, backup, dan B0 tidak dibaca ulang; memakai catatan William pukul 10:15.

## Hasil cek revisi v3 (22 Des, siang)

Dokumen: skrip v3 `1Z4pIayqcZVoiuR1CjvVB3Yw2sB2QkDPg`, DoD v3 `1XuACQwKihtAnVE2ww0sDfziHsu1_MssZ`, rekomendasi v8 `1WEVMg5AHGtFTYGcOoCpLSAd86QkAsPqc`, tracker `1B9H4ip1HZYzk7-AdLr5FxsIZHRwC7iii`.

- Lima revisi wajib, 12 karakteristik, saksi STR-C-12, dan penguji ZPP001/ZSDF_INV_LOCAL: sudah masuk. Usulan putusan: skrip v3 disetujui sebagai dasar uji; eksekusi tetap menunggu gerbang.
- Lead FICO setuju SO 3/10 terbatas (tanpa GI/GR/konfirmasi/settlement, stok dan EBEW identik), menurut William. Konfirmasi Lead PP dan Test Lead Functional belum ada.
- Terbuka: (a) jadwal v8 bila izin coding terlambat; (b) penguji independen ZPP001 untuk TL-07 28-29 Des belum ditunjuk; (c) ZUT-02B-1 dan B-2 belum punya fault yang valid, usul diuji di v8; (d) tracker ZPP001 masih menulis ATC "Belum dijalankan", catatan kita 0 P1 pada 16 Des.

## Keputusan dua defect v7 (pesan grup 22 Des, nama pengirim tidak ada di tempelan)

- DRAF-DEF-COR1 dan DRAF-DEF-MILL: diusulkan Sev2, wajib diperbaiki di v8. Pencatatan resmi menunggu PM.
- Hijau hanya sah bila nomor order, order gabungan, dan batch terisi dan terbukti di tabel. Berlaku untuk uji ulang v7 28-29 Des; sudah ada di skrip v3 (ZUT-01A langkah 2 dan kriteria penilaian bagian 5).
- SO 3/10 disetujui dengan syarat Lead FICO. Speed 650 dan extra length 40 disetujui sebagai data uji.

## Dampak pesan Pak Yuda 22 Des 13:09 dan 13:19

- Gerbang terbuka (POST-01 dan B0 tercatat). Urutan: T459K 047, T006 ROL/KG, ZTS001, TCORU (ZP01, ZPP2, ZCP2), satu per satu.
- Jenis order ikut ECC: JRAANI ZP01 tanpa digabung; SRAANI ZPP2 digabung menjadi ZCP2. ZPE2/ZCE2 hanya untuk uji ulang v7, jadi hasil v7 tidak membuktikan jalur string test. v8 perlu skrip uji dan data ZPP2/ZCP2 sendiri.
- v8: nomor order ZPP2 eksternal P20000000000 s.d. P29999999999, unlimited overdelivery diisi program.
- Cek ZPP001 aktif di ADB (baca saja): VALIDASI_ORDER_TYPE pada ZPPI_SR_PROCESS_F01 sudah memuat ZCP2 (baris 15275) dan ZCE2 (15280). T003O ADB memuat ZP01, ZPP2, ZCP2. Belum diuji jalan dengan ZCP2.
- Mbak Alfa merangkap Lead MM dan PP, jadi persetujuan SO 3/10 dari Lead PP sudah tercakup.
