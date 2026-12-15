# No.15 dimatikan (NO15_OFF) - 10 Des 2026

Tujuan: no.15 ikut naik bersama kasus 7/8/9/12 tapi tidak aktif; logic & pesan out limit lama tetap.

- Sumber: source DEV live 10 Des (`../dev_live_1012/`).
- File pasang ke DEV: `ZQMI_COA_F01_NO15_OFF.abap` (hanya F01; TOP/F02/ALV/layar tidak diubah).
- Perubahan (penanda `*NO15_OFF`):
  - GET_DATA ±baris 1042: `PERFORM SET_LOT_STATUS` di-comment.
  - GET_MIC ±baris 1511-1514: `PERFORM NOLOT_STATUS` + `IT_MIC-LOT_MAP` di-comment.
  - `LT_MICINS` tidak disentuh (dipakai GET_PLAN_MIC / no.20).
- Aktifkan lagi: hapus `*NO15_OFF` di 5 baris itu.
- Regresi harness 24 DO data DEV (pool sementara, DEV tidak diubah): ST_on.txt vs ST_off.txt
  - 261 baris; VBELN/MATNR/CHK/NUM/MIC/CMICMIT/INSLOT/RANGE_FLAG identik.
  - ON: T 40, R 21, L 11, M 2. OFF: semua status kosong.
- Syarat CR: layar 0100/0200 OUT_ICON len 60 ikut satu CR.
- Belum: syntax check di DEV setelah pasang, uji GUI :120 (DO 6276 merah, DO 3757 tanpa ikon status & Print tidak diblok).

## Verifikasi 15 Desember 2026

- [Tracker Support After Go Live COA, item 15](https://docs.google.com/spreadsheets/d/16-9VdGVVX1lRBak6_D7N227ElLG-pgnTMad6VjsE5dg/edit?gid=0#gid=0&range=A16:I16) mencatat requester Pak Mugi, PIC Budi dan Aisyah, status PLANNED, dan status email NOT YET.
- Saat fitur aktif, [uji GUI DEV 9 Desember](../../uji_planned_20261209/HASIL_UJI_PLANNED_DEV_20261209.md) membuktikan indikator dan penolakan cetak untuk skenario yang tersedia. Kasus MIC absen dari inspection plan belum diuji GUI.
- Source live DEV dan QA per 15 Desember menunjukkan `ZQMI_COA_F01` (8.197 baris) masih mengomentari dua pemanggilan pengisian status lot melalui `NO15_OFF`. `ZQMI_COA_F02` (1.405 baris) masih memuat ikon, tooltip, dan pesan khusus, yang bergantung pada status lot. Source mencatat penonaktifan sambil menunggu konfirmasi Pak Mugi. Status PRD belum diverifikasi.
- Cek limit lama masih berjalan. Nilai nol kuantitatif yang berada dalam limit bisa lolos cek lama, termasuk nol pengganti ketika hasil inspeksi hilang. Kasus ini perlu diuji ulang saat aktivasi.

- RFC DEV TRD 130 untuk DO `0085003757`: lot `040000009460` memuat MIC `PAAASHTD` di `QAMV` (operasi internal `00000001`, karakteristik `0090`), dengan 0 baris hasil pada kunci yang sama di `QAMR`. Status uji `R` timbul karena hasil belum tersedia. Untuk nilai nol kuantitatif yang tercatat, `QAMR-ANZWERTG > 0` menjaga status hasil tetap valid. Cetak tetap mengikuti limit.

- Uji nol terukur di DEV 15 Desember. Lot `040000002323`, material `JRCADI`, batch `0000173422`, MIC `PCADSHTD` (Shrinkage TD). `QASE` mencatat −0,04%, 0,00%, dan +0,04%. `QAMR` mencatat tiga pengukuran, rata-rata 0,00%, dan status 5. Limit lot `QAMV` 0,00–0,50%. Harness baca saja menjalankan `SET_LOT_STATUS` dan `CHECK_DETAIL_PRINT` dari source DEV untuk satu baris dengan limit lot. [Hasil uji](../check_real_zero_20261215.txt) menunjukkan PASS dengan item 15 aktif maupun nonaktif. Uji ini mencakup validasi baris. Cetak satu DO lengkap dan limit override customer belum diuji.

## Aktivasi sandbox-new 15 Desember 2026

Baginda menyetujui push ke sandbox. `ZQMI_COA_F01` mengaktifkan kembali lima baris `NO15_OFF` pada `GET_DATA` dan `GET_MIC`. [Backup sebelum push](../../ZQMI_COA_F01_sandbox_new_TRS_before_item15_20261215.abap). Alias `sandbox-new` terverifikasi pada IP `192.168.6.243`, client 130. Layar 0100 dan 0200 sudah memiliki panjang field ikon 60.

- **PASS** Push `Z_RFC_PROGRAM_UPDATE` mengembalikan `EV_SUCCESS=X`. Baca ulang 8.195 baris cocok. Syntax `ZQMI_COA` RC 0. `DWINACTIV` untuk F01 kosong.
- **PASS** Lot `040000002323` / `PCADSHTD`. Nol terukur dalam limit 0,00–0,50% lolos.
- **PASS** Lot `040000009460` / `PAAASHTD`. Nol pengganti dalam limit lot 0,00–3,00% diblokir saat status hasil kosong aktif.
- **NOT RUN** Uji GUI cetak satu DO lengkap dan limit override customer. Kedua uji di atas menjalankan validasi satu baris melalui harness baca saja di sandbox.
