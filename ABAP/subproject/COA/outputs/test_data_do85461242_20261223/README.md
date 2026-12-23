# Data uji DO 0085461242 (limit COF alias) - sandbox-new + DEV AIX, 23 Des 2026

Replika DO PRD 0085461242, dibatasi ke item SRAFDI (10, 20) dan SRAO4I (70, 80, 90): 26 roll. Item lain (SRIBQI, SRIDDI, SRIBOI, SRICAI) tidak disalin.
Cara: baca PRD (RFC baca saja) lalu INSERT baris tabel, sama dengan kasus MZOB-18. Nomor DO, SO 0000122252, batch, lot, order, dokumen material = PRD.

- Isi: `muat.json`. Semua baris berhasil INSERT di kedua sistem, tidak ada yang bentrok (`run_sbx.out`, `run_dev.out`).
- Histori JR hanya batch yang punya inspection lot. Tabel stok (MCHB dll.) tidak diisi.
- SRAFDI/JRAFDI dan plan MFB20S/J milik sistem tujuan tidak disentuh. Yang baru: material SRAO4I/JRAO4I, plan UMFB-20S/J, MIC *AO4*, ZMAP_COA SRAFDI + SRAO4I (24 baris).
- AUSP ZZCORETYPE: ATINN PRD 901 -> sandbox 910, DEV 914. Nilai ZZCODE AO4 tidak ditambahkan ke karakteristik.

Rollback (hanya kunci yang tercatat ok di log_sbx.json / log_dev.json):
`node load.mjs <"sandbox-new"|"Development AIX"> del <TABEL...>`

Patch dan regresi: `../../src/alias_limit_20261223/`.
