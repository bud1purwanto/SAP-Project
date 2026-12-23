# Verifikasi PRD COA Case 26–28

| Atribut | Isi |
|---|---|
| Waktu | 2026-12-23 16:45 WIB |
| Sistem | Production AIX, client 999 |
| T-code | ZQM002, ZQM003 |
| Cakupan | Source aktif dan data inspeksi/mapping. Regresi output semua kolom tertahan. |
| Referensi | [Tracker Support After Go Live COA](https://docs.google.com/spreadsheets/d/16-9VdGVVX1lRBak6_D7N227ElLG-pgnTMad6VjsE5dg/edit?gid=0#gid=0) |

## Ringkasan

Source aktif `ZQMI_COA_F01` (8.476 baris) sama dengan patch TRDK925145. Data PRD mendukung ketiga perbaikan. Hasil di bawah berasal dari pencocokan source aktif dengan LIKP, LIPS, QALS, QAMV, QAMR dan ZMAP_COA.

| Case | DO | Temuan PRD dan hasil yang diharapkan di COA |
|---|---|---|
| 26 | 0085463349 | SRAPHI menggunakan JRATBI, lot 040001078434, batch 0034280899. Kesepuluh MIC PATB* target punya hasil aktual, termasuk FDNT 0,348. F01 aktif memetakan PAPH* ke PATB*. Contoh hasil lot: Tensile MD 15,3278, Tensile TD 30,8278, Elongation MD 195,4778, Elongation TD 67,3333. |
| 27 | 0085463572 | Empat MIC Tensile/Elongation kosong di lot asal 040001082109 dan 040001081177. Sequence 016 dan 015 juga kosong. Lot sampling 040001082058 (mundur 3) dan 040001081164 (mundur 1) berisi keempat hasil. F01 mencari hasil sebelumnya per MIC dalam 20 sequence. |
| 28 | 0085461242 | Mapping SRAO4I/SAO4FDMT dan SRAFDI/SAFDFDMT sama-sama 0,2–0,5. Kunci campuran SRAO4I/SAFDFDMT kosong. F01 memakai MIC material asli dari GT_AMIC untuk limit. Lima lot pembentuk hasil COF bernilai 0,261 / 0,180 / 0,218 / 0,266 / 0,332. Rata-rata 0,2514, tampil sesuai pembulatan yang diharapkan 0,251. |

Kasus tambahan 27, DO 0085463559. Lot TTA 040001076562 belum punya hasil Tensile/Elongation. Pemeriksaan ini hanya mencakup lot asal tersebut, sehingga hasil fallback TTA untuk DO ini belum ditentukan.

## Status regresi output PRD

Status **BLOCKED**. SAP PRD menolak eksekusi harness RFC dengan pesan `Changes to Repository objects are not permitted in this client`. Percobaan dihentikan. SAP GUI PRD sudah terbuka pada layar login client 999 di VNC. Tampilan semua kolom dan fungsi cetak belum diuji. Tidak ada perubahan program, data bisnis, mapping, atau tracker.

[Bukti tabel PRD](../outputs/regresi_prd_case26_28_20261223/bukti_prd.json) · [Status eksekusi RFC](../outputs/regresi_prd_case26_28_20261223/run.log)
