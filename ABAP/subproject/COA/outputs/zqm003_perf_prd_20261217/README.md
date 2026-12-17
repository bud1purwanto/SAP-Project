# ZQM003 rentang Delivery Date – cek performa PRD (17 Des 2026)

- Uji waktu lewat pool sementara di PRD **ditolak sistem** (`RFC_ABAP_INSTALL_AND_RUN` → TK729 "Changes to Repository objects are not permitted in this client"). Tidak ada program yang terpasang di PRD.
- Volume dibaca dengan RFC_READ_TABLE (baca saja): `vol.mjs` (LIKP per hari 1 Nov–17 Des), `vol2.mjs` (LIPS batch + ZMAP_COA untuk 13, 15, 16 Des), hasil `vol2_out.txt`.

| Tanggal (ERDAT) | DO semua tipe | DO material bermapping | Batch unik bermapping | Material SR/SS tanpa mapping |
|---|--:|--:|--:|--:|
| 13 Des (Minggu) | 40 | 26 | 283 | 5 |
| 15 Des | 243 | 190 | 8.867 | 15 |
| 16 Des | 236 | 167 | 2.066 | 35 |

- Setiap hari ada material SR/SS tanpa mapping, jadi ZQM003 PRD saat ini (masih STOP) berhenti untuk rentang tanggal apa pun.
- Waktu belum terukur di PRD; perlu run ZQM003 asli di SAP GUI PRD (login user).

## Pemakaian & dump PRD (1–17 Des 2026, baca saja)

- `snap.mjs`: SNAP sejak 1 Des = 1.002 dump, **0 dari ZQMI_COA** (TIME_OUT 2 dari ZPPI_SR_PROCESS; memori dari program lain).
- `usage.mjs` (ST03N `SWNC_COLLECTOR_GET_AGGREGATES`, bulan Des): ZQM003 dipakai ringan, total 195 dialog step ±890 dtk (QAK_CRD02 69 step 612 dtk, TRST-FUNCT06 12 step 195 dtk, TRSTDEV 86 step 45 dtk, QAK_05 17 step 36 dtk, QAW_02 9 step). Tidak ada ZQM003 di hitlist response time.
- Kenapa sekarang aman tanpa batas: rentang tanggal di PRD hampir selalu kena material tanpa mapping → ZQM003 STOP lebih dulu, jadi rentang panjang belum pernah benar-benar diproses penuh. Setelah patch baris tanpa mapping, rentang panjang akan diproses sampai habis.
