# Patch ZQM002: mapping customer = daftar MIC final + Item per material (8 Des 2026)

Sumber: email QA Admin (Yopi) 8 Des 11:49, DO PRD 0085461193 (customer 1800000002 NAVIS INDUSTRIES, SRAUWI item 10–50).

## Masalah dan penyebab
| # | Gejala | Penyebab di kode |
|---|---|---|
| 1 | Kolom Item SRAUWI campur 20/50, centang terbelah | Baris MIC = rata-rata semua item, tapi label Item diambil dari roll wakil (lot terbaru). `TOGGLE_DO_ITEM_CHECK` centang per DO + UECHA |
| 2 | Thickness tetap muncul walau mapping customer tanpa Thickness | GET_DATA: mapping umum jadi dasar, customer hanya timpa/tambah, tidak bisa membuang MIC |
| 2b | (ditemukan saat uji) MIC customer tidak ter-merge, dobel | Setelah `APPEND IT_ZMAP_CUS`, IT_ZMAP tidak diurut ulang sehingga `READ ... BINARY SEARCH` berikutnya gagal |

## Isi patch (sandbox-new, $TMP; DEV belum)
| Include | Perubahan |
|---|---|
| ZQMI_COA_F01 GET_DATA | `SORT IT_ZMAP BY MIC` setelah APPEND MIC customer |
| ZQMI_COA_F01 GET_DATA | Bila ada mapping customer: `DELETE IT_ZMAP WHERE KUNNR IS INITIAL` (MIC hanya-umum dibuang). Limit/SEQ kosong di customer tetap dari mapping umum MIC yang sama |
| ZQMI_COA_F01 ALIAS_READ_MAP | Aturan yang sama untuk jalur alias |
| ZQMI_COA_F01 SET_ITEM_SORT | `IT_DATA-UECHA` = item induk terkecil per DO + material COA (label kolom Item) |
| ZQMI_COA_F02 TOGGLE_DO_ITEM_CHECK | Centang massal per DO + COA_MAT |

File: `ZQMI_COA_F01_custmic_patch.abap` (7597), `ZQMI_COA_F02_custmic_patch.abap` (1265), `ZQMI_COA_custmic.diff`. Base = `*_sbx_base.abap` (= DEV 8 Des, identik). Push `sbx_push_check.mjs`, RS_SYNTAX_CHECK RC 0, readback identik.

## Uji harness sandbox-new (`scripts/custmic/hrn_custmic.mjs`, GET_DATA + ZQM003 RPT, 1 proses per DO)
| DO | Kasus | ZQM002 baris as-is / patch | Hasil |
|---|---|---|---|
| 85003766 | SRAABI item 10+20, customer 1141100244 (7 MIC customer, 11 umum) | 17 / 7 | 10 MIC hanya-umum hilang, semua Item = 10, SAABSTTR ter-merge (SEQ 010 dari umum, mapping SR Converting dari customer) |
| 85003169 | SRCADI item 10+120 | 10 / 10 | Hanya label Item 120 → 10; nilai, limit, SEQ, ZQM003 sama |
| 85000149, 85000118, 85002165 | SRACLI customer (tanpa mapping umum) | sama | identik |
| 85004940 | umum | sama | identik |

Catatan DO 85003766: nilai SAABSTTR 39 → 40 karena kini memakai mapping customer (SR Converting, lot 050000007502); as-is mengabaikan baris customer akibat bug 2b. UoM jadi `DCM` (QPMK) karena UoM di mapping customer sandbox kosong dan aturan merge lama menimpa UoM/Method/Deskripsi walau kosong (tidak diubah).

## Dampak PRD (data ZMAP_COA PRD 8 Des, 34 kombinasi material+customer)
13 kombinasi akan kehilangan MIC hanya-umum:

| Material | Customer | MIC yang tidak tampil lagi |
|---|---|---|
| SRAB1I | 1141100236 | PAB1ELMD, PAB1ELTD, SAB1FDIN |
| SRAB4I | 1141100663 | PAB4TH00 |
| SRAB8I | 1141100236 | SAB8FDOT, SAB8SHM1, SAB8SHT1 |
| SRAG5I | 1141100164 | PAG5TH00 |
| SRASFI | 1141100394 | PASFSINT, PASFSSSL, PASFTH00 |
| SRASRI | 1800000005 | PASRTH00 |
| SRAUWI | 1800000002 | PAUWTH00 (kasus email) |
| SRCASI | 1141100485 | PCASTH00 |
| SRGAGI | 1141100663 | PGAGTH00 |
| SRVC8I | 1141100687 | SVC8SSSS |
| SRVCUI | 1141100687 | SW21SSSS |
| SRVCUI | 1141100713 | PW21TH00 |
| SRVCUI | 1141100725 | PW21TH00 |

21 kombinasi lain tidak berubah. Daftar ini perlu dikonfirmasi QA (mapping customer memang sengaja tanpa MIC tsb).

## Belum
- Uji GUI (klik centang screen 0100) belum.
- Jalur alias + mapping customer belum ada DO uji.
- DEV/CR: menunggu perintah user.
