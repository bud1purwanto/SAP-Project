# Versi MIC jalur cadangan ikut inspection plan — 9 Des 2026

**Objek:** ZQMI_COA_F01 (sandbox-new). DEV belum (deploy oleh user).

## Perubahan
- Jalur utama (MIC ada di lot, QAMV) tidak diubah: sudah ikut versi plan saat lot dibuat.
- Jalur cadangan (SEQ 99, MIC mapping tidak ada di lot): deskripsi, UOM, lower/upper limit sekarang dibaca dari baris MIC di inspection plan (PLMK), FORM baru `GET_PLAN_MIC`.
  - Plan = plan lot tahap mapping (QALS-PLNNR/PLNAL), lalu MAPL material+plant lot; multi-level pakai lot silsilah (GT_MT_LOT); tanpa lot pakai MAPL material+plant DO.
  - Baris PLMK: VERWMERKM = MIC, GUELTIGAB <= hari ini, change state terbaru; terhapus = dianggap tidak ada.
  - Isian ZMAP_COA (MIC_DESC, UOM, LOWER/UPPER_LIMIT) tetap menimpa.
  - MIC tidak ada di plan mana pun: logika lama (QPMT/QPMK) tetap.
- MICFMT (desimal, semua jalur) tidak diubah.

## Uji
| Uji | Hasil |
|---|---|
| Harness DEV 24 DO (6234–6289), sandbox base vs patch | 249 baris, **0 beda**, 0 error |
| Debug baca plan (DO 6280, 6281, 6243, 6288, 6241) | plan ditemukan, MKVERSION 000001 plant 2000, limit = PLMK |
| Push sandbox-new | INSERT RC 0, 7.918 baris, readback identik, syntax ZQMI_COA RC 0 |

Catatan: semua MIC uji di DEV masih versi 1, jadi belum ada kasus nyata versi 2 yang memperlihatkan beda nilai.

Backup sebelum push: `outputs/ZQMI_COA_F01_sandbox-new_sbx_pre_micver_20261209.abap`. Source: `src/micver_plan_sbx/ZQMI_COA_F01.abap`, diff: `outputs/micver_20261209/ZQMI_COA_F01_micver.diff`.
