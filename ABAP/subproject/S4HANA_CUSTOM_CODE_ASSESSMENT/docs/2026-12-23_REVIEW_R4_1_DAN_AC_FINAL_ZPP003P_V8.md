# Review ZPP003P v8 R4.1 dan acceptance criteria final (23 Des 2026)

Source: `02_..._V8_CANDIDATE.abap` R4.1, 3.232 baris, SHA256 `10bc57db...ad6fc08` (cocok README). Paket Drive `1E5ThycFAxJaSYDeTWaOCGR-XYRsu-eff`.

**Putusan usulan: setuju dengan satu perbaikan wajib (W3, 2 baris). Sesudah itu boleh langsung syntax check dan ATC.**

## W3, wajib
Baris 3054 dan 3194 membandingkan ekspresi aritmatika dengan literal teks: `abs( ... ) > '0.000001'`. Compiler menolaknya.
- Bukti: potongan kode dengan pola sama dijalankan di sandbox TRD (7.31), ditolak dengan pesan "An arithmetic expression cannot be compared with t..." (terpotong). Versi dengan variabel DECFLOAT34 lolos.
- Dokumentasi 7.54 memuat aturan yang sama: https://eduardocopat.github.io/abap-docs/7.54/abenlogexp_rules_expr_arith
- Perbaikan: konstanta DECFLOAT34 bernilai 0.000001, dipakai di kedua baris. Baris perbandingan formula di LOOP lt_required tidak terkena, karena sisi kanannya juga ekspresi (diuji, lolos).
- Kompilasi di ADB belum dijalankan.

## Hasil lain
- W1 dan W2 dari PM sudah benar di R4.1.
- abaplint 754: sisa pesan hanya konstanta ICON/SLIS yang memang tidak ada di pemeriksa offline.
- Static 73/73 dan model 111/111 terulang, tetapi tidak menangkap W3.
- Rumus R4.1 dicocokkan manual dengan nilai batch ADB 0000000011: sesuai.
- Baris 641: teks pesan masih "keputusan AC03 belum ada". Ganti setelah AC-03 disetujui (tidak menahan).

## Acceptance criteria
| AC | Isi final usulan |
|---|---|
| 01, 04, 05, 06, 11, 12 | Sesuai README R4.1 |
| 02 | SO 6 item 10, dua order 7 + 7 roll, 14 batch, 917,28 KG. Menunggu Test Lead Functional |
| 03 | Satu order ditolak sebelum COR1, tidak ada order/batch. Menunggu Test Lead Functional |
| 07a | Nomor sudah ada: merah, tanpa perubahan |
| 07b | Gagal di COR1: format tanggal profil penguji (SU3) diganti sementara dari DD.MM.YYYY ke MM/DD/YYYY, karena BDC selalu mengirim DD.MM.YYYY. Cadangan: SLoc 2322 (tidak ada di MARD, hanya 2304). Keduanya belum diuji |
| 08 | Dua order dibuat dulu lewat COR1 dengan isi sama seperti file, satu dikunci di COR2, lalu jalankan dengan P_RESUME. Tanpa langkah ini tidak ada waktu mengunci |
| 09 | CORE = 9 pada satu roll. Pesan menyebut derivative/position |
| 10 | P_RESUME sesudah AC-08 dan AC-09, lalu diulang sekali lagi: nol objek baru |

## Pembacaan ulang ADB
- CABN ZZNUMBEROFROLL: ATSON = X.
- SO 6 item 10: SRAANI, plant 2000, 917,280 KG, NETWR 206388.00 (tampil 20.638.800 IDR), SOBKZ E, tidak ditolak.
- USR01: 25 user TRST* memakai format tanggal 1 (DD.MM.YYYY).

## Independensi ZPP001
Log sub-project 14 dan 16 Des mencatat port ZPP001 ke ADB, remediasi F01, dan pengisian tabel mapping dikerjakan dari sisi Test Lead ABAP. Jawaban jujur: pernah. Sesuai keputusan butir 5, pengetiknya pelaksana kedua, saksi Lead FICO.

Berkas keputusan di Drive (`1GOLuYZQ4mlf6-kjzlChqhLjxt7rgNAXa`) berjudul USANG "sebelum DEC-S235". Versi barunya tidak ditemukan dari akun Budi.
0 write data SAP.
