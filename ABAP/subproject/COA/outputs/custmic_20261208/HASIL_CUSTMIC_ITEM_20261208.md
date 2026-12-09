# Patch ZQM002 v2: mapping customer berdiri sendiri + Item per material (8–9 Des 2026)

Sumber: email QA Admin (Yopi) 8 Des 11:49, DO PRD 0085461193 (customer 1800000002 NAVIS INDUSTRIES, SRAUWI item 10–50). Aturan dikonfirmasi Aisyah (chat 9 Des): **mapping MIC per customer berdiri sendiri, patokan pertama customer dulu**.

## Masalah dan penyebab
| # | Gejala | Penyebab di kode |
|---|---|---|
| 1 | Kolom Item SRAUWI campur 20/50, centang terbelah | Baris MIC = rata-rata semua item, label Item dari roll wakil (lot terbaru). `TOGGLE_DO_ITEM_CHECK` centang per DO + UECHA |
| 2 | Thickness tetap muncul walau mapping customer tanpa Thickness | Mapping umum jadi dasar, customer hanya timpa/tambah per MIC |
| 2b | Baris customer bisa tidak ter-merge (dobel) | `APPEND` tanpa SORT lalu `READ ... BINARY SEARCH` (hilang dengan v2 karena merge dihapus) |

## Aturan v2
- Customer DO punya mapping aktif (ZMAP_COA, DELETION <> 'X') untuk material → hanya baris customer yang dipakai (MIC, SEQ, limit, method, mapping, UoM). Tanpa gabung/isian dari mapping umum.
- Customer tidak punya mapping material tsb → mapping umum (sama dengan as-is).
- Kolom Item = item induk terkecil per DO + material COA; centang massal per DO + material COA.

## Isi patch (sandbox-new, $TMP; DEV belum)
| Include / FORM | Perubahan |
|---|---|
| F01 GET_DATA | Merge umum+customer diganti: `IT_ZMAP = IT_ZMAP_CUS` bila ada, selain itu `IT_ZMAP_GEN` |
| F01 GET_DATA (cache METHOD) | Fallback METHOD umum hanya bila customer tidak punya mapping material |
| F01 ALIAS_READ_MAP | Sama: `LT_GEN = LT_CUS` bila ada |
| F01 ALIAS_APPLY_LIMIT | Limit umum hanya bila customer tidak punya mapping material |
| F01 SET_ITEM_SORT | `IT_DATA-UECHA` = item induk terkecil |
| F01 FORM baru CUS_MAP_ON | Cek (cache) customer punya mapping material |
| F02 TOGGLE_DO_ITEM_CHECK | Centang massal per DO + COA_MAT |

File: `ZQMI_COA_F01_custmic_v2.abap` (7595), `ZQMI_COA_F02_custmic_v2.abap` (1265), `ZQMI_COA_custmic_v2.diff`. Base `*_sbx_base.abap` = DEV 8 Des (identik). Push `sbx_push_check.mjs`, RS_SYNTAX_CHECK RC 0, readback identik. (v1 = `*_custmic_patch.abap`, tidak dipakai.)

## Regresi DEV (harness subroutine pool, program DEV tidak diubah, 1 sesi RFC per DO)
Builder `scripts/custmic/pool_build.mjs` (pemetaan difflib), runner `scripts/custmic/run_pool_reg.mjs`, hasil `reg/asis2.txt` vs `reg/patch2.txt`. Dicek: semua baris ZQM002 (item, material, COA_MAT, path, CHK, NUMMIC, NUM, MIC, MIC batch, lot, nilai, nilai QM, limit, method, UoM, plant, range flag) + semua baris ZQM003.

| Hasil | DO |
|---|---|
| Identik (ZQM002 + ZQM003) | 3757, 3759, 6234, 6235, 6240, 6241, 6243, 6244, 6245, 6248, 6270, 6271, 6276, 6277, 6278, 6281, 6285, 6286, 6288 |
| Hanya kolom Item (perbaikan #1), lainnya + ZQM003 identik | 6242, 6272, 6279 |
| Sesuai aturan baru: customer 1141000506 (10 MIC tanpa Thickness) → Thickness hilang, SEQ tidak dobel | 6289 (11 → 10 MIC) |
| Sesuai aturan baru: data uji DEV customer 1141000514 hanya 1 baris (SRAACI PAACTSTD 26–34) → hanya MIC itu; nilai & limit baris itu sama | 6280, 6282, 6284 (9 → 1 MIC) |

Catatan: 6280/6282/6284 kembali 9 MIC bila data uji 1141000514 di DEV dilengkapi (atau dihapus untuk kembali ke mapping umum).

## Uji sandbox-new (`scripts/custmic/hrn_custmic.mjs`)
| DO | Hasil |
|---|---|
| 85003766 (SRAABI item 10+20, customer 1141100244) | 17 → 7 MIC (hanya baris customer; SEQ customer kosong → 999, method kosong) |
| 85003169 | Hanya label Item 120 → 10 |
| 85000149, 85000118, 85002165, 85004940 | identik |

## Dampak PRD (ZMAP_COA PRD 9 Des, 36 kombinasi material+customer)
14 kombinasi kehilangan MIC hanya-umum:

| Material | Customer | MIC yang tidak tampil lagi |
|---|---|---|
| SRAB1I | 1141100236 | PAB1ELMD, PAB1ELTD, SAB1FDIN |
| SRAB4I | 1141100663 | PAB4TH00 |
| SRAB8I | 1141100236 | SAB8FDOT, SAB8SHM1, SAB8SHT1 |
| SRAG5I | 1141100164 | PAG5TH00 |
| SRAPAI | 1141100075 | PAPATH00 |
| SRASFI | 1141100394 | PASFSINT, PASFSSSL, PASFTH00 |
| SRASRI | 1800000005 | PASRTH00 |
| SRAUWI | 1800000002 | PAUWTH00 (kasus email) |
| SRCASI | 1141100485 | PCASTH00 |
| SRGAGI | 1141100663 | PGAGTH00 |
| SRVC8I | 1141100687 | SVC8SSSS |
| SRVCUI | 1141100687 | SW21SSSS |
| SRVCUI | 1141100713 | PW21TH00 |
| SRVCUI | 1141100725 | PW21TH00 |

Field kosong di mapping customer yang dulu terisi dari mapping umum: hanya 3 MIC — Lower limit COF (umum = 19) untuk 1141100485 SRCASI PCASFDOT, SRCMBI PCMBFDNT, SRCMCI PCMCFDOT → kini ikut spec QM. SEQ/Method/UoM: tidak ada perubahan (UoM kosong sudah menimpa di as-is).

## Belum
- Uji GUI (klik centang screen 0100, cetak) belum.
- DEV/CR menunggu perintah user.
