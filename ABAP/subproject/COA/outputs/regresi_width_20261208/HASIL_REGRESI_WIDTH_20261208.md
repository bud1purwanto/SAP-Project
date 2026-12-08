# Regresi patch Width semua size (8 Des 2026)

**Objek:** ZQMI_COA_TOP / F01 / F02 versi Width (GET_DO_WIDTH, GET_BL_WIDTH, IS_BL_WIDTH_DEFAULT, ALPHA VBELN). DEV sekarang = sandbox-new (sudah dipasang user).

**Cara:** harness subroutine pool di DEV client 130 (read-only), 24 DO (23 skenario + 6288).
- Before = backup DEV sebelum patch Width (`width_all_20261208/dev_backup_before_deploy`).
- After = source DEV sekarang (tag `now20261208w`).
- Generator `scripts/mt_pool_build2.mjs` diperbaiki: buang `VISIBLE LENGTH` saat PARAMETERS diubah ke DATA (P_VWID).

## Hasil before vs after
| Uji | Baris | Before vs after |
|---|--:|---|
| ZQM002 nilai tercetak (MT) | 285 | **0 beda** |
| ZQM002 nilai asli + limit (#Q) | 309 | **0 beda** |
| ZQM003 per roll (ALV) | 33.303 | **0 beda** |

Nilai SAP (`mt_compare_expected.py`): COCOK 95/119, sama untuk before dan after. Acuan perf2 pagi: 97/119; selisih 2 = DO 6241 di bawah.

## Perubahan data DEV sejak acuan perf2 (pagi 8 Des)
Muncul di before **dan** after, jadi berasal dari data, bukan patch.

| DO | Material | MIC | Pagi | Sekarang |
|---|---|---|--:|--:|
| 85006241 | SREWEI | SEWEMVTR | 0.19 | 0.06 |
| 85006241 | SREWEI | SEWEO2TR | 0.21 | 0.09 |
| 85006288 | SRAAAI | PAAAELMD | 0 | 180 |
| 85006288 | SRAAAI | PAAAELTD | 0 | 60 |
| 85006288 | SRAAAI | PAAAFDNT | 0.000 | 0.400 |
| 85006288 | SRAAAI | PAAAFDTR | 0.000 | 0.450 |
| 85006288 | SRAAAI | PAAAG400 | 0 | 95 |
| 85006288 | SRAAAI | PAAAHZ00 | 0.00 | 1.50 |
| 85006288 | SRAAAI | PAAASHMD | 0.00 | 4.00 |
| 85006288 | SRAAAI | PAAATSMD | 0.00 | 14.50 |
| 85006288 | SRAAAI | PAAATSTD | 0.00 | 28.50 |
| 85006288 | SRAAAI | SAAASTTR | 0 | 40 |
| 85006288 | SRAABI | PAABTH00 | 0.00 | 20.00 |
| 85006288 | SRAABI | PAABTSMD | 0.00 | 14.50 |
| 85006288 | SRAABI | PAABTSTD | 0.00 | 28.50 |
| 85006288 | SRAABI | PAABELMD | 0 | 180 |
| 85006288 | SRAABI | PAABELTD | 0 | 60 |
| 85006288 | SRAABI | PAABSHMD | 0.00 | 4.00 |
| 85006288 | SRAABI | PAABHZ00 | 0.00 | 1.50 |
| 85006288 | SRAABI | PAABG400 | 0 | 95 |
| 85006288 | SRAABI | SAABSTTR | 0 | 40 |
| 85006288 | SRAABI | PAABFDNT | 0.000 | 0.400 |

## Width baru per DO (perubahan disengaja)
`WIDTH_old_vs_new.txt` (kolom OLD harness = ZZWIDTH baris MIC, selalu 0, tidak dipakai). Width baru: 6240 `600;720`, 6241 `930;1,060`, 6245 `1,020;1,090`, 6279 `760;800`, 6280 `500;1,000`, 6282 `830;870;985`, 6284 `700;860`; DO lain 1 lebar.

Waktu tidak dibandingkan (before dan after dijalankan paralel dengan beban berbeda).
