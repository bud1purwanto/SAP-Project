# Hasil uji popup Insp. Lot ZQM003 di sandbox

| Atribut | Isi |
|---|---|
| Tanggal | 23 Desember 2026 |
| Sistem | sandbox-new, client 130 |
| Objek | ZQMI_COA_F01 (8.527 baris), ZQMI_COA_ALV (1.534 baris) |
| Status | Popup benar di semua data uji. DEV, QA, PRD belum dipasang |
| Bukti | [Excel hasil](../outputs/zqm003_popup_lot_fix_20261223/HASIL_UJI_POPUP_ZQM003_20261223.xlsx) · [UAT terisi](../outputs/zqm003_popup_lot_fix_20261223/UAT_ZQM003_TRS.xlsx) · screenshot di folder `gui/` |

## Hasil background

| Pemeriksaan | Hasil |
|---|---|
| DO sandbox | 192 (168 jalur biasa, 24 jalur ZQM003 karena memuat material tanpa mapping) |
| Popup / baris | 1.901 / 4.612, dicocokkan ke QALS, QAMV, QAMR, QASE: 0 salah |
| Rata-rata baris Ya = Value | 435 dari 435 |
| Rata-rata per grup JR | 1.875 cocok, 0 beda |
| Nilai ZQM002/ZQM003 terhadap program asli | 192 dari 192 DO identik |
| Data DEV, program di memori | 32 DO, 351 popup, 267 rata-rata cocok, nilai identik |

26 baris sibling lintas material hanya dicek lewat rata-rata grup, bukan per nama MIC.

## Hasil SAP GUI

48 popup di 15 DO diklik, isinya sesuai. Termasuk sel Insp. Lot kosong, klik setelah sort, sel biasa, baris tanpa mapping, log New Value, dan DO 294 roll. Layar ZQM002 DO 85004908 sama dengan ZQM003 (13 dari 13 MIC).

DO 85004907 adalah padanan keluhan PRD 85463721: MVTR 0.100 dan 0.350 = 0.23, lot ketiga "Tidak, Belum ada hasil barrier".

## Diperbaiki selama uji

1. Mapping kosong untuk roll alias (11 popup, DO 85004996 dan 85461242).
2. Baris Ya tanpa keterangan padahal nilainya dari sibling (DO 85003759 SAAASTTR).
3. Value 0 pada lot yang belum punya hasil sekarang dikosongkan.
4. Lot yang tidak ada dibedakan dari MIC yang tidak ada di lot.

## Temuan lama, belum diubah

1. **Banyak DO sekaligus, roll tanpa nomor roll.** DO 85004998 Thickness 12.28 bila sendiri, 25.12 bila bersama 85004997. Cache GT_TRACE_DATA memakai nomor mother roll sebagai kunci, dan nomor kosong dianggap sama. Ada 20 roll seperti ini di sandbox. Roll bernomor: 0 kejadian. Gejala sama di program asli.
2. **Filter Material pada DO alias.** DO 85461246 filter SREAII: Thickness 18.02, tanpa filter 18.00. Filter membuang 2 roll SRE1AI sebelum rata-rata.
3. **MIC kode dari sibling tampil 0.** DO 85003759 SRFCUNTR, sibling A1.
4. **Barrier jalur cadangan** memakai sibling di luar DO (DO 85461246 MVTR 0.19). Perlu konfirmasi QA.

## Belum teruji

- Barrier dengan hasil 0 yang sah dan barrier lintas material: tidak ada datanya di sandbox.
- Klik New Value yang kosong, kombinasi tanggal + DO, filter ALV dan pindah kolom.
- Multi-level converting hanya lewat data DEV di background.
