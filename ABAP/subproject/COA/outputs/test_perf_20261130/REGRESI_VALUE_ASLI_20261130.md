# Regresi nilai asli ZQM002 per skenario, DO, MIC (30 Nov 2026)

Nilai = **hasil inspeksi asli** (`QM_CMICMIT`, sebelum override `ZLOG_COA`). As-is = program DEV sebelum patch performa (F01 `dev_30nov_b`); Setelah = program DEV sekarang (F01 patch performa, deploy 30 Nov). Dijalankan lewat harness subroutine pool di Development AIX client 130, program DEV tidak diubah.

**Ringkasan:** 23 DO, 247 MIC dicetak, **0 beda** antara as-is dan setelah patch.

| Skenario | DO | Material | MIC | Sama | Beda |
|:--|:--|:--|--:|--:|--:|
| L-QM01, L-QM15 | 0085006234 | SRCADI | 10 | 10 | 0 |
| L-QM02 | 0085006235 | SRAABI | 11 | 11 | 0 |
| L-QM03 | 0085006240 | SRGIDI | 9 | 9 | 0 |
| L-QM04 | 0085006241 | SREWEI | 13 | 13 | 0 |
| L-QM05, L-QM06 | 0085006242 | SRVC2I | 12 | 12 | 0 |
| L-QM07, L-QM08 | 0085006243 | SREASI | 10 | 10 | 0 |
| L-QM09 | 0085006244 | SRAABI | 11 | 11 | 0 |
| L-QM10 | 0085006245 | SRGJBI | 10 | 10 | 0 |
| L-QM11 | 0085006270 | SRAABI | 12 | 12 | 0 |
| L-QM12 | 0085006271 | SRAABI | 11 | 11 | 0 |
| L-QM13 | 0085006272 | SREASI | 10 | 10 | 0 |
| ML-QM01 | 0085006276 | SRACBI | 14 | 14 | 0 |
| ML-QM02 | 0085006277 | SRACBI | 14 | 14 | 0 |
| ML-QM03 | 0085006278 | SRGLBI | 10 | 10 | 0 |
| ML-QM04 | 0085006279 | SREC7I | 10 | 10 | 0 |
| AL-STRUKTUR | 0085006280 | SRABDI | 9 | 9 | 0 |
| AL-MIXED | 0085006281 | SRAABI | 11 | 11 | 0 |
| AL-VALUE1 | 0085006282 | SRAABI | 9 | 9 | 0 |
| AL-VALUE2 | 0085006284 | SRAAAI | 9 | 9 | 0 |
| TTA-OUTSOURCE | 0085006285 | SRCBUX | 10 | 10 | 0 |
| TTA-CONVERTING | 0085006286 | SREYAI | 10 | 10 | 0 |
| JR-NOLOT | 0085003759 | SRAAAI | 11 | 11 | 0 |
| JR-NOLOT-1MIC | 0085003757 | SRAAAI | 11 | 11 | 0 |

## L-QM01, L-QM15: DO `0085006234`

BF normal, 1 JR sama dalam 1 DO

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRCADI | PCADELMD | Elongation MD | 70 | 150 | 0 | 0 | SAMA |
| 002 | SRCADI | PCADELTD | Elongation TD | 60 | 120 | 0 | 0 | SAMA |
| 003 | SRCADI | PCADSHMD | Shrinkage MD | 1.00 | 3.00 | 1.36 | 1.36 | SAMA |
| 004 | SRCADI | PCADSHTD | Shrinkage TD | 0.00 | 0.50 | 0.81 | 0.81 | SAMA |
| 005 | SRCADI | PCADHZ00 | Haze | 1.50 | 3.00 | 2.95 | 2.95 | SAMA |
| 006 | SRCADI | PCADG400 | Gloss 45° | 120 | 140 | 127 | 127 | SAMA |
| 007 | SRCADI | PCADSTTR | Surface Tension Treated Side | 55 | 58 | 58 | 58 | SAMA |
| 008 | SRCADI | PCADFDNT | COF Untreated Side Dyn | 0.200 | 0.600 | 0.480 | 0.480 | SAMA |
| 009 | SRCADI | PCADTSMD | Tensile Strength MD | 16.00 | 26.00 | 0.00 | 0.00 | SAMA |
| 010 | SRCADI | PCADTSTD | Tensile Strength TD | 18.00 | 30.00 | 0.00 | 0.00 | SAMA |

## L-QM02: DO `0085006235`

BF normal, beda JR dalam 1 DO

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAABTH00 | Thickness | 19.40 | 20.60 | 19.58 | 19.58 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 11.00 | 18.00 | 12.92 | 12.92 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 22.00 | 35.00 | 27.71 | 27.71 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 120 | 240 | 151 | 151 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 30 | 90 | 46 | 46 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 3.00 | 5.00 | 4.33 | 4.33 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 0.00 | 3.00 | 2.05 | 2.05 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 1.00 | 2.00 | 1.75 | 1.75 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 90 | 100 | 97 | 97 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 38 | 42 | 39 | 39 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.265 | 0.265 | SAMA |

## L-QM03: DO `0085006240`

Conv normal, 1 JR Conv sama dalam 1 DO

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRGIDI | PALZTH00 | Thickness | 67.90 | 72.10 | 69.97 | 69.97 | SAMA |
| 002 | SRGIDI | PGIDTSMD | Tensile Strength MD | 6.00 | 8.00 | 0.64 | 0.64 | SAMA |
| 003 | SRGIDI | PGIDTSTD | Tensile Strength TD | 10.00 | 17.00 | 16.00 | 16.00 | SAMA |
| 004 | SRGIDI | PGIDELMD | Elongation MD | 130 | 170 | 138 | 138 | SAMA |
| 005 | SRGIDI | PGIDELTD | Elongation TD | 30 | 70 | 45 | 45 | SAMA |
| 006 | SRGIDI | PGIDSHMD | Shrinkage MD | 1.00 | 4.00 | 3.25 | 3.25 | SAMA |
| 007 | SRGIDI | PGIDSHTD | Shrinkage TD | 1.00 | 3.00 | 2.87 | 2.87 | SAMA |
| 008 | SRGIDI | SGIDSTCD | Surface Tension Coated Side | 38 | 44 | 40 | 40 | SAMA |
| 009 | SRGIDI | PGIDFDG2 | Gloss 20° | 50 | 80 | 67 | 67 | SAMA |

## L-QM04: DO `0085006241`

Conv normal, beda JR Conv dalam 1 DO

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SREWEI | PCGATH00 | Thickness | 11.64 | 12.36 | 12.17 | 12.17 | SAMA |
| 002 | SREWEI | PCGATSMD | Tensile Strength MD | 18.00 | 26.00 | 27.00 | 27.00 | SAMA |
| 003 | SREWEI | PCGATSTD | Tensile Strength TD | 20.00 | 30.00 | 26.00 | 26.00 | SAMA |
| 004 | SREWEI | PCGAELMD | Elongation MD | 90 | 150 | 95 | 95 | SAMA |
| 005 | SREWEI | PCGAELTD | Elongation TD | 75 | 120 | 85 | 85 | SAMA |
| 006 | SREWEI | PCGASHMD | Shrinkage MD | 0.00 | 2.00 | 1.40 | 1.40 | SAMA |
| 007 | SREWEI | PCGASHTD | Shrinkage TD | 0.00 | 0.60 | 0.32 | 0.32 | SAMA |
| 008 | SREWEI | SEWESTUZ | Surface Tension Unmetz Side | 55 | 58 | 55 | 55 | SAMA |
| 009 | SREWEI | PEWEFDUZ | Surface Tension Metz Side | 0.500 | 1.000 | 0.690 | 0.690 | SAMA |
| 009 | SREWEI | SEWESTMZ | COF Unmetz Side Dyn | 50 | 58 | 55 | 55 | SAMA |
| 010 | SREWEI | SEWEMVTR | MVTR | 0.00 | 0.20 | 0.19 | 0.19 | SAMA |
| 011 | SREWEI | SEWEO2TR | O2TR | 0.00 | 0.20 | 0.21 | 0.21 | SAMA |
| 012 | SREWEI | SEWEODMZ | Optical Density | 3.00 | 3.50 | 3.14 | 3.14 | SAMA |

## L-QM05, L-QM06: DO `0085006242`

SR BF change grade

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRVC2I | PVC2TH00 | Thickness | 24.25 | 25.75 | 25.07 | 25.07 | SAMA |
| 002 | SRVC2I | PVC2TSMD | Tensile Strength MD | 5.53 | 6.11 | 6.48 | 6.48 | SAMA |
| 003 | SRVC2I | PVC2TSTD | Tensile Strength TD | 3.78 | 4.18 | 2.73 | 2.73 | SAMA |
| 004 | SRVC2I | PVC2ELMD | Elongation MD | 617 | 681 | 389 | 389 | SAMA |
| 005 | SRVC2I | PVC2ELTD | Elongation TD | 725 | 801 | 640 | 640 | SAMA |
| 006 | SRVC2I | PVC2SHMD | Shrinkage MD | -1.00 | 0.00 | -0.32 | -0.32 | SAMA |
| 007 | SRVC2I | PVC2SHTD | Shrinkage TD | 0.00 | 2.00 | 1.39 | 1.39 | SAMA |
| 008 | SRVC2I | SVC2HZ00 | Haze | 5.50 | 6.50 | 5.85 | 5.85 | SAMA |
| 009 | SRVC2I | PVC2G400 | Gloss 45° | 70 | 90 | 79 | 79 | SAMA |
| 010 | SRVC2I | SVC2STNS | Surface Tension Non Seal Side | 36 | 40 | 39 | 39 | SAMA |
| 011 | SRVC2I | SVC2SSSS | Seal Strength Sealable Side ( 115 °C ) | 1900 | 2300 | 2185 | 2185 | SAMA |
| 012 | SRVC2I | SVC2FDSS | COF Sealable Side Dyn | 0.050 | 0.150 | 0.136 | 0.136 | SAMA |

## L-QM07, L-QM08: DO `0085006243`

SR Conv change grade

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SREASI | PAH8TH00 | Thickness | 48.50 | 51.50 | 50.09 | 50.09 | SAMA |
| 002 | SREASI | PAH8TSMD | Tensile Strength MD | 12.00 | 18.00 | 3.27 | 3.27 | SAMA |
| 003 | SREASI | PAH8TSTD | Tensile Strength TD | 25.00 | 32.00 | 0.36 | 0.36 | SAMA |
| 004 | SREASI | PAH8ELMD | Elongation MD | 150 | 220 | 1 | 1 | SAMA |
| 005 | SREASI | PAH8ELTD | Elongation TD | 50 | 80 | 92 | 92 | SAMA |
| 006 | SREASI | PAH8SHMD | Shrinkage MD | 3.00 | 5.00 | 0.58 | 0.58 | SAMA |
| 007 | SREASI | PAH8SHTD | Shrinkage TD | 0.50 | 1.50 | 0.59 | 0.59 | SAMA |
| 008 | SREASI | SEASSTUZ | Surface Tension Unmetz Side | 38 | 44 | 38 | 38 | SAMA |
| 009 | SREASI | PEASFDUZ | COF Unmetz Side Dyn | 0.400 | 0.700 | 0.000 | 0.000 | SAMA |
| 010 | SREASI | SEASODMZ | Optical Density | 2.20 | 2.70 | 2.65 | 2.65 | SAMA |

## L-QM09: DO `0085006244`

SR BF di secondary slitting

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAABTH00 | Thickness | 19.40 | 20.60 | 19.58 | 19.58 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 11.00 | 18.00 | 12.92 | 12.92 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 22.00 | 35.00 | 27.71 | 27.71 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 120 | 240 | 151 | 151 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 30 | 90 | 46 | 46 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 3.00 | 5.00 | 4.33 | 4.33 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 0.00 | 3.00 | 2.05 | 2.05 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 1.00 | 2.00 | 1.75 | 1.75 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 90 | 100 | 97 | 97 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 38 | 42 | 37 | 37 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.265 | 0.265 | SAMA |

## L-QM10: DO `0085006245`

SR Conv di secondary slitting

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRGJBI | PAH8TH00 | Thickness | 48.50 | 51.50 | 50.09 | 50.09 | SAMA |
| 002 | SRGJBI | PAH8TSMD | Tensile Strength MD | 12.00 | 18.00 | 3.27 | 3.27 | SAMA |
| 003 | SRGJBI | PAH8TSTD | Tensile Strength TD | 25.00 | 32.00 | 0.36 | 0.36 | SAMA |
| 004 | SRGJBI | PAH8ELMD | Elongation MD | 150 | 220 | 1 | 1 | SAMA |
| 005 | SRGJBI | PAH8ELTD | Elongation TD | 50 | 80 | 92 | 92 | SAMA |
| 006 | SRGJBI | PAH8SHMD | Shrinkage MD | 3.00 | 5.00 | 0.58 | 0.58 | SAMA |
| 007 | SRGJBI | PAH8SHTD | Shrinkage TD | 0.50 | 1.50 | 0.59 | 0.59 | SAMA |
| 008 | SRGJBI | PGJBHZ00 | Haze | 1.80 | 3.00 | 2.04 | 2.04 | SAMA |
| 009 | SRGJBI | SGJBSTCD | Surface Tension Coated Side | 40 | 44 | 45 | 45 | SAMA |
| 010 | SRGJBI | PGJBFDCD | COF Coated Side Dyn | 0.300 | 0.600 | 0.600 | 0.600 | SAMA |

## L-QM11: DO `0085006270`

Join 2 input JR + mapping khusus customer

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAABTH00 | Thickness | 19.40 | 20.60 | 20.99 | 20.99 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 11.00 | 18.00 | 13.46 | 13.46 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 22.00 | 35.00 | 27.31 | 27.31 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 120 | 240 | 166 | 166 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 30 | 90 | 56 | 56 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 3.00 | 5.00 | 4.49 | 4.49 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 0.00 | 3.00 | 1.92 | 1.92 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 1.00 | 2.00 | 1.38 | 1.38 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 90 | 100 | 93 | 93 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 38 | 42 | 40 | 40 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.358 | 0.358 | SAMA |
| 012 | SRAABI | PAABFDTR | COF Treated Side Dyn | 0.300 | 0.600 | 0.467 | 0.467 | SAMA |

## L-QM12: DO `0085006271`

Join 2 JR, inspeksi seq >= 20

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAABTH00 | Thickness | 19.40 | 20.60 | 21.25 | 21.25 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 11.00 | 18.00 | 15.05 | 15.05 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 22.00 | 35.00 | 27.45 | 27.45 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 120 | 240 | 183 | 183 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 30 | 90 | 60 | 60 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 3.00 | 5.00 | 4.05 | 4.05 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 0.00 | 3.00 | 1.67 | 1.67 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 1.00 | 2.00 | 1.23 | 1.23 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 90 | 100 | 93 | 93 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 38 | 42 | 41 | 41 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.399 | 0.399 | SAMA |

## L-QM13: DO `0085006272`

1 DO 3 JR beda line

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SREASI | PAH8TH00 | Thickness | 48.50 | 51.50 | 50.14 | 50.14 | SAMA |
| 002 | SREASI | PAH8TSMD | Tensile Strength MD | 12.00 | 18.00 | 3.27 | 3.27 | SAMA |
| 003 | SREASI | PAH8TSTD | Tensile Strength TD | 25.00 | 32.00 | 0.36 | 0.36 | SAMA |
| 004 | SREASI | PAH8ELMD | Elongation MD | 150 | 220 | 1 | 1 | SAMA |
| 005 | SREASI | PAH8ELTD | Elongation TD | 50 | 80 | 92 | 92 | SAMA |
| 006 | SREASI | PAH8SHMD | Shrinkage MD | 3.00 | 5.00 | 1.90 | 1.90 | SAMA |
| 007 | SREASI | PAH8SHTD | Shrinkage TD | 0.50 | 1.50 | 0.37 | 0.37 | SAMA |
| 008 | SREASI | SEASSTUZ | Surface Tension Unmetz Side | 38 | 44 | 42 | 42 | SAMA |
| 009 | SREASI | PEASFDUZ | COF Unmetz Side Dyn | 0.400 | 0.700 | 0.543 | 0.543 | SAMA |
| 010 | SREASI | SEASODMZ | Optical Density | 2.20 | 2.70 | 2.56 | 2.56 | SAMA |

## ML-QM01: DO `0085006276`

Alias, 1 DO 1 alias

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRACBI | PACBTH00 | Thickness | 17.46 | 18.54 | 17.95 | 17.95 | SAMA |
| 002 | SRACBI | PACBTSMD | Tensile Strength MD | 11.00 | 18.00 | 14.51 | 14.51 | SAMA |
| 003 | SRACBI | PACBTSTD | Tensile Strength TD | 22.00 | 35.00 | 28.15 | 28.15 | SAMA |
| 004 | SRACBI | PACBELMD | Elongation MD | 120 | 240 | 160 | 160 | SAMA |
| 005 | SRACBI | PACBELTD | Elongation TD | 30 | 90 | 49 | 49 | SAMA |
| 006 | SRACBI | SACBSHMD | Shrinkage MD | 6.00 | 8.00 | 4.84 | 4.84 | SAMA |
| 007 | SRACBI | SACBSHTD | Shrinkage TD | 7.00 | 9.00 | 7.01 | 7.01 | SAMA |
| 008 | SRACBI | SACBHZ00 | Haze | 1.50 | 2.50 | 2.21 | 2.21 | SAMA |
| 009 | SRACBI | SACBG400 | Gloss 45° | 85 | 100 | 88 | 88 | SAMA |
| 010 | SRACBI | SACBSIIN | SIT Inside | 102 | 108 | 111 | 111 | SAMA |
| 011 | SRACBI | SACBSIOT | SIT Outside | 102 | 108 | 110 | 110 | SAMA |
| 012 | SRACBI | PACBSSIN | Seal Strength at SIT ( Inside ) | 200 | 400 | 294 | 294 | SAMA |
| 013 | SRACBI | PACBSSOT | Seal Strength at SIT ( Outside ) | 200 | 400 | 267 | 267 | SAMA |
| 014 | SRACBI | SACBFDIN | COF Inside Dyn | 0.200 | 0.400 | 0.265 | 0.265 | SAMA |

## ML-QM02: DO `0085006277`

1 DO lebih dari 1 alias

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRACBI | PACBTH00 | Thickness | 17.46 | 18.54 | 17.87 | 17.87 | SAMA |
| 002 | SRACBI | PACBTSMD | Tensile Strength MD | 11.00 | 18.00 | 15.81 | 15.81 | SAMA |
| 003 | SRACBI | PACBTSTD | Tensile Strength TD | 22.00 | 35.00 | 25.75 | 25.75 | SAMA |
| 004 | SRACBI | PACBELMD | Elongation MD | 120 | 240 | 185 | 185 | SAMA |
| 005 | SRACBI | PACBELTD | Elongation TD | 30 | 90 | 56 | 56 | SAMA |
| 006 | SRACBI | SACBSHMD | Shrinkage MD | 6.00 | 8.00 | 6.93 | 6.93 | SAMA |
| 007 | SRACBI | SACBSHTD | Shrinkage TD | 7.00 | 9.00 | 8.83 | 8.83 | SAMA |
| 008 | SRACBI | SACBHZ00 | Haze | 1.50 | 2.50 | 1.72 | 1.72 | SAMA |
| 009 | SRACBI | SACBG400 | Gloss 45° | 85 | 100 | 91 | 91 | SAMA |
| 010 | SRACBI | SACBSIIN | SIT Inside | 102 | 108 | 108 | 108 | SAMA |
| 011 | SRACBI | SACBSIOT | SIT Outside | 102 | 108 | 107 | 107 | SAMA |
| 012 | SRACBI | PACBSSIN | Seal Strength at SIT ( Inside ) | 200 | 400 | 294 | 294 | SAMA |
| 013 | SRACBI | PACBSSOT | Seal Strength at SIT ( Outside ) | 200 | 400 | 267 | 267 | SAMA |
| 014 | SRACBI | SACBFDIN | COF Inside Dyn | 0.200 | 0.400 | 0.275 | 0.275 | SAMA |

## ML-QM03: DO `0085006278`

Produksi 4 tahap BF-Coat-Metz-Coat

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRGLBI | PAH8TSMD | Tensile Strength MD | 12.00 | 18.00 | 0.00 | 0.00 | SAMA |
| 002 | SRGLBI | PAH8TSTD | Tensile Strength TD | 25.00 | 32.00 | 0.00 | 0.00 | SAMA |
| 003 | SRGLBI | PAH8ELMD | Elongation MD | 150 | 220 | 0 | 0 | SAMA |
| 004 | SRGLBI | PAH8ELTD | Elongation TD | 50 | 80 | 0 | 0 | SAMA |
| 005 | SRGLBI | PGLASHMD | Shrinkage MD | 3.00 | 5.00 | 2.62 | 2.62 | SAMA |
| 006 | SRGLBI | PGLASHTD | Shrinkage TD | 0.00 | 2.00 | 0.34 | 0.34 | SAMA |
| 007 | SRGLBI | SGLASTCD | Surface Tension Coated Side | 40 | 44 | 42 | 42 | SAMA |
| 008 | SRGLBI | SGLASTMZ | Surface Tension Metz Side | 38 | 58 | 52 | 52 | SAMA |
| 009 | SRGLBI | PGLAG6CD | Gloss 60Â° ( Coated Side ) | 600 | 660 | 636 | 636 | SAMA |
| 010 | SRGLBI | PGLBOD00 | Optical Density | 2.20 | 2.80 | 2.38 | 2.38 | SAMA |

## ML-QM04: DO `0085006279`

Outsource base film SR*X

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SREC7I | SVLCTSMD | Tensile Strength MD | 12.00 | 0.00 | 16.15 | 16.15 | SAMA |
| 002 | SREC7I | SVLCTSTD | Tensile Strength TD | 22.00 | 0.00 | 24.17 | 24.17 | SAMA |
| 003 | SREC7I | SVLCELMD | Elongation MD | 0 | 300 | 237 | 237 | SAMA |
| 004 | SREC7I | SVLCELTD | Elongation TD | 0 | 80 | 73 | 73 | SAMA |
| 005 | SREC7I | SVLCSHMD | Shrinkage MD | 0.00 | 5.00 | 0.00 | 0.00 | SAMA |
| 006 | SREC7I | SVLCSHTD | Shrinkage TD | 0.00 | 4.00 | 0.00 | 0.00 | SAMA |
| 007 | SREC7I | SEC7STCD | Surface Tension Corona side | 38 | 42 | 39 | 39 | SAMA |
| 008 | SREC7I | PEC7FDCD | COF Corona Side Dyn | 0.300 | 0.800 | 0.470 | 0.470 | SAMA |
| 009 | SREC7I | SEC7MVTR | MVTR | 0.05 | 0.15 | 0.07 | 0.07 | SAMA |
| 010 | SREC7I | SEC7O2TR | O2TR | 0.05 | 0.15 | 0.07 | 0.07 | SAMA |

## AL-STRUKTUR: DO `0085006280`

Alias 2 material, value 0

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRABDI | PAACTH00 | Thickness | 19.40 | 20.60 | 0.00 | 0.00 | SAMA |
| 002 | SRABDI | PAACTSMD | Tensile Strength MD | 12.00 | 18.00 | 0.00 | 0.00 | SAMA |
| 003 | SRABDI | PAACTSTD | Tensile Strength TD | 28.00 | 35.00 | 0.00 | 0.00 | SAMA |
| 004 | SRABDI | PAACELMD | Elongation MD | 150 | 220 | 0 | 0 | SAMA |
| 005 | SRABDI | PAACELTD | Elongation TD | 50 | 80 | 0 | 0 | SAMA |
| 006 | SRABDI | PAACSHMD | Shrinkage MD | 3.00 | 5.00 | 0.00 | 0.00 | SAMA |
| 007 | SRABDI | PAACSHTD | Shrinkage TD | 0.50 | 1.50 | 0.00 | 0.00 | SAMA |
| 008 | SRABDI | PAACHZ00 | Haze | 1.00 | 1.50 | 0.00 | 0.00 | SAMA |
| 009 | SRABDI | PAACG400 | Gloss 45 | 90 | 99 | 0 | 0 | SAMA |

## AL-MIXED: DO `0085006281`

Alias + tanpa alias dalam 1 grup

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAABTH00 | Thickness | 19.40 | 20.60 | 0.00 | 0.00 | SAMA |
| 002 | SRAABI | PAABTSMD | Tensile Strength MD | 11.00 | 18.00 | 0.00 | 0.00 | SAMA |
| 003 | SRAABI | PAABTSTD | Tensile Strength TD | 22.00 | 35.00 | 0.00 | 0.00 | SAMA |
| 004 | SRAABI | PAABELMD | Elongation MD | 120 | 240 | 0 | 0 | SAMA |
| 005 | SRAABI | PAABELTD | Elongation TD | 30 | 90 | 0 | 0 | SAMA |
| 006 | SRAABI | PAABSHMD | Shrinkage MD | 3.00 | 5.00 | 0.00 | 0.00 | SAMA |
| 007 | SRAABI | PAABSHTD | Shrinkage TD | 0.00 | 3.00 | 0.00 | 0.00 | SAMA |
| 008 | SRAABI | PAABHZ00 | Haze | 1.00 | 2.00 | 0.00 | 0.00 | SAMA |
| 009 | SRAABI | PAABG400 | Gloss 45° | 90 | 100 | 0 | 0 | SAMA |
| 010 | SRAABI | SAABSTTR | Surface Tension Treated Side | 38 | 42 | 0 | 0 | SAMA |
| 011 | SRAABI | PAABFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.000 | 0.000 | SAMA |

## AL-VALUE1: DO `0085006282`

Alias 1 material, 3 roll / 3 JR

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAABI | PAACTH00 | Thickness | 19.40 | 20.60 | 20.05 | 20.05 | SAMA |
| 002 | SRAABI | PAACTSMD | Tensile Strength MD | 11.00 | 18.00 | 13.57 | 13.57 | SAMA |
| 003 | SRAABI | PAACTSTD | Tensile Strength TD | 22.00 | 35.00 | 32.51 | 32.51 | SAMA |
| 004 | SRAABI | PAACELMD | Elongation MD | 120 | 240 | 179 | 179 | SAMA |
| 005 | SRAABI | PAACELTD | Elongation TD | 30 | 90 | 44 | 44 | SAMA |
| 006 | SRAABI | PAACSHMD | Shrinkage MD | 3.00 | 5.00 | 3.85 | 3.85 | SAMA |
| 007 | SRAABI | PAACSHTD | Shrinkage TD | 0.00 | 3.00 | 1.30 | 1.30 | SAMA |
| 008 | SRAABI | PAACHZ00 | Haze | 1.00 | 2.00 | 1.71 | 1.71 | SAMA |
| 009 | SRAABI | PAACG400 | Gloss 45 | 90 | 100 | 96 | 96 | SAMA |

## AL-VALUE2: DO `0085006284`

Alias 2 material

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRAAAI | PAACTH00 | Thickness | 17.46 | 18.54 | 19.01 | 19.01 | SAMA |
| 002 | SRAAAI | PAACTSMD | Tensile Strength MD | 11.00 | 18.00 | 13.53 | 13.53 | SAMA |
| 003 | SRAAAI | PAACTSTD | Tensile Strength TD | 22.00 | 35.00 | 33.39 | 33.39 | SAMA |
| 004 | SRAAAI | PAACELMD | Elongation MD | 120 | 240 | 179 | 179 | SAMA |
| 005 | SRAAAI | PAACELTD | Elongation TD | 30 | 90 | 43 | 43 | SAMA |
| 006 | SRAAAI | PAACSHMD | Shrinkage MD | 3.00 | 5.00 | 3.76 | 3.76 | SAMA |
| 007 | SRAAAI | PAACSHTD | Shrinkage TD | 0.00 | 3.00 | 2.62 | 2.62 | SAMA |
| 008 | SRAAAI | PAACHZ00 | Haze | 1.00 | 2.00 | 1.37 | 1.37 | SAMA |
| 009 | SRAAAI | PAACG400 | Gloss 45 | 90 | 100 | 97 | 97 | SAMA |

## TTA-OUTSOURCE: DO `0085006285`

Outsource TTA lewat vendor batch

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SRCBUX | PCADTH00 | Thickness | 11.64 | 12.35 | 12.00 | 12.00 | SAMA |
| 002 | SRCBUX | PCADTSMD | Tensile Strength MD | 16.00 | 26.00 | 23.00 | 23.00 | SAMA |
| 003 | SRCBUX | PCADTSTD | Tensile Strength TD | 18.00 | 30.00 | 27.00 | 27.00 | SAMA |
| 004 | SRCBUX | PCADELMD | Elongation MD | 70 | 150 | 133 | 133 | SAMA |
| 005 | SRCBUX | PCADELTD | Elongation TD | 60 | 120 | 123 | 123 | SAMA |
| 006 | SRCBUX | PCADSHMD | Shrinkage MD | 1.00 | 3.00 | 2.00 | 2.00 | SAMA |
| 007 | SRCBUX | PCADSHTD | Shrinkage TD | 0.00 | 0.50 | 0.30 | 0.30 | SAMA |
| 008 | SRCBUX | PCADHZ00 | Haze | 1.50 | 2.50 | 2.00 | 2.00 | SAMA |
| 009 | SRCBUX | PCADG400 | Gloss 45 | 120 | 140 | 128 | 128 | SAMA |
| 010 | SRCBUX | PCADSTNT | Surface Tension Untreated Side | 44 | 50 | 0 | 0 | SAMA |

## TTA-CONVERTING: DO `0085006286`

SR TTA jadi input converting

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 001 | SREYAI | PEYATH00 | Thickness | 11.64 | 12.35 | 12.00 | 12.00 | SAMA |
| 002 | SREYAI | PEYATSMD | Tensile Strength MD | 16.00 | 26.00 | 23.00 | 23.00 | SAMA |
| 003 | SREYAI | PEYATSTD | Tensile Strength TD | 18.00 | 30.00 | 27.00 | 27.00 | SAMA |
| 004 | SREYAI | PEYAELMD | Elongation MD | 70 | 150 | 133 | 133 | SAMA |
| 005 | SREYAI | PEYAELTD | Elongation TD | 60 | 120 | 123 | 123 | SAMA |
| 006 | SREYAI | PEYASHMD | Shrinkage MD | 1.00 | 3.00 | 2.00 | 2.00 | SAMA |
| 007 | SREYAI | PEYASHTD | Shrinkage TD | 0.00 | 0.50 | 0.30 | 0.30 | SAMA |
| 008 | SREYAI | PEYAHZ00 | Haze | 1.50 | 2.50 | 2.00 | 2.00 | SAMA |
| 009 | SREYAI | PEYAG400 | Gloss 45 | 120 | 140 | 128 | 128 | SAMA |
| 010 | SREYAI | PEYASTNT | Surface Tension Untreated Side | 44 | 50 | 47 | 47 | SAMA |

## JR-NOLOT: DO `0085003759`

JR tanpa lot, ambil seq sebelumnya

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 999 | SRAAAI | PAAAELMD | Elongation MD | 120 | 240 | 139 | 139 | SAMA |
| 999 | SRAAAI | PAAAELTD | Elongation TD | 30 | 90 | 40 | 40 | SAMA |
| 999 | SRAAAI | PAAAFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.400 | 0.400 | SAMA |
| 999 | SRAAAI | PAAAFDTR | COF Treated Side Dyn | 0.300 | 0.600 | 0.400 | 0.400 | SAMA |
| 999 | SRAAAI | PAAAG400 | Gloss 45° | 90 | 100 | 99 | 99 | SAMA |
| 999 | SRAAAI | PAAAHZ00 | Haze | 1.00 | 2.00 | 1.00 | 1.00 | SAMA |
| 999 | SRAAAI | PAAASHMD | Shrinkage MD | 3.00 | 5.00 | 4.00 | 4.00 | SAMA |
| 999 | SRAAAI | PAAASHTD | Shrinkage TD | 0.00 | 3.00 | 4.00 | 4.00 | SAMA |
| 999 | SRAAAI | PAAATSMD | Tensile Strength MD | 11.00 | 18.00 | 12.00 | 12.00 | SAMA |
| 999 | SRAAAI | PAAATSTD | Tensile Strength TD | 22.00 | 35.00 | 23.00 | 23.00 | SAMA |
| 999 | SRAAAI | SAAASTTR | Surface Tension Treated Side | 38 | 42 | 55 | 55 | SAMA |

## JR-NOLOT-1MIC: DO `0085003757`

JR tanpa lot, lot sebelumnya 1 MIC

| No | Material | MIC | Deskripsi | Lower | Upper | As-is | Setelah | Status |
|--:|:--|:--|:--|--:|--:|--:|--:|:--|
| 999 | SRAAAI | PAAAELMD | Elongation MD | 120 | 240 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAELTD | Elongation TD | 30 | 90 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAFDTR | COF Treated Side Dyn | 0.300 | 0.600 | 0.000 | 0.000 | SAMA |
| 999 | SRAAAI | PAAAG400 | Gloss 45° | 90 | 100 | 0 | 0 | SAMA |
| 999 | SRAAAI | PAAAHZ00 | Haze | 1.00 | 2.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHMD | Shrinkage MD | 3.00 | 5.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAASHTD | Shrinkage TD | 0.00 | 3.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSMD | Tensile Strength MD | 11.00 | 18.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | PAAATSTD | Tensile Strength TD | 22.00 | 35.00 | 0.00 | 0.00 | SAMA |
| 999 | SRAAAI | SAAASTTR | Surface Tension Treated Side | 38 | 42 | 0 | 0 | SAMA |

## Catatan: MIC yang punya override ZLOG_COA (tidak dihitung di regresi)

Value tercetak di layar berbeda dengan nilai asli karena user pernah mengubah value lalu Save.

| Skenario | DO | MIC | Nilai asli | Tercetak (override) |
|:--|:--|:--|--:|--:|
| L-QM01, L-QM15 | 0085006234 | PCADELMD | 0 | 75 |
| L-QM01, L-QM15 | 0085006234 | PCADELTD | 0 | 110 |
| L-QM01, L-QM15 | 0085006234 | PCADSHTD | 0.81 | 0.43 |
| L-QM01, L-QM15 | 0085006234 | PCADTSMD | 0.00 | 17.5 |
| L-QM01, L-QM15 | 0085006234 | PCADTSTD | 0.00 | 22.5 |
| L-QM13 | 0085006272 | PAH8TSMD | 3.27 | 13.27 |
| L-QM13 | 0085006272 | PAH8TSTD | 0.36 | 27.36 |
| L-QM13 | 0085006272 | PAH8ELMD | 1 | 178 |
| L-QM13 | 0085006272 | PAH8ELTD | 92 | 72 |
| L-QM13 | 0085006272 | PAH8SHMD | 1.90 | 4.90 |
| L-QM13 | 0085006272 | PAH8SHTD | 0.37 | 1.37 |
