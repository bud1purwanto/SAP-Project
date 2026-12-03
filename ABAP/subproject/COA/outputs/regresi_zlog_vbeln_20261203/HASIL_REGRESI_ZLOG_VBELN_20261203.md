# Regresi patch ZQM003: baca ZLOG_COA dengan kunci lengkap (3 Des 2026)

Patch ada di ZQMI_COA_ALV sandbox-new (626 baris). Isinya: SELECT dan READ ZLOG_COA memakai VBELN + PRUEFLOS + MIC + KUNNR, sama dengan ZQM002 (F01 baris 975, F02 baris 957). Backup sebelum patch: `outputs/ZQMI_COA_ALV_sandbox-new_backup_before_zlogvbeln_20261203.abap` (identik dengan ALV DEV/QA sekarang).

Metode: harness subroutine pool (`h_asis.abap` = ALV dari DB, `h_patch.abap` = ALV patch). Harness menjalankan GET_DATA, lalu RPT_FILTER dan RPT_BUILD, kemudian membandingkan seluruh baris `#A` (POSNR, CHARG, MATNR, MIC, INS, CMICMIT, MIN, MAX, NUM, NEW_VALUE). Program sementara dijalankan lewat RFC, baca saja, tanpa mengubah program DEV/QA.

## DEV (client 130): 23 DO regresi, semua identik
| DO | Baris ALV | Baris New Value | Hasil |
|---|:-:|:-:|:-:|
| 0085006234, 235, 240–245, 271, 276–286, 0085003757, 3759 | 20–441 | 0 | SAMA |
| 0085006270 | 168 | 14 | SAMA |
| 0085006272 (kasus lot wakil) | 230 | 138 | SAMA |

ZLOG_COA DEV tidak punya kasus bocor (7 baris aktif, tidak ada kunci lot/MIC/KUNNR yang muncul di lebih dari 1 DO).

## QA (TRQ 320): kasus temuan smoke test
| DO | ZLOG milik DO | As-is | Patch | Hasil |
|---|---|---|---|---|
| 0085051549 | tidak ada | SAABSTTR New Value **43** di 17 baris (bocor dari DO 582) | kosong | **Diperbaiki**. Kolom lain sama |
| 0085051582 | ada (Aisyah) | 43 / 0.465 | 43 / 0.465 | SAMA |
| 0085051571 | ada (Aisyah) | New Value lot 040000140744/140790 + lot kosong | sama | SAMA |
| 0085051592 | ada (Aisyah) | PEYATH00 12.32 | 12.32 | SAMA |

Hasil mentah: `raw/`.

## Status
- Sandbox-new: patch aktif dan terverifikasi.
- DEV dan QA: lihat update di bawah.

---

# Update 3 Des siang: setelah deploy DEV

## Status source
| Sistem | ZQMI_COA_ALV | Keterangan |
|---|---|---|
| sandbox-new | 626 baris, hash = patch | |
| DEV 130 | 626 baris, hash = patch | Deploy user, CR **TRDK924971** (task TRDK924972) "Update ZQM003 case fix bug new value COA", **belum released** |
| QA 320 | 618 baris (lama) | Belum menerima CR, sehingga GUI ZQM003 di QA masih menampilkan bug |

TOP/F01/F02 sama di ketiga sistem.

## Regresi DEV dari source DB (`h_db.abap`)
23 DO identik dengan hasil patch sebelumnya (`raw/<DO>_db.out` vs `raw/<DO>_patch.out`).

## Uji live di QA: 45 DO uji 0085051549–593, data QA, ALV patch
Program sementara dijalankan lewat RFC di QA, tanpa mengubah program QA.

| DO | Baris New Value: lama → patch | Keterangan |
|---|:-:|---|
| 0085051549 | 17 → 0 | Bocor SAABSTTR 43 dari DO 582, sudah hilang |
| 0085051573 | 13 → 0 | Bocor SAABSTTR 43 dari DO 582, sudah hilang |
| 0085051577 | 14 → 0 | Bocor SAABSTTR 43 dari DO 582, sudah hilang |
| 0085051571 | 98 → 98 | ZLOG sendiri, sama |
| 0085051582 | 20 → 20 | ZLOG sendiri, sama |
| 0085051592 | 2 → 2 | ZLOG sendiri, sama |
| 39 DO lain | 0 → 0 | Output identik. 20 DO tidak menghasilkan baris ALV, baik di program lama maupun patch (DO/mapping uji UAT) |

## Validasi semua baris ZLOG_COA aktif (`val.py`)
Aturan: nilai print ZQM002 (CMICMIT pada lot dan MIC di ZLOG) = VALUE2, dan semua baris ZQM003 untuk MIC tersebut menampilkan New Value = VALUE2. Tidak ada New Value pada MIC yang tidak punya ZLOG.

| Sistem | DO | Lot | MIC | ZLOG | ZQM002 | ZQM003 New Value (baris) | Hasil |
|---|---|---|---|---|---|---|:-:|
| DEV | 0085006270 | 040000020867 | PAABTH00 | 20.53 | 20.53 | 20.53 (14) | OK |
| DEV | 0085006272 | 040000020690 | PAH8TSMD / TSTD / ELMD / ELTD / SHMD / SHTD | 13.27 / 27.36 / 178 / 72 / 4.90 / 1.37 | sama | sama (23 per MIC) | OK |
| QA | 0085051582 | 0 / 040000140846 | SAABSTTR / PAABFDNT | 43 / 0.465 | sama | sama (10 per MIC) | OK |
| QA | 0085051571 | 040000140744 | PAH8TSMD / TSTD / ELMD / ELTD | 17.40 / 28.50 / 170 / 65 | sama | sama (14 per MIC) | OK |
| QA | 0085051571 | 040000140791 / 0 / 0 | PGLASHMD / SGLASTCD / SGLASTMZ | 4.29 / 42 / 41 | sama | sama (14 per MIC) | OK |
| QA | 0085051592 | 040000137937 | PEYATH00 | 12.32 | 12.32 | 12.32 (2) | OK |

Total 17/17 baris ZLOG OK. 0 New Value tanpa ZLOG.

## Sisa
- Release CR TRDK924971 dan import ke QA. Setelah itu lakukan uji GUI ZQM003 di QA (DO 549, 573, 577 harus kosong; DO 571, 582, 592 tetap).
- Import ke PRD setelah CR 4 TRDK924626.

---

# Update 3 Des: CR TRDK924971 sudah di QA
- ZQMI_COA_ALV QA = patch (626 baris, hash sama). CR released 3 Des 10:24.
- Regresi RFC QA dengan source DB (`raw/QA_<DO>_db.out`): 45/45 DO identik dengan hasil ALV patch.
- Validasi ZLOG QA: semua OK. ZLOG QA tidak berubah sejak pagi.
- Uji GUI ZQM003 QA: OK, lihat `../gui_qa_zqm003_fix_20261203/`.
- Sisa: import ke PRD setelah CR 4 TRDK924626 (urutan CR 1→2→3→4→TRDK924971).
