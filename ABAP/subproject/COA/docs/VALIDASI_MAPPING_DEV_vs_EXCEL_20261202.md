# Validasi data mapping COA: DEV vs Excel QA (2 Des 2026)

Sumber Excel (dari user, 2 Des): `Copy_of_06_Template_Master_Data_Mapping_COA_R3.XLSX` (sheet **Template IT konfirmasi**), `02_Batch_List___Header_COA.xlsx`, `03_Type_Film_Alias.xlsx`, `04_List_Customer_SOLD___SHIP_TO_PARTY.xlsx` (KUNNR PRD).
DEV = Development AIX client 130, QA = TRQ client 320. Semua baca saja (RFC_READ_TABLE). Snapshot: scratchpad `val/dev.json`, `val/kna1.json`.

## Kesimpulan
**DEV belum sesuai Excel, jadi QA jangan disalin dari DEV.** QA sebaiknya diisi langsung dari Excel lewat ZQM001A/ZQM001B (upload), setelah poin "Perlu keputusan" dijawab.

| Tabel | DEV | Excel | Status |
|---|---|---|---|
| ZMAP_COA (Mapping COA) | 260 baris, 22 material | 7.405 baris, 607 material | ❌ DEV hanya data uji |
| ZMAP_COA_GRP_COL (kolom Batch List) | 6 group, 49 baris | DOM-G, DOM-01, DOM-02, EXP-G, EXP-01 | ⚠️ EXP-01 beda 1 field, DOM-03 hanya di DEV |
| ZMAP_COA_GRP_CST (customer Batch List) | 60 | 65 | ⚠️ 7 kurang, 2 lebih |
| ZMAP_COA_HDR_COL (field header export) | 11 group, 68 baris | 11 group | ✅ sama |
| ZMAP_COA_HDR_CST (customer header) | 14 | 16 | ⚠️ 4 kurang, 2 lebih |

## 1. ZMAP_COA
- DEV hanya berisi material skenario uji (22 material, 27 kombinasi material+customer, 21 baris flag hapus). Dari 260 baris DEV, 150 kuncinya ada di Excel; 110 tidak ada di Excel (override customer uji seperti SRAABI/1141000026, SRKPNI/1141000223, SRETRI/1141000265, SRAACI/1141000514).
- Untuk 150 baris yang sama, DEV berbeda dengan Excel di UoM (47, mis. `um` vs `µm`, `kg/mm2` vs `kg/mm²`), metode (21, mis. `ASTM F1249 38°C, 90%RH` vs `ASTM F 1249 (38 ⁰C, 100 %RH)`), deskripsi MIC (14, termasuk 2 tertukar di SREWEI: SEWESTMZ/PEWEFDUZ), dan limit (1, SRICRI PICRFDNE 40–48 di DEV, kosong di Excel). Kolom Mapping semuanya sama.

Kualitas Excel (sheet Template IT konfirmasi) yang perlu dibereskan sebelum upload:
- **183 kunci ganda** (material + MIC + customer sama): 167 isinya identik (cukup ambil satu), **16 berbeda** (umumnya Gloss 20° dengan metode `ASTM D 2457` vs `ASTM D 1003`, mis. SRGILI PGILFDG2, SRGIDI PGIDFDG2). Tabel hanya menerima satu baris per kunci, jadi QA perlu pilih.
- **41 baris Status Validasi "Mismatch"** (Mapping for Get Insp seharusnya SR/JR Base Film/JR Converting).
- **66 baris "MIC belum dimaintain di SAP"** dan 314 baris "Material Plant TTA" (catatan dari kolom Note).
- 13 KUNNR override customer; 4 tidak ada di QA (1141100375, 1141100687, 1141100713, 1141100725) dan 2 di QA milik customer lain (1141100394, 1141100485).

## 2. Batch List (GRP_COL / GRP_CST)
Kolom per group (bandingkan sheet Batch List Dom/Exp + COA Domestic/Export SAP):
- DOM-01, DOM-02, DOM-G, EXP-G: field sama.
- **EXP-01**: DEV `NUMBER_OF_JOINT`, sheet *COA Export SAP* `LENGTH_OF_SPLICE` ("Panjang Join"); sheet *Batch List Exp* menulis "Number of Joint (Splice)". Excel tidak konsisten → konfirmasi QA.
- **DOM-03** (DO Number, Roll, Batch, Width, Length, Production Date) dengan customer 1141000004 Ajinomoto hanya ada di DEV (data uji), tidak ada di Excel.
- Ukuran kolom DEV sebagian `S` sedangkan Excel `M` (sudah diubah sengaja 1 Des, lihat AutoFit).

Customer per group:
- Ada di Excel, tidak ada di DEV: 1141000142, 1141000296, 1141000297, 1141000869, 1141000945, 1141001112 (DOM-01), 1141001094 (EXP-01). Penyebab: KUNNR tidak ada di KNA1 DEV.
- Ada di DEV, tidak ada di Excel group: 1141000004 (DOM-03, uji), 1141001292 Induksarana (DOM-01; ada di sheet COA Domestic SAP tapi di sheet Batch List Dom tertulis 1141000119).
- Sheet COA Export SAP berisi 1141000010 Amcor Indonesia dan 1141100063 Amcor China dengan kolom export, tapi tidak masuk daftar EXP-01 → saat ini jatuh ke EXP-G.

## 3. Header COA Export (HDR_COL / HDR_CST)
- 11 group dan field sama dengan sheet Map Header.
- Customer DEV kurang 4 (KUNNR tidak ada di KNA1 DEV): 1141100319 Primaplas NZ, 1141100353 Primaplas SG (EXP-CONT), 1141100443 Dura (EXP-WID-SHP), 1141100551 Amcor Philippines (EXP-DDAT).
- DEV lebih 2: 1141100083 UPM Raflatac AU dan 1141100084 UPM Raflatac FR di EXP-RAW; Excel hanya UPM Raflatac SDN BHD (1141100082).
- Header domestik: Excel hanya "GENERAL" (5 field), tidak ada mapping per customer; sesuai program (tanpa tabel).

## 4. Alias (03_Type_Film_Alias)
Bukan tabel mapping; alias dibaca dari ZZALIAS. 446 alias unik, hanya 186 yang nama tipenya ada di template ZMAP_COA. Alias lain akan fallback ke COA per tipe produksi (bukan error).

## 5. KUNNR di QA (dibanding file 04 = PRD)
Nomor sama, customer berbeda di QA: 1141000391 (QA: TEST CREDIT CONTROL), 1141000697 (QA: Penjalindo), 1141100353, 1141100394, 1141100441, 1141100443, 1141100485, 1141100490.
Tidak ada di QA: 1141000869, 0870, 0939, 0940, 0942, 1025, 1026, 1105, 1265, 1292, 1296, 1141100375, 0502, 0551, 0588, 0592, 0603, 0687, 0695, 0699, 0713, 0725, 1600000053.
Mapping tetap memakai KUNNR PRD; di QA customer tersebut tidak bisa dipakai untuk uji.

## Perlu keputusan QA sebelum isi QA
1. 16 kunci ganda yang isinya berbeda (pilih metode Gloss 20°).
2. 41 baris Mismatch: pakai kolom "Mapping Seharusnya"?
3. EXP-01: `NUMBER_OF_JOINT` atau `LENGTH_OF_SPLICE`?
4. 1141001292 vs 1141000119 (Induksarana), 1141000010 dan 1141100063 masuk EXP-01 atau tidak.
5. EXP-RAW: hanya 1141100082, atau juga 0083/0084?
6. DOM-03 (uji) tidak dibawa ke QA.

## Load ke QA (2 Des 2026, atas perintah user "ikut excel, insert via RFC")
Keputusan: data mengikuti Excel, bukan DEV. Aturan yang dipakai:
- ZMAP_COA dari sheet *Template IT konfirmasi*. Mapping = kolom "Mapping Seharusnya" (bila ada). UoM dinormalisasi seperti upload ZQM001A (`µm`→`um`, `²`→`2`). Limit `-` dianggap kosong. SEQ_NO = urutan baris per material(+customer).
- Baris ganda: 169 identik dipakai satu. 14 beda: Gloss 20° pakai `ASTM D 2457` (baris No 55xx–57xx); SRGJGI SGJGSTCD pakai Surface Tension Coated Side (No 4442).
- Batch List: kolom/label/ukuran dari sheet *COA Domestic SAP* / *COA Export SAP* (EXP-01 pakai `LENGTH_OF_SPLICE`), DOM-G/EXP-G dari sheet *Batch List Dom/Exp*; customer per group dari sheet *Batch List Dom/Exp*. DOM-03 tidak dibawa.
- Header: 11 group + 16 KUNNR PRD (EXP-RAW hanya 1141100082).
- Insert lewat `RFC_ABAP_INSTALL_AND_RUN` (user TRSTDEV, TRQ 320) dengan validasi sama seperti ZQM001A (MARA, QPMK aktif di plant material, KNA1, mapping, limit, kunci belum ada). Uji kering dulu, lalu insert.

| Tabel | Data Excel | Masuk QA | Ditolak | Penyebab ditolak |
|---|---|---|---|---|
| ZMAP_COA | 7.208 | 2.845 | 4.363 | MIC tidak ada di QPMK QA 4.101, material tidak ada di MARA QA 249, customer tidak ada di KNA1 QA 13 |
| ZMAP_COA_GRP_COL | 43 | 43 | 0 | |
| ZMAP_COA_HDR_COL | 68 | 68 | 0 | |
| ZMAP_COA_GRP_CST | 65 | 44 | 21 | KUNNR tidak ada di KNA1 QA |
| ZMAP_COA_HDR_CST | 16 | 15 | 1 | 1141100551 tidak ada di KNA1 QA |

Readback QA: semua baris yang masuk identik dengan data Excel. Daftar ditolak: `outputs/qa_mapping_load_20261202/QA_mapping_ditolak_20261202.xlsx`; data lengkap `qa_load.json`, log `ins_qa.txt`.

Keputusan user 2 Des: baris yang ditolak **dibiarkan** (tidak dipaksa masuk). Menunggu master data QA (MIC/material/customer) lengkap, atau uji memakai material yang mapping-nya sudah masuk.
