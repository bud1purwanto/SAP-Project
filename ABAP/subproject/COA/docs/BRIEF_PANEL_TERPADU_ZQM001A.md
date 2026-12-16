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
