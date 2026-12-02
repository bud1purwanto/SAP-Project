# Data uji QA: 2 type film dijadikan 1 alias (2 Des 2026)

Sistem: QA (TRQ) client 320. Permintaan Aisyah: bukan 1 type film punya 2 alias, tetapi 2 type film dijadikan 1 alias.

## 1. Data
| Item | Isi |
|:--|:--|
| SO | `0000015877` (ZDOR, customer 1141000004, sales area 1000/01/00, PO UAT-COA-AL-2MAT, harga ZD00 100 IDR) |
| DO | `0085051588` (ZDLF, 2 item, tanpa PGI) |
| Item 10 | SRAABI, 5 roll `0003885731`–`735` @2302, 240,24 kg/roll |
| Item 20 | SRAC2I, 10 roll `0003884268`–`277` @2302, 3,96 kg/roll |
| ZZALIAS | `PLE-22` di ke-15 roll (nilai awal kosong) |
| Mapping | ZMAP_COA material `SRAACI`, 9 MIC umum (salinan DEV, tanpa override customer 1141000514), dimuat 2 Des |

Skrip dan log: `outputs/qa_prep_20261126/` (`so_A1`, `so_A1fix`, `do_A1`, `sp_A1`, `als_A1`, `map_A1`).

## 2. Hasil ZQM002 (user TRST-BUDI, QA 320)
- Sebelum mapping: pesan "Alias PLE-22 dicetak per tipe produksi: NOMAP", COA terpisah per type film (screenshot `zqm002_sebelum_mapping.png`).
- Sesudah mapping: pesan **"COA gabungan alias PLE-22 SRAACI 2 tipe produksi"**, 1 COA dengan 9 MIC SRAACI (screenshot `zqm002_do_0085051588.png`).

| MIC | Deskripsi | Limit | Value | Out limit |
|:--|:--|:-:|--:|:-:|
| PAACTH00 | Thickness | 19.40–20.60 | 17.97 | ya |
| PAACTSMD | Tensile Strength MD | 11.00–18.00 | 14.64 | |
| PAACTSTD | Tensile Strength TD | 22.00–35.00 | 32.93 | |
| PAACELMD | Elongation MD | 120–240 | 141 | |
| PAACELTD | Elongation TD | 30–90 | 46 | |
| PAACSHMD | Shrinkage MD | 3.00–5.00 | 8.28 | ya |
| PAACSHTD | Shrinkage TD | 0.00–3.00 | 11.35 | ya |
| PAACHZ00 | Haze | 1.00–2.00 | 1.55 | |
| PAACG400 | Gloss 45 | 90–100 | 90 | |

Catatan: SRAABI (JR tanpa hasil, 5 roll) memberi nilai 0 sebelum digabung; nilai gabungan datang dari rata-rata roll yang punya hasil (SRAC2I). Value belum dibandingkan dengan ZQM005 per lot. Batch List, ZQM003 dan Print belum diuji.

## 3. Rollback
Hapus DO 0085051588 (VL02N) dan SO 15877, kosongkan ZZALIAS 15 roll, hapus 9 baris ZMAP_COA SRAACI (hanya jika tidak dipakai DO lain).

---

# Revisi: type film sejenis keluarga PLE-18 (2 Des 2026, malam)

Permintaan Aisyah (email 2 Des 18:08): alias memakai type film berbeda tapi sejenis (EPLE4/6/7-18, PLE6/7-18, PLC7-18 → PLE-18; PLE6/7-25 → PLE-25). DO 0085051588 (SRAABI + SRAC2I → PLE-22) digantikan DO berikut sebagai contoh UAT.

## 1. Data
| Item | Isi |
|:--|:--|
| SO | `0000015879` (ZDOR, cust 1141000004, PO UAT-COA-AL-PLE18, ZD00 100 IDR) |
| DO | `0085051590` (ZDLF, tanpa PGI) |
| Item 10 | SRAAAI (PLE-18): 15 roll dari 4 JR punya hasil (`0003642331` 4 roll, `0003599149` 5, `0003597418` 3, `0003699057` 3), 2111,37 kg |
| Item 20 | SRAANI (PLE6-18): 10 roll `0003870667`–`676` @2304, 36,04 kg/roll, 360,40 kg |
| ZZALIAS | `PLE-18` di ke-25 roll (nilai awal kosong) |

## 2. Master yang disalin dari PRD ke QA (read PRD, tulis QA, 2 Des)
Sebelumnya ZQM002 gagal menggabung (status NONE): SRAANI tidak punya MIC di QA.
| Objek | Isi | Jumlah |
|:--|:--|--:|
| QPMK / QPMT / QPMZ | MIC master `PAAN*` (22) dan `SAANDTTR`, `SAANSTTR`, plant 1000/2000 | 51 / 51 / 2 baris |
| Inspection plan `PLE6-18S` (SRAANI) | 10 grup (plant 1000 dan 2000), PLKO/PLAS/PLPO/MAPL | 12 / 12 / 12 / 12 |
| Inspection plan `PLE6-18J` (JRAANI) | 2 grup plant 2000 | (termasuk di atas) |
| PLMK | karakteristik plan SRAANI dan JRAANI | 113 |
| ZMAP_COA | SRAANI = salinan SRAAAI (11 baris), bukan dari PRD karena ZMAP_COA belum ada di PRD | 11 |

Disalin per baris dengan INSERT dari data PRD (work center ARBID sama di QA dan PRD). Skrip: `outputs/qa_prep_20261126/zqa_qpm*.abap`, `zqa_p_*.abap`, `map_A2.abap`. Rollback: hapus baris itu berdasarkan PLNNR `PLE6-18S`/`PLE6-18J` dan MKMNR `PAAN*`/`SAANDTTR`/`SAANSTTR`.

## 3. Hasil ZQM002 (TRST-BUDI, QA 320)
Pesan **"COA gabungan alias PLE-18 SRAAAI 2 tipe produksi"**, 1 COA 11 MIC, tidak ada out limit (`zqm002_do_0085051590.png`; sebelum master: `..._sebelum_master.png`).
Thickness 18.06, Tensile MD 15.07, Tensile TD 29.88, Elongation MD 157, Elongation TD 55, Shrinkage MD 4.55, Shrinkage TD 1.01, Haze 1.32, Gloss 94, Surface Tension 41, COF Untreated Dyn 0.441.

Catatan: roll SRAANI tidak punya JR/hasil di QA, jadi nilai dari roll SRAAAI. Batch List, ZQM003, Print dan perbandingan ZQM005 belum diuji.
