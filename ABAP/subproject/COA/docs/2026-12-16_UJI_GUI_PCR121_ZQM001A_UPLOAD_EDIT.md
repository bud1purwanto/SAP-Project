# Uji GUI Upload Edit ZQM001A di PCR :121

| Atribut | Isi |
|---|---|
| Tanggal | 16 Desember 2026 |
| Modul | QM |
| Server | Sandbox New Company, client 130, host `eccdevlinux` (`192.168.6.243:3200`) |
| Sesi | PCR `:121`, SAP GUI for Java, `TRSTDEV` |
| Objek | `ZQM001A` / `ZMAP_COA_MIC`, COA no. 24 |

## Ringkasan

Menu dan preview lulus. Change Data dengan nol perubahan dan validasi duplikat Upload New juga lulus. Uji UPDATE dan INSERT yang benar-benar menulis master COA berstatus NOT RUN.

Workbook [Excel hasil uji PCR :121](../outputs/uji_gui_zqm001a_upload_edit_20261216/Laporan_Uji_GUI_PCR121_ZQM001A_Upload_Edit_20261216.xlsx) memuat ringkasan, skenario, detail sembilan baris preview, dan enam screenshot SAP.

## Hasil

| Skenario | Status | Hasil dan bukti |
|---|---|---|
| Menu awal | PASS | Tambah Data, Ubah Data, Lihat Data tampil dalam satu kotak. Upload New terpilih saat transaksi dibuka. Upload Edit memakai blok Upload File yang sama. [Menu](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_01_menu.png) |
| Preview 9 baris `SRVC2I` | PASS | 2 berubah, 1 sama, 6 ditolak. Sel Lower dan Upper pada `PVC2TSMD` serta Sequence pada `PVC2ELMD` kuning. Remarks merah pada dua baris duplikat, limit terbalik, mapping salah, deletion flag, dan MIC tidak ditemukan. Limit yang berbeda di baris limit terbalik tetap kuning. [Preview](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_02_preview.png) |
| Back dari preview, baca ulang lewat Display | PASS | Lower dan Upper `PVC2TSMD` masih kosong. Sequence `PVC2ELMD` masih 4. [Display](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_04_display.png) |
| Change Data tanpa baris valid yang berubah | PASS | 1 sama + 6 ditolak, status `0 baris tersimpan, 6 ditolak.` Ringkasan di status bar tanpa popup. [Hasil Change Data](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_03_change_data_zero.png) |
| Upload New | PASS untuk validasi | `SRVC2I/PVC2TSTD` tertolak di validasi master MIC. Tiga kunci umum `SRKPNI` diverifikasi via Display lalu diunggah ulang dengan file regresi 8 Desember. Ketiganya ditolak sebagai kunci yang sudah ada. [Validasi MIC](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_05_upload_new_validasi_mic.png), [Duplikat](../outputs/uji_gui_zqm001a_upload_edit_20261216/121_06_upload_new_duplikat.png) |
| Simpan nilai baru di Upload Edit dan INSERT baris baru di Upload New | NOT RUN | Master mapping COA dan kolom audit dapat berubah. Uji ini memakai skenario tanpa update atau insert. |

## Temuan UI

- Status bar menunjuk `Save`. Tombol yang menjalankan simpan bernama `Change Data`. Ikon Save standar tidak aktif di ALV.
- `Delete Data` tampil di preview Upload Edit. Tombol itu tidak dijalankan dalam uji ini.
- Setelah Change Data, dua baris gagal validasi nilai tampil merah sepanjang baris. Saat preview, indikator gagal validasi ada di sel Remarks, dan sel nilai yang berubah tetap berwarna kuning.
- SAP GUI Java menolak akses file baru jika path diketik langsung. Memilih file yang sama lewat F4 berhasil.

File input dan bukti disimpan di [folder uji](../outputs/uji_gui_zqm001a_upload_edit_20261216/). Jendela SAP uji dibuat melalui `/oZQM001A` dan ditutup setelah pengujian. Sesi PCR kembali ke layar yang semula aktif.
