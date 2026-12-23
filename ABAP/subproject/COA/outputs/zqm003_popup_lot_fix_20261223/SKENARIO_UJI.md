# Skenario uji popup Insp. Lot ZQM003 (23 Des 2026)
Versi final: `v2/ZQMI_COA_F01_v2.abap` (8.527 baris) dan `v2/ZQMI_COA_ALV_v2.abap` (1.534 baris). Terpasang di sandbox-new, DEV/QA/PRD belum. [Hasil uji final](../../docs/2026-12-23_HASIL_UJI_POPUP_ZQM003_SANDBOX.md). Angka di bawah dari v1.

## Uji program (selesai)
- 87 DO (DEV 32 lewat pool sementara, sandbox-new 55; berisi data 32 + 9): semua kolom ZQM002/ZQM003 identik sebelum dan sesudah.
- Rata-rata baris "Ya" = Value: 352 MIC cocok, 0 beda. Rata-rata Hasil Lot per grup = Value grup: 496 cocok, 0 beda.
- Sandbox-new live: 9 DO berisi data identik, syntax RC 0, inaktif 0.
- Ulangi: `regress_popup.mjs`, `cek_popup.py`, `cek_grup.py`.

## Uji layar di DEV (NOT RUN, setelah deploy)
Jalankan ZQM003, isi Nomor ODO, F8, klik Insp. Lot pada baris MIC.

| No | DO | MIC | Hasil yang diharapkan |
|---|---|---|---|
| 1 | 0085006241 | SEWEMVTR | Lot 50000014210 = 0.010 Ya, 50000014215 = 0.100 Ya, 50000014209 Tidak "Belum ada hasil barrier". Value 0.06 |
| 2 | 0085006241 | SEWEO2TR | 0.010 Ya, 0.160 Ya, 50000014209 Tidak. Value 0.09 |
| 3 | 0085006242 | SVC2HZ00 | Lot 50000014217 muncul sebagai "Sibling", Hasil Lot 6.1. Value 5.85 |
| 4 | 0085006235 | PAABTH00 | Hasil Lot kosong, keterangan "Nilai dari lot JR sebelumnya 40000020752". Value 19.58 |
| 5 | 0085461246 | SEAIODMZ | Value 2.67. Dua roll berketerangan "juga grup lot 50001568885" |
| 6 | DO 1-5 | semua | Value ZQM003 = ZQM002, sama dengan sebelum deploy |

Di PRD nanti: DO 0085463721, MVTR 0.242 dan 0.201 (Value 0.22), O2TR 0.171 dan 0.258 (rata-rata mentah 0.2145).

## Review independen 23 Des 2026 — WARN

Jalankan `python3 review_lot.py` tanpa -O di direktori ini. Input berupa hasil harness tersimpan, `review_dev.json` (QAMV, QASE, QAMR DEV dibaca ulang per maksimal 3 lot), dan snapshot PRD. Tidak menjalankan transaksi SAP.

- Output sebelum blok popup sama untuk 87 pasangan sistem/DO, 41 berisi data. Dari 9 hasil live sandbox, 8 identik byte per byte dengan patch. DO 85461246 berbeda tanda baca keterangan dan hash kolom terkait. Setelah normalisasi keterangan, baris popup sama. Hasil utama sama tanpa normalisasi.
- 458 kombinasi sistem/DO/material/MIC. 352 cocok dalam toleransi cek_popup.py, 106 Value nol tanpa Ya. Cek grup lama memakai toleransi, 496 cocok termasuk 41 multi-lot, 2 kode dilewati. Kecocokan rata-rata saja tidak mendeteksi lot tertukar.
- DEV 85006241 dan 85006279, 16 baris MVTR/O2TR. Validasi lot, hasil cycle terakhir valid 3 desimal, keterangan dan Ya/Tidak. 14 Ya dan 2 Tidak. DO kedua punya 5 lot per MIC, Value keduanya 0.07.
- DEV 85461246 SREAII, 46 baris MVTR/O2TR. Dua lot SRE1AI memakai SE1A. Tidak ada cycle di 22 lot pada baris DO. Sibling 50001577600 di luar DO menyumbang rata-rata QAMR 0.188 dan 13.257, Value 0.19 dan 13.26. Cycle terakhir sibling 0.166 dan 13.204 tidak dipakai. Jalur cadangan sudah ada sebelum patch. Perlu konfirmasi bisnis jika hanya cycle dalam DO yang boleh dipakai.
- PRD 85463721 hanya referensi 8 lot dari kasus awal. Pastikan tepat lot 50001581730 dan 50001581769 Ya, enam lainnya Tidak dan kosong. Rata-rata mentah berbeda dari format tampilan. Belum menguji patch langsung pada DO ini.
- NOT RUN GUI, preview cetak, multi-DO dalam satu eksekusi, override manual, pasangan WVTR/OTR, hasil valid nol, serta penelusuran independen seluruh sumber JR. Uji di DEV sesudah deploy. Buka popup berurutan setelah sort/filter, lalu bandingkan Value dengan preview ZQM002 tanpa menyimpan perubahan. Jalankan 85006241 dan 85006279 bersama dan terpisah untuk mendeteksi sumber tertukar.
