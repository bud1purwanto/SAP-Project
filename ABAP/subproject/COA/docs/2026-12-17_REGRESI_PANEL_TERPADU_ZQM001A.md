# Regresi Panel Terpadu ZQM001A

| Atribut | Isi |
|---|---|
| Tanggal | 17 Desember 2026 |
| Sistem | Sandbox New Company, client 130 |
| Klien | SAP GUI for Java, PCR :121 |
| Program aktif | `ZMAP_COA_MIC`, 6.679 baris. Source aktif cocok dengan workspace |
| Hasil | 21 PASS, 2 FAIL, 1 NOT RUN |

## Hasil per skenario

| Skenario | Status | Hasil |
|---|---|---|
| Download Template di PCR Java | FAIL | SAP GUI menolak target penulisan dan file hasil tidak terbentuk. Source server dapat dibaca, dengan header ZIP `504B0304`. [Security Access Violation](../outputs/uji_gui_zqm001a_panel_retest_20261217/02_download_template.png), [status SAP](../outputs/uji_gui_zqm001a_panel_retest_20261217/03_download_status.png) |
| Upload XLSX langsung | FAIL | File XLSX uji diperlakukan sebagai teks dan muncul sebagai 20 baris acak di buffer. Muat ulang membuang semua baris itu. Format yang diharapkan panel adalah teks tab-delimited. [buffer XLSX](../outputs/uji_gui_zqm001a_panel_retest_20261217/07_upload_xlsx_langsung.png) |
| Upload TSV campuran | PASS | Dari empat baris, 1 kunci baru masuk buffer. 3 dilewati karena kunci aktif sudah ada, kunci berflag hapus sudah ada, atau kunci baru terulang dalam file. Simpan memasukkan 1 baris `SRA9BI/SA9BSTNT/Umum`. [buffer](../outputs/uji_gui_zqm001a_panel_retest_20261217/08_upload_tsv_mixed.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_upload_saved.json) |
| Unggah ulang TSV yang sama | PASS | 0 ditambahkan, 4 dilewati. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/41_upload_duplikat_saja.png) |
| Upload TSV customer | PASS | 1 baris customer baru masuk buffer dan tersimpan. 1 kunci customer berflag hapus dilewati. [buffer](../outputs/uji_gui_zqm001a_panel_retest_20261217/43_upload_customer_staging.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_customer_upload_saved.json) |
| Upload file kosong | PASS | 0 ditambahkan, 0 dilewati. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/04_upload_empty.png) |
| Batalkan pemilih file dan simpan kosong | PASS | Panel kembali tanpa perubahan. Simpan menampilkan Tidak ada perubahan. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/42_upload_cancel_noop.png) |
| Upload data master / limit tidak valid | PASS | Material, MIC, customer yang tidak ada, dan Lower 41 > Upper 40 menghasilkan 4 error saat Simpan. Tidak ada INSERT. [bukti GUI](../outputs/uji_gui_zqm001a_panel_retest_20261217/06_upload_invalid_save.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_after_invalid.json) |
| Download di SAP GUI Windows dan putar balik dari file hasil unduh | NOT RUN | Retest menggunakan SAP GUI Java di PCR :121. File hasil Download Template gagal terbentuk di klien itu. |
| Goto Panel Terpadu, Mode Klasik, dan buka ulang | PASS | Layar klasik kembali dan panel bisa dibuka ulang dalam sesi yang sama. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/40_exit_buang.png) |
| Lock dua sesi dan pelepasan lock | PASS | Sesi kedua menampilkan mode baca saja, Simpan dan Upload hilang. Setelah pemegang lock keluar, buka ulang panel memperoleh mode edit. Lock akhir `ZMAP_COA` kosong. [baca saja](../outputs/uji_gui_zqm001a_panel_retest_20261217/37_lock_read_only.png), [mode edit](../outputs/uji_gui_zqm001a_panel_retest_20261217/38_lock_release.png) |
| Legenda | PASS | Enam warna dan artinya tampil. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/29_legenda.png) |
| Baru material tanpa MIC | PASS | `SRA9DI` masuk daftar kosong. Simpan tidak membuat mapping selama belum ada MIC. [bukti](../outputs/uji_gui_zqm001a_panel_retest_20261217/28_baru_tanpa_mic.png) |
| Tambah MIC manual dan simpan dropdown | PASS | `SRA9BI/SA9BSITR/Umum` tersimpan dengan `SR Converting`. Ini mengulang jalur INSERT manual yang sebelumnya gagal. [GUI](../outputs/uji_gui_zqm001a_panel_retest_20261217/10_manual_insert.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_manual_saved.json) |
| Copy material dan simpan | PASS | `SRA9BI → SRA9CI` menyalin dua MIC umum aktif. MIC sumber yang berflag hapus dilewati. [GUI](../outputs/uji_gui_zqm001a_panel_retest_20261217/12_copy_material_save.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9CI_copy_saved.json) |
| Naik/Turun dan simpan | PASS | Uji di `SRA9CI`. `SA9BSITR` berubah urutan 003 → 002 → 003. [Naik](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9CI_naik.json), [Turun](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9CI_turun.json) |
| Tandai hapus MIC, Undelete, Hapus material | PASS | Hapus material menandai kedua MIC `SRA9CI`. Undelete mengaktifkan satu MIC. Hapus MIC menonaktifkan lagi baris yang sama. [Hapus material](../outputs/uji_gui_zqm001a_panel_retest_20261217/16_hapus_material_save.png), [Undelete](../outputs/uji_gui_zqm001a_panel_retest_20261217/17_undelete_mic.png), [Hapus MIC](../outputs/uji_gui_zqm001a_panel_retest_20261217/18_hapus_mic.png) |
| Tambah customer, pilih subset MIC, salin, simpan | PASS | 1 dari 2 MIC umum dipilih. Masing-masing satu baris untuk customer `1141000371` dan `1141000436` tersimpan. [subset](../outputs/uji_gui_zqm001a_panel_retest_20261217/19_tambah_customer_subset.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_customer_saved.json) |
| Pratinjau mapping khusus dan fallback umum | PASS | Mapping khusus menampilkan satu MIC dicetak dan satu tidak dicetak. Sesudah semua MIC customer itu ditandai hapus, pratinjau menampilkan dua MIC umum. [mapping khusus](../outputs/uji_gui_zqm001a_panel_retest_20261217/21_pratinjau_customer.png), [fallback](../outputs/uji_gui_zqm001a_panel_retest_20261217/25_preview_fallback.png) |
| Samakan dengan umum dan navigasi Ke umum | PASS | Lower customer di buffer 37 kembali ke nilai umum 36. Ke umum memindahkan konteks ke MIC umum. Simpan berhasil. [Samakan](../outputs/uji_gui_zqm001a_panel_retest_20261217/22_samakan_umum.png), [Ke umum](../outputs/uji_gui_zqm001a_panel_retest_20261217/23_ke_umum_simpan.png) |
| Hapus/Undelete customer dan simpan | PASS | Flag `1141000371` berubah kosong → X → kosong. Customer lain tetap aktif sampai tahap pembersihan fixture. [Hapus](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_cust_flagged.json), [Undelete](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_cust_undeleted.json) |
| F4 lima kolom dan isi nilai | PASS | [Deskripsi](../outputs/uji_gui_zqm001a_panel_retest_20261217/30_f4_desc.png), [Lower](../outputs/uji_gui_zqm001a_panel_retest_20261217/30_f4_lower.png), [Upper](../outputs/uji_gui_zqm001a_panel_retest_20261217/30_f4_upper.png), [UoM](../outputs/uji_gui_zqm001a_panel_retest_20261217/30_f4_uom.png), dan [Method](../outputs/uji_gui_zqm001a_panel_retest_20261217/30_f4_method.png) membuka pilihannya. Pilih Lower dari QPMK mengisi 16.00. [hasil pemilihan](../outputs/uji_gui_zqm001a_panel_retest_20261217/31_f4_pilih_lower.png) |
| Keluar dengan perubahan dan Muat ulang | PASS | Cancel menyisakan perubahan, Simpan menyimpan lalu kembali ke klasik, Buang menutup tanpa perubahan. Muat ulang membuang preview XLSX dan upload invalid. [Cancel](../outputs/uji_gui_zqm001a_panel_retest_20261217/33_exit_cancel.png), [Simpan](../outputs/uji_gui_zqm001a_panel_retest_20261217/34_exit_simpan.png), [Buang](../outputs/uji_gui_zqm001a_panel_retest_20261217/40_exit_buang.png) |
| Validasi batch campuran valid dan invalid | PASS | Lower 19 > Upper 18 ditolak. Perubahan valid Lower 22 → 23 dalam batch ikut tidak tersimpan. Readback 18 baris identik dengan kondisi sebelum percobaan. [GUI](../outputs/uji_gui_zqm001a_panel_retest_20261217/39_valid_invalid_atomik.png), [readback](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRKPNI_after_atomic.json) |

## Analisa temuan file

- `ZBC_DOWNLOAD_TEMPLATE` memakai pemisah Windows dan menurunkan kapitalisasi seluruh path target. Di PCR Java, folder yang dipilih berubah dari `TRST-BUDI` menjadi `trst-budi` dan nama file disambung dengan backslash. Penolakan akses terjadi pada path hasil transformasi. Pembacaan empat byte pertama file sumber di server berhasil. Bukti ini belum memverifikasi seluruh workbook.
- `NV_UPLOAD` mengirim file ke `GUI_UPLOAD` dalam mode `ASC` dengan pemisah field dan membolehkan semua tipe file di dialog. XLSX biner perlu ditolak sebelum pengisian grid jika panel tetap menerima format tab-delimited.

## Status data akhir

- Tujuh baris uji baru tetap tercatat di sandbox dengan `DELETION=X`. `SRA9BI` memiliki lima baris baru dan satu fixture lama yang juga berflag hapus. `SRA9CI` memiliki dua baris baru, keduanya berflag hapus. [SRA9BI akhir](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9BI_final.json), [SRA9CI akhir](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRA9CI_final.json)
- Lower `SRKPNI / PCDRTSMD / Umum` kembali ke 11 setelah uji Simpan dari popup keluar. Seluruh field bisnis pada 18 baris sampel cocok dengan baseline. Jejak audit pada baris uji tetap mencatat pengujian. [sebelum](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRKPNI_before.json), [setelah pemulihan](../outputs/uji_gui_zqm001a_panel_retest_20261217/SRKPNI_restored.json)
- Tidak ada pemasangan source pada regresi ini. Folder bukti memuat file input dan screenshot. `04_direct_xlsx.xlsx` adalah file uji buatan untuk skenario format salah.

## Keputusan Baginda

- Pada 17 Desember 2026, Baginda memutuskan kedua temuan file (`Download Template` melalui `ZBC_DOWNLOAD_TEMPLATE` dan `Upload` `GUI_UPLOAD` mode `ASC` tab-delimited) dibiarkan *as-is* tanpa patch kode, karena perlakuannya identik dengan Mode Klasik yang sudah fix dan dipahami user.
- Source aktif `ZMAP_COA_MIC` (6.679 baris di `sandbox-new` client 130) dan FM `ZBC_DOWNLOAD_TEMPLATE` (`FUGR ZABAP`) tidak disentuh.
