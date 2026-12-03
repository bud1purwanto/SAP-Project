# Status QA environment COA (3 Des 2026 pagi)

Dicek langsung ke QA (TRQ client 320) lewat RFC_READ_TABLE, baca saja. Menggantikan `STATUS_QA_COA_20261202.md`.

## 1. Transport: 4/4 CR di QA ✅
| No | CR | Isi | Di QA |
|:-:|---|---|---|
| 1 | TRDK924965 | Barrier (ZQMI_PENDING_BARRIER, ZQM004) | 1 Des 14:09 |
| 2 | TRDK924967 | 7 tabel COA | 1 Des 15:38 |
| 3 | TRDK924969 | Program mapping, ZQM001A/ZQM001B, ZMAP_GLOBAL | 1 Des 16:47 |
| 4 | TRDK924626 | ZQMI_COA + include, ZQM002/ZQM003, Smart Form, variant, revisi barrier | 2 Des 13:08 |

Tidak ada CR COA lain yang masuk QA setelah 2 Des.

## 2. Objek di QA ✅
| Objek | Status |
|---|---|
| Program ZQMI_COA + TOP/F01/F02/ALV, ZQMI_PENDING_BARRIER | versi 2 Des |
| Program ZMAP_COA, ZMAP_COA_MIC, ZMAP_COA_BATCH, ZMAP_GLOBAL | versi 1 Des |
| Tcode + teks | ZQM001A, ZQM001B, ZQM002, ZQM003, ZQM004 sesuai BP Step; ZQM001 lama tidak ada |
| Title GUI | T0100 `Print Certificate of Analysis && Batch List`, MAIN101–103 Mapping COA |
| Smart Form | ZQMF_COA, ZQMF_COA_EXPORT |
| Tabel | 7 tabel COA aktif + ZLOG_BARRIER |
| Variant | ZQMI_COA REPORT, ZQMI_PENDING_BARRIER PENDING |

Uji GUI tcode 2 Des (user TRST-ABAP, baca saja): ZQM001A, ZQM001B, ZQM002, ZQM003, ZQM004 semua OK (`outputs/gui_test_qa_tcode_20261202/`). Catatan: judul layar ZQM003 masih "Print Certificate of Analysis & Batch List".

## 3. Data UAT di QA ✅
### Mapping (dari Excel, data uji, dikurangi untuk skenario UAT)
| Tabel | Isi sekarang | Catatan |
|---|---|---|
| ZMAP_COA | 2.837 baris | Load 2 Des 2.845, plus tambahan SRAACI/SRAANI/SRCBUX (sesi data uji). Sebagian dihapus untuk uji input (backup `outputs/ZMAP_COA_QA_TRQ320_SRALNI_SRALZI_backup_20261202.json`). 2 baris diubah TRST-AISYAH |
| Batch List kolom | 32 baris: DOM-G, DOM-01, EXP-G, EXP-01 | DOM-02 dihapus untuk uji input UAT (backup `outputs/BACKUP_ZQM001B_BATCH_HEADER_QA_TRQ320_20261202.md`) |
| Batch List customer | 39 | 5 customer dihapus (backup idem) |
| Header export kolom | 44 baris, 7 group | EXP-LC, EXP-LIF, EXP-PART, EXP-RAW dihapus untuk uji input (backup idem) |
| Header export customer | 10 | |

QA cukup data uji, PRD wajib mapping penuh.

### DO uji (QA, belum PGI)
| DO | Skenario | Dibuat |
|---|---|---|
| 0085051549–583 (18 DO) | L-QM01–10, ML-QM01–03, AL-STRUKTUR/MIXED/VALUE2, TTA-Z3, TTA-CONV, SRWCNI | 26 Nov |
| 0085051584–587 | Export CN, VN, TH, TR | 27 Nov |
| 0085051588 | Alias 2 type film → 1 alias (PLE-22, SRAACI) | 2 Des |
| 0085051589 | Export (dibuat TRST-ALDI) | 2 Des |
| 0085051590 | Alias 2 type film PLE-18 (SRAAAI + SRAANI; MIC & plan SRAANI disalin dari PRD) | 2 Des |
| 0085051591 | TTA outsource (SRCBUX, lot TTA 040000137937) | 2 Des |
| 0085051592 | TTA converting non-X (SREYAI) | 2 Des |
| 0085051593 | Outsource non-TTA ML-QM04 (SREZKI ← SRVLCX) | 2 Des |

Uji performa ZQM002 2 Des (23 skenario): 19 OK, rata-rata 0,46 detik, maksimal 2,46 detik. 4 skenario gagal karena data QA (L-QM07/08, ML-QM04 DO 572, TTA-Z3 DO 583, SRWCNI); ML-QM04 dan TTA sudah diganti DO 0085051591–593 (`outputs/gui_perf_qa_zqm002_20261202/`). Detail data: `docs/DATA_UJI_QA_*_20261202.md`.

Aktivitas user:
- ZLOG_COA berisi 10 baris edit New Value ZQM003 oleh TRST-AISYAH, untuk DO 0085051571, 582, dan 592.
- ZLOG_PRT_COA berisi 0 baris, artinya belum ada cetak ZQM002 di QA.
- ZLOG_BARRIER tidak punya entri baru sejak 1 Des.

## 4. Role QA: dibuat Basis 3 Des 07:51–08:10 ⚠️
Acuan: email Aisyah ke SAP-BASIS 2 Des 13:23 "SAP Enhancement Streamlined COA" (tiket ITSM 20350), lampiran:
- 01 Design Role ZQM001A/B/002/003
- 02 Design Role ZQM004
- 03 Design Change Role (hapus ZQM002)

| Design (Aisyah) | Di QA | Status |
|---|---|---|
| ZTS_QM_COA, copy ZTS_QM_DELIVERY_KR_1, S_TCODE ZQM001A/B/002/003 | Role ada (T-TQ031533), S_TCODE ZQM001A, ZQM001B, ZQM002, ZQM003 | ✅ |
| Assign ZTS_QM_COA: QAK_CRD01, QAK_CRD02, QAK_05, QAK_02, QAW_02 | 5 user sama | ✅ |
| ZTS_QM_BARRIER_INSPECTION, copy ZTS_QM_W_LABORAT_KR_1, S_TCODE **ZQM004P → ZQM004** | Role ada (T-TQ031534), tapi S_TCODE dan menu masih **ZQM004P** (Slit Roll Inspection) | ❌ tcode belum diganti |
| Assign BARRIER: QAK_CRD01, QAK_07, QAK_12 | 3 user sama | ✅ |
| Hapus ZQM002 dari ZTS_QM_COORDINATOR_1 | sudah dihapus (08:10) | ✅ |
| Hapus ZQM002 dari ZTS_QM_DELIVERY_KR_1, ZTS_QM_DELIVERY_WR_1, ZTS_QM_REP_COORDINATOR | ZQM002 masih ada | ❌ belum |

Akibatnya:
- **Tidak ada user QA yang bisa membuka ZQM004.** QAK_07, QAK_12, dan QAK_CRD01 tidak punya ZQM004 dari role lain.
- Cancel UD tidak perlu role tambahan. ZQM004 memanggil QA12 di dalam program, dan QA12 dicek lewat Q_TCODE. Ketiga user sudah punya Q_TCODE QA12 dari role laborat/coordinator.
- Tidak termasuk design Aisyah, hanya catatan: ZTA_QM_COORDINATOR_1, ZTA_QM_DELIVERY_KR_1, dan ZUN_QM_COORDINATOR_1 juga masih memberi ZQM002.

## 5. Perlu tindakan
1. **Basis (tiket 20350):** di ZTS_QM_BARRIER_INSPECTION, ganti S_TCODE/menu ZQM004P → **ZQM004** sesuai design 02, lalu generate dan user compare.
2. **Basis (tiket 20350):** hapus ZQM002 dari ZTS_QM_DELIVERY_KR_1, ZTS_QM_DELIVERY_WR_1, ZTS_QM_REP_COORDINATOR sesuai design 03.
3. Judul layar ZQM003 masih judul Print (dari uji GUI 2 Des), cek di F01 per tcode.
4. UAT oleh user QA: ZQM001A/B, ZQM002 cetak (belum ada log cetak), ZQM003, ZQM004 (setelah poin 1).
5. ZQM003 New Value bocor antar DO (smoke test 3 Des): patch kunci lengkap ZLOG_COA sudah di sandbox-new dan regresinya OK. **Selesai di QA**: CR TRDK924971 sudah diimport, regresi dan uji GUI OK. PRD setelah CR 4.
6. PRD: import CR 1→2→3→4, buat role yang sama (setelah perbaikan), isi mapping penuh.
