# Uji GUI: validasi cetak di Print screen 0100 (sandbox-new, 3 Des 2026)

Sistem: Sandbox New Company (TRD 130, eccdevlinux), sesi PCR TRST-BUDI :120, ZQM002. Program sandbox = F02 patch `CHECK_DETAIL_PRINT` (+ TOP/F01 patch urut item). Tidak ada value yang diubah atau disimpan, dan Print COA di screen 0200 tidak diklik.

| DO | Skenario | Material | Isi screen 0100 | Hasil klik Print 0100 | Status |
|---|---|---|---|---|---|
| 0085003817 | Out limit | SRAAAI | Decay Time Treated **174** (limit 0–100), ikon merah | Popup "Ada value MIC di luar Lower/Upper Limit. Ubah value & Save sebelum Print, atau hubungi Tim QA.", tetap di 0100 | SESUAI |
| 0085003828 | Data OK | SREWAI | 5 MIC dalam limit | Masuk screen 0200 (Certificate of Analysis, KZMB-12) | SESUAI |
| 0085004908 | Value kosong + out limit | SREWEI | Optical Density **0.00**, plus Shrinkage TD 1.00 / Thickness 11.00 / MVTR 1.00 out limit | Popup "Ada hasil MIC yang belum di-record, COA tidak bisa dicetak. Silakan hubungi Tim QA.", tetap di 0100 | SESUAI |

Untuk DO 4908, urutan pesan sama dengan screen 2: cek value kosong lebih dulu, baru out limit.

Bukti:
- Screenshot: `gui/01..08_*.png`
- Excel: `UJI_GUI_OUTLIMIT_SCREEN0100_SANDBOX_20261203.xlsx` (sheet Ringkasan + satu sheet per DO)

Catatan sesi: setelah uji, sesi sandbox di-logout dengan `/nex`. Sesi QA (TRQ 320) di :120 juga sudah tidak ada sesudahnya. Belum pasti apakah ikut tertutup oleh `/nex` atau sudah tertutup sebelumnya.
