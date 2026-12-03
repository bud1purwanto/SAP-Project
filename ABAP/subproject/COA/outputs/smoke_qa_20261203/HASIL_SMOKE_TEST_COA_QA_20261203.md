# Smoke test COA di QA (TRQ 320), 3 Des 2026

Sesi PCR TRST-BUDI (display :120), SAP GUI Java. Uji baca saja: tanpa Save, Print, atau Upload.
Role user QA (QAK_*) **tidak teruji**, karena login memakai user IT TRST-BUDI.
Excel: `SMOKE_TEST_COA_QA_20261203.xlsx` (ringkasan + 1 sheet per uji). Screenshot ada di `screenshots/`.

| No | T-Code | Uji | Hasil | Status |
|:-:|---|---|---|---|
| 1 | ZQM001A | Display Master Data COA | ALV mapping tampil | OK |
| 2 | ZQM001B | Mapping Batch List | DOM-G 6 kolom, EXP-G 7, DOM-01 8 kolom / 20 customer, EXP-01 11 / 19 | OK |
| 3 | ZQM001B | Mapping Header COA | 7 group header export | OK |
| 4 | ZQM002 | DO 0085051549 domestik (SRAABI) | 11 MIC, 2 out limit | OK |
| 5 | ZQM002 | DO 0085051584 export (SRACBI) | 14 MIC, pesan alias HSS-18 MIXED | OK |
| 6 | ZQM003 | DO 0085051549 | Value sama dengan ZQM002. **New Value salah** (lihat temuan 1). Judul masih judul Print | **GAGAL** |
| 7 | ZQM004 | Buka tcode | Layar Barrier Inspection Process terbuka | OK |

## Temuan
1. **ZQM003 menampilkan New Value dari DO lain.** Contohnya DO 0085051549, MIC SAABSTTR: New Value = **43**, padahal ZLOG_COA untuk DO 549 kosong dan ZQM002 DO 549 menampilkan 0. Angka 43 berasal dari edit Aisyah di DO **0085051582**, untuk customer yang sama (1141000004) dan MIC yang sama, yang lot-nya kosong (PRUEFLOS 0).
   - Penyebab: ZQMI_COA_ALV membaca ZLOG_COA dengan kunci PRUEFLOS + MIC + KUNNR **tanpa VBELN**. Lihat SELECT di sekitar baris 222 dan READ di baris 344.
   - Sebaliknya, ZQM002 (ZQMI_COA_F01 baris 975 dan ZQMI_COA_F02 baris 957) membaca dengan kunci **VBELN** + PRUEFLOS + MIC + KUNNR.
   - Dampaknya: New Value bocor antar DO untuk customer yang sama bila lot-nya kosong, atau bila lot yang sama dipakai di beberapa DO.
   - Kode ini sudah begitu sebelum patch lot wakil 2 Des, jadi bukan regresi.
   - Perbaikan: VBELN ditambah ke SELECT dan READ LT_ZLOG di RPT_BUILD. Sudah di sandbox-new 3 Des, regresi OK (`../regresi_zlog_vbeln_20261203/`). Belum ada di DEV/QA.
2. **Judul ZQM003** di layar seleksi dan ALV masih "Print Certificate of Analysis & Batch List". Ini kosmetik.
