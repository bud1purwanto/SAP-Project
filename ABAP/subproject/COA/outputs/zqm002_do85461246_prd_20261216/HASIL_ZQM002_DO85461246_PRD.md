# ZQM002 DO 0085461246 (PRD TRP 999) – 16 Des 2026

Customer 1800000005 PRIMAPLAS. Dijalankan GUI :121, baca saja (tanpa Print/Save), lalu logout.

Pesan status: **"Alias MZOB-18 dicetak per tipe produksi: NONE"**

| Kelompok | Item | Material | Jumlah MIC |
|---|---|---|---|
| VOB-18 | 10 | SRGA1I | 11 |
| MZOB-18 | 30 | SREAII | 12 |
| 1MZOB-18 (roll alias MZOB-18) | 40 | SRE1AI | 12 |

Seharusnya (aturan alias): 2 kelompok, VOB-18 (item 10+20) dan MZOB-18 SREAII (item 30 + 2 roll alias item 40).

Penyebab: ALIAS_TRANSLATE_GROUP mencari MIC mapping SREAII di plan SRE1AI/JRE1AI (MZOB118S/J).
7 MIC base film PW18* tidak ada di plan SR/JR -> NONE -> seluruh kelompok alias fallback.
