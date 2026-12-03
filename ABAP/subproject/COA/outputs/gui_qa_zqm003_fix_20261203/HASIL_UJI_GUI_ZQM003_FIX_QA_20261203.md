# Uji GUI ZQM003 di QA setelah fix New Value (3 Des 2026)

QA TRQ 320, sesi PCR TRST-BUDI (display :120), uji baca saja. CR **TRDK924971** sudah released (DEV 3 Des 10:24). ZQMI_COA_ALV di QA = patch (626 baris, hash sama dengan DEV dan sandbox-new). Excel: `UJI_GUI_ZQM003_FIX_QA_20261203.xlsx`.

| DO | Data ZLOG_COA | Sebelum patch (smoke test pagi) | Hasil GUI sekarang | Status |
|---|---|---|---|:-:|
| 0085051549 | tidak ada | SAABSTTR New Value 43 | kosong | OK |
| 0085051573 | tidak ada (batch 3885659 juga dipakai DO 582) | SAABSTTR 43 | kosong | OK |
| 0085051577 | tidak ada | SAABSTTR 43 | kosong | OK |
| 0085051582 | SAABSTTR 43, PAABFDNT 0.465 | 43 / 0.465 | 43 / 0.465 | OK |
| 0085051571 | PAH8TSMD 17.40, TSTD 28.50, ELMD 170, ELTD 65, PGLASHMD 4.29, SGLASTCD 42, SGLASTMZ 41 | sama | sama | OK |
| 0085051592 | PEYATH00 12.32 | 12.32 | 12.32 | OK |

Regresi RFC di QA dengan source dari DB: 45 DO (0085051549–593) identik dengan hasil ALV patch sebelumnya. Validasi ZLOG_COA QA 13/13 OK (10 baris ZLOG ditambah 3 cek "tanpa ZLOG"). Detail: `../regresi_zlog_vbeln_20261203/`.

Masih terbuka (kosmetik): judul layar ZQM003 tetap "Print Certificate of Analysis & Batch List".
