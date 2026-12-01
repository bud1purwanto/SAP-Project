# Pembagian CR COA Automation (urutan transport)

Ditetapkan user 1 Des 2026. Tujuan: satu objek hanya ada di satu CR, dan CR diimport ke QA/PRD sesuai urutan di bawah.
Ref Issue: 26032-01. Permintaan CR 2 dan 3 dikirim ke William 1 Des 2026 (14:33 dan 14:36 WIB).

| Urutan | CR | Isi | Status |
|---|---|---|---|
| 1 | **TRDK924965** (task TRDK924966) "Create new program Barrier Inspection Result for COA" | Barrier | **Released, sudah di QA** (transport partial). Revisi barrier berikutnya ikut CR 4 |
| 2 | **TRDK924967** (task TRDK924968) "AB - Create table for COA Automation", dibuat 1 Des 15:03 | Tabel | **Released 1 Des 15:29, di QA** (import 15:38 RC 4; 7 tabel aktif, jumlah field = DEV) |
| 3 | **TRDK924969** (task TRDK924970) "AB - Create New Program Mapping COA & Batch List", dibuat 1 Des 15:14 | Master data (program mapping) | Modifiable; lengkap 7 objek (1 Des, dipindah Claude) |
| 4 | **TRDK924626** (task TRDK924627) "AB - Enhancement Program for COA Automation Project" | Print & Report COA | Ada, Modifiable |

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
