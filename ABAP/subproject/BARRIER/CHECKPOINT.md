# CHECKPOINT — BARRIER

## Terakhir Dikerjakan
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-23 |
| Pekerjaan | Review keluhan `ZQM004` lambat (baca saja di PRD) |
| Temuan | `USAGE_DECISION` memanggil `VERIFY_UD_RESTORED` (10 x `WAIT 1 dtk`) sebelum UD dipasang lagi, padahal UD sudah dibatalkan: +10 dtk per lot yang pernah UD. Bukti PRD 22 Des QAK_07: 52 lot, jarak UD antar lot 10-11 dtk. Terpisah: `ZQM004P` (`ZQMI_SR_INS`) full scan `ZQM_LOG_GS` (filter `NONIK`, `NOSEQ` tanpa index) |
| Status | Draft patch lokal, BELUM di-push ke server mana pun, belum diuji submit |
| File | `outputs/ZQMI_PENDING_BARRIER_perf_ud_wait_patch_v2_20261223.diff`, `outputs/ZQMI_PENDING_BARRIER_perf_ud_wait_candidate_v2_20261223.abap` (v1 jangan dipakai: tidak menutup race cancel/UD) |

## Sebelumnya (9 Des)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-09 16:23 |
| Pekerjaan | Push patch `ZQMI_PENDING_BARRIER` (`ZQM004`): samakan lookup toleransi `OK`/`NOT OK` di 3 mode (Pending List, Upload/Preview, Edit ALV) dengan prioritas `ZQM002` (`QAMV` → `PLMK` `GUELTIGAB <= SY-DATUM` terbaru → `QPMK` exact version / `GUELTIGAB <= SY-DATUM` + `LOEKZ = '2'`) ke `sandbox-new` (`TRS` 130) |
| Status | Patched & pushed ke `sandbox-new` (`TRS` 130) via `Z_RFC_PROGRAM_UPDATE` (`EV_SUCCESS = 'X'`), `SYNTAX_RC 0`, readback `4.688`L (`0` diff kode, beda 1 baris kosong EOF), live test `GET_BARRIER_TOL` (`050000000281`/`SG1BMVTR` `P1_QAMV` & `P2_PLAN`: `TUN=3.0`, `TOB=8.0`) lulus |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_base_20261209.abap`, `outputs/ZQMI_PENDING_BARRIER_tol_qamv_validfrom_candidate_20261209.abap`, `outputs/ZQMI_PENDING_BARRIER_tol_qamv_validfrom_patch_20261209.diff` |

## Sebelumnya (8 Des, 10:50)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-08 10:50 |
| Pekerjaan | Hapus `SELECT SINGLE` `ZMAP_TYPE` (`BARRIER`/`WORKCENTER`) di `ZQM004` (`ZQMI_PENDING_BARRIER`, `FORM CONFIRMATION`) & hardcode `ARBPL = 'QA-Z04'` persis `ZQM002` (`ASK_PRT_NIK`) |
| Status | Patched & pushed ke `sandbox-new` (`TRS` 130) via `Z_RFC_PROGRAM_UPDATE` (`EV_SUCCESS = 'X'`), `SYNTAX_RC 0`, `GENERATE_RC 0`, `DWINACTIV` 0 baris, readback `TRS = lokal` (4.498 baris, 0 diff). Belum ke `DEV`/`QA`/`PRD` |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_before_hardcode_qaz04_20261208.abap` |

## Sebelumnya (8 Des, 10:21)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-08 10:21 |

## Sebelumnya (3 Des, 18:24)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-03 18:24 |
| Pekerjaan | Analisa QA (`TRQ 320`, batch `0003885929` & `0003885211`) & patch `ZQM004` (`ZQMI_PENDING_BARRIER`) di `sandbox-new` (`TRS`): (1) `DISPLAY_DATA` + `CLASS1->HANDLE` (`DATA_CHANGED_FINISHED` + `REGISTER_EDIT_EVENT`) agar edit `VALUE1..4` langsung hitung ulang `LAST_VALUE` & `STATUS` dan refresh ALV; (2) `GET_DATA_PREVIEW` ambil toleransi dari `QAMV` (`LT_QAMV_BULK`) per `PRUEFLOS`+`MERKNR` sebelum fallback `IT_MAP_INSP_CHAR` (`MATNR`+`VERWMERKM`) & `QPMK` |
| Status | Patched & pushed ke `sandbox-new` (`TRS`) via `Z_RFC_PROGRAM_UPDATE` (`EV_SUCCESS = 'X'`), `GENERATE_OK`, readback `TRS = lokal` (4.578 baris, 0 diff). Belum ke `TRD`/`TRQ`/`PRD` |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_before_preview_status_20261203.abap` |
| Uji DEV | 3 Des malam, setelah user pasang ke DEV (CR TRDK924975): source DEV = sandbox (4578 baris), syntax RC 0, aktif, tanpa objek inaktif. GUI DEV batch SR 0000407203 (lot 050000014340, MVTR/O2TR 0.05–0.15): 9/9 edit status langsung update, 0/0.00 tidak tampil; RFC tanpa inspection lot diblok. Excel CR sheet 7 dan 8 diperbarui ke hasil DEV, screenshot `outputs/gui_uji_dev_20261203/`. Tanpa Submit. |
| Uji GUI | 3 Des malam, GUI sandbox (TRD 130 eccdevlinux), ZQM004 Pending List Batch SR 0000116106 (lot 050000000281, MVTR/O2TR 3–8): edit VALUE1 5→OK, 9→NOT OK, 1→NOT OK, kosong→NOT YET, O2TR 0.05→NOT OK, status update langsung tanpa Execute/Submit. 6/6 sesuai, tanpa Submit. `outputs/UJI_BARRIER_PREVIEW_STATUS_20261203.xlsx`, screenshot `outputs/gui_uji_20261203/`. Belum ke DEV/QA. Uji tambahan: 0/0.00 di VALUE1 tidak tampil, status NOT YET (GUI); tanpa inspection lot diblok (RFC GET_DATA_PREVIEW, upload GUI diblok kebijakan keamanan Java). |

## Sebelumnya (3 Des, 17:15)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-03 17:15 |
| Pekerjaan | Patch `ZQM004` (`ZQMI_PENDING_BARRIER`): blokir submit/preview tanpa Inspection Lot (`PRUEFLOS`) atau karakteristik Barrier (`MERKNR`) agar tidak false-positive `Transaction Success` (wajib scan `ZQM004P` dulu), + set `NO_ZERO = 'X'` pada `VALUE1..4` & `LAST_VALUE` di `BUILD_FIELDCAT` agar nilai kosong tidak tampil `0.000` di ALV |
| Status | Patched & pushed ke `sandbox-new` (`TRS`) via `Z_RFC_PROGRAM_UPDATE`, `GENERATE_OK`, `TRS = lokal` (4.392 baris, 0 diff). Belum ke `TRD`/`TRQ`/`PRD` |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_before_insplot_nozero_20261203.abap` |

## Sebelumnya (3 Des)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-04 08:40 |
| Pekerjaan | Pembaruan SOP / User Manual `ZQM004` (`USER_MANUAL_ZQM004_BARRIER_INSPECTION.md` & `.docx`) dengan 8 screenshot terbaru fitur `NO_ZERO` & update `STATUS`/`Last Value` real-time memakai data `CYCLE = 3` (`Batch SR 0000407203`, `MZUBD-18`, `VALUE1..3`) tanpa istilah teknis |
| Status | Selesai (`images=8`, `TOTAL_FORBIDDEN_HITS=0`, `605 KB`, tersinkron di `BARRIER/docs/` & `COA/docs/user_manual/`) |
| Dokumen | `docs/USER_MANUAL_ZQM004_BARRIER_INSPECTION.docx` |

## Sebelumnya (1 Des)
| Atribut | Isi |
|---|---|
| Waktu | 2026-12-01 |
| Pekerjaan | Ubah validasi selection screen `ZQM004` (`ZQMI_PENDING_BARRIER`, `SCREEN 3000` `CRET`) agar hanya **Batch SR** (`V_CHARGS`) yang required, sedangkan tanggal (`S_GSTRP`) opsional |
| Status | Patched & pushed ke `sandbox-new` (TRS) via `Z_RFC_PROGRAM_UPDATE`, `GENERATE_OK`, TRS = lokal (`src/ZQMI_PENDING_BARRIER.abap`). Belum ke DEV (oleh user) |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_20261201.abap` |

## Sebelumnya (26 Nov)
| Atribut | Isi |
|---|---|
| Waktu | 2026-11-26 |
| Pekerjaan | Analisa laporan tester: NCR approval "hilang" di ZQM004 setelah update WVTR/OTR (DEV, batch SRRPAI/0000407498) |
| Temuan | Approval TIDAK terhapus di ZLOG_BARRIER (guard v8 jalan). `GET_JUDGEMENT` mengabaikan baris jika UD R/C/L lebih baru dari CPUDT/CPUTM baris → tampil kosong, dan `GET_SHIPMENT` menimpa CANBESHIP=X. Direproduksi read-only di DEV |
| Status | Keputusan: approval dibekukan. Patch `GET_JUDGEMENT` + syarat hitung ulang pushed sandbox-new, GENERATE_OK, TRS = lokal, uji dummy T1/T2 LULUS. Belum ke DEV (oleh user), belum uji GUI ZQM004 |
| Dokumen | `outputs/uji_ncr_20261126/ANALISA_NCR_HILANG_DEV_20261126.md` |
| Backup | `outputs/ZQMI_BARRIER_PASS_FAIL_dev_TRD_20261126.abap` |

## Sebelumnya (19 Nov)
| Atribut | Isi |
|---|---|
| Waktu | 2026-11-19 |
| Pekerjaan | Re-apply guard NCR approval (v8) ke `ZQMI_BARRIER_PASS_FAIL` setelah sandbox ditimpa source dev terbaru (subcont 541/543 + FM `ZQM_GET_BATCH_CHANGE_GRADE`) |
| Alasan | Dev masih pakai `MODIFY ZLOG_BARRIER FROM WA_JUDGEMENT` (full row dari WA basi) di `INSERT_JUDGEMENT` & `GET_SHIPMENT`: approval NCR (form `APPROVAL`) bisa tertimpa kosong saat job/re-run berjalan bersamaan, dan batch Approved di-soft-delete + versi baru |
| Status | Pushed sandbox-new, GENERATE_OK, TRS = lokal. Uji RFC batch dummy LULUS (S1–S5), data asli tidak berubah: `outputs/uji_ncr_20261119/`. Belum uji GUI, belum ke DEV |
| Next step | Bawa guard ke DEV (oleh user) supaya tidak hilang lagi; opsional uji GUI ZQM004 layar NCR Approval |
| Backup | `outputs/ZQMI_BARRIER_PASS_FAIL_sandbox_new_TRS_20261119_from_dev.abap` |

## Sebelumnya
| Atribut | Isi |
|---|---|
| Waktu | 2026-11-05 |
| Pekerjaan | Analisa ZQM004 template Excel cuma kolom Value 1 (data NOT YET) |
| Status | Patched (3 baris `DOWNLOAD_EXCEL_PENDING`) & pushed sandbox-new via `Z_RFC_PROGRAM_UPDATE`, GENERATE_OK, source TRS diverifikasi = lokal |
| Next step | Uji GUI ZQM004 di TRS: data NOT YET cycle 3 → Template harus Value 1–3; upload balik. Lalu transport ke dev/QA |
| Dokumen | `docs/2026-11-05_ANALISA_ZQM004_TEMPLATE_KOLOM_VALUE.md` |
| Backup | `outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_before_template_cycle_20261105.abap` |
- 4 Des: uji GUI upload DEV berhasil (file di folder kerja sesi SAP GUI /tmp/abap/SAPGUI/TRD.<sesi>/work, diizinkan security GUI Java; security tidak diubah). Batch 0000999999 dan 0000000001 merah "Inspection Lot not found!", O2TR 0.00 kosong NOT YET, MVTR 0.10 OK. Submit 2 baris tanpa lot diblok (tanpa popup, tanpa posting). Screen 0200 memang read-only (EDIT hanya 0100). Screenshot gui_uji_dev_20261203/dev_20..25, Excel CR sheet 8 diperbarui.
- 4 Des (revisi QA ZQM004 manual): edit value di screen 0100 tidak lagi update Last Value/Status live. Handler DATA_CHANGED_FINISHED dikembalikan ke versi asli (hanya GET_SELECTED_ROWS); Last Value/Status dihitung ulang oleh FORM REFRESH setelah Submit sukses (kode lama, tidak diubah). Upload preview (GET_DATA_PREVIEW) tidak diubah. Pushed sandbox-new, GENERATE_OK, baca ulang = lokal. Backup: outputs/ZQMI_PENDING_BARRIER_sandbox_new_TRS_before_manual_nolive_20261204.abap. CR TRDK924975 sudah released: perlu CR baru untuk DEV. Belum uji GUI.
- 4 Des: email minta CR baru revisi ZQM004 manual (objek ZQMI_PENDING_BARRIER, import setelah TRDK924975) terkirim ke william.fp (cc sitiaisyah, SAP-ABAP), messageId <761bac29-4429-8c56-8179-e3778ba45bff@trst.co.id>. Draft: outputs/DRAFT_EMAIL_CR_ZQM004_MANUAL_20261204.html. Menunggu nomor CR.
- 5 Des: CR baru dari William TRDK924977 (task TRDK924978, TRSTDEV, 4 Des 22:07) "AB - Update ZQM004 case bug Last Value and Status", status D (modifiable). Task berisi R3TR PROG ZQMI_PENDING_BARRIER. Source DEV = patch sandbox (handler asli + komentar 04/12/2026), tidak ada versi inaktif. Belum uji GUI DEV.
- 5 Des: CR 7 TRDK924977 dicatat di COA/docs/PEMBAGIAN_CR_COA_20261201.md, MATRIX_CR_COA_20261201.md, CHECKLIST_GOLIVE_COA_20261203.md (#17). Draft permintaan import QA ke Basis: outputs/DRAFT_PERMINTAAN_BASIS_IMPORT_QA_TRDK924977_20261205.html (belum dikirim; CR belum released).
