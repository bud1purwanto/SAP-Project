# Checklist go-live COA: cek realtime (3 Des 2026)

Dicek langsung ke DEV (130), QA (TRQ 320), dan PRD (999) lewat RFC baca saja, plus isi folder `subproject/COA`.
Legenda: ✅ sudah · ⚠️ sebagian · ❌ belum · ❓ tidak bisa dicek dari SAP/repo (konfirmasi tim)

## A. Sebelum go-live
| No | Item | Status | Bukti / catatan |
|:-:|---|:-:|---|
| 1 | Sign-off UAT/EUT dari QA | ❓ | Tidak ada dokumen sign-off di repo. Aktivitas UAT di QA: ZLOG_COA 10 edit (Aisyah); ZLOG_PRT_COA 0 (belum ada cetak ZQM002); ZLOG_BARRIER tidak ada entri baru |
| 2 | Daftar isu UAT dan keputusannya | ❌ | Belum ada log isu UAT |
| 3 | Approval go-live (CAB/PM) + jadwal import PRD | ❓ | Rencana awal Kamis 3 Des; PRD belum menerima CR |
| 4 | Versi DEV = versi QA (tidak ada perubahan setelah UAT) | ✅ | Source 10 program identik DEV vs QA (hash sama); tidak ada request DEV terbuka berisi objek COA, kecuali piece list Basis TRD_P00023 (ZMAP_GLOBAL) |
| 5 | Patch sandbox sudah ikut DEV/QA | ✅ | Cek 3 Des: source sandbox-new = DEV = QA (9 program, 0 selisih). Patch ZQM003 New Value lot wakil (ZQMI_COA_ALV, kasus DO 6272) dan AutoFit Batch List (ZQMI_COA_F01) sudah ada di DEV dan QA, jadi ikut CR 4 ke PRD |
| 6 | Judul layar ZQM003 | ⚠️ | Kode F01 (AT SELECTION-SCREEN OUTPUT) set SY-TITLE 'Report COA' untuk ZQM003, tapi uji GUI QA 2 Des 13:38 (setelah CR 4 masuk 13:08) tetap tampil "Print Certificate of Analysis & Batch List" di layar seleksi dan ALV (`outputs/gui_test_qa_tcode_20261202/screenshots/10_zqm003_sel.png`, `11_zqm003_do549.png`). Kosmetik; perbaikan butuh CR baru |
| 7 | 4 CR siap import PRD (urutan 1→2→3→4), plus CR 5 TRDK924971 (fix ZQM003 New Value) | ✅/❌ | Keempat CR sudah released di DEV dan ada di QA. Di PRD belum ada satu pun (E070 PRD kosong) |
| 8 | Role QA sesuai design Aisyah | ⚠️ | ZTS_QM_COA ✅. ZTS_QM_BARRIER_INSPECTION masih ZQM004P (harus ZQM004). ZQM002 belum dihapus dari ZTS_QM_DELIVERY_KR_1/WR_1 dan ZTS_QM_REP_COORDINATOR |
| 9 | Role PRD | ❌ | ZTS_QM_COA dan ZTS_QM_BARRIER_INSPECTION belum ada di PRD (juga tidak ada di DEV, karena dibuat langsung di QA, jadi perlu dibuat atau ditransport terpisah oleh Basis). ZQM002 di PRD masih di 7 role lama |
| 10 | File mapping final dikonfirmasi tim QA | ⚠️ | Dipakai `qa_load.json` (Excel 2 Des). Pilihan yang dibuat IT perlu konfirmasi QA: 14 kunci ganda (Gloss 20° pakai ASTM D 2457, SRGJGI SGJGSTCD), 41 Mismatch pakai "Mapping Seharusnya", EXP-01 pakai LENGTH_OF_SPLICE, Induksarana 1141000119, EXP-RAW hanya 1141100082 |
| 11 | Validasi mapping vs master PRD | ✅ | **7.198/7.208 lolos** (validasi = upload ZQM001A). 10 gagal, lihat bagian D. Batch List: 1 customer berflag hapus di PRD (1141100083 UPM Raflatac PTY), tidak bisa dipilih di ZQM001B. Header: 16/16 OK |
| 12 | Siapa yang upload mapping PRD | ❓ | Keputusan 30 Nov: awal dipegang IT, file dari user. User upload belum ditentukan |
| 13 | Backup Smart Form ZQMF_COA PRD (XML) | ❌ | Belum ada backup XML PRD. ZQMF_COA PRD masih versi 2019 |
| 14 | Prosedur rollback | ✅ | `KEBUTUHAN_RILIS_PRD_COA_20261130.md` §10 (ZQM002 → ZQMI_CERTIFICATE) |
| 15 | Pengumuman ke user + manual/quick guide | ⚠️ | Ada materi EUT/UAT v2 (27 Nov) dan Cutover Strategy (30 Nov). Pengumuman go-live dan quick guide per tcode tidak ada di repo |
| 16 | Dokumen rilis diperbarui | ❌ | `KEBUTUHAN_RILIS_PRD_COA_20261130.md` usang (1 TR, ZQM001, INDX) |

### Smoke test QA 3 Des (sesi TRST-BUDI)
ZQM001A, ZQM001B, ZQM002 (DO domestik + export), dan ZQM004 OK. **ZQM003 GAGAL (pagi), sudah diperbaiki**: New Value bocor antar DO, karena baca ZLOG_COA tanpa VBELN (DO 549 menampilkan 43 dari DO 582). Detail: `outputs/smoke_qa_20261203/`. Perlu CR perbaikan sebelum PRD (atau diterima sebagai known issue). **Update 3 Des:** CR 5 TRDK924971 sudah dibuat William, fix sudah ada di DEV dan tervalidasi (syntax RC 0). QA belum, tunggu release dan import (lihat `PEMBAGIAN_CR_COA_20261201.md`).

**Update 3 Des:** patch kunci lengkap (VBELN+PRUEFLOS+MIC+KUNNR) sudah di sandbox-new. Regresi: 23 DO DEV identik; QA DO 549 tidak bocor lagi; DO 571/582/592 tetap sama (`outputs/regresi_zlog_vbeln_20261203/`). Siang: sudah di DEV (CR **TRDK924971**, belum released). Regresi DEV 23 DO identik. Uji live QA 45 DO: bocor hilang di DO 549, 573, 577. Validasi 17/17 baris ZLOG OK. Sore: TRDK924971 sudah di QA. Regresi QA 45 DO identik, uji GUI ZQM003 QA OK (`outputs/gui_qa_zqm003_fix_20261203/`). Sisa: import PRD setelah CR 4.

**Update 7 Des:** status PRD ada di `docs/STATUS_PRD_COA_20261207.md`. Ringkasnya: 7 CR masuk PRD 5 Des 17:54 dan source DEV = QA = PRD. Mapping ZMAP_COA baru 2.693 baris. Role baru belum ada. Belum ada cetak.

## B. Hari go-live
| No | Item | Status |
|:-:|---|:-:|
| 17 | Import CR ke PRD, RC ≤ 4, urutan TRDK924965 → TRDK924967 → TRDK924969 → TRDK924626 → **TRDK924971** (fix ZQM003, wajib setelah CR 4) → **TRDK924975** (revisi Tim QA, released 4 Des) → **TRDK924977** (revisi ZQM004 input manual, belum released; lihat `MATRIX_CR_COA_20261201.md`) | ❌ |
| 18 | Cek teknis PRD (program, 7 tabel, Smart Form, SE93, variant) | ❌. Kondisi PRD sekarang: ZQM002 → ZQMI_CERTIFICATE "Certificate"; tabel ZMAP_COA* belum ada; ZQM001A/B, ZQM003, ZQM004 belum ada |
| 19 | Role PRD generate + user compare | ❌ |
| 20 | Upload mapping PRD (ZQM001A, lalu ZQM001B), cek jumlah baris | ❌ |
| 21 | Smoke test (DO domestik + export, ZQM002 = ZQM005, ZQM003, Batch List, ZQM004) pakai user QA | ❌ |
| 22 | Email go-live done | ❌ |

## C. Setelah go-live (hypercare)
| No | Item | Status |
|:-:|---|:-:|
| 23 | Rencana hypercare (durasi, PIC, monitoring ST22, ZLOG_COA, ZLOG_PRT_COA, ZLOG_BARRIER) | ❌ |
| 24 | Log isu hypercare | ❌ |
| 25 | BAST / close project, dokumen teknis final, handover ZQM001A/B ke user | ❌ |
| 26 | Bersih-bersih: tcode ZQM001 lama di DEV, sinkron ABAP-Git ke versi PRD | ❌ |

## D. 10 baris mapping yang gagal di PRD
| Material | MIC | Alasan | No Excel |
|---|---|---|---|
| SW5RBI (9 baris: PAH8TSMD, PAH8TSTD, PAH8ELMD, PAH8ELTD, PGKISHMD, PGKISHTD, SGLISTCD, SGLISTMZ, …) | | Material tidak ada di PRD (salah ketik?) | 4910… |
| SREC7I | PEC7FDNC (COF Corona Side Dyn) | MIC tidak ada di QPMK PRD | 4445 |

Catatan: 15 material di file berstatus blok ZT di PRD (mis. SRW21I, SRW2PI, SRW4GI). Mapping tetap bisa diupload, tapi material itu tidak akan ada DO baru.
