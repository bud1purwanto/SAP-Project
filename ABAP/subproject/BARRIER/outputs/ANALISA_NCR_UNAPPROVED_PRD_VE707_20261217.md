# Analisa: 4 roll VE707 muncul lagi di NCR unapproved list (PRD, 16 Des 2026)

Sumber: email Hattori 16 Des 17:29 JST (= 15:29 WIB), "4 rolls with 0 kg have appeared again in the NCR unapproved list".
Data: Production AIX (PRT), baca saja, 17 Des 2026.

## Roll → batch

| No Roll | Batch SR (SRRPAI) | Stok TTE |
|---|---|---|
| C1 RPA 106 106 1 01 01 | 0034132852 | 0 (2309/2310/2801) |
| C1 RPA 106 106 1 01 02 | 0034132853 | 0 |
| C1 RPA 106 106 1 02 01 | 0034132855 | 0 |
| C1 RPA 106 106 1 02 02 | 0034132856 | 0 |

Lot inspeksi (dari batch wakil 0034132852):

| Lot | UD | Tanggal UD |
|---|---|---|
| 050001566060 | NCR | 18.11.2026 10:20:46 |
| 050001566061 | PASS | 18.11.2026 10:20:47 |
| 050001566062 | PASS | **16.12.2026 08:49:46** |

## ZLOG_BARRIER (4 batch polanya sama)

| Versi | Judgement | NCR Approval | CanBeShip | Deletion | Dibuat | Diubah |
|---|---|---|---|---|---|---|
| 000001 | NCR | Approved | O | X | 24.11 00:15 TRST-BASIS | 16.12 15:29–15:37 MG_E03 |
| 000002 | NCR | Approved | O | | 16.12 15:37:26 MG_E03 | 17.12 00:10–00:12 TRST-BASIS |

## Kronologi

1. 24 Nov: V1 NCR, lalu di-approve.
2. 16 Des 08:49: UD lot 050001566062 (PASS) masuk, lebih baru dari V1 (24 Nov).
3. PRD `GET_JUDGEMENT` masih versi lama: baris ZLOG dipakai hanya jika CPUDT/CPUTM ≥ waktu UD.
   V1 diabaikan → NCR approval tampil kosong → 4 roll masuk NCR unapproved list (yang dilihat Hattori ±15:29 WIB).
4. 16 Des 15:29–15:37 run MG_E03: `INSERT_JUDGEMENT` versi lama soft-delete V1 dan buat V2.
   V2 menyalin isi V1 (termasuk `Approved`) sehingga sekarang tampil Approved lagi.

## Kesimpulan

- Kasus sama dengan temuan DEV 26 Nov (`ANALISA_NCR_HILANG_DEV_20261126.md`): UD baru setelah approval → approval diabaikan.
- Sudah tercakup perbaikan: source QA (TRQ) berisi `GET_JUDGEMENT` "Approved dipakai tanpa cek waktu UD",
  guard `INSERT_JUDGEMENT` (tidak buat versi baru bila Approved), dan syarat hitung ulang `ITAB-NCR_APPROVAL NE 'Approved'`.
- Source PRD (PRT, 3.560 baris) belum berisi ketiganya. QA 3.708 baris.
- Saat ini 4 batch sudah Approved lagi (V2), jadi seharusnya tidak muncul di list lagi; bisa muncul lagi untuk batch lain
  setiap ada UD baru setelah approval, sampai patch masuk PRD.
