# Cek popup Lot Value ZQM003 PRD, DO 85463721, SEWBMVTR (23 Des 2026)
Baca saja di PRD. Data: `data_prd.txt`. Source aktif PRD: `ZQMI_COA_F01_PRD.abap`, `ZQMI_COA_ALV_PRD.abap`.

- Value 0.22 benar: FORM GET_BAR_AVG = rata-rata cycle terakhir QASE semua lot Z04 di DO = (0.242 lot 50001581730 + 0.201 lot 50001581769) / 2 = 0.2215.
- Rincian popup salah: 0.22 ditempel ke semua lot. Lot sumber (730, 769) tertulis "Tidak", lot tanpa hasil (685, 686, 731, 770) tertulis "Ya".
- Penyebab: GT_AVGLOT diisi dengan kunci grup JR (GET_AVG_KEY), padahal nilai barrier dihitung per DO oleh GET_BAR_AVG.
- Dampak: hanya tampilan popup, untuk MIC MVTR/WVTR/OTR/O2TR. Belum diperbaiki.

## MIC selain barrier (data: `data_nonbarrier_prd.txt`)
- SR Converting (STMZ, STUZ, ODMZ): Ya/Tidak dan keterangan sesuai perhitungan. Value = rata-rata grup JR, bukan hasil lot itu sendiri. Lot sibling di luar DO ikut dihitung tetapi tidak tampil.
- ODMZ hitung ulang (grup dari nomor roll): JR 089 = 3.1921, JR 090 = 3.1852, JR 091 = 3.1782, rata-rata 3.1852.
- JR: bila lot sendiri kosong, nilai diambil dari lot JR sebelumnya (GET_JR_PREV_LOT), tetapi popup tidak menyebut lot sumbernya. Temuan dari kode, belum diuji dengan DO.
- Konfirmasi user: nilai popup MVTR harus 0.242 dan 0.201. O2TR cycle terakhir: 0.171 (730) dan 0.258 (769), rata-rata 0.2145.
