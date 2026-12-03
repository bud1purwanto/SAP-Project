# Expired Date (Batch List) dan Shelf Life (header export) = ZZEXPIREDLIVE (3 Des 2026)

Permintaan baru: kolom Expired Date di Batch List dan Shelf Life di header COA export memakai nilai karakteristik ZZEXPIREDLIVE, bukan tanggal.

Keputusan user:
- Format: "365 Days".
- Header Shelf Life dengan nilai batch campur: ambil nilai terkecil.

## Karakteristik ZZEXPIREDLIVE
| Atribut | Isi |
|---|---|
| Tipe | NUM, 3 digit, 0 desimal |
| Deskripsi | Expired Life (day), satuan hari |
| Nilai di DEV (sampel 3000 batch) | 365 (1679), 180 (1309), 60 (12) |
| Nilai di sandbox (sampel 3000 batch) | 180 (2741), 365 (258), 120 (1) |
| Kunci klasifikasi batch | AUSP-OBJEK = MCH1-CUOBJ_BM (KLART 023) |

## Perubahan
| Objek | Sebelum | Sesudah |
|---|---|---|
| ZQMI_COA_TOP | GT_DATE_CACHE: CHARG, PROD_DATE, EXP_DATE | tambah `LIVE_DAYS` (ZZEXPIREDLIVE, hari) |
| ZQMI_COA_F01 `PREPARE_DATE_CACHE` | hitung EXP_DATE = tgl produksi + ZZEXPIREDLIVE | sama, plus simpan LIVE_DAYS |
| ZQMI_COA_F01 `GET_COA_COL_VALUE` kolom `EXPIRED_DATE` | tanggal dd.mm.yyyy | "365 Days"; kosong bila batch tanpa ZZEXPIREDLIVE |
| ZQMI_COA_F01 `PREPARE_EXPORT_HEADER` isian Shelf Life (P_VLIF) | Expired Date batch bernomor terkecil | ZZEXPIREDLIVE **terkecil** dari semua batch, mis. "180 Days"; tetap bisa diubah di popup |
| ZQMI_COA_F01 FORM baru `FMT_LIVE_DAYS` | – | angka hari → "N Days" |
| ZMAP_COA_BATCH (ZQM001, katalog field Batch List) | EXPIRED_DATE kategori "Date" | kategori "Shelf Life"; field dan label "Expired Date" tetap, jadi data mapping tidak perlu diubah |

Tidak berubah: nomor lot Gudang Garam (GG Part Number, rumus ZSD024A) tetap memakai tanggal kedaluwarsa DDMMYY dari EXP_DATE. Kolom Production Date juga tetap.

File:
- Patch: `../ZQMI_COA_TOP_shelflife_patch.abap`, `../ZQMI_COA_F01_shelflife_patch.abap`, `../ZMAP_COA_BATCH_shelflife_patch.abap`
- Diff: `../ZQMI_COA_shelflife.diff`
- Base (sandbox sebelum patch): `../*_sandbox-new_shelflife_base.abap`. TOP/F01 base = patch urut item, ZMAP_COA_BATCH base = DEV

## Uji sandbox-new (external PERFORM ke ZQMI_COA)
| Batch | Material | ZZEXPIREDLIVE | Tanggal kedaluwarsa (cache, tetap ada) | Kolom Expired Date |
|---|---|---|---|---|
| 0000000001 | SRCCAI | 365 | ada | 365 Days |
| 0000000002 | SRCCAI | 365 | ada | 365 Days |
| 0000000010 | SRAFFI | 180 | ada | 180 Days |
| 0000000011 | SRAFFI | 180 | 16.09.2012 | 180 Days |
| 0000031256 | SRIIBI | 120 | 17.12.2010 | 120 Days |
| 0000022093 | SRECAI | 60 | 23.11.2012 | 60 Days |
| Header Shelf Life (6 batch di atas) | | | | **60 Days** |

## Status
- Sandbox-new: TOP 568, F01 7105, ZMAP_COA_BATCH 1717, syntax RC 0, readback sama dengan file patch.
- Belum diuji di GUI: popup header export dan download Batch List.
- DEV belum.
  - TOP/F01 sudah terkunci di CR **TRDK924975**.
  - ZMAP_COA_BATCH sudah ditambahkan ke task TRDK924976 (pos 6, terkunci) 3 Des.

## Tambahan 3 Des sore: Total Roll dan Total Weight Per Pallet (Batch List)
| Kolom | Sebelum | Sesudah |
|---|---|---|
| TOTAL_ROLL | jumlah roll dalam pallet (HU) | selalu "1" per baris |
| TOTAL_WEIGHT_PALET | berat pallet (VEKP-NTGEW) | kosong |

- Hanya cabang kolom di `GET_COA_COL_VALUE` yang berubah. Cache HU tetap, karena jumlah roll pallet masih dipakai indikator standar kemasan pada lot Gudang Garam.
- File `../ZQMI_COA_F01_totroll_patch.abap` (di atas patch Shelf Life), diff `../ZQMI_COA_F01_totroll.diff`.
- Sandbox-new F01 7101 baris, RC 0, readback sama.
- Uji 6 batch: Total Roll = 1, Total Weight kosong.
- **File F01 untuk DEV sekarang `ZQMI_COA_F01_totroll_patch.abap`**: berisi urut item + Shelf Life + Total Roll.
