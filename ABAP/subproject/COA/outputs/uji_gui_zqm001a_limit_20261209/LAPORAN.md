# Uji GUI ZQM001A – tolak Lower Limit > Upper Limit (sandbox-new)

Tanggal: 9 Des 2026 · Sesi PCR TRST-BUDI (display :120), user TRSTDEV client 130.
Catatan sistem: GUI menampilkan database "TRD" dengan banner "SAP SANDBOX NEW COMPANY BB2".
Data GUI sama dengan data sandbox-new di gateway (SRAACI/PAACTSTD 25–35, baris customer 1141000514 26–34),
dan patch `CHECK_LIMIT_ORDER` aktif di sesi ini, jadi ini sandbox-new.

## 1. Upload (`01_upload_hasil.png`, file `upload_limit_test.txt`)
Semua baris memakai kunci yang sudah ada, jadi tidak ada yang tertulis.

| Baris | Lower–Upper | Remarks di layar | Hasil |
|---|---|---|---|
| SRAACI / PAACELMD | 230–140 | Lower Limit 230 is greater than Upper Limit 140! | ditolak, sesuai |
| SRAACI / PAACTSTD | 25–35 | SRAACI / Umum / PAACTSTD : is exist, use Edit to change...! | lolos cek limit, sesuai |
| SRKPNI / PCDRTSTD | 40–22 | Lower Limit 40 is greater than Upper Limit 22! | ditolak, sesuai |
| SRKPNI / PCDRELMD | 120,5–240 | SRKPNI / Umum / PCDRELMD : is exist, use Edit to change...! | lolos cek limit (koma dibaca desimal), sesuai |

## 2. Edit (`02_edit_ditolak.png`)
SRAACI / PAACTSTD (tanpa customer): Upper Limit 35.00 diubah ke 20 (Lower 25), lalu Change Data →
baris merah, Remarks "Lower Li…" (pesan batas). Dicek ulang lewat RFC: nilai di tabel tetap 25.00–35.00, tidak berubah.

## Catatan
- Kolom Remarks pada layar Edit terpotong ("Lower Li…"); lebar kolom bisa diperlebar user, tidak diubah.
- Tidak ada data yang ditulis/diubah di tabel ZMAP_COA.
- Sesi dikembalikan ke SAP Easy Access, tidak di-logout karena login dari user.
