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
