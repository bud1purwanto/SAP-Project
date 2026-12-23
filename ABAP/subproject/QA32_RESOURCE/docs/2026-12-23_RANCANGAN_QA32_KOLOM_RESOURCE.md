# Rancangan: Kolom Resource di QA32

| Atribut | Isi |
|---|---|
| Status | DRAFT, menunggu review. Belum ada objek yang dipasang di sistem mana pun |
| Tanggal | 23 Desember 2026 |
| Permintaan | Tim QA: tambah kolom Resource di QA32 |
| Tcode terdampak | QA32, QA33, ZQA32A, ZQA32B, ZQA33 (satu program: `RQEEAL10`) |
| Draf kode | `src/ZQM_GET_LOT_RESOURCE.abap` |

## 1. Tujuan
QA bisa melihat mesin yang menghasilkan roll langsung di daftar inspection lot, tanpa membuka ZPP011 atau ZPP016N.

## 2. Aturan pengisian

| Inspection type | Arti | Resource | Cara mengambil |
|---|---|---|---|
| Z02, ZE02 | Jumbo Roll | Mesin JR | Order + dokumen GR di `QALS` -> `AFRU` (`LTXA1` = dokumen GR) -> `CRHD` |
| Z04, ZE04, GR 101 | Slit Roll hasil slitting | Mesin slitting | Batch -> `MSEG` 101 -> combine order (`AFPO-MILL_OC_AUFNR_U`) -> `AFRU` -> `CRHD` |
| Z04, ZE04, GR 531 | Slit Roll hasil mutasi | Mesin slitting | Batch -> `MSEG` 531 -> `MKPF-XABLN` |
| Tipe lain (Z05, Z06, Z0A, Z0B, dll.) | Bukan lot produksi | Kosong | Tidak dicari |

Inspection type menentukan lot mana yang diisi. Khusus SR, jenis GR (101 atau 531) menentukan sumbernya.

## 3. Antisipasi bug cancel

ZPP016N membaca konfirmasi seperti ini:

```abap
SELECT SINGLE ARBID INTO V_ARBID FROM AFRU
  WHERE AUFNR = <FS_MSEG>-COMB.
```

Tidak ada filter cancel dan tidak ada urutan, sehingga baris mana pun bisa terambil.

Kasus nyata PRD, combine order `100007330439` (22 Des 2026):

| Counter | Resource | STOKZ | STZHL | Arti |
|---|---|---|---|---|
| 1 | CFUJI | X | 0 | Konfirmasi yang dibatalkan |
| 2 | **CDAHUA4** | | 0 | **Konfirmasi yang benar** |
| 3 | CFUJI | | 1 | Baris pembatal untuk counter 1 |

Lot terdampak: `050001582412` (batch 0034543621) dan `050001582413` (batch 0034543620).

Filter `STOKZ = ' '` saja tidak cukup, karena baris 3 tetap lolos dan resource-nya juga CFUJI. Rancangan memakai:

1. `STOKZ = ' '` dan `STZHL = '00000000'`, jadi hanya konfirmasi aktif.
2. Jika ada lebih dari satu konfirmasi aktif, ambil yang terbaru.
3. GR yang sudah dibatalkan (102/532) tidak dipakai.

## 4. Objek

| Jenis | Nama | Baru/ubah | Keterangan |
|---|---|---|---|
| Data element | `ZRESOURCE` | Baru | Domain `ARBPL`, label "Resource" |
| Append structure | `ZZCHAR` (`QALS_D02`) | Ubah | Tambah field `ZRESOURCE` |
| Append structure | `ZZCHARACTERISTIC` (`QALS`) | Ubah | Tambah field `ZRESOURCE`, lihat 4.1 |
| Function module | `ZQM_GET_LOT_RESOURCE` | Baru | Semua logika resource, perlu function group baru |
| Enhancement | `ZQME0002` | Ubah | Satu panggilan FM di masing-masing blok |

### 4.1 Kenapa tabel QALS ikut berubah
QA32 memasukkan setiap kolom yang ditampilkan ke daftar SELECT tabel `QALS` (`SELECT_FIELDS_MANIP2_F16`). Kolom yang tidak ada di `QALS` berisiko error saat ditampilkan. Delapan kolom custom yang ada sekarang juga terdaftar di kedua struktur. Nilai di tabel `QALS` tetap kosong, isinya dihitung saat QA32 dijalankan.

### 4.2 Perubahan di ZQME0002
Blok 1 (`CALL_LISTVIEWER_F14`, awal form), setelah `ENDLOOP`, **sebelum** `P_OBJECT_TAB[] = OBJECT_TAB[]`:

```abap
  CALL FUNCTION 'ZQM_GET_LOT_RESOURCE'
    CHANGING
      CT_LOT = OBJECT_TAB[].
```

Blok 2 (`AKTUALISIEREN_F14`, akhir form, dipakai saat refresh): panggilan yang sama setelah `ENDLOOP`.

Logika kolom lama tidak diubah. FM membaca data sekaligus untuk semua lot, bukan per baris.

### 4.3 Cakupan ABAP Git
| Objek | Cakupan |
|---|---|
| `ZQM_GET_LOT_RESOURCE` | Bisa (FUNCTION) |
| `ZZCHAR`, `ZZCHARACTERISTIC` | Versi dan compare bisa (TABLE). Tulis append belum pernah diuji, pakai SE11 |
| `ZRESOURCE` | Tidak didukung, SE11 manual |
| `ZQME0002` | Tipe ENHO tidak didukung. Include `ZQME0002======================E` hanya untuk baca dan compare, ubah lewat SE19 |

**Baseline `ZQME0002`: pakai DEV/PRD.** Isi sandbox-new berbeda (logika halal 26.07.2023, tabel `ZVELI_DETAIL`), jangan disalin utuh ke DEV.

## 5. Hasil validasi (baca saja)

Logika dihitung terhadap data PRD 1-23 Desember 2026:

| Lot | Jumlah | Terisi | Kosong | Alasan kosong |
|---|---|---|---|---|
| SR (Z04/ZE04) | 7.411 | 7.374 | 37 | GR manual MB31, order ZAD2 (26) dan ZBS2 (11), tanpa konfirmasi mesin |
| JR (Z02/ZE02) | 3.769 | 3.579 | 190 | 186 GR dibatalkan, 4 lihat bagian 6 |

Draf ABAP dijalankan sebagai program sementara di sandbox-new: tanpa error sintaks. Jumlah terisi sama dengan hitungan terpisah di luar ABAP:

| Tipe | Lot | Terisi (ABAP) | Terisi (hitungan terpisah) |
|---|---|---|---|
| Z02 | 1.433 | 529 | 529 |
| ZE02 | 266 | 204 | 204 |
| Z04 | 493 | 19 | 19 |
| ZE04 | 301 | 295 | 295 |

Belum diuji: tampilan di QA32, tombol refresh, dan waktu proses pada volume PRD.

## 6. Keputusan yang diperlukan
4 lot JR punya GR aktif tetapi tidak punya konfirmasi aktif:

| Lot | Batch | Order | Penyebab |
|---|---|---|---|
| 040001084492 | 0034534054 | 100007303891 | Konfirmasi dibatalkan |
| 040001084487 | 0034533847 | 100007303886 | Konfirmasi dibatalkan |
| 040001084617 | 0034538523 | 100007303886 | Konfirmasi dibatalkan |
| 040001084334 | 0034528137 | 800000044496 | Tidak pernah ada konfirmasi |

Usulan: biarkan kosong, sama dengan ZPP011.

## 7. Skenario uji

| # | Skenario | Data PRD acuan | Hasil diharapkan |
|---|---|---|---|
| 1 | JR normal | Lot 040001085666 | JROPP06 |
| 2 | SR GR 101 | Lot 050001582648 | PU8902 |
| 3 | SR GR 531 | Lot 050001582844 | CFUJI |
| 4 | SR, konfirmasi pernah dibatalkan | Lot 050001582412 | CDAHUA4, bukan CFUJI |
| 5 | JR, GR dibatalkan | Lot 040001085286 | Kosong |
| 6 | Delivery dan retur | Lot 100000895062, 050001582872 | Kosong |
| 7 | Refresh daftar | Lot no. 1-4 | Nilai tidak berubah |
| 8 | Kolom Resource disembunyikan lalu ditampilkan | Semua | Terisi, tanpa error |
| 9 | Delapan kolom custom lama | Sebelum dan sesudah | Tidak berubah |
| 10 | Waktu proses | Satu bulan lot | Dibandingkan sebelum dan sesudah |

Skenario 4 perlu data tiruan di DEV: konfirmasi dengan mesin A, batalkan, lalu konfirmasi ulang dengan mesin B.

## 8. Urutan pengerjaan
1. Backup `ZQME0002`, `ZZCHAR`, dan `ZZCHARACTERISTIC`.
2. Buat data element, field append, dan FM di sandbox-new.
3. Ubah `ZQME0002`, lalu uji skenario 1-10.
4. Naik ke DEV dan QA setelah disetujui, lalu UAT oleh QA.
5. Transport ke PRD di luar jam sibuk, karena struktur tabel `QALS` ikut diaktifkan.
6. QA menambahkan kolom Resource ke layout yang dipakai.

## 9. Di luar ruang lingkup
- Perbaikan ZPP016N. Bug di bagian 3 tetap ada di report itu sampai diperbaiki terpisah. Untuk data yang terdampak, nilai QA32 dan ZPP016N bisa berbeda, dan QA32 yang benar.
- Perbedaan status `UDRE` antara blok 1 dan blok 2 di `ZQME0002`.
