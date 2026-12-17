# Uji GUI ZQM001A (`ZMAP_COA_MIC`) di DEV AIX (`TRD` Client `130`)

| Atribut | Isi |
|---|---|
| Tanggal | 17 Desember 2026 (`11:01–11:13 WIB`) |
| Sistem | Development AIX (`TRD`, client `130`, host `192.168.2.8` / `trsteccdev`) |
| Klien | SAP GUI for Java 8.10 rev 6, PCR `:121` (`DISPLAY=:121`) |
| Program aktif | `ZMAP_COA_MIC` (`7.173` baris, `0 diff` vs [ZMAP_COA_MIC.abap](../src/ZMAP_COA_MIC.abap)), `CUAD SEL1000` + `MAIN101`–`104`, screen `0100`/`1000`/`9000`, `DWINACTIV = 0` |
| Mode uji | **Zero DB write** (tidak klik `Simpan`, `Change Data`, `Create Data`, maupun `Delete Data`) |
| Hasil | **14/14 skenario PASS** (`0` write DB, `0` lock sisa `ZMAP_COA`, `0` dump `SNAP` baru) |

## Hasil per skenario

| No | Skenario | Status | Hasil & Bukti |
|---:|---|---|---|
| 1 | Selection Screen `1000` (`ZQM001A`) | PASS | Tampil rapi (`Tambah Data`, `Ubah Data`, `Lihat Data`, `Upload File`, `Download Template`), tanpa tombol toolbar `FC01` nyasar. [Sel 1000](../outputs/uji_gui_dev_zqm001a_20261217/01_zqm001a_sel1000.png) |
| 2 | Menu `Goto -> Panel Terpadu` (`SEL1000`) | PASS | Entri `Panel Terpadu` (`NV_OPEN`) muncul di urutan atas menu `Goto`. [Menu Goto](../outputs/uji_gui_dev_zqm001a_20261217/02_goto_menu_panel_terpadu.png) |
| 3 | Buka Panel Terpadu (`9000`) mode edit | PASS | Terbuka dalam mode edit penuh (`Simpan`, `Muat ulang`, `Upload`, `Legenda`, `Mode Klasik`), tanpa lock. [Panel awal](../outputs/uji_gui_dev_zqm001a_20261217/03_panel_terpadu_awal.png) |
| 4 | Pilih material `SRAABI` (Umum & ringkasan customer) | PASS | Menampilkan `11` MIC Umum dan `2` customer khusus (`1141000026`, `1141000506`) + `1141100304` (`Kembali ke umum`). [SRAABI Umum](../outputs/uji_gui_dev_zqm001a_20261217/04_sraabi_umum.png) |
| 5 | Pilih customer khusus `1141000506` | PASS | Panel kanan berganti ke `10` MIC `CAHAYA BINTANG PLASTINDO` dengan sorotan sel oranye beda nilai & tombol `Samakan dgn umum` / `Ke umum`. [Cust 1141000506](../outputs/uji_gui_dev_zqm001a_20261217/05_sraabi_cust_1141000506.png) |
| 6 | Pratinjau mapping customer | PASS | Popup `Pratinjau SRAABI - 1141000506` menampilkan `10` MIC `Dicetak` dan `1` MIC `Tidak dicetak` (`PAABTH00`). [Pratinjau](../outputs/uji_gui_dev_zqm001a_20261217/06_pratinjau_cust.png) |
| 7 | F4 kontekstual (`Method` & `Lower Limit`) | PASS | F4 `Method` (`28` entri) dan F4 `Lower Limit` (`3` entri: `Inspection Plan`, `Master QPMK`, `ZMAP_COA`) terbuka normal tanpa dump. [F4 Method](../outputs/uji_gui_dev_zqm001a_20261217/07_f4_method.png), [F4 Lower](../outputs/uji_gui_dev_zqm001a_20261217/07b_f4_lower.png) |
| 8 | Legenda 7 warna | PASS | Popup `Legenda warna` menampilkan seluruh 7 warna termasuk `Hijau muda` (Baru) dan `Kuning` (Ubah). [Legenda 7 warna](../outputs/uji_gui_dev_zqm001a_20261217/08_legenda_7_warna.png) |
| 9 | Upload Tambah+Ubah -> Popup ALV Preview | PASS | Fixture [dev_panel_upload_preview.txt](../outputs/uji_gui_dev_zqm001a_20261217/dev_panel_upload_preview.txt) terbaca lengkap: `Preview Upload: 5 brs (1 Baru, 1 Ubah, 1 Sama, 2 Tolak)` — `BARU` (`C500` hijau muda, centang), `UBAH` (`C300` kuning + sel `Lower` oranye `11 -> 12`, centang), `SAMA` (putih, disabled), `DILEWATI` (`C600` merah, hapus, disabled), `ERROR` (`C610` merah tua, `Lower > Upper`, disabled). [Popup Preview](../outputs/uji_gui_dev_zqm001a_20261217/09_upload_preview_popup.png) |
| 10 | Upload Preview -> Cancel | PASS | Status bar menampilkan `Upload dibatalkan.`, buffer layar tetap bersih tanpa tag baru/ubah. [Cancel Preview](../outputs/uji_gui_dev_zqm001a_20261217/10_upload_preview_cancel.png) |
| 11 | Upload Preview -> OK masuk buffer (`BARU` & `UBAH`) | PASS | Status bar `1 baris baru, 1 diubah masuk layar ( 3 dilewati/error). Cek lalu klik Simpan.`; `(UMUM)` tampil `PAABDS00` hijau muda `C500` (`Baru (blm smp)`); customer `1141000506` tampil kuning `C300` (`Ubah (blm smp)`) dengan `PAABTSMD Lower = 12`. [Buffer Baru Umum](../outputs/uji_gui_dev_zqm001a_20261217/11_buffer_baru_umum.png), [Buffer Ubah Cust](../outputs/uji_gui_dev_zqm001a_20261217/12_buffer_ubah_cust.png) |
| 12 | Keluar `Mode Klasik` dengan perubahan -> `Buang` | PASS | Muncul popup `Perubahan belum disimpan` (`Simpan` / `Buang` / `Cancel`); klik `Buang` membuang seluruh buffer dan kembali ke Selection Screen `1000`. [Popup Buang](../outputs/uji_gui_dev_zqm001a_20261217/13_exit_unsaved_popup.png) |
| 13 | Mode Klasik -> `Display Master Data COA` (`SRVC2I`) | PASS | Menampilkan tepat `14` baris `SRVC2I` (`2` berflag hapus merah + `12` aktif) tanpa dump. [Display SRVC2I](../outputs/uji_gui_dev_zqm001a_20261217/14_klasik_display_srvc2i.png) |
| 14 | Mode Klasik -> `Upload Edit` Preview (`SRVC2I`) & keluar `/n` | PASS | Fixture [dev_klasik_upload_edit.txt](../outputs/uji_gui_dev_zqm001a_20261217/dev_klasik_upload_edit.txt) menghasilkan `Preview: 4 baris dibaca, 1 berubah, 1 tidak berubah, 2 ditolak. Cek lalu Save.` (`1` sel kuning `Lower/Upper`, `1` `No change`, `2` `Remarks` merah). Keluar via `/n` ke `SAP Easy Access`. [Upload Edit Preview](../outputs/uji_gui_dev_zqm001a_20261217/15_klasik_upload_edit_preview.png), [Easy Access](../outputs/uji_gui_dev_zqm001a_20261217/16_easy_access_clean.png) |

## Verifikasi Zero Write, Lock, dan Dump (DEV AIX `TRD` 130)

- **Readback `ZMAP_COA`:** [before_dev_snapshot.json](../outputs/uji_gui_dev_zqm001a_20261217/before_dev_snapshot.json) vs [after_dev_snapshot.json](../outputs/uji_gui_dev_zqm001a_20261217/after_dev_snapshot.json) — **`0 diff`** (`SRAABI` `46` baris, `SRVC2I` `14` baris identik 100%).
- **Lock `ENQUEUE_READ` (`GNAME = 'ZMAP_COA'`):** `NUMBER = 0`, `ENQ = []` (tidak ada lock tersisa).
- **Short Dump `SNAP` (`20261217`):** tetap `16` baris seperti sebelum uji (`0` dump baru terkait `ZMAP_COA_MIC` / `ZQM001A`).

## Catatan Wajib Sebelum Release Transport

- **Status `E071` task `TRDK925090` (CR `TRDK925089`, holder `TRSTDEV`, tiket GLPI `#20558`) — SUDAH DILENGKAPI (`17 Des 2026 11:29 WIB`):** melalui `TR_APPEND_TO_COMM_OBJS_KEYS` (`RC = 0`) + `TR_SORT_AND_COMPRESS_COMM` (`RC = 0`) via `sap-leader-mcp` (`TRSTDEV`, `scripts/_adhoc/dev_bind_zmap_coa_mic_trdk925090.mjs`), entri `LIMU REPS ZMAP_COA_MIC` telah diperbarui dan dikompresi menjadi **`000001 | R3TR | PROG | ZMAP_COA_MIC | LOCKFLAG = X`** dan **`000002 | R3TR | PROG | ZQMI_COA_F01 | LOCKFLAG = X`** (`DWINACTIV = 0`, status `TRDK925089`/`TRDK925090` tetap `Modifiable`).
- Saat release CR ke QA/PRD, tetap tandai `ZMAP_COA_MIC` sebagai objek tambahan pada balasan tiket GLPI `#20558` (karena ruang lingkup awal `#20558` hanya `ZQMI_COA_F01`).
