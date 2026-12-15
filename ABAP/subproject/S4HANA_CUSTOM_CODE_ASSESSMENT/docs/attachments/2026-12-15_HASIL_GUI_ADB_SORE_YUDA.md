# Hasil GUI ADB 130, 15 Des 2026 sore (16:50-16:55)
Konteks: PoC S/4HANA 1909, sandbox ADB client 130. DEC-S120 (izin GUI) dan DEC-S121 (periode MM 2023/11, tanggal manual Nov 2023). Catatan: tanggal sistem ADB berjalan di 2021 (AEDAT 20210105, dump 05.01.2021).

## 1. Maintenance plan 30000-30003 (IP02) - SELESAI
| Plan | TRP ref | STADT | HORIZ | STICH | FABKL | SFAKT |
|---|---|---|---|---|---|---|
| 30000 | 31170 | 20231101 | 092 | 1 | ZT | *00 |
| 30001 | 31171 | 20231101 | 092 | 1 | ZT | *00 |
| 30002 | 33445 | 20231101 | 088 | 1 | ZT | *00 |
| 30003 | 35142 | 20231101 | 088 | 1 | ZT | *00 |
Read-back MPLA RFC sesudah simpan. Nilai = TRP kecuali STADT (TRP 2012, sengaja Nov 2023). IP10/start scheduling TIDAK dijalankan; diputuskan saat uji PM. Pemetaan TRP mengikuti arahan koordinator; belum dicek ulang di log.

## 2. SPAD LOCL - SELESAI
TSP03D ADB: PASTANDORT LOCAL, PAMSG LOCAL, SAPWIN, method G. Sama dengan TRP.

## 3. Output faktur 0090000002 - GAGAL di print preview (temuan ABAP)
- VF02: ZD00 sudah ada (Invoice Local, partner BP 1141000284, medium 1 Print output). Tidak perlu tambah; tidak disimpan.
- VF03 > Issue Output To > ZD00 > Print preview: SHORT DUMP.
  - Runtime error CONVT_NO_NUMBER, exception CX_SY_CONVERSION_NO_NUMBER
  - Program ZSDF_INV_LOCAL, FORM F_COLLECT_DATA
  - Short text: "21.000.000" cannot be interpreted as a number
  - Dugaan (confidence sedang): program memformat net value 21.000.000 IDR ke string (WRITE/format user dengan titik ribuan) lalu memindahkan ke field numerik. Cek ST22 untuk baris source; cek juga format desimal user (SU01) vs TRP.
- Bukti: screenshot dump tersimpan di sesi agent (tool-results). Test Lead ABAP disarankan buka ST22 ADB, tanggal 05.01.2021 16:51:51.
- Tidak ada cetak fisik.

## 4. Reserved JRAANI plant 2000 - SELESAI (baca saja)
RESB aktif (BDART AR, movement 261, BDTER 20.11.2023, tanpa LGORT/batch):
| Reservasi | Order | Qty |
|---|---|---|
| 0000000033 | E20000900011 | 1 KG |
| 0000000034 | E20000900012 | 1 KG |
| 0000000040 | E29999999998 | 1 KG |
(0000000028 / E20000900010 sudah dihapus, XLOEK X.)
Total 3 KG. "3.000 KG" di MMBE = 3,000 KG (3 desimal), bukan tiga ribu (confidence tinggi). Order E2... = order PP/proses dari dry run. MARD F005 unrestricted 0.

## Rollback
Lihat MUAT/LOG_PEMUATAN_ADB.md entri 16:51-16:53.
