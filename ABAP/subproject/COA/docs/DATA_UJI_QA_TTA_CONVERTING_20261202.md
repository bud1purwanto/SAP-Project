# Data uji QA: COA TTA converting (material DO non-X)

Sistem: QA (TRQ, client 320). Dibuat 2 Des 2026 atas permintaan Aisyah. Material DO harus converting (bukan X), dengan SRCBUX TTA sebagai komponen di rantainya. Ini meniru skenario TTA-CONVERTING di DEV (DO 0085006286).

## DO uji

| Item | Nilai |
|---|---|
| DO | **0085051592** |
| SO | 15881 (ZDOR, customer 1141000004, PO UAT-COA-TTA-CONV) |
| Material | SREYAI (SR converting Trias, non-X) |
| Roll | 0003885953 (pos MS 01), 0003885954 (pos MS 02), masing-masing 110 kg, sloc 2310, item ZB 900001/900002 |

## Rantai (JR TTA → SR TTA → SR*O → SR*X → JR Trias → SR Trias)

| Level | Material / batch | Bukti |
|---|---|---|
| JR TTA | JRSEFI 0003864505, lot Z02 **040000137937** (ada 20 hasil QAMR) | data QA yang sudah ada |
| SR TTA | SRSEFI plant TTA2 → 601 dok 4903937019 (vendor batch) | data QA yang sudah ada |
| SR*O | SRCBUO (LICHA batch X) | data QA yang sudah ada |
| SR*X | SRCBUX **9003864623** | klasifikasi Z3 diisi: ZZPRODLINE Z3, ZZNOMORROLL "Z3 SEF 109 001 9K 13 10" |
| JR Trias | JREYAI **0003878694** (GR order 100000776344, BKTXT "G EYA 124 026"), lot Z02 040000139515 | UD P1, stok unrestricted 221,91 kg |
| SR Trias | SREYAI 0003885953/0003885954 | dibuat 2 Des (di bawah) |

## Yang dibuat di QA (2 Des 2026)

| # | Objek | Hasil |
|---|---|---|
| 1 | Klasifikasi SRCBUX 9003864623 (Z3) | `tta_cls623.abap` |
| 2 | Order PPA2 **A29000009001** (SREYAI, versi 0001, 2 ROL, sloc 2310, ZFILM 920/11500) | `qa_slit_order.mjs` (COR1 BDC) |
| 3 | Order ZCA2 **100000779019** (MILL_OC, unloading point MS, `MILL_OC_AUFNR_U` = A29000009001) | `qa_mill_oc.mjs`, release `rel_ord.abap` |
| 4 | Batch SREYAI 0003885953 / 0003885954 (LICHA A29000009001) | `qa_msc1_batch.mjs`, klasifikasi lengkap `qa_cls_sr.abap` (ZZNOMORROLL H EYA 126 901 9C 01/02 01) |
| 5 | GI 261 JR 0003878694 221,91 kg ke ZCA2, dok **4903968776**, BKTXT 100000779019 | `qa_gi_jr.abap` |
| 6 | GR 101 SR 2 × 110 kg ke A29000009001, dok **5000770728**, BKTXT 100000779019 | `qa_gr_sr.abap` |
| 7 | SO 15881, DO 0085051592, split ZB | `so_A5.abap`, `do_A5.abap`, `sp_A5.abap` |

Mapping ZMAP_COA SREYAI sudah ada di QA (9 baris), tidak diubah.

Script ada di `outputs/qa_prep_20261126/`.

## Hasil uji ZQM002 (GUI QA, user TRST-BUDI)

Screenshot: `outputs/qa_tta_20261202/zqm002_do_0085051592.png`

| MIC | Deskripsi | Lower | Upper | Value | Out limit |
|---|---|---|---|---|---|
| PEYATH00 | Thickness | 11.64 | 12.36 | 12.52 | ya |
| PEYATSMD | Tensile Strength MD | 18.00 | 26.00 | 22.00 | |
| PEYATSTD | Tensile Strength TD | 20.00 | 30.00 | 25.00 | |
| PEYAELMD | Elongation MD | 90 | 150 | 122 | |
| PEYAELTD | Elongation TD | 75 | 120 | 86 | |
| PEYASHMD | Shrinkage MD | 0.00 | 2.00 | 1.63 | |
| PEYASHTD | Shrinkage TD | 0.00 | 0.60 | 0.35 | |
| PEYAHZ00 | Haze | 1.50 | 3.00 | 2.53 | |
| PEYAG400 | Gloss 45 | 120 | 140 | 133 | |

Nilai 9/9 sama dengan rata-rata lot JR TTA 040000137937 (sama seperti DO 0085051591). Program sudah menelusuri dari SR Trias sampai lot TTA.

Catatan:
- Sebelum klasifikasi Z3 di 9003864623 diisi, ZQM002 menampilkan semua value 0 (TTA_CHECK gagal). Setelah diisi, nilai lot TTA terbaca.
- Lot JR Trias 040000139515 sudah UD P1 tanpa hasil karakteristik. Nilai COA tetap diambil dari lot TTA, sesuai rantai DEV.
- Yang diuji baru layar ZQM002. Print COA, Batch List, dan ZQM003 belum diuji.

## Rollback

- Batalkan DO 0085051592 dan SO 15881.
- Cancel dok GR 5000770728 dan GI 4903968776 (MBST).
- TECO atau hapus order 100000779019 dan A29000009001.
- Klasifikasi 9003864623: hapus nilai Z3.
