# Uji GUI ZQM001B – group General tanpa customer (10 Des 2026)

Sistem: sandbox-new (TRD 130), sesi TRST-BUDI di display :120. Program ZMAP_COA_BATCH (patch 10 Des). Tanpa Save, data mapping tidak berubah.

| No | Skenario | Hasil | Bukti |
|---|---|---|---|
| 1 | Pilih group DOM-G, klik Assign customer | Ditolak, pesan "Group default (General) tidak bisa di-assign customer" | tc1_assign_domg_ditolak.png |
| 2 | Pilih customer di DOM-02, klik Pindah group | Popup hanya berisi DOM-01 dan EXP-01; DOM-G, EXP-G (dan DOM-02 sendiri) tidak ada | tc0_dom02_customer_terpilih.png, tc2_popup_pindah.png |
| 3 | Tutup popup tanpa memilih | DOM-02 tetap 3 customer, tidak ada perubahan | – |

Belum diuji: Assign ke EXP-G (kode sama dengan DOM-G), mode Header COA Export, kasus "tidak ada group lain".
Catatan: popup tampil penuh layar dan kotak tabel tidak rapi di Java GUI/Xvfb, isi tabel benar.

## Mode Header COA (ZQM001B → Mapping Header COA), uji 10 Des 2026

Sistem sama (sandbox-new, :120), tanpa Save.

| No | Skenario | Hasil | Bukti |
|---|---|---|---|
| 4 | Pilih group EXP-G, klik Assign customer | Ditolak, pesan "Group default (General) tidak bisa di-assign customer" | hc1_header_assign_expg_ditolak.png |
| 5 | Pilih customer di EXP-CONT, klik Pindah group | Popup berisi 9 group khusus (EXP-DDAT, LC, LIF, PART, RAW, THK-GRM, WID, WID-MFR, WID-SHP); EXP-G dan EXP-CONT tidak ada | hc0_header_expcont_terpilih.png, hc2_header_popup_pindah.png |
| 6 | Tutup popup tanpa memilih | Tidak ada perubahan | – |

Belum diuji: pesan "Tidak ada group lain untuk tujuan pindah".
