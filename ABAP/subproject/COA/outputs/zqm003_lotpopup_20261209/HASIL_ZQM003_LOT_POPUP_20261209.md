# ZQM003: popup lot penyusun Value (Insp. Lot hotspot) — 9 Des 2026

## Perubahan (sandbox-new, belum DEV, belum commit ABAP Git)
- ZQMI_COA_F01: tabel global GT_AVGLOT diisi di blok rata-rata GET_DATA (lot unik per DO + material COA + MIC, ikut/tidak, lot kunci grup JR, jumlah roll DO). Tidak mengubah perhitungan.
- ZQMI_COA_ALV: kolom Insp. Lot jadi hotspot; FORM RPT_SHOW_LOT menampilkan popup:
  Insp. Lot | Insp. Type | Material Lot | Batch Lot | Batch DO | Jumlah Roll DO | Value | Ikut Rata-rata | Keterangan | Mapping for Get Insp. | Sumber Mapping (Customer/Umum).
  Judul: "Lot Value DO <DO> - <MIC> = <Value ZQM003>".
- Keterangan: "Belum ada hasil", "MIC tidak ada di lot tahap mapping", "Satu grup JR, sudah dihitung lewat lot X", "Nilai = rata-rata SR sibling satu JR".
- Mapping dibaca dari ZMAP_COA: mapping customer dulu; customer yang punya mapping aktif tidak jatuh ke umum (aturan CUS_MAP_ON).

## Verifikasi
- Syntax inline sandbox-new RC 0 (uji negatif terdeteksi), setelah push SYNTAX_CHECK_SUCCESS, readback 0 diff.
- Harness 25 DO regresi (DEV data, program DEV tidak diubah): ZQM002 IT_DATA identik 25/25, ZQM003 IT_ALVR identik 25/25.
- 271 baris ZQM002: rata-rata lot "Ikut" = Value (toleransi pembulatan desimal MIC) 271/271.
- Kategori lot popup: 340 Ya, 6 Ya (rata-rata SR sibling), 53 belum ada hasil, 61 MIC tak ada di lot, 6 satu grup JR.
- GUI :121 sandbox DO 85003766 MIC SAABSTTR: popup 3 lot ikut (40, 40, 39) → 40, cocok (screenshot s2_alv, s3_popup).
- Catatan: setelah popup tampil, GUI Java :121 berhenti repaint (input tidak direspons); klik Last Printed By setelah perubahan belum teruji di GUI.

## File
- ZQMI_COA_F01_sbx_new.abap, ZQMI_COA_ALV_sbx_new.abap (base: *_sbx_base.abap = DEV saat ini)
- h_base.abap / h_new.abap, base.txt / new.txt, runner_*.abap

## Uji GUI DEV :120 (setelah deploy user, F01/ALV DEV = patch)
| DO | MIC | Value | Lot popup | Hasil |
|---|---|---|---|---|
| 85006279 | SVLCTSMD | 16.15 | 14329 13.30, 14330 18.45, 14331 16.70 (SR Base Film) | OK |
| 85006279 | PEC7FDCD | 0.470 | 4 lot JR Converting Ya, 21118 Belum ada hasil | OK |
| 85006279 | SEC7MVTR | 0.07 | 5 lot SR Converting | OK |
| 85006241 | SEWEODMZ | 3.14 | 14210 Ya (rata-rata SR sibling), 14215 Ya, 14209 Tidak (grup JR lewat 14210) | OK |
| 85006277 | PACBTSMD | 15.81 | 2 lot JR Base Film Ya, 21077 Belum ada hasil | OK |
| 85006277 | Last Printed By | - | Log Print COA 6 baris | OK |
- Jumlah Roll DO di GUI benar (6279: 2+4+4 = 10 roll); angka dobel di harness = artefak runner.
- Popup tutup normal di :120 (masalah repaint hanya di :121).
- Excel: HASIL_UJI_POPUP_LOT_DEV_20261209.xlsx
