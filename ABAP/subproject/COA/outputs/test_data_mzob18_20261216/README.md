# Data uji case MZOB-18 PRIMAPLAS (DO PRD 85461246) – 16 Des 2026

Tujuan: meniru pola DO PRD 0085461246, yaitu roll tanpa alias + roll material lain ber-ZZALIAS
yang menunjuk ke material roll pertama. Mapping material alias memuat MIC base film yang tidak
ada di plan SR/JR roll alias, sehingga ALIAS_TRANSLATE_GROUP = NONE dan kelompok jatuh ke fallback.

SREAII/SRE1AI tidak ada di sandbox-new maupun DEV (tidak ada stok, lot, plan, atau ZMAP).
Pengganti yang disetujui user:

| Peran | PRD | Uji |
|---|---|---|
| Material alias (tanpa alias) | SREAII MZOB-18 | **SREASI MZOB-50** (base film PAH8*) |
| Roll beralias | SRE1AI 1MZOB-18, ZZALIAS MZOB-18 | **SRGJBI PA71-50**, ZZALIAS **MZOB-50** (base film PAH8* sama) |
| Customer | 1800000005 PRIMAPLAS | 1800000005 PRIMAPLAS |

Catatan: MIC converting SREASI (STUZ/FDUZ/ODMZ) tidak ada di SRGJBI. Setelah fix base film pun
kelompok ini tetap fallback karena converting, jadi data ini cocok untuk menguji kondisi PRD saat
ini (fallback), bukan untuk membuktikan penggabungan berhasil.

## Hasil

| Sistem | SO | DO | Item 10 SREASI | Item 20 SRGJBI (ZZALIAS MZOB-50) |
|---|---|---|---|---|
| sandbox-new | 0000005690 (ZEOR) | **0085004996** | 0000363221, 0000363222 | 0000189267, 0000107962 |
| Development AIX | 0000007214 (ZEOR) | **0085006290** | 0000387092, 0000387093 | 0000189267, 0000107962 |

Tiap roll 4,55 KG (ZB, UECHA = item induk), sloc DO 2813, tanpa PGI. SO: VTWEG 02, harga ZE00 3,50 USD/KG,
PO "UJI ALIAS MZOB-50 (CASE MZOB-18)".

## Log perubahan

| Langkah | Script | Output |
|---|---|---|
| ZZALIAS = MZOB-50 (kelas ZZSRCOATING) pada SRGJBI 0000189267 + 0000107962 | alias_set.abap | (sandbox: terminal), alias_dev.txt |
| SO ZEOR | so_run.abap (dari so_tmpl.abap) | so_sandbox.txt, so_dev.txt |
| Harga ZE00 | so_price_sbx.abap / so_price_dev.abap | price_dev.txt |
| DO | dlv_sbx.abap / dlv_dev.abap | dlv_sandbox.txt, dlv_dev.txt |
| Batch split | split_sbx.abap / split_dev.abap | split_sandbox.txt, split_dev.txt |

Dijalankan lewat `scripts/mt_run_abap.mjs <file> <server>`.

## Rollback

1. Hapus DO (VL02N / BAPI_OUTB_DELIVERY_CHANGE DLV_DEL), tanpa PGI.
2. Hapus SO (VA02).
3. Hapus nilai ZZALIAS di kedua roll SRGJBI (CL20N / BAPI_OBJCL_CHANGE tanpa ZZALIAS). Sebelumnya tidak ada nilai ZZALIAS.

## Verifikasi

- LIPS kedua DO sama dengan struktur PRD (ZP + ZB).
- Uji GUI ZQM002 sandbox (:121, 16 Des): program langsung kembali ke Easy Access untuk semua DO, termasuk
  DO lama 85000583. Ini masalah lingkungan sandbox, bukan data. Uji GUI belum selesai.

## Perbaikan tcode ZQM002 sandbox (16 Des 2026)

ZQM002 di sandbox-new langsung kembali ke Easy Access saat Execute: TSTC-CINFO = 00 (dialog transaction)
dan TSTCC GUI support kosong, sedangkan DEV = 80 (report transaction) + `1 X X`.
Diperbaiki atas perintah user lewat tc_fix.abap (UPDATE TSTC CINFO 80 + TSTCC S_WEBGUI 1/S_WIN32 X/S_PLATIN X).
Snapshot: tc_snapshot_before.txt / tc_snapshot_after.txt. Rollback: CINFO 00, flag TSTCC kosong.
Uji GUI :121: ZQM002 DO 85004996 tampil, pesan "Alias MZOB-50 dicetak per tipe produksi: NONE".
Catatan: jam sistem sandbox 23.07.2029.

## Pola PRD dibuat lewat mapping customer (17 Des 2026)

Simulasi semua pasangan material ber-stok (pair/sim_pair*.abap, DEV + sandbox): tidak ada pasangan alami
yang gagal HANYA karena MIC base film (yang ada di mapping roll beralias tapi tidak di plan-nya).
Dibuat: ZMAP_COA SREASI x KUNNR 1800000005 (PRIMAPLAS) = 7 MIC base film PAH8* (salinan mapping umum),
TERM1 'UJI CASE MZOB-18 (CLAUDE)', di DEV dan sandbox (pair/zmap_add*.txt).
Dampak: hanya DO uji 85006290 (DEV) / 85004996 (sandbox); PRIMAPLAS tidak punya mapping customer lain.

Expected program sekarang: alias MZOB-50 NONE (PAH8* tidak ada di plan SRGJBI/JRGJBI), item 10 SREASI 7 MIC,
item 20 SRGJBI terpisah. Setelah fix (MIC ada di ZMAP SRGJBI = cocok) -> 1 COA MZOB-50, 7 MIC, 4 roll.
Rollback: DELETE ZMAP_COA WHERE MATNR = 'SREASI' AND KUNNR = '1800000005'.
