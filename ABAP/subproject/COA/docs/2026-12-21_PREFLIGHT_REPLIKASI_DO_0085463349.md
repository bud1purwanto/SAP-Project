# Preflight Replikasi DO 0085463349

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-21 |
| Modul | PP, QM, SD |
| Sumber | PRD AIX PRT 999 |
| Target | sandbox-new TRS 130 dan DEV AIX TRD 130 |
| Status | Pemeriksaan baca saja selesai. Data uji dan baseline ZQM002 belum dibuat. |

## Rantai PRD terverifikasi

| Tahap | Data | Sumber |
|---|---|---|
| Produksi JR | Order ZP01 `100007268521`, GR 101 `5006913803/2026`, JRATBI batch `0034280899`, plant 2000, sloc J042, 5.133,900 kg, tanggal 11 Nov | AUFK, MSEG, MKPF |
| Inspeksi JR | Lot Z02 `040001078434`, plan PL7.20J, hasil PATB* | QALS, QAMV, QAMR |
| Slitting | Order referensi ZPP2 `P21015504259` terhubung ke order gabungan ZCP2 `100007276676` lewat `AFPO-MILL_OC_AUFNR_U` | AUFK, AFPO |
| Konsumsi JR | GI 261 `4933100862/2026`, 1.887,700 kg dari JRATBI `0034280899`, tanggal 12 Nov | MSEG, MKPF |
| Produksi SR | GR 101 `5006915322/2026` pada order referensi, item 0004–0006, SRAPHI batch `0034278082`, `0034278083`, `0034278084`, sloc 2326, masing-masing 240,240 kg, tanggal 12 Nov | MSEG, MKPF |
| SD | SO ZDOR `0000122328`, item 000010, sold-to `1141000869`; DO ZDLF `0085463349`, batch split 900001–900003, sloc 2813, 720,720 kg total | VBAK, LIKP, LIPS |
| Pascadelivery | PGI `4933339878` tanggal 18 Des dan billing `0090418281` | LIKP, VBFA, VBUK |

Header `MKPF-BKTXT` pada GR SR dan GI JR sama, yaitu `100007276676`. GI `4933138347` pada order gabungan yang sama memakai BKTXT berbeda dan dikeluarkan oleh filter COA. Bukti ini melengkapi analisa awal yang hanya mencari GI pada order referensi. Lot untuk ketiga batch SR belum teridentifikasi lewat pencarian QALS per batch persis. Analisa awal mencatat SAPHSTTR tampil, sehingga sumbernya perlu divalidasi pada replika. Rincian hasil inspeksi JR ada di [analisa PRD](../outputs/zqm002_do85463349_prd_20261221/HASIL_ANALISA_DO85463349_PRD.md).

## Kondisi target

DO, SO, ketiga order PP, lot JR, empat batch, kedua material dan ekstensi plant 2000, customer, serta mapping SRAPHI belum ditemukan di kedua target. ZDLF memakai nomor internal RV_BELEG interval 18 dan field NUMKE kosong. Lot memakai interval 04 QLOSE yang internal.

| Target | NRLEVEL RV_BELEG 18 | NRLEVEL QLOSE 04 |
|---|---|---|
| sandbox-new TRS 130 | 0085004996 | 040000018799 |
| DEV AIX TRD 130 | 0085006316 | 040000021199 |

NRLEVEL adalah status interval saat dibaca. Buffer dapat membuat nomor transaksi berikutnya berbeda. Pemeriksaan CVERS untuk TDMS/CNV dan pencarian nama FM salin terkait belum menemukan alat untuk salin selektif dengan nomor PRD.

## Jalur replikasi dan verifikasi

- Nomor persis memerlukan mekanisme salin data selektif yang disetujui Basis dan mempertahankan relasi dokumen serta ID internal. Lingkupnya meliputi master material/customer, klasifikasi batch, plan QM, mapping, PP/MM/SD, dan dependensi PGI/billing. Metode salin dan dependensinya belum terverifikasi.
- Jika nomor internal baru disetujui, siapkan master uji, pertahankan nomor batch bila konfigurasi mengizinkan, jalankan JR GR dan hasil inspeksi, slitting dan order gabungan, GI/GR dengan BKTXT yang cocok, perpindahan ke sloc kirim, SO dan DO dengan batch split, lalu PGI/billing sesuai alur sumber. Validasi dengan transaksi/BAPI standar.
- Verifikasi akhir pada masing-masing target mencakup rantai tiga batch ke lot JR, 10 MIC PAPH* di mapping dan 10 padanan PATB* di lot, serta keluaran as-is ZQM002 sebelum enhancement. Status uji saat ini NOT RUN.

Risiko data mencakup benturan nomor, stok, pencatatan FI, dan keluaran pengiriman/billing. Belum ada posting, perubahan number range, perubahan program atau write SAP.
