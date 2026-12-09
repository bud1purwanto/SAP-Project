# Uji DO campuran (material customer + material umum), sandbox-new, 9 Des 2026

## Koreksi F01 (v3)
Push patch v2 (8 Des) menimpa perubahan sesi lain di sandbox-new: pemisahan Batch List `EXPIRED_DATE` (tanggal) vs `EXPIRED_DAYS` (`<N> Days`) di `GET_COA_COL_VALUE` (8 Des 15:14). Kasus 1 Item dari sesi itu sama persis dengan Edit E + F02 v2.

- F01 v3 = v2 + blok `EXPIRED_DATE`/`EXPIRED_DAYS` dikembalikan: `outputs/custmic_20261208/ZQMI_COA_F01_custmic_v3.abap` (7604 baris).
- v3 vs versi sandbox sebelum ditimpa (`kasus1_item_20261208/ZQMI_COA_F01_kasus1_patch.abap`): hanya edit mapping customer (A–D + FORM CUS_MAP_ON).
- Push sandbox-new: RC syntax 0, readback identik. Backup v2: `ZQMI_COA_F01_sbx_backup_v2_before_v3_20261209.abap`.
- F02 tidak berubah (v2 = versi sesi lain).
- ZQM002/ZQM003 DO 85000583 v2 vs v3 identik (blok hanya dipakai Batch List).

## Skenario
DO **85000583**, customer 1141100118: item 10 SRAABI (11 MIC umum termasuk Thickness PAABTH00), item 20 SRCADI (10 MIC umum).
Mapping customer **sementara** untuk SRAABI/1141100118 saja: 10 MIC umum tanpa PAABTH00; SAABSTTR SEQ 001, limit 39–43 (penanda).

| Material | Sebelum (umum) | Dengan mapping customer SRAABI |
|---|---|---|
| SRAABI | 11 MIC, PAABTH00 SEQ 1, SAABSTTR SEQ 10 limit 38–42 | **10 MIC**, PAABTH00 hilang, SAABSTTR SEQ 1 limit **39–43** |
| SRCADI | 10 MIC | **10 MIC identik** (ZQM002 + ZQM003) |

- GUI :120 (TRD 130 sandbox) sama dengan harness. Centang 1 baris SRAABI → 10 baris SRAABI ikut tidak tercentang, SRCADI tetap tercentang.
- Mapping sementara dihapus (10 baris), customer 1141100118 kembali 0 baris; harness DO setelah hapus identik dengan sebelum.

Berkas: `pre_v3_85000583.txt`, `post_85000583.txt`, `after_cleanup_85000583.txt`, `screenshot/`. Skrip: `scripts/custmic/tmp_mixed_map.mjs`, `find_mixed_do.mjs`, `find_multi_do.mjs`.
