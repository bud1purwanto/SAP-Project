# ZMAP_COA_MIC (ZQM001A) – fix "is exist" setelah Create ulang (8 Des 2026)

Sumber: email QA ADMIN (Yopi) 8 Des 2026, material SRAB4I customer 1141100663.
Data tersimpan 08.12.2026 08:46:12 tanpa Sequence/Limit, lalu Create berikutnya merah "is exist".

## Patch (sandbox-new, $TMP, belum DEV)
| No | Perubahan |
|---|---|
| 1 | Field internal `ITAB-SAVED`; baris sukses ditandai dan dilewati saat Create ditekan lagi (remark sukses tetap) |
| 2 | Pesan exist/deletion menyebut `MATNR / KUNNR (atau Umum) / MIC` + arahan Edit/Undelete |
| 3 | Cek `SY-SUBRC` setelah `INSERT ZMAP_COA`; gagal → remark "failed to save" (dulu tetap "Successfully") |

Tidak diubah: validasi wajib Sequence/Limit (belum diputuskan).

File: `ZMAP_COA_MIC_sandbox-new_backup_before_exist_fix_20261208.abap` (= PRD), `..._after_exist_fix_20261208.abap`.
Push: Z_RFC_PROGRAM_UPDATE, syntax RC 0, readback identik, 21 text element utuh.

## Uji (harness `scripts/hrn_zmap_coa_mic_exist.mjs`, F_CREATE_DATA 2x, ROLLBACK – tidak ada data tersimpan)
| Baris | Program lama run 2 | Patch run 2 |
|---|---|---|
| SRKPNI / 1141000026 / PCDRELTD (baru) | merah "is exist" | "Successfully added" (tidak diproses ulang) |
| SRKPNI / 1141000223 / PCDRSHMD (sudah ada) | is exist | is exist (pesan baru) |
| SRKPNI / 1141000223 / PKPNFDMZ (deletion) | mark for deletion | mark for deletion (pesan baru) |

DB dalam LUW: SEQ 005, Lower 1.4, Upper 2 → nilai grid tersimpan utuh. Setelah ROLLBACK: SUBRC 4 (bersih).
Uji GUI belum (sesi :120 belum login sandbox).
