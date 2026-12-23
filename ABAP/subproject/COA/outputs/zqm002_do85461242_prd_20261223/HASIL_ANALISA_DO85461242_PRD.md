# DO PRD 0085461242: limit COF Matte ZQM002 beda dengan mapping (23 Des 2026, baca saja)

Gejala: baris SAFDFDMT (kolom Material SRAO4I) tampil 0.250-0.450, padahal ZMAP_COA SRAFDI/SAFDFDMT dan SRAO4I/SAO4FDMT = 0.2-0.5.

## Rantai penyebab
1. 21 roll SRAO4I; semua ZZALIAS = MFB-20 -> SRAFDI, digabung dengan 5 roll SRAFDI (tanpa alias).
2. Limit baris alias dicari di ZMAP_COA dengan kunci material asli roll wakil + BATCH_MIC (ALIAS_APPLY_LIMIT).
3. Roll wakil = lot tertinggi. Untuk MIC SR: lot 050001575038, dipakai roll SRAO4I 0034416626/628 (mother roll 6 AO4 116 217).
   Mother roll itu tidak punya lot Z04 SRAO4I; JR-nya (0034414530) juga di-slit jadi SRAFDI dan lot-nya ada di batch SRAFDI 0034416633, MIC SAFD*.
4. XMAT_MAP_MIC (no.26) membaca MIC lot SAFDFDMT, dan GET_DATA mengisi BATCH_MIC = IT_MIC1-MIC = MIC lot, bukan MIC mapping SAO4FDMT.
5. Kunci SRAO4I + SAFDFDMT tidak ada di ZMAP_COA -> limit tetap spec lot (QAMV) 0.250-0.450.

MIC JR tidak kena karena lot JR = JRAO4I (MIC PAO4*), cocok dengan mapping.

## Bukti lot
| Lot | Material | COF | Thickness |
|---|---|---|---|
| 050001575036 | SRAO4I | 0.261 | 19.989 |
| 050001575037 | SRAO4I | 0.180 | 19.886 |
| 050001575038 | SRAFDI | 0.218 | 20.211 |
| 050001561106 | SRAFDI | 0.266 | 20.343 |
| 050001538475 | SRAFDI | 0.332 | 19.930 |
| Rata-rata | | 0.251 | 20.07 |

Sama dengan Value di layar. Data mentah: d*.out, skrip d*.mjs.

## Usulan fix (belum dipasang)
ALIAS_APPLY_LIMIT: MIC untuk SELECT ZMAP_COA = GT_AMIC-BMIC (kunci VBELN, COA_MAT, MATNR, MIC alias); bila tidak ada baru BATCH_MIC.
BATCH_MIC sendiri jangan diubah, dipakai GET_AVG_KEY untuk rata-rata.

## Perbaikan dan uji (23 Des 2026)

Patch: `src/alias_limit_20261223/alias_limit.diff`, hanya FORM ALIAS_APPLY_LIMIT di ZQMI_COA_F01. Terpasang di sandbox-new 23 Des 2026 (8.476 baris, syntax ZQMI_COA bersih). DEV: deploy user 23 Des 2026 (TRDK925146), source sama persis, syntax bersih. QA/PRD belum.
Data uji: DO 0085461242 di sandbox-new dan DEV, lihat `outputs/test_data_do85461242_20261223/README.md`.

| MIC | Sebelum | Sesudah | Value |
|---|---|---|---|
| COF Matte Side Dyn | 0.250-0.450 | 0.2-0.5 | 0.251 (tetap) |
| Thickness | 19.40-20.60 | 19.4-20.6 (format saja) | 20.07 (tetap) |
| 10 MIC lain | - | tidak berubah | tetap |

Hasil sama di sandbox-new dan DEV. Regresi DEV: 31 DO lain identik. Sandbox: 54 DO lain identik, tetapi hanya 8 yang berisi data.
Uji lewat subroutine pool (F01 utuh, generate tanpa error). Uji GUI belum.

### Regresi semua kolom (23 Des 2026)
Harness `src/alias_limit_20261223/regress_full.mjs` + `runner_full.abap`: semua kolom IT_DATA, IT_LOT, IT_MIC1, IT_ZMAP, GT_AMIC, GT_AROLL, GT_AGRP, GT_AVGLOT, layar detail Print (logika EXEC asli, termasuk pesan), roll Batch List, dan ALV ZQM003, plus header cetak dan width.

| Sistem | DO | Berisi data | Identik | Berbeda |
|---|---|---|---|---|
| DEV (patch di memori) | 32 | 32 | 31 | 0085461242 |
| DEV (program terpasang) | 32 | 32 | 31 | 0085461242 |
| sandbox-new (patch di memori) | 55 | 9 | 54 | 0085461242 |
| sandbox-new (program terpasang) | 55 | 9 | 54 | 0085461242 |

Kolom yang berubah hanya MICMIN, MICMAX, RAW_MICMIN, RAW_MICMAX. Pesan Print sama sebelum dan sesudah: value di luar limit (Elongation MD 210, Shrinkage TD 0.12, Surface Tension Matte 49).
