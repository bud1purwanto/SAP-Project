# Validasi cetak di tombol Print screen 0100 (3 Des 2026)

Permintaan QA manager: value out limit dan value kosong sudah ditolak di screen awal, sehingga data yang masuk screen 2 (0200) pasti OK. Arahan user: validasinya sama dengan screen 2, memanggil logika yang sama, dengan pesan yang sama.

## Perubahan (ZQMI_COA_F02)
| Bagian | Sebelum | Sesudah |
|---|---|---|
| Print screen 0200 (`PRNT`) | cek kosong + out limit ditulis langsung di module | memanggil FORM `CHECK_DETAIL_PRINT`, isi logika sama persis |
| Print screen 0100 (`EXEC`) | langsung `CALL SCREEN 0200` | `CHECK_DETAIL_PRINT` atas IT_DETAIL (data yang akan tampil di 0200). Kalau ada masalah: pesan sama dengan screen 2, tetap di 0100. Kalau OK: masuk 0200 |
| FORM baru `CHECK_DETAIL_PRINT` | – | blok validasi screen 0200 yang dipindah (hitung RANGE_FLAG, cek kosong, cek Lower/Upper Limit, hanya baris dicentang) |

Pesan (sama dengan screen 2):
- Kosong: "Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA."
- Out limit: "Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA."

File:
- Patch: `outputs/ZQMI_COA_F02_outlim_patch.abap`
- Diff: `outputs/ZQMI_COA_F02_outlim.diff`
- Base = sandbox-new dan DEV 3 Des (F02 sama): `outputs/ZQMI_COA_F02_sandbox-new_outlim_base.abap`

## Uji (harness DEV client 130, program DEV tidak diubah)
Tombol Print 0100 dijalankan lewat harness (`UC=1`: module USER_COMMAND_0100 jadi FORM, `CALL SCREEN 0200` dicatat). Per DO dipilih material COA pertama yang tercentang. Suite 23 DO + 0085006288. TOP/F01 = versi sandbox-new (patch urut item).

Di harness RFC tidak ada layar, jadi pesan blokir muncul sebagai error. Teks pesannya dicocokkan dengan hasil cek data versi as-is (aturan screen 2).

Hasil: **24/24 sesuai**.
- 4 DO data OK (6270, 6272, 6277, 6282) tetap masuk 0200, isi detail identik dengan as-is.
- 10 DO out limit diblok dengan pesan limit.
- 10 DO kosong diblok dengan pesan "belum di-record".

Rincian per DO ada di `tabel.md`, hasil mentah di `raw/`.

## Status
- Sandbox-new: F02 1216 baris, RC 0, readback sama dengan file patch. TOP/F01/ALV tidak berubah (TOP/F01 = patch urut item).
- DEV: belum, deploy oleh user. Untuk DEV, F02 ini bisa dipasang sendiri karena tidak bergantung pada patch urut item.
- Belum diuji di SAP GUI. Pesan tipe I DISPLAY LIKE E di screen 0100 perlu dilihat langsung di layar.
