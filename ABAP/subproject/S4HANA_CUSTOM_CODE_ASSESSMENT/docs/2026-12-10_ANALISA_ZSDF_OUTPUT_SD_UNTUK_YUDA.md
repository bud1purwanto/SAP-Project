# Analisa: Program/Form Output SD ZSDF_* vs Scope Custom Code PoC

Tanggal: 10 Des 2026. Pemicu: pertanyaan Pak Yuda (tim PoC), file `FORM_OUTPUT_ZSDF_UNTUK_WILLIAM_BUDI.md`.
Pertanyaan tim PoC: 17 baris TNAPR Z di TRP menunjuk 8 objek ZSDF_* (cetak SO, delivery, faktur). Objek-objek itu belum ada di ADB 130. Apakah masuk scope custom code PoC?

## 1. Daftar custom code PoC (catatan kita)

### a. Fase 1, disetujui Baginda 26 Nov (timeframe 30 Nov–30 Des, belum sign-off manager)
| No | T-code | Program | Modul | Isi pekerjaan |
|---|---|---|---|---|
| 1 | ZPP005 | ZPPC_UP_BOM | PP | Upload BOM (BDC CS01) |
| 2 | ZQM014 | ZQMI_DEL_INS_LIST | QM | VBUK/VBUP diganti |
| 3 | ZSD008 | ZSDI_SOTOSO | SD | VBUK/VBUP + baca stok |
| 4 | ZMM056 | ZMM_GRN_PO | MM | MKPF/MSEG → MATDOC, Native SQL |
| 5 | ZFI103 | ZFIF_KWITANSI_PENJUALAN | FI | KONV → PRCD_ELEMENTS, BSID/BSAD, BP/CVI |

Sumber: `docs/Timeframe_Konversi_S4_Fase1_v1.xlsx`.

### b. Di luar Fase 1, dikerjakan atas permintaan per gelombang PoC
| Objek | Kebutuhan | Status |
|---|---|---|
| ZPP001 / ZPPI_SR_PROCESS (+ varian) | W4 slitting | Rencana port + estimasi 7 Des, draft (`2026-12-07_RENCANA_PORT_ZPP001_ZPPI_SR_PROCESS.md`) |
| ZRGGBS000 / substitution ZTR01 | M20 CO-PA, W3 billing ZDIN | Analisa selesai 7 Des |
| ZMMI_PO_EMAIL, ZQMI_BARRIER_APPROVAL, ZPPI_JR_EXEC | Program uji tool konversi ZS4CCA | Uji tool, bukan deliverable PoC |

### c. Kandidat (belum scope)
File Alfa 24 Nov memuat 54 T-code Z dari blueprint BS1–BS36 (39 program Z). Hanya 5 program di atas yang masuk Fase 1. Sisanya menunggu keputusan Fase 2.

## 2. Posisi ZSDF_* output SD
- **8 objek ZSDF_* (TNAPR/NACE) tidak ada di daftar mana pun di atas.** Inventaris Alfa disusun per T-code. Langkah cetak di blueprint memakai T-code standar (Print Invoice VF02/VF03, Print Surat Jalan VT02N/VT03N), jadi tercatat "Pendamping" (standar). Program/form output di balik NACE tidak ikut terinventaris.
- Satu-satunya program cetak SD yang tercatat: **ZSD003 = ZSDF_FAKTUR_PAJAK** (BS24, BS25). Program ini report mandiri (ALV + cetak Smartforms `ZSDF_FAKTUR_PAJAK`, `_NR`, `_NCN`, `_NRE`), bukan print program NACE. Statusnya kandidat, **tidak masuk Fase 1**.
- Blueprint tetap butuh cetak invoice dan surat jalan di banyak skenario (mis. BS3, BS10, BS22, BS23). Untuk uji alur PoC, form standar cukup. Form Z baru wajib saat uji dokumen keluaran dengan key user.

## 3. Usulan jawaban
1. ZSDF_* output SD **tidak masuk scope custom code PoC Fase 1**.
2. Untuk PoC, setuju pakai **form standar SAP** dulu (mis. RVADOR01 untuk SO, LE_SHP_DELNOTE untuk delivery, RVADIN01/LB_BIL_INVOICE untuk billing). TNAPR Z boleh tidak dimuat. Output type Z boleh dibuat dengan program/form standar.
3. 8 objek ZSDF_* (+ ZSD003) dicatat sebagai kandidat **Fase 2**. Estimasi diberikan setelah daftar objek dan jenis form (SAPscript/Smartforms/Adobe) dikonfirmasi.

## 4. Hasil cek TNAPR Production AIX (PRT 999, read-only, 10 Des)
| Output type | App | Objek | Jenis | Smartform yang dipanggil | Baris | Tabel Z | Isu S/4 |
|---|---|---|---|---|---|---|---|
| ZD00, ZE00 | V3 Billing | ZSDF_INV_LOCAL | Print program | ZSDF_INV_LOCL | ±3.500 | ZCONV_FLW, ZMAP_TYPE, ZNAST, ZSIGN | KONV |
| ZUNS | V3 Billing | ZSDF_INV_LOCAL_UNS | Print program | ZSDF_INV_LOCL (via TNAPR-SFORM, ada juga ZSDF_INV_LOCL_UNS) | ±3.350 | ZCONV_FLW, ZNAST, ZSIGN | KONV |
| ZSJW | V2 Delivery | ZSDF_SURAT_JALAN | Print program | ZSDF_SJ_NEW, _NEW_UNS, _TTAE | ±3.300 | ZBOARDR, ZCONV_FLW, ZCORER, ZMAPP_RTP, ZNAST, ZPALLETR | VBUK |
| ZSJN | V7 Shipment | ZSDF_SURAT_JALAN | (sama) | | | | |
| ZUNS | V7 Shipment | ZSDF_SURAT_JALAN_UNS | Print program | ZSDF_SJ_NEW, ZSDF_SJ_TTAE | ±2.500 | ZBOARDR, ZCORER, ZMAPP_RTP, ZNAST, ZPALLETR | VBUK |
| ZSHL, ZTT | V7 Shipment | ZSDF_SHIPMENTLIST_AND_TT | Print program | ZSDF_SHIPMENTLIST_AND_TT (+ style) | ±670 | ZNAST | – |
| ZQUO | V1 Quotation | ZSDF_QUOTATION_PRINT | Print program | ZSDF_QUOTATION_PRINT | ±730 | ZMAP_TYPE | KONV |
| ZIM1 | ME Inventory | ZSDF_SJ_MB90 | Print program | ZSDF_SJ_ZIM1 | ±1.100 | ZNAST | MKPF/MSEG |
| ZIM1 | ME | ZSDF_DO_NEW | Isian FONAM (SAPscript) | – | – | – | Objek tidak ada di PRD (TADIR/STXH kosong), program memakai Smartforms |

Catatan:
- Semua 8 objek cocok dengan angka tim PoC. Objek riil = 7 print program + 1 isian form yang tidak ada.
- Semua print program dan Smartforms ada di paket ZTRD. **ADB: 0 objek ZSDF_***.
- Tabel Z pendukung di ADB: ZMAP_TYPE dan ZCORER ada. ZCONV_FLW, ZNAST, ZSIGN, ZBOARDR, ZMAPP_RTP, ZPALLETR belum ada.
- Total ±15 ribu baris ABAP + 9 Smartforms + 1 style. Ini bukan pekerjaan kecil.
- Pemakaian NAST per output type tidak dicek, untuk menghindari full scan NAST di PRD.

## 5. Dampak ke PoC Mbak Alfa (Integration Testing All DEV 130, BS1–BS36)
| Langkah cetak di skenario | T-code | Jumlah BS | Output type → objek | Status |
|---|---|---|---|---|
| Print Invoice | VF02/VF03 | 20 (BS3–8, 10–16, 22, 27–32) | ZD00/ZE00/ZUNS → ZSDF_INV_LOCAL(_UNS) | Butuh ZSDF, belum ada di ADB |
| Print Surat Jalan | VT02N/VT03N | 18 (BS3, 4, 6–8, 10, 11, 13–16, 22, 23, 27, 28, 30–32) | ZSJN/ZUNS (V7) → ZSDF_SURAT_JALAN(_UNS); ZSHL/ZTT shipment list | Butuh ZSDF, belum ada di ADB |
| Create Export Quotation | VA21 | 3 (BS6, 13, 30) | ZQUO → ZSDF_QUOTATION_PRINT | Cetak tidak tertulis di skenario; opsional |
| Print Credit Memo / Faktur Pajak | ZSD003 | 2 (BS24, 25) | Report mandiri, SF ZSDF_FAKTUR_PAJAK* | Kandidat, bukan Fase 1, belum ada di ADB |
| Print Kwitansi | ZFI103 | 15 | SF ZFIF_KWITANSI_PENJUALAN(_TS) | Fase 1 |
| Print Surat Jalan scrap | ZPP_RS | 3 (BS5, 12, 29) | SF ZPPF_REC_MAT_BY_PROD / ZPPF_TIMBANG_SCRAP (bukan ZSDF) | Kandidat |
| (MB90 / ZIM1) | – | 0 | ZSDF_SJ_MB90 | Tidak dipakai di skenario Alfa |

Kesimpulan: alur PoC Alfa tetap bisa jalan dengan form standar, karena langkah cetak hanya memicu output, bukan bagian posting. Yang belum bisa diuji adalah tampilan invoice dan surat jalan Z (±20 skenario). Kalau PoC Alfa menuntut cetak sesuai format Z, prioritasnya 2 keluarga program: ZSDF_INV_LOCAL(_UNS) + SF ZSDF_INV_LOCL(_UNS), dan ZSDF_SURAT_JALAN(_UNS) + ZSDF_GLOBAL + SF ZSDF_SJ_NEW/_UNS/_TTAE, beserta tabel ZNAST, ZCONV_FLW, ZSIGN, ZBOARDR, ZMAPP_RTP, ZPALLETR. ZQUO, ZSHL/ZTT, dan ZIM1 bisa ditunda.

## 6. Keputusan
- Keputusan scope tetap di Baginda/manager. Dokumen ini hanya usulan.
