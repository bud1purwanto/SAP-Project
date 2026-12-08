# Data uji Width banyak size (meniru DO PRD 85462141 Pak Hadi) - DEV 130, 8 Des 2026

- DO **85006181**, produk COA **SRAAAI**, 50 roll (kelas batch ZZSRBOPP).
- ZZWIDTH roll diubah (bergiliran) jadi 11 lebar seperti PRD: 320, 330, 340, 360, 370, 380, 390, 420, 430, 440, 480.
- Cara: `scripts/width_all/dev_set_zzwidth.mjs` (BAPI_OBJCL_GETDETAIL -> ubah ZZWIDTH -> BAPI_OBJCL_CHANGE + COMMIT; karakteristik lain tetap).
- Nilai asli: `backup_85006181_zzwidth_before.txt` (260 x20, 285 x14, 300 x16). Sesudah: `after_85006181_zzwidth.txt`.
- Cek: ZQM002 terbaca 11 MIC, semua berisi nilai; GET_DO_WIDTH = 320;330;340;360;370;380;390;420;430;440;480.
- Rollback: jalankan `dev_set_zzwidth.mjs` per nilai asli dari file backup.
