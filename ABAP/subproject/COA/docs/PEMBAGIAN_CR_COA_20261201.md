# Pembagian CR COA Automation (urutan transport)

> **Urutan naik ke PRD: TRDK924965 → TRDK924967 → TRDK924969 → TRDK924626 → TRDK924971 → TRDK924975 → TRDK924977.**
> CR 6 (TRDK924975) wajib setelah CR 4, karena CR 4 juga membawa TOP/F01/F02, ZQMF_COA, dan style ZQMF_COA versi lama.
> CR 7 (TRDK924977) wajib setelah CR 6, karena CR 6 juga membawa ZQMI_PENDING_BARRIER versi sebelumnya (status live saat edit manual).
> CR 5 (TRDK924971) wajib setelah CR 4, karena CR 4 juga membawa ZQMI_COA_ALV versi lama. Kalau urutannya terbalik, versi lama menimpa fix.

Ditetapkan user 1 Des 2026. Tujuan: satu objek hanya ada di satu CR, dan CR diimport ke QA/PRD sesuai urutan di bawah.
Ref Issue: 26032-01. Permintaan CR 2 dan 3 dikirim ke William 1 Des 2026 (14:33 dan 14:36 WIB).

| Urutan | CR | Isi | Status |
|---|---|---|---|
| 1 | **TRDK924965** (task TRDK924966) "Create new program Barrier Inspection Result for COA" | Barrier | **Released, sudah di QA** (transport partial). Revisi barrier berikutnya ikut CR 4 |
| 2 | **TRDK924967** (task TRDK924968) "AB - Create table for COA Automation", dibuat 1 Des 15:03 | Tabel | **Released 1 Des 15:29, di QA** (import 15:38 RC 4; 7 tabel aktif, jumlah field = DEV) |
| 3 | **TRDK924969** (task TRDK924970) "AB - Create New Program Mapping COA & Batch List", dibuat 1 Des 15:14 | Master data (program mapping) | Modifiable; lengkap 7 objek (1 Des, dipindah Claude) |
| 4 | **TRDK924626** (task TRDK924627) "AB - Enhancement Program for COA Automation Project" | Print & Report COA | **Released 2 Des 11:45** (task 11:45), sudah di QA |
| 5 | **TRDK924971** (task TRDK924972) "AB - Update ZQM003 case fix bug new value COA", dibuat William (TRSTDEV) 3 Des 09:48 | Fix bug New Value ZQM003 (ZQMI_COA_ALV) | **Released 3 Des 10:24** (task 10:24), menunggu import QA oleh Basis |
| 6 | **TRDK924975** (task TRDK924976) "AB - Update ZQM002 case bug validation data", dibuat William (TRSTDEV) 3 Des 14:47 | Revisi Tim QA: urut item, validasi out limit 0100, tanggal Surabaya (domestik + export), judul 14pt, Shelf Life, barrier ZQM004 | **Released 4 Des 09:43** (task 09:43), 8 objek; import QA diminta ke Basis 4 Des |
| 7 | **TRDK924977** (task TRDK924978) "AB - Update ZQM004 case bug Last Value and Status", dibuat William (TRSTDEV) 4 Des 22:07 | Revisi Tim QA ZQM004: input manual tidak update Last Value/Status sebelum Submit (ZQMI_PENDING_BARRIER) | Modifiable; 1 objek, source DEV = patch sandbox (cek 5 Des), belum uji GUI DEV |

## Objek per CR (posisi E071 task TRDK924627 per 1 Des 2026)

### 1. Barrier: TRDK924965
| Objek | Catatan |
|---|---|
| R3TR PROG ZQMI_PENDING_BARRIER | sudah di TRDK924966 |
| R3TR TRAN ZQM004 | sudah di TRDK924966 |
| Variant ZQMI_PENDING_BARRIER PENDING | Sudah ada di QA (VARID, 1 Des, TRST-BUDI). Tidak perlu CR lagi. |
| LIMU REPS ZQMI_PENDING_BARRIER (pos 46 di TRDK924627) | **Sengaja di CR 4**: revisi barrier setelah CR 1 naik ke QA (keputusan user 1 Des) |

### 2. Tabel: CR baru (menyusul)
Pindahkan dari TRDK924627:
| Objek | Pos |
|---|---|
| R3TR TABL ZMAP_COA + LIMU TABD ZMAP_COA | 8, 19 |
| R3TR TABL ZMAP_COA_GRP_COL + LIMU TABD | 39, 38 |
| R3TR TABL ZMAP_COA_GRP_CST + LIMU TABD | 40, 37 |
| R3TR TABL ZMAP_COA_HDR_COL | 41 |
| R3TR TABL ZMAP_COA_HDR_CST | 42 |
| R3TR TABL ZLOG_COA + LIMU TABD ZLOG_COA | 15, 16 |
| R3TR TABL ZLOG_PRT_COA | 45 |

ZLOG_BARRIER tidak ikut: sudah ada di QA (27 Okt 2025) dan PRD (15 Des 2025).

### 3. Master data (program mapping): CR baru (menyusul)
Pindahkan dari TRDK924627:
| Objek | Pos |
|---|---|
| R3TR PROG ZMAP_COA | 7 |
| R3TR PROG ZMAP_COA_MIC | 22 |
| R3TR PROG ZMAP_COA_BATCH | 31 |
| R3TR TRAN ZQM001A | 43 |
| R3TR TRAN ZQM001B | 44 |
| LIMU REPS ZMAP_GLOBAL + LIMU REPT ZMAP_GLOBAL | 17, 18 (keputusan user: ikut CR 3) |

### 4. Print & Report COA: TRDK924626 (tetap)
| Objek | Pos |
|---|---|
| R3TR PROG ZQMI_COA, ZQMI_COA_TOP, ZQMI_COA_F01, ZQMI_COA_F02, ZQMI_COA_ALV | 1–4, 20 |
| R3TR TRAN ZQM002, ZQM003 | 13, 11 |
| R3TR SSFO ZQMF_COA, ZQMF_COA_EXPORT | 23, 36 |
| R3TR SSST ZQMF_COA | 34 |
| LIMU VARX ZQMI_COAREPORT | 33 |
| LIMU REPS ZQMI_PENDING_BARRIER | 46 (revisi barrier) |

Setelah CR 2 dan 3 terisi, TRDK924627 hanya berisi objek tabel bagian 4.

## Status cek DEV 1 Des sore
- CR Tabel TRDK924967/924968 berisi R3TR TABL ZMAP_COA, ZMAP_COA_GRP_COL, ZMAP_COA_GRP_CST, ZMAP_COA_HDR_COL, ZMAP_COA_HDR_CST, ZLOG_COA, ZLOG_PRT_COA + LIMU TABT ZLOG_COA. Tidak ada lagi entri tabel di TRDK924627.
- CR Master data belum ada: ZMAP_COA, ZMAP_COA_MIC, ZMAP_COA_BATCH, ZQM001A, ZQM001B, ZMAP_GLOBAL (REPS/REPT) masih di TRDK924627.
- CR Barrier TRDK924965 sudah released dan ada di QA (program + variant PENDING terpasang 1 Des). Revisi barrier (LIMU REPS) sengaja ikut CR 4.
- ZMAP_GLOBAL juga tercatat R3TR PROG di request TRD_P00023 (TRST-BASIS, modifiable).

## Pemindahan 1 Des sore (Claude, atas permintaan user)
Dari TRDK924627 ke TRDK924970 via `TR_DELETE_COMM_OBJECT_KEYS` + `TR_APPEND_TO_COMM_OBJS_KEYS`: LIMU REPS/REPT ZMAP_GLOBAL, R3TR PROG ZMAP_COA_MIC, ZMAP_COA_BATCH, R3TR TRAN ZQM001A, ZQM001B (semua RC 0, lock ikut). Isi akhir:
- TRDK924968 (Tabel): 7 TABL + 7 LIMU TABD.
- TRDK924970 (Master data): ZMAP_COA, ZMAP_GLOBAL (REPS/REPT), ZMAP_COA_MIC, ZMAP_COA_BATCH, ZQM001A, ZQM001B.
- TRDK924627 (Print & Report): ZQMI_COA + TOP/F01/F02/ALV, ZQM002, ZQM003, ZQMF_COA (SSFO+SSST), ZQMF_COA_EXPORT, VARX ZQMI_COAREPORT, LIMU REPS ZQMI_PENDING_BARRIER.
Tidak ada objek di dua task. ABAP-Git: variant ZQMI_PENDING_BARRIER::PENDING tanpa CR (sudah di QA lewat CR barrier, tidak perlu CR).
Snapshot sebelum/sesudah: `outputs/tcode_title_20261201/e071_before_move.txt` / `e071_after_move.txt`.

## Langkah setelah nomor CR dari William ada
1. (Barrier: tidak ada tindakan, revisi ikut CR 4.)
2. Pindahkan objek bagian 2 ke task CR Tabel, dan bagian 3 (termasuk ZMAP_GLOBAL) ke task CR Master data (SE09 / `TR_DELETE_COMM_OBJECT_KEYS` + insert ke CR baru, supaya lock ikut pindah).
3. Cek ulang tidak ada objek yang tercatat di dua CR (E071 per objek), lalu cek status CR di ABAP-Git project COA Automation (id 3).
4. Release dan import sesuai urutan 1 → 2 → 3 → 4. Program di CR 3 dan 4 butuh tabel dari CR 2. CR 4 juga butuh tabel mapping yang sudah terisi (lewat ZQM001A/ZQM001B dari CR 3).

## CR 5: TRDK924971, fix bug New Value ZQM003 (3 Des 2026)
Diminta lewat email ke William 3 Des (Message-ID `<8aa9ddc2-13d5-450d-84d8-da8992cbe363@trst.co.id>`). Bug ditemukan saat smoke test QA 3 Des: ZQM003 DO 0085051549 menampilkan New Value 43 dari DO 0085051582, karena ZLOG_COA dibaca tanpa VBELN.

| Item | Isi |
|---|---|
| Issue / tiket | Issue no **26032-05** (bukan 26032-01). Komunikasi lanjut lewat ITSM GLPI **#0020385** (https://itsm.trst.co.id/front/ticket.form.php?id=20385), sesuai balasan William 3 Des 09:53 |
| CR / task | TRDK924971 (K, Modifiable) / TRDK924972 (S, Modifiable), owner TRSTDEV, 3 Des 09:48 |
| Objek | R3TR PROG ZQMI_COA_ALV (pos 1, terkunci) |
| Isi perubahan | Kunci ZLOG_COA di ZQM003 = VBELN + PRUEFLOS + MIC + KUNNR (SELECT, SORT, READ di RPT_BUILD), sama dengan ZQM002 |

Validasi DEV 3 Des (RFC, baca saja):
| Cek | Hasil |
|---|---|
| Source ZQMI_COA_ALV DEV = sandbox-new = `src/tcode_title_sbx/ZQMI_COA_ALV.abap` | Sama (626 baris) |
| Selisih DEV vs QA | Hanya ZQMI_COA_ALV, dan hanya bagian kunci VBELN. 9 program COA lain identik DEV = QA |
| Syntax ZQMI_COA (DEV) | RC 0 |
| Objek inaktif ZQMI_COA* (DEV) | 0 |
| ZQMI_COA_ALV juga tercatat di TRDK924626/924627 | Ya (versi lama, sudah di QA). Karena itu CR 5 diimport setelah CR 4 |

Bukti: `outputs/cr5_trdk924971_20261203/` (source DEV/QA/SBX). Script: `scripts/_adhoc/dev_check_cr_trdk924971.mjs`, `cmp_coa_dev_qa.mjs`.

Catatan teknis: koneksi RFC bernama "Quality AIX" ternyata mengarah ke TRD (DEV). Untuk QA, pakai nama koneksi `QA` (TRQ 320).

Langkah berikutnya:
1. Release TRDK924972, lalu TRDK924971, kemudian import ke QA. Draft email permintaan release sudah ada di mailbox (Drafts), salinannya di `outputs/DRAFT_EMAIL_RELEASE_CR_TRDK924971_20261203.html`. Update juga di tiket GLPI #0020385.
2. Uji ulang ZQM003 di QA. Untuk DO 0085051549, MIC SAABSTTR, New Value harus kosong (bukan 43). Untuk DO 0085051582, New Value 43 tetap tampil.
3. Import ke PRD sesuai urutan di atas.

## CR 6: TRDK924975, revisi COA dari Tim QA (3 Des 2026)
Diminta lewat email ke William 3 Des (Message-ID `<a7bc3394-9064-a84e-7907-2407e2a4e45a@trst.co.id>`, dikirim ulang karena font tabel Outlook: `<7bf61f45-72dc-4aa0-1051-6bd0871e5334@trst.co.id>`).

| Item | Isi |
|---|---|
| Issue / tiket | Issue no **26032-06** (Update ZQM002 case bug validation data), dibalas William lewat ITSM GLPI |
| CR / task | TRDK924975 (K, Modifiable) / TRDK924976 (S, Modifiable), owner TRSTDEV, 3 Des 14:47 |
| Isi | 1) urut MIC ZQM002 per item DO + fix label roll setelah GET_BAR_AVG; 2) validasi kosong/out limit di Print screen 0100 (FORM CHECK_DETAIL_PRINT); 3) tanggal COA domestik "Surabaya, dd Bulan yyyy"; 4) judul T1 12 → 14pt (domestik + ekspor); 5) Batch List Expired Date + header Shelf Life = ZZEXPIREDLIVE "N Days" (plus ZMAP_COA_BATCH); 6) Batch List Total Roll = 1, Total Weight Per Pallet kosong. File F01 untuk DEV: `outputs/ZQMI_COA_F01_totroll_patch.abap` (kebutuhan 1+5+6) |
| Urutan import | Setelah TRDK924626 (objek yang sama) dan TRDK924969 (ZMAP_COA_BATCH). Tidak tumpang tindih dengan TRDK924971 (ZQMI_COA_ALV) |

Objek di task TRDK924976:
| Pos | Objek | Lock | Isi di DEV (cek 3 Des) | Sumber patch |
|---|---|---|---|---|
| 1 | R3TR PROG ZQMI_COA_TOP | X | **Terpasang** 3 Des 15:36 (568, sama dengan patch) | `outputs/ZQMI_COA_TOP_shelflife_patch.abap` (568; urut item + Shelf Life) |
| 2 | R3TR PROG ZQMI_COA_F01 | X | **Terpasang** 3 Des 15:36 (7101, sama dengan patch) | `outputs/ZQMI_COA_F01_totroll_patch.abap` (7101; urut item + Shelf Life + Total Roll) |
| 3 | R3TR PROG ZQMI_COA_F02 | X | **Terpasang** 3 Des 15:36 (1216, sama dengan patch) | `outputs/ZQMI_COA_F02_outlim_patch.abap` (1216) |
| 4 | R3TR SSFO ZQMF_COA | X | **Terpasang** (FM hasil generate berisi "Surabaya", DATE_COMPUTE_DAY 0) | `outputs/ZQMF_COA_surabaya_candidate.xml` |
| 5 | R3TR SSST ZQMF_COA | X | **Terpasang** (T1 = 140, D2 tetap 120) | SMARTSTYLES → Paragraph T1 → 14 pt |
| 6 | R3TR PROG ZMAP_COA_BATCH | X | **Terpasang** 3 Des 15:36 (1717, sama dengan patch). Ditambahkan Claude 3 Des atas perintah user (`scripts/_adhoc/dev_bind_zmap_coa_batch_cr6.mjs`, RC 0). Sebelumnya hanya di TRDK924969/970 (released) | `outputs/ZMAP_COA_BATCH_shelflife_patch.abap` (kategori EXPIRED_DATE) |
| 7 | R3TR PROG ZQMI_PENDING_BARRIER | X | Diikat Claude 3 Des atas perintah user (`scripts/_adhoc/dev_bind_pending_barrier_cr6.mjs`, RC 0). Sebelumnya hanya di TRDK924965/966 dan TRDK924626/627 (released) | - |

Validasi DEV 3 Des (RFC, baca saja):
| Cek | Hasil |
|---|---|
| CR dan task ada, status modifiable | OK |
| 5 objek terdaftar dan terkunci di TRDK924976 | OK |
| Objek yang sama di CR lain yang belum released | Tidak ada. TOP/F01/F02/ZQMF_COA juga ada di TRDK924626/924627, tetapi CR itu sudah released |
| Objek inaktif ZQM*COA* di DEV | 0 |
| Isi objek = versi sandbox-new | **Belum**, kelima objek masih versi sebelum perubahan |

Setelah dipasang di DEV, perlu dicek ulang: source TOP/F01/F02 = file patch, syntax ZQMI_COA RC 0, %CODE2 ZQMF_COA berisi "Surabaya", T1 = 140, lalu regenerate ZQMF_COA_EXPORT.

Validasi DEV setelah dipasang user, 3 Des 15:37 (RFC, baca saja, `scripts/_adhoc/dev_check_cr6_install_20261203.mjs`, salinan source di `outputs/dev_check_cr6_20261203/`):
| Cek | Hasil |
|---|---|
| Source ZQMI_COA_TOP / F01 / F02 / ZMAP_COA_BATCH = file patch | OK, 568 / 7101 / 1216 / 1717 baris, 0 baris beda |
| Syntax ZQMI_COA dan ZMAP_COA_BATCH | RC 0 |
| ZQMF_COA (FM /1BCDWB/SF00000078) | "Surabaya" ada, DATE_COMPUTE_DAY tidak ada |
| ZQMF_COA_EXPORT (FM /1BCDWB/SF00000223) | Ter-generate ulang 15:37 (memuat style baru); tidak memuat "Surabaya", sesuai karena hanya domestik |
| Smartstyle ZQMF_COA | T1 = 140 (14pt), D2 tetap 120 |
| Objek inaktif Z*COA* | 0 |
| CR TRDK924975 / task TRDK924976 | Modifiable, 6 objek terkunci |
| Uji GUI DEV 3 Des (6 permintaan) | SESUAI semua, `outputs/uji_gui_cr6_dev_20261203/` (Excel + markdown) |
| Belum | Release CR |

## CR 7: TRDK924977, revisi ZQM004 input manual (4 Des 2026)
| Atribut | Isi |
|---|---|
| CR / task | TRDK924977 (K, Modifiable) / TRDK924978 (S, Modifiable), owner TRSTDEV, 4 Des 22:07 |
| Permintaan | Tim QA (Aisyah, 4 Des): input manual value 1/2/3 di ZQM004 tidak boleh langsung mengubah Last Value dan Status; keduanya baru ter-update setelah Submit berhasil. Preview upload tetap menampilkan Last Value/Status (tidak berubah) |
| Perubahan | Handler DATA_CHANGED_FINISHED dikembalikan ke versi asli (hanya GET_SELECTED_ROWS). Hitung ulang setelah Submit tetap lewat FORM REFRESH |
| Objek | R3TR PROG ZQMI_PENDING_BARRIER (pos 1) |
| Urutan import | Setelah TRDK924975 (objek yang sama) |
| Email permintaan CR | Ke William 4 Des, messageId `<761bac29-4429-8c56-8179-e3778ba45bff@trst.co.id>` (`../../BARRIER/outputs/DRAFT_EMAIL_CR_ZQM004_MANUAL_20261204.html`) |
| Cek DEV 5 Des | Source = patch sandbox (0 baris beda), tidak ada versi inaktif |
| Belum | Uji GUI DEV, release CR, import QA |
