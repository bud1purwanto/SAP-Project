# Design Brief — Panel Terpadu di ZQM001A

| Atribut | Isi |
|---|---|
| Status | AGREED, putaran 1 |
| Tanggal | 16 Desember 2026 |
| Sumber | Source aktif `ZMAP_COA_MIC` dan `ZMAP_COA_MIC_NEW` di sandbox-new, konfigurasi `TSTC`, dan [hasil GUI Upload Edit](2026-12-16_UJI_GUI_PCR121_ZQM001A_UPLOAD_EDIT.md) |
| Sub-project | COA |
| Server analisa | sandbox-new, client 130, hanya baca |
| Server write yang diusulkan | sandbox-new, client 130, `$TMP` |

## 1. Tujuan

Tambahkan **Goto → Panel Terpadu** pada layar awal `ZQM001A`. Menu membuka panel Material, MIC, dan Customer khusus yang tersedia di prototipe. Tombol **Mode Klasik** kembali ke layar awal transaksi.

## 2. Analisa FS

- `TSTC` menunjukkan `ZQM001A` menjalankan `ZMAP_COA_MIC` pada selection screen 1000. Tidak ada transaksi pada `TSTC` yang langsung menunjuk ke `ZMAP_COA_MIC_NEW`.
- Source aktif `ZMAP_COA_MIC` berisi 1.998 baris, cocok dengan kandidat Upload Edit di workspace. Source aktif prototipe berisi 6.668 baris. Seluruh 30 FORM klasik sama pada kedua source.
- Prototipe memakai GUI status `SEL1000` untuk menu `Goto → Panel Terpadu`, function code `NV_OPEN`, dan selection screen 9000 untuk panel. Status pada layar 9000 memakai `RSSYSTDB %_00` dengan function key 1–5.
- Panel membaca dan menyimpan `ZMAP_COA` memakai perilaku prototipe. Mode Klasik tetap menjadi layar awal dengan Upload New sebagai default. Semua mode klasik termasuk Upload Edit dipertahankan.

## 3. Pertanyaan terbuka

| Yang perlu dikonfirmasi | Oleh |
|---|---|
| Panel Terpadu dan menu Goto pada `ZMAP_COA_MIC` di sandbox-new client 130 | Disetujui Baginda |

## 4. Peta objek

| Kebutuhan | Sumber aktif | Keputusan yang diusulkan |
|---|---|---|
| Menu awal | `ZMAP_COA_MIC_NEW`, `SEL1000`, `NV_OPEN` | Salin satu GUI status ke `ZMAP_COA_MIC` dan pasang handler di selection screen 1000 |
| Panel Material, MIC, Customer | Selection screen 9000, `LCL_NV_HANDLER`, FORM `NV_*`, `BTN_FILL` | Integrasikan blok panel aktif ke `ZMAP_COA_MIC`. Gunakan helper yang sama dengan mode klasik jika sudah tersedia |
| Label panel | Selection text `S_NMAT` pada prototipe | Tambahkan label Material sambil mempertahankan seluruh text pool klasik |
| Penyimpanan | `ZMAP_COA` | Pakai jalur simpan panel dan aturan mode klasik yang sudah ada |

## 5. Opsi

| Opsi | Dampak |
|---|---|
| Integrasi ke report yang dipanggil ZQM001A, diusulkan | Panel dan klasik berada dalam satu report. T-code, varian ALV, screen 100, dan status klasik memakai nama program asal. Tidak ada ketergantungan runtime pada report prototipe |
| Shortcut yang menjalankan prototipe | Source perubahan lebih pendek, tetapi fitur transaksi bergantung pada report kedua dan pengaturan titik masuk khusus |

## 6. Rancangan yang disepakati

Pertahankan `TSTC` dan program prototipe. Tambahkan selection screen 9000 yang dibentuk dari source, event panel, label yang dibutuhkan panel, dan GUI status `SEL1000` pada `ZMAP_COA_MIC`. Pertahankan screen 100, GUI status klasik, selection text klasik, dan 30 FORM klasik yang sudah cocok. Pastikan menu panel kembali ke selection screen yang sama ketika keluar atau memilih Mode Klasik.

## 7. Daftar objek

| Jenis | Nama | Perubahan | Backup sebelum write |
|---|---|---|---|
| REPS, generated selection screen, text elements | `ZMAP_COA_MIC` | Menu entry point, source panel, screen 9000, label panel | Snapshot source dan text pool aktif |
| CUAD | `ZMAP_COA_MIC` | Tambah `SEL1000` | Snapshot konfigurasi CUA aktif, termasuk status klasik |

## 8. Build dan pengujian

1. Pull ulang source dan CUA aktif, cek diff, backup source/text pool/CUA, lalu pasang perubahan di sandbox-new setelah persetujuan.
2. Cek syntax, versi aktif, menu `NV_OPEN`, pemetaan `TSTC`, text pool, dan perbedaan source klasik.
3. Uji GUI lewat PCR :121. Buka Goto → Panel Terpadu, pilih material dan customer, cek toolbar/F4, kembali ke Mode Klasik, buka lagi panel, lalu regresi Display dan preview Upload Edit.
4. Uji ini membaca data mapping dan menghindari penyimpanan nilai baru. Uji simpan positif perlu data uji yang disepakati karena mengubah mapping dan audit.

## 9. Log keputusan

| Putaran | Keputusan | Oleh | Tanggal |
|---|---|---|---|
| 1 | Rekomendasi integrasi panel ke report aktif `ZQM001A` | Codex | 16 Desember 2026 |
| 2 | Biarkan Download Template (ZBC_DOWNLOAD_TEMPLATE) dan Upload tab-delimited as-is; tidak ada perubahan Mode Klasik maupun Panel Terpadu karena perilaku sudah sama dengan klasik | Baginda | 17 Desember 2026 |
| 3 | Sign-off Upload Tambah+Ubah + Popup Preview & pembeda Baru/Ubah di Panel Terpadu ("sudah ok semua ya") | Baginda | 17 Desember 2026 |

## 10. Persetujuan

> Persetujuan Baginda pada 16 Desember 2026: "gas", menjawab konfirmasi perubahan source, text elements, dan GUI status di sandbox-new client 130.

## 11. Target yang diusulkan

`sandbox-new`, client 130, package `$TMP`. Source, text elements, dan GUI status dari report `ZMAP_COA_MIC`.

## 12. Implementasi dan hasil uji

Panel aktif pada `ZMAP_COA_MIC` di sandbox-new client 130, package `$TMP`. `ZQM001A` tetap membuka selection screen 1000. `SEL1000` aktif dengan fungsi `NV_OPEN`. Aktivasi source melalui `Z_RFC_PROGRAM_UPDATE` menghasilkan `EV_SUCCESS=X`, readback 6.660 baris identik, syntax RC 0, dan `DWINACTIV` kosong. Seluruh 30 FORM klasik identik dan entri CUA klasik tetap ada setelah salin satu status.

Perbandingan source aktif menunjukkan `S_NMAT` merupakan selection text sisa pada prototipe. Screen 9000 mengisi petunjuk dari `NVHINT` dan label toolbar dari `BTN_FILL`. Seluruh 22 entri text pool klasik dipertahankan persis.

| Skenario PCR :121 | Status | Hasil |
|---|---|---|
| Goto → Panel Terpadu | PASS | Menu tampil. Klik membuka layar berisi panel Material, MIC, dan Customer. [Menu](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/01_goto_panel.png), [panel awal](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/02_panel_awal.png) |
| Material dan customer | PASS | `SRAABI` menampilkan 11 MIC umum. Pilih customer `1141000026` dan panel MIC beralih ke 12 MIC customer. [Customer khusus](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/03_customer_khusus.png) |
| F4 dan toolbar panel | PASS | F4 Method untuk `PAABTH00` membuka 48 pilihan. Tooltip Mode Klasik terbaca. [F4](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/04_f4_method.png), [tooltip](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/05_tooltip_mode_klasik.png) |
| Mode Klasik dan buka panel ulang | PASS | Tombol Mode Klasik kembali ke layar awal. Menu membuka panel lagi dalam sesi yang sama. [Buka ulang](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/06_panel_dibuka_ulang.png) |
| Regresi Display dan Upload Edit | PASS | Display `SRVC2I` menampilkan data tersimpan. Preview tetap 2 berubah, 1 sama, 6 ditolak dengan warna per sel. [Display](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/07_display_klasik.png), [preview](../outputs/uji_gui_zqm001a_panel_terpadu_20261216/08_preview_upload_edit_klasik.png) |
| Simpan mapping panel, UPDATE dan INSERT aktual | NOT RUN | Uji GUI tidak menyimpan perubahan master COA. Simpan aktual mengubah data dan audit `ZMAP_COA`. |

Backup sebelum pemasangan tersedia untuk [source](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_panel_20261216.abap) dan [GUI status dan text pool](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_panel_20261216_repository.xml).

### Uji simpan 17 Desember 2026

**PASS** melalui PCR :121, sandbox-new client 130. Sampel `SRKPNI / PCDRTSMD / Umum` berasal dari data uji regresi 8 Desember. Dua kali Simpan masing-masing menampilkan `1 baris tersimpan ke ZMAP_COA`.

| Tahap | Lower | Upper | Bukti |
|---|---:|---:|---|
| Sebelum uji | 11 | 18 | [GUI](../outputs/uji_gui_zqm001a_simpan_20261217/01_sebelum.png), [readback](../outputs/uji_gui_zqm001a_simpan_20261217/SRKPNI_PCDRTSMD_before.json) |
| Sesudah simpan | 12 | 18 | [GUI](../outputs/uji_gui_zqm001a_simpan_20261217/03_simpan.png), [readback](../outputs/uji_gui_zqm001a_simpan_20261217/SRKPNI_PCDRTSMD_saved.json) |
| Sesudah pemulihan | 11 | 18 | [GUI](../outputs/uji_gui_zqm001a_simpan_20261217/04_pulih.png), [readback](../outputs/uji_gui_zqm001a_simpan_20261217/SRKPNI_PCDRTSMD_restored.json) |

Seluruh field bisnis dalam snapshot baris uji cocok kembali dengan kondisi awal. Kolom audit perubahan menunjukkan user `TRSTDEV` dan jam SAP `08:25:50` pada penyimpanan pemulihan. INSERT dan simpan melalui Upload Edit klasik di luar skenario uji ini.

### Undelete MIC dan customer

- **Undelete di panel MIC** mengaktifkan kembali baris berstatus hapus yang dipilih di grid atas. Klik nama customer di panel bawah untuk menampilkan MIC khusus customer tersebut, atau pilih `(UMUM)` untuk MIC umum.
- **Undelete di panel customer** mengaktifkan kembali semua MIC berstatus hapus untuk material dan customer khusus yang sedang dipilih, termasuk MIC yang sebelumnya ditandai hapus satu per satu. Customer dengan semua MIC bertanda hapus dapat dipilih dari baris `Kembali ke umum`.
- Perubahan berlaku di layar dahulu. **Simpan** menjalankan validasi sebelum memperbarui `ZMAP_COA`. Setelah simpan berhasil, COA customer dengan MIC khusus aktif memakai daftar MIC khusus yang aktif. Gunakan **Pratinjau** untuk memeriksa hasil sebelum simpan.

### Regresi skenario Panel Terpadu 17 Desember 2026

PCR :121 pada sandbox-new client 130. Uji simpan positif sebelumnya menggunakan `SRKPNI / PCDRTSMD / Umum`. Tambahan uji INSERT dan deletion flag memakai satu fixture baru `SRA9BI / SA9BSTTR / Umum`. [Folder bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/)

| Skenario | Status | Hasil |
|---|---|---|
| Lock dan mode baca saja | PASS | Sesi lain menampilkan pemilik lock. Simpan, Upload, dan toolbar edit hilang. Sesudah keluar dari sesi pemegang lock, buka ulang panel bisa mengedit. Sesudah penutupan tes, lock `ZMAP_COA` kosong. [Bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/01_lock_read_only.png) |
| Naik/Turun MIC | PASS | `PCDRTSTD` pindah 2 → 1 → 2 pada grid. Perubahan urutan tetap di buffer dan kemudian dibuang. [Naik](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/02_naik.png), [Turun](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/03_turun.png) |
| Validasi nilai nonangka dan simpan seluruh batch | PASS | Lower `ABC` ditolak. Baris lain pada batch tidak tersimpan. Snapshot 18 baris `SRKPNI` sebelum/sesudah identik. [Bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/04_validasi_invalid.png) |
| Validasi Lower > Upper | FAIL | Saat Lower 19 > Upper 18 dan baris lain berisi `ABC`, hanya `ABC` ditandai error. Baris limit terbalik lolos validasi. Batch berhenti karena baris `ABC`, sehingga limit terbalik tidak tersimpan. `NV_VALIDATE` belum memanggil `CHECK_LIMIT_ORDER`. [Bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/18_limit_terbalik_tidak_ditolak.png) |
| Keluar ketika ada perubahan dan Muat ulang | PASS | Mode Klasik menampilkan Simpan/Buang/Cancel. Cancel kembali ke panel. Buang kembali ke klasik tanpa simpan. Muat ulang membuang tambahan sementara dan menampilkan data tersimpan. [Keluar](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/05_keluar_belum_simpan.png), [Muat ulang](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/15_muat_ulang.png) |
| Tambah material dan MIC | PASS di grid | `SRA9BI` masuk grid, pemilihan inspection MIC menambah `SA9BSTTR`. [Material](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/06_material_baru.png), [MIC](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/07_tambah_mic.png) |
| Simpan MIC setelah pilih dropdown Mapping | FAIL | Memilih `SR Converting` pada baris manual tampil sebagai `SR CONVERTING` dan baris ditolak saat Simpan. `NV_VALIDATE` membandingkan huruf besar/kecil dengan empat label valid. Baris dari file dengan nilai `SR Converting` lolos. [Bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/08_tambah_mic_simpan_gagal.png) |
| Copy material | PASS di grid | Salin `SRA9BI → SRA9CI` membawa 1 mapping umum dan 2 mapping customer dari buffer. Salinan dibuang. Readback `SRA9CI` kosong. [Bukti](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/14_copy_material.png) |
| Tambah, salin, dan pratinjau customer | PASS di grid | Customer `1141000371` menerima 1 MIC. Salin menambah 1 MIC untuk `1141000436`. Pratinjau menampilkan MIC yang akan dicetak dengan status Belum disimpan. Perubahan customer dibuang. [Tambah](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/11_tambah_customer.png), [Salin](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/12_salin_customer.png), [Pratinjau](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/13_pratinjau_customer.png) |
| Hapus dan Undelete customer | PASS di grid | Pada `SRKPNI / 1141000026`, tiga MIC khusus ditandai hapus, lalu diaktifkan kembali. Muat ulang membuang perubahan buffer. [Hapus](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/19_hapus_customer_buffer.png), [Undelete](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/20_undelete_customer_buffer.png) |
| Upload file panel dan INSERT | PASS | File dua baris menambah satu baris baru dan melewati satu kunci yang sudah ada. Database masih kosong untuk `SRA9BI` sebelum Simpan. Sesudah Simpan terdapat tepat 1 mapping baru aktif. [Upload](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/09_upload_staging.png), [Simpan](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/10_upload_simpan.png) |
| Tandai hapus MIC, Undelete, dan Hapus material | PASS | `SA9BSTTR` disimpan dengan flag X, diaktifkan kembali dengan flag kosong, lalu ditandai hapus lagi lewat Hapus material. Readback memverifikasi tiap tahap. [Tandai hapus MIC](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/16_tandai_hapus.png), [Undelete](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/17_undelete.png), [Status akhir](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/21_cleanup_material.png) |

**Status akhir data.** Satu baris fixture `SRA9BI / SA9BSTTR / Umum` tetap tercatat dengan `DELETION = X`. `SRA9CI` kosong dan semua 18 baris `SRKPNI` cocok dengan snapshot sebelum uji invalid. [Readback akhir fixture](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/SRA9BI_final.json) · [Readback SRKPNI](../outputs/uji_gui_zqm001a_panel_lengkap_20261217/SRKPNI_final.json)

**QA Panel Terpadu: NOT READY** untuk validasi simpan manual. Dua kegagalan di atas perlu ditutup. Uji ini membuktikan tambah/salin melalui grid dan satu INSERT melalui Upload panel. Penyimpanan salinan customer/material dan Save Upload Edit klasik belum diuji.

### Perbaikan dan uji ulang validasi Panel Terpadu

Baginda meminta kedua temuan dibetulkan. Patch satu FORM `NV_VALIDATE` aktif pada `ZMAP_COA_MIC` di sandbox-new client 130. Pilihan mapping dinormalisasi ke empat label resmi sebelum simpan. Pemeriksaan `Lower > Upper` memakai `CHECK_LIMIT_ORDER` yang sudah dipakai Mode Klasik. Syntax check RC 0, 6.679 baris readback identik, `DWINACTIV` kosong. [Backup source](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_panel_validasi_20261217.abap)

| Skenario | Hasil |
|---|---|
| Dropdown Mapping dan simpan aktual | PASS. Pilih `SR Converting` pada `SRKPNI / PCDRTSMD / Umum`. `ZMAP_COA` menyimpan kapitalisasi resmi. Mapping dikembalikan ke `JR Base Film`. [Simpan](../outputs/uji_gui_zqm001a_panel_validasi_20261217/04_dropdown_simpan.png), [pemulihan](../outputs/uji_gui_zqm001a_panel_validasi_20261217/05_mapping_dipulihkan.png) |
| Batch dengan Lower > Upper | PASS. Lower 19 > Upper 18 mendapat Remark error. Baris lain yang valid (Lower 22 → 23) ikut gagal disimpan. Snapshot 18 baris material identik sebelum dan sesudah penolakan. [Batch ditolak](../outputs/uji_gui_zqm001a_panel_validasi_20261217/01_batch_limit_ditolak.png), [Remark](../outputs/uji_gui_zqm001a_panel_validasi_20261217/02_remark_limit.png) |
| Uji rutin tanpa write | PASS 7/7. Empat label mapping, angka desimal koma, limit sama dan limit satu sisi, nilai nonangka, mapping tidak dikenal. Jalur validasi baris baru memakai satu MIC valid yang belum dipetakan. [Hasil RFC](../outputs/uji_gui_zqm001a_panel_validasi_20261217/validasi_nv_rfc.json) |

Kedua temuan tertutup pada uji retest. Uji positif simpan dropdown lewat GUI memakai UPDATE satu baris. Validasi INSERT dijalankan lewat rutin SAP dan INSERT aktual lewat Upload sudah dibuktikan pada regresi sebelumnya. Seluruh field bisnis sampel `SRKPNI` kembali ke baseline. Jejak audit perubahan pada `PCDRTSMD` mencatat uji positif.

### Retest menyeluruh sesudah patch

[Regresi Panel Terpadu dan file](2026-12-17_REGRESI_PANEL_TERPADU_ZQM001A.md) mendokumentasikan 21 PASS, 2 FAIL, dan 1 NOT RUN di PCR :121. Download Template gagal di SAP GUI Java. XLSX yang dipilih langsung masuk buffer sebagai teks acak. Upload TSV, INSERT manual melalui dropdown, copy material/customer sampai Simpan, dan validasi batch lulus. Pada 17 Desember 2026, Baginda memutuskan kedua temuan file tersebut dibiarkan as-is tanpa patch lanjutan karena perlakuannya sudah sama dengan Mode Klasik dan dipahami user.

### Upload Tambah + Ubah dengan Popup Preview (17 Desember 2026)

Atas persetujuan Baginda, fitur `NV_UPLOAD` di Panel Terpadu (`ZMAP_COA_MIC`, `sandbox-new` client `130`, `$TMP`) diperbarui untuk mendukung **Tambah baru (`INSERT`) + Ubah yang berubah (`UPDATE`)** dengan **Popup ALV Preview (`REUSE_ALV_GRID_DISPLAY_LVC`)** sebelum data masuk buffer panel. Mode Klasik (`1–69`, `250–2375`) dan FM `ZBC_DOWNLOAD_TEMPLATE` tetap **0 diff** (`7.173` baris total; [backup sebelum perubahan](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_upload_preview_20261217.abap)).

- **Pembeda di Popup Preview (`NV_UPL_PREVIEW_POPUP` / `NV_UPL_BUILD_PRV`):** `BARU` (`C500` hijau muda, `SEL = 'X'`), `UBAH` (`C300` kuning + highlight sel oranye `COL = 7` via `NV_UPL_DIFF` + `Ubah: <field> <lama> -> <baru>`, `SEL = 'X'`), `SAMA` (putih, disabled), `DILEWATI` (`C600` merah muda untuk berflag hapus / kunci kembar di file, disabled), dan `ERROR` (`C610` merah tua, disabled). Klik **Continue (OK)** memindahkan baris terpilih ke buffer panel (otomatis fokus ke material & konteks customer/umum baris pertama); **Cancel** batal bersih.
- **Pembeda di 3 Panel Utama, Legenda, & Simpan:** Panel MIC membedakan `STAT = 'N'` (`C500` hijau muda, `Baru (upload)`) dan `STAT = 'U'` (`C300` kuning, `Ubah: ...`); Panel Material & Customer membedakan `Baru (blm simpan)` (`C500`) vs `Ubah (blm simpan)` (`C300`) vs `Baru & Ubah` (`C300`); `NV_LEGEND` menampilkan 7 warna (termasuk `Hijau muda` dan `Kuning`); dan `NV_SAVE` menampilkan rincian `<tot> baris tersimpan ke ZMAP_COA (<n> baru, <u> diubah)`.
- **Verifikasi:** `Z_RFC_PROGRAM_UPDATE` `EV_SUCCESS=X`, readback `7.173` baris `0 diff`, `DWINACTIV` kosong, `SYNTAX-CHECK RC 0`, `TP_CNT=22`, CUA utuh (`MAIN101`–`MAIN104` + `SEL1000`, `93` fungsi), `SNAP` `0` dump baru. Uji rutin `RFC_ABAP_INSTALL_AND_RUN` (`0` write DB) **7/7 PASS** termasuk verifikasi warna panel (`C500` vs `C300`). Uji GUI PCR `:121` **PASS** untuk buka Panel Terpadu (mode tampilan karena lock aktif `TRSTDEV` di `KR-IT-BUDI`), [Legenda 7 warna](../outputs/uji_gui_zqm001a_upload_preview_20261217/05_legenda.png), dan kembali ke [Mode Klasik](../outputs/uji_gui_zqm001a_upload_preview_20261217/07_klasik.png). Skenario GUI **Upload Preview, Cancel, OK, Simpan, dan Pemulihan** tercatat **NOT RUN** karena sesi `KR-IT-BUDI` (`TRSTDEV`) memegang lock `ZMAP_COA`. **0 perubahan data** pada `ZMAP_COA` ([snapshot awal](../outputs/uji_gui_zqm001a_upload_preview_20261217/before.json), [TSV uji campuran](../outputs/uji_gui_zqm001a_upload_preview_20261217/upload_mixed_preview.txt)). Baginda menguji langsung di SAP GUI Windows (`KR-IT-BUDI`, `09:51–09:52 WIB`, `SNAP` `0` dump) dan menyatakan **"sudah ok semua ya"**.

### Uji GUI DEV AIX pasca deploy (`TRD` Client `130`, 17 Desember 2026)

Setelah Baginda memasang source `7.173` baris (`0 diff`) dan `CUAD SEL1000` di **DEV AIX (`TRD` `130`)**, dilakukan regresi GUI live lewat PCR `:121` (`trsteccdev`, **0 DB write**): **14/14 skenario PASS** — mencakup `Goto -> Panel Terpadu`, navigasi `SRAABI` + customer `1141000506`, `Pratinjau`, F4 `Method` & `Lower`, `Legenda` 7 warna, Upload `BARU` (`C500`) + `UBAH` (`C300` + sel oranye) + `SAMA` + `DILEWATI` + `ERROR` di Popup Preview, Cancel, OK ke buffer -> keluar `Buang`, serta Mode Klasik `Display` (`14` baris `SRVC2I`) dan `Upload Edit` Preview (`4` baris). Readback `ZMAP_COA` sebelum/sesudah `0 diff`, `ENQUEUE_READ = 0`, `SNAP = 0` dump baru. Catatan transport: task `TRDK925090` (`TRDK925089`) masih mencatat `LIMU REPS ZMAP_COA_MIC`, perlu dilengkapi ke `R3TR PROG ZMAP_COA_MIC` di `SE09` sebelum release. [Laporan lengkap & 16 bukti](2026-12-17_UJI_GUI_DEV_AIX_ZQM001A.md)

### Freeze Kolom Horizontal Panel Material & Panel MIC (17 Desember 2026)

Atas persetujuan Baginda (`AGREED`), Panel Terpadu `ZMAP_COA_MIC` (`sandbox-new` `130`, `$TMP`) ditambahkan freeze kolom horizontal memakai `FIX_COLUMN = 'X'` (tanpa `KEY = 'X'`, agar `ROWCOLOR`/`CELLCOL` tetap utuh; Mode Klasik & `NV_FCAT_CSUM` `0 diff`; [backup sebelum perubahan](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_freeze_col_20261217.abap)):
- `FORM NV_FCAT_MAT`: `MATNR` (`Material`) dan `MAKTX` (`Deskripsi`) diset `FIX_COLUMN = 'X'`.
- `FORM NV_FCAT_ROW` (khusus `PV_PANEL = 'I'`): `SEQ_NO` (`Urut`), `MIC`, dan `MIC_DESC` (`Deskripsi MIC`) diset `FIX_COLUMN = 'X'`.
- **Verifikasi:** push `Z_RFC_PROGRAM_UPDATE` `EV_SUCCESS=X`, readback `7.187` baris `0 diff`, `DWINACTIV=0`, `SYNTAX-CHECK RC 0`, `RS_SYNTAX_CHECK RC 0`, `TEXTPOOL 22`, `CUAD SEL1000`+`MAIN101`–`104` utuh, `SNAP=0` dump, unit test runtime `NV_FCAT_MAT` (`2/7` frozen) & `NV_FCAT_ROW('I')` (`3/11` frozen) & `('K')` (`0/13` frozen) PASS. Uji GUI visual tercatat `NOT RUN`.

### Ringkasan Simpan dan Undo perubahan MIC (21 Desember 2026)

Ringkasan Simpan bersyarat dan Undo perubahan MIC aktif di `sandbox-new`. Undo dapat memulihkan perubahan tersimpan terakhir per MIC selama panel masih terbuka. [Alur dan hasil verifikasi](BRIEF_ZQM001A_RINGKASAN_UNDO.md)

### Mode tampilan saat tabel terkunci (22 Desember 2026)

Source aktif TRS mengonfirmasi Panel Terpadu ZQM001A mengambil lock eksklusif untuk seluruh tabel `ZMAP_COA` saat dibuka. Jika gagal, panel beralih ke mode tampilan, biasanya dengan nama pemegang lock. Simpan, Upload, dan toolbar edit disembunyikan. Setelah pemegang lock keluar, buka ulang panel agar lock dicoba lagi. ZQM001B menjalankan mekanisme serupa pada tabel mapping Batch List atau Header miliknya. Lock kedua transaksi berbeda.

**Interaksi dengan Mode Klasik.** Source aktif TRS dan DEV AIX (7.605 baris) menunjukkan Upload New klasik langsung menjalankan `F_CREATE_DATA` dan Upload Edit klasik menulis melalui `F_CHANGE_DATA` setelah preview dan Save. Keduanya tidak meminta lock SAP yang digunakan Panel Terpadu. Lock itu berlaku untuk jalur yang ikut memintanya. Saat menyimpan perubahan atas baris yang sudah ada, Panel Terpadu membandingkan baris aktual dengan snapshot dan membatalkan batch jika menemukan konflik. Upload klasik yang menyimpan setelah Panel Terpadu masih dapat menimpa nilai pada baris yang sama. Verifikasi ini hanya membaca source.

### Informasi audit MIC (22 Desember 2026)

**Info Audit** aktif di toolbar MIC Panel Terpadu pada sandbox-new (TRS 130), termasuk Mode Tampilan. Pilih satu MIC Umum atau customer untuk membuka popup pembuatan dan perubahan terakhir. Popup membaca nilai tersimpan langsung dari `ZMAP_COA` agar dapat melihat perubahan terbaru dari Mode Klasik. MIC baru akan memiliki audit setelah simpan. Field audit yang kosong ditampilkan sebagai belum tercatat. Baginda mengizinkan aktivasi `ZMAP_COA_MIC` di sandbox-new.

Aktivasi PASS (`EV_SUCCESS=X`, 7.704 baris identik, `DWINACTIV` kosong). Syntax ABAP PASS, format audit 2/2 PASS, regresi ringkasan dan Undo 10/10 PASS. Uji popup di SAP GUI NOT RUN. Tidak ada write data bisnis. [Backup TRS](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_info_audit_20261222.abap)

**Revisi tampilan audit mapping.** Kandidat mengganti popup teks dengan ALV **Audit Mapping COA**, menampilkan identitas material, MIC, dan customer di judul. Baris **Dibuat** dan **Terakhir diubah** masing-masing menampilkan tanggal, jam, user, dan terminal dari `ZMAP_COA`. Nilai kosong ditampilkan sebagai strip. Readback TRS untuk contoh `SRACJI / SACJSHMD / Umum` mengonfirmasi field Created dan Changed memang belum terisi pada mapping tersebut. Syntax check RC 0, uji format 2/2 dan regresi 10/10 PASS. [Backup sebelum revisi](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_audit_alv_20261222.abap)

Baginda mengizinkan aktivasi revisi tampilan pada sandbox-new. Aktivasi PASS dengan `EV_SUCCESS=X`. Source aktif TRS 7.737 baris identik, syntax aktif RC 0 dan `DWINACTIV` kosong. Uji visual SAP GUI NOT RUN. Tidak ada perubahan data bisnis.

**Posisi Audit Mapping.** Tombol dipindah ke item paling kanan di toolbar MIC pada mode edit dan Mode Tampilan. Perubahan satu baris aktif di sandbox-new dengan izin Baginda. Syntax RC 0, regresi 10/10 PASS, readback 7.737 baris identik. Posisi di SAP GUI belum diperiksa. Data bisnis tidak berubah.

**Audit Mapping dilepas (22 Desember 2026).** Atas perintah Baginda, `ZMAP_COA_MIC` di sandbox-new dikembalikan sama dengan DEV AIX (7.605 baris, readback identik, syntax RC 0) karena fitur ini belum ada permintaan user. Fitur disimpan di [audit_mapping_pending_20261222](../src/audit_mapping_pending_20261222/README.md) dan menunggu laporan. Ringkasan Simpan, Undo, dan freeze kolom tetap ada.

**Audit Mapping dipulihkan (23 Desember 2026).** Dengan persetujuan Baginda, popup ALV Audit Mapping dipasang kembali dari patch yang diarsipkan. Tombol di paling kanan toolbar MIC. Perbaikan Back/Exit/Cancel dipulihkan bersama patch audit. Aktivasi sandbox-new PASS, readback 7.745 baris identik, syntax aktif RC 0, `DWINACTIV` kosong, regresi rutin 10/10 PASS. Uji visual SAP GUI NOT RUN. Data bisnis tidak berubah. [Backup sebelum pemulihan](../outputs/ZMAP_COA_MIC_sandbox_new_TRS_before_restore_audit_20261223.abap)
