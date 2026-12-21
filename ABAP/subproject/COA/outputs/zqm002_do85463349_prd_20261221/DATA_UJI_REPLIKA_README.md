# Data uji replika kasus DO PRD 0085463349 (tracker no.26)

Dibuat 21 Des 2026 atas permintaan user: nomor dokumen boleh berbeda, yang wajib sama adalah alur dan kasusnya.
Material SRAPHI/JRATBI tidak ada di sandbox-new, jadi dipakai pasangan yang polanya sama: SR **SRAABI** (mapping umum yang sudah ada, 10 MIC JR Base Film **PAAB*** + 1 MIC SR Base Film SAABSTTR) memakai JR material lain.

## Alur (sama dengan PRD)

Order slitting ZPP2 (referensi) → order gabungan (AFPO-MILL_OC_AUFNR_U) → GI 261 JR pengganti ke order gabungan → GR 101 tiga batch SR ke order referensi (BKTXT GI = GR = nomor order gabungan) → SO ZDOR → DO ZDLF item 10 + batch split 900001–900003.

## Nomor dokumen

| Objek | DEV AIX (TRD 130) | sandbox-new (TRS 130) |
|---|---|---|
| Order referensi / gabungan | P26000981401 / 100000073823 | P29000981401 / 100000069413 |
| JR pengganti (GI 261) | JRACBI 0000406863, mat doc 4900436867/2026 | JRAADI 0000367603, mat doc 4900433863/2029 |
| Lot JR (Z02) | 040000021056, plan HSB18J, MIC **PACB*** | 040000014955, plan PLE25J, MIC **PAAD*** |
| GR 101 SR | 5000078082/2026, SRAABI 0000407688/89/90 | 5000075956/2029, SRAABI 0000411096/97/98 |
| SO | 7245 (PO "UJI COA 85463349 JR XMAT") | 5691 |
| DO | **0085006317** | **0085004997** |
| Lot SR Base Film hasil trace | tidak ada | 050000011352 (SRAADI sibling, MIC SAAD*) |

PGI dan billing tidak dibuat (tidak dipakai ZQM002).

## Baseline as-is ZQM002 (harness pool, source live masing-masing sistem)

Berkas: `baseline_dev_0085006317.txt`, `baseline_sandbox-new_0085004997.txt`. Runner: `fixture_baseline.mjs` + `fixture_baseline.abap` (baris `T|` = hasil trace lot).

| Sistem | Hasil as-is | Prediksi setelah enhancement |
|---|---|---|
| DEV 0085006317 | 11 MIC × 3 roll = 0, INSLOT kosong | 9 MIC JR terisi dari PACB* (TH00, TSMD, TSTD, ELMD, ELTD, SHMD, SHTD, HZ00, G400). PAABFDNT tetap 0 karena lot HSB18J tidak punya padanan FDNT. SAABSTTR tetap 0 (tidak ada lot SR) |
| sandbox-new 0085004997 | 11 MIC × 3 roll = 0, INSLOT kosong | 10 MIC JR terisi dari PAAD* (sama dengan PRD 10/10). SAABSTTR → SAADSTTR = 40 (jalur SR Base Film lintas material) |

## Rollback (bila diminta)

Hapus DO (VL02N) → hapus SO → batalkan GR 101 dan GI 261 (MBST) → TECO/hapus order. Mapping ZMAP_COA SRAABI tidak diubah (data lama).

## Koreksi 21 Des: alur PRD yang belum tereplika (SR Base Film)

Cek PRD (baca saja). Di PRD, SAPHSTTR = 39 berasal dari **roll saudara**, bukan dari roll DO:
- Order gabungan 100007276676 punya **4 order referensi**: P21015504258 / 259 / 260 / 261. GR 101 ada dalam satu dokumen, 5006915322 (8 roll).
- Roll DO 0034278082–84 (order 259) tidak punya lot.
- Roll **0034278086** (order 261, item 8) punya lot Z04 **050001569098**: origin 05, plan PLE7.-20, dibuat QAK_08 lewat QA01/ZQM004P tanggal 13 Nov. Isinya SAPHSTTR = 39 dan SAPHDTTR = 23.
- ZQM002 menemukan lot ini lewat `ZQM_GET_BATCH_SR_BY_JR` (semua SR dari JR yang sama). Lot SR Conv sibling lalu dilabel ulang menjadi SR Base Film.
- JR 0034280899 juga dikonsumsi 2 order gabungan lain (100007278949, 100007283839). Semuanya SRAPHI.

Replika pertama tidak punya roll saudara dengan lot Z04 SRAABI:
- DEV: tidak ada lot SR.
- sandbox: roll saudara bermaterial lain (SRAADI, dari pemakaian JR lama).

## Replika v2 (21 Des) — alur persis PRD, **dipakai untuk uji**

| Objek | DEV AIX | sandbox-new |
|---|---|---|
| Order gabungan | 100000073824 | 100000069414 |
| Order ref A (roll DO) / B (roll saudara) | P26000981402 / P26000981403 | P29000981402 / P29000981403 |
| JR pengganti (GI 261, BKTXT = order gabungan) | JRACBI 0000406861, lot 040000021054 (HSB18J, PACB*), doc 4900436868/2026 | JRABRI 0000103415, lot 040000000097 (PLB12J, PABR*), doc 4900433864/2029 |
| GR 101 (1 dokumen, 4 roll) | 5000078083/2026: A 0000407691–93, B 0000407694 | 5000075957/2029: A 0000411099–101, B 0000411102 |
| Lot Z04 roll B (QA01, origin 05, plan PLE20S) | 050000014415: SAABSTTR 39, SAABDTTR 23 | 050000012853: SAABSTTR 39, SAABDTTR 23 |
| SO / DO | 7246 / **0085006318** | 5692 / **0085004998** |

Baseline as-is (`baseline_dev_0085006318.txt`, `baseline_sandbox-new_0085004998.txt`) **sama pola PRD**:
- 10 MIC JR Base Film = 0 (lot JR ketemu, MIC tidak cocok).
- SAABSTTR = **39** dari lot roll saudara (dilabel SR Base Film).

Perbedaan dengan PRD: kedua lot JR tidak punya padanan FDNT, jadi setelah enhancement 9/10 MIC JR terisi; PAABFDNT tetap 0 (di PRD 10/10).
Replika v1 (DO 0085006317 / 0085004997) dibiarkan, tidak dipakai.
