# Data uji QA: COA outsource non-TTA (ML-QM04)

Sistem: QA (TRQ, client 320). Dibuat 2 Des 2026. Skenario acuan DEV: **ML-QM04**, DO 0085006279 (SREC7I). Rantainya: SR*X outsource → JR converting → SR converting, tanpa JR base film. Nilai SR Base Film diambil dari lot Z04 SR*X.

Di QA, JREC7I dan SREC7I diblokir (status material ZT). Jadi rantai dibuat dengan material yang aktif: **SRVLCX → JREZKI → SREZKI**.

## DO uji

| Item | Nilai |
|---|---|
| DO | **0085051593** |
| SO | 15882 (ZDOR, customer 1141000004, PO UAT-COA-OUTSRC-X) |
| Material | SREZKI (SR converting) |
| Roll | 0003885958 (pos MS 01), 0003885959 (pos MS 02), masing-masing 480 kg, sloc 2310, item ZB 900001/900002 |

## Rantai

| Level | Material / batch | Keterangan |
|---|---|---|
| SR*O | SRVLCO | data QA (order ZAD2 100000778967) |
| SR*X outsource | SRVLCX **0003885850**, lot Z04 **050000165961** | 12 hasil diisi 2 Des (lihat bawah) |
| JR converting | JREZKI **0003885957** (order ZP04 100000779022), lot Z02 040000140882 | UD P1, stock posting QA12 |
| SR converting | SREZKI 0003885958 / 0003885959 (PPA2 A29000009002 + ZCA2 100000779023) | |

Hasil lot SRVLCX 050000165961: TSMD 16.7, TSTD 24.5, ELMD 250, ELTD 65 (nilai lot DEV 050000014331); SHMD 2.1, SHTD 1.2, TR00 0.6, G400 92, STTR 40, SSSL 2.5, FDNT 0.42, FSNT 0.47.

## Objek yang dibuat di QA

| # | Objek | Dokumen / nomor |
|---|---|---|
| 1 | Hasil lot SRVLCX 050000165961 | BAPI_INSPOPER_RECORDRESULTS |
| 2 | Order JREZKI 100000779022 (ZP04 ver 0001) | COR1 BDC |
| 3 | GI 261 SRVLCX 983,78 kg, BKTXT "H EZK 126 901" | 4903968782 |
| 4 | Batch JREZKI 0003885957 (klasifikasi salinan 0003872804, roll H EZK 126 901), GR 975 kg sloc 2053 | 5000770730 |
| 5 | Lot 040000140882: UD P1 (BAPI), stock posting unrestricted (QA12, NIK user) | |
| 6 | PPA2 A29000009002 + ZCA2 100000779023 (MILL_OC, released) | |
| 7 | Batch SREZKI 0003885958/959 (klasifikasi salinan 0003872812, LICHA A29000009002, ZZSPECIALTOUCH-1 = JR 0003885957) | |
| 8 | GI 261 JR ke ZCA2, BKTXT 100000779023 | 4903968784 |
| 9 | GR 101 SR 2 × 480 kg ke A29000009002, BKTXT 100000779023 | 5000770731 |
| 10 | ZMAP_COA SREZKI: 6 MIC SR Base Film SVLC* (sama dengan SREC7I DEV) | |
| 11 | SO 15882, DO 0085051593, split ZB | |

## Hasil uji ZQM002 (GUI QA, user TRST-BUDI)

Screenshot: `outputs/qa_outsrc_20261202/zqm002_do_0085051593.png`

| MIC | Deskripsi | Lower | Upper | Value | Out limit |
|---|---|---|---|---|---|
| SVLCTSMD | Tensile Strength MD | 12.00 | 0.00 | 16.70 | ya |
| SVLCTSTD | Tensile Strength TD | 22.00 | 0.00 | 24.50 | ya |
| SVLCELMD | Elongation MD | 0 | 300 | 250 | |
| SVLCELTD | Elongation TD | 0 | 80 | 65 | |
| SVLCSHMD | Shrinkage MD | 0.00 | 5.00 | 2.10 | |
| SVLCSHTD | Shrinkage TD | 0.00 | 4.00 | 1.20 | |

Hasil: 6 dari 6 nilai sama dengan lot SR*X 050000165961. Program menelusuri SR converting → JR converting → komponen SRVLCX.

Catatan:
- Out Limit pada Tensile MD/TD muncul karena upper limit 0.00 di spesifikasi. Ini sama dengan temuan ML-QM04 di DEV.
- Mapping hanya berisi tahap SR Base Film. Tahap JR/SR converting tidak dimasukkan, karena lot converting baru belum punya hasil.
- Yang diuji baru layar ZQM002. Print COA, Batch List, dan ZQM003 belum diuji.

## Sisa uji coba (bukan bagian rantai)

- Order JREWJI 100000779020: GI dibatalkan (4903968778), semua sloc JREWJI ditandai hapus. Order perlu di-TECO.
- Order JRECII 100000779021: GI dibatalkan (4903968781). Batch JRECII 0003885956 975 kg unrestricted (GR 5000770729, lot 040000140881 UD), karena SRECII diblokir. Rollback: cancel GR 5000770729, TECO order.

## Rollback rantai utama

Batalkan DO 0085051593 dan SO 15882, cancel GR 5000770731, GI 4903968784, GR 5000770730, GI 4903968782 (MBST), TECO order 100000779022 / 100000779023 / A29000009002, hapus ZMAP_COA SREZKI.
