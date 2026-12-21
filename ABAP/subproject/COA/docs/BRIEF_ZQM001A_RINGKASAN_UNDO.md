# Design Brief — Ringkasan Simpan dan Undo ZQM001A

| Atribut | Isi |
|---|---|
| Status | AGREED untuk alur Panel Terpadu |
| Tanggal | 21 Desember 2026 |
| Sumber | [Panel Terpadu](BRIEF_PANEL_TERPADU_ZQM001A.md), diskusi Baginda, source aktif TRS 7.187 baris |
| Target | `sandbox-new`, TRS 130, `$TMP` |

## Alur yang disepakati

- Perubahan dalam satu material dan satu konteks Umum/customer langsung diproses saat Simpan. Ringkasan ALV muncul untuk beberapa konteks atau saat daftar MIC khusus customer aktif atau kembali ke Umum. Ringkasan dikelompokkan per material dan customer serta menampilkan nilai lama dan baru.
- Undo di toolbar MIC menampilkan konfirmasi untuk baris terpilih. Edit yang belum disimpan kembali ke baseline terakhir. Untuk baris tanpa edit tertunda, Undo menyiapkan nilai sebelum perubahan tersimpan terakhir pada baris itu. Simpan diperlukan untuk menerapkan pemulihan tersimpan.
- Riwayat setelah simpan disimpan selama Panel Terpadu masih terbuka, termasuk setelah Muat ulang. Histori lintas sesi perlu keputusan terpisah mengenai penyimpanan SAP. Baris yang baru disimpan dipulihkan lewat tanda hapus. Baris baru yang belum disimpan dibuang dari buffer.
- Bandingkan snapshot dengan data tersimpan sebelum menyiapkan Undo dan periksa ulang baris yang akan diperbarui pada Simpan untuk mencegah penimpaan perubahan lain. Mapping COA atau audit hanya berubah setelah Simpan berhasil.

## Objek dan verifikasi

| Objek | Perubahan | Backup |
|---|---|---|
| PROG `ZMAP_COA_MIC` | Toolbar MIC, ringkasan Simpan, baseline dan Undo per baris, verifikasi konflik | [Source TRS](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_review_undo_20261221.abap) |

Uji satu konteks, beberapa konteks, perubahan fallback customer, batal popup, Undo sebelum dan sesudah Simpan, Undo insert, konflik, validasi dan rollback. Uji GUI melalui PCR :121 bila sesi tersedia. Fitur berada di Panel Terpadu sehingga jalur klasik bebas dari perubahan algoritme.

> Persetujuan alur Baginda pada 21 Desember 2026 berbunyi “oke silahkan terapkan”.

## Hasil aktivasi dan QA

Baginda mengizinkan aktivasi `ZMAP_COA_MIC` di TRS client 130 setelah cek lulus. `Z_RFC_PROGRAM_UPDATE` mengembalikan `EV_SUCCESS=X`. Source aktif 7.605 baris identik dengan kandidat dan tidak ada versi inactive di `DWINACTIV`.

| Cek | Hasil |
|---|---|
| Syntax kandidat dan source aktif di TRS | PASS, RC 0 |
| Uji rutin RFC dengan popup dan seleksi dimodelkan | PASS 10/10. Satu/beberapa konteks, perpindahan khusus/Umum, batal popup, Undo edit/insert belum simpan, Undo edit/insert sudah simpan, konflik |
| Uji GUI lengkap PCR :121 dan Simpan aktual data mapping | NOT RUN. Sesi PCR belum terautentikasi ke sandbox-new. Tidak ada write data bisnis |
| QA gate | READY WITH WARNINGS untuk uji GUI |

Popup ALV memakai **centang hijau** untuk konfirmasi dan **Kembali/Esc** untuk membatalkan. Undo edit setelah Simpan mengisi perubahan di layar. Klik Simpan untuk menerapkannya. Riwayat terakhir per MIC hanya tersedia selagi panel terbuka.

Source kandidat tersedia di [ZMAP_COA_MIC.abap](../src/ZMAP_COA_MIC.abap). Reproduksi uji rutin menggunakan [test_zqm001a_review_undo.mjs](../tests/test_zqm001a_review_undo.mjs).
