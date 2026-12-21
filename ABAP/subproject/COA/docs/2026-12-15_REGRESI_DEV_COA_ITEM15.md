# Regresi DEV COA item 15

| Atribut | Isi |
|---|---|
| Tanggal | 15 Desember 2026 |
| Sistem | DEV AIX, TRD client 130 |
| Objek | `ZQM002`, sampel `ZQM003`, include `ZQMI_COA_F01` |
| Transport | `TRDK925089`, task `TRDK925090`, keduanya masih Modifiable saat diperiksa |

## Ringkasan

Regresi teknis **PASS**. Item 15 aktif di DEV. Pembandingan sebelum dan sesudah aktivasi memakai data DEV yang sama menunjukkan nilai MIC, lot, pilihan cetak, urutan, flag nilai manual, dan flag limit identik pada 282 baris dari 26 DO. Aktivasi menghasilkan 84 status lot pada baris yang sebelumnya tidak punya status.

Source aktif main `ZQMI_COA`, TOP, F01, F02, dan ALV cocok dengan sandbox-new. `RS_SYNTAX_CHECK` RC 0 dan `DWINACTIV` 0. Task `TRDK925090` memuat `R3TR PROG ZQMI_COA_F01` dengan `LOCKFLAG = X`. Layar 0100 dan 0200 memiliki panjang teknis ikon 60, lebar tampilan 9, serta atribut ikon aktif.

## Hasil uji

| Skenario | Hasil |
|---|---|
| GET_DATA, 26 DO | **PASS**. 282 baris identik untuk field yang dibandingkan selain status dan sumber status lot. Status aktif terdiri dari R 21, T 40, L 20 dan M 3. |
| Nol terukur, lot `040000002323`, MIC `PCADSHTD` | **PASS**. Tiga hasil tercatat, rata-rata 0,00, limit 0,00–0,50. Validasi baris lolos saat item 15 aktif maupun nonaktif. |
| Nol pengganti, DO `0085003757`, lot `040000009460`, MIC `PAAASHTD` | **PASS**. Tidak ada hasil QAMR. Nilai pengganti 0,00 dengan limit 0,00–3,00 lolos validasi baris lama, lalu diblokir saat item 15 aktif. |
| Alur EXEC `ZQM002`, 9 DO | **PASS**. DO 6270, 6272, 6277, dan 6278 tetap masuk jalur detail 0200. DO 3757, 6279, dan 6289 tetap terblokir dengan alasan yang mengikuti status lot. DO 6288 tetap ditolak karena tipe film berbeda. DO 6240 tetap ditolak karena di luar limit. |
| Sampel `ZQM003`, DO 6278, 6279, 3757, dan 6240 | **PASS**. 707 baris sama dalam isi dan urutan untuk DO, item, batch, MIC dan nilai yang dibandingkan. |
| GUI dan output Smart Form | **NOT RUN**. Uji alur EXEC menjalankan logika tombol di memori dan menandai jalur masuk layar 0200. Render, spool, dan hasil cetak tidak diuji. |

## Metode dan bukti

Pembanding nonaktif dibuat dari source QA dengan `NO15_OFF`. Setelah lima baris status diaktifkan dan dua komentar penonaktifan dilepas, source pembanding cocok dengan source aktif DEV. Kedua versi dijalankan di client DEV 130 lewat pool sementara. Untuk uji EXEC, pesan dialog dicatat sebagai keluaran dan pemanggilan layar 0200 diganti dengan penanda. Pengujian tidak menyimpan hasil inspeksi atau mengubah data SAP.

- [Data dengan item 15 aktif](../outputs/regresi_dev_item15_20261215/on.txt) dan [data pembanding nonaktif](../outputs/regresi_dev_item15_20261215/off.txt)
- [Ringkasan validasi EXEC](../outputs/regresi_dev_item15_20261215/exec_verifikasi_ringkasan.txt)
- [Nol terukur](../outputs/regresi_dev_item15_20261215/nol_terukur.txt) dan [hasil kosong](../outputs/regresi_dev_item15_20261215/hasil_kosong.txt)
- [Ringkasan regresi ZQM003](../outputs/regresi_dev_item15_20261215/alv_ringkasan.txt)

## Kandidat penonaktifan 21 Desember 2026

Baginda meminta lima baris item 15 dikomentari kembali. Kandidat `ZQMI_COA_F01` dibangun dari source live sandbox-new (8.222 baris), dengan diff tepat lima komentar `NO15_OFF` dan syntax check RC 0. Komentar itu menonaktifkan indikator status lot serta blokir cetak khusus item 15. Validasi limit biasa tetap berlaku, sehingga nol pengganti hasil kosong yang masuk limit bisa lolos. Baginda mengonfirmasi push. `Z_RFC_PROGRAM_UPDATE` mengembalikan `EV_SUCCESS=X` di sandbox-new TRS 130. Source hasil baca ulang cocok untuk 8.222 baris, syntax check `ZQMI_COA` RC 0, dan `DWINACTIV` kosong. Uji GUI belum dijalankan.

- [Kandidat](../outputs/ZQMI_COA_F01_NO15_OFF_candidate_20261221.abap)
- [Backup source live](../outputs/ZQMI_COA_F01_sandbox_new_TRS_before_comment_item15_20261221.abap)

### Dampak pada ZQM003

Cek source live sandbox-new menunjukkan `LOT_MAP` menyimpan label tahap dari `ZMAP_COA-MAPPING`, misalnya `JR Base Film`. Nilainya dipakai pada pesan status saat MIC atau lot tidak ditemukan. `ZQM003` ikut membaca `LOT_ST` dan `LOT_MAP` di `RPT_OUT_STATUS` untuk kolom Status dan Remarks. Dengan lima baris `NO15_OFF`, keterangan dan indikator khusus item 15 berhenti tampil. Kolom Status dan Remarks tetap ada dan masih dapat menampilkan indikator lain, termasuk Out Limit. Penelusuran lot tetap menggunakan mapping aslinya. Hasil ini berasal dari cek source live, GUI belum diuji.
