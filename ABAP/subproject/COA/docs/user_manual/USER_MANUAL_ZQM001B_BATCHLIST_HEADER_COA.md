# Panduan Pengguna — `ZQM001B` (Mengatur Kolom Batch List & Header COA)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM001B` |
| **Nama Menu** | Mapping Batch List & Header COA |
| **Pengguna** | Tim QA / QC & Admin Data Master |
| **Kegunaan** | Mengatur kolom apa saja yang muncul pada lembar **Batch List** dan bagian atas (**Header**) dokumen COA per kelompok pelanggan |

---

## 2. Persiapan Sebelum Memulai

1. Pastikan Anda sudah login ke aplikasi **SAP**.
2. Pastikan akun SAP Anda sudah memiliki hak akses menu `ZQM001B` dari tim IT.
3. Pelanggan yang ingin dimasukkan ke suatu kelompok harus berstatus aktif di data pelanggan SAP.

---

## 3. Langkah demi Langkah Menggunakan `ZQM001B`

### Langkah 1 — Membuka Menu `ZQM001B`
Klik kotak pencarian menu di pojok kiri atas SAP, ketik **`ZQM001B`**, lalu tekan **Enter**.

![Mengetik ZQM001B di kotak menu SAP](screenshots/01b_01_ketik_tcode.png)
*Gambar 1: Ketik `ZQM001B` di kotak pencarian menu pojok kiri atas lalu tekan Enter.*

---

### Langkah 2 — Memilih Jenis Pengaturan
Di layar awal **Mapping Batch List & Header COA**, pilih salah satu pengaturan lalu tekan **F8** (ikon jam hijau):
- **Mapping Batch List**: mengatur kolom tabel daftar roll/batch pada lembar Batch List.
- **Mapping Header COA**: mengatur informasi bagian atas dokumen COA (khusus pengiriman Export).

![Layar pilihan modul ZQM001B](screenshots/01b_02_menu_awal.png)
*Gambar 2: Layar awal `ZQM001B` untuk memilih Mapping Batch List atau Mapping Header COA.*

---

### Langkah 3 — Mengenal Tampilan 3 Bagian pada `Mapping Batch List`
Setelah menekan F8 pada **Mapping Batch List**, layar terbagi menjadi 3 bagian:
1. **Bagian Kiri (`Group`)**: daftar kelompok pelanggan. Ada 2 kelompok bawaan:
   - **`DOM-G`**: aturan standar untuk semua pelanggan **Domestik** yang belum dimasukkan ke kelompok khusus.
   - **`EXP-G`**: aturan standar untuk semua pelanggan **Export** yang belum dimasukkan ke kelompok khusus.
2. **Bagian Kanan Atas (`Kolom ...`)**: daftar kolom yang akan tampil di Batch List (maksimal **14 kolom**).
3. **Bagian Kanan Bawah (`Customer di ...`)**: daftar pelanggan yang mengikuti aturan kelompok tersebut.

![Tampilan kelompok standar DOM-G di ZQM001B](screenshots/01b_03_batchlist_domg.png)
*Gambar 3: Tampilan awal `Mapping Batch List per Group` saat memilih kelompok bawaan `DOM-G`.*

---

### Langkah 4 — Melihat & Mengatur Kolom Kelompok Khusus (Contoh: `DOM-01` & `EXP-01`)
Klik nama kelompok di bagian kiri (misalnya **`DOM-01`**) untuk melihat isi kolom dan daftar pelanggannya.

![Tampilan kelompok DOM-01 di ZQM001B](screenshots/01b_04_batchlist_dom01.png)
*Gambar 4: Klik `DOM-01` untuk melihat 8 kolom aktif dan daftar 20 pelanggan di dalamnya.*

Klik kelompok lain seperti **`EXP-01`** untuk melihat perbedaan kolom Export.

![Tampilan kelompok EXP-01 di ZQM001B](screenshots/01b_05_batchlist_exp01.png)
*Gambar 5: Klik `EXP-01` untuk melihat 11 kolom aktif dan daftar 20 pelanggan Export.*

#### Cara Mengubah Pengaturan di Layar Ini:
- **Membuat kelompok baru**: klik **Baru**, atau pilih kelompok yang mirip lalu klik **Copy**.
- **Menambah kolom**: klik **Tambah kolom**, pilih kolom yang diinginkan, atur **Label di Batch List**, pilih ukuran **Size** (`S`/`M`/`L`), dan pastikan kotak **Aktif** tercentang.
- **Mengubah urutan kolom**: pilih baris kolom lalu klik tombol panah **Naik (`^`)** atau **Turun (`v`)**.
- **Menambah atau memindahkan pelanggan**: gunakan tombol **Assign customer** atau **Pindah group** di panel kanan bawah.
- **Menyimpan perubahan**: klik tombol **Simpan** di kiri atas (atau klik **Muat ulang** untuk membatalkan editan).

---

### Langkah 5 — Mengatur Bagian Atas Dokumen (`Mapping Header COA`)
Kembali ke menu awal `ZQM001B`, pilih **Mapping Header COA**, lalu tekan **F8**. Tampilannya sama-sama terbagi 3 bagian, dengan kelompok bawaan **`EXP-G`** dan kelompok khusus pelanggan Export (maksimal **16 kolom**).

![Tampilan Mapping Header COA di ZQM001B](screenshots/01b_06_header_expg.png)
*Gambar 6: Layar `Mapping Header COA per Group` menampilkan kelompok bawaan `EXP-G` beserta daftar kelompok Export lainnya.*

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Perubahan Anda **baru tersimpan** setelah menekan tombol **Simpan** di pojok kiri atas. Jika layar ditutup sebelum klik Simpan, seluruh perubahan akan hilang.
> 2. **Jangan menghapus kelompok bawaan `DOM-G` dan `EXP-G`**, karena kedua kelompok ini menjadi cadangan otomatis untuk pelanggan yang belum masuk kelompok khusus.
> 3. Setiap pelanggan hanya boleh terdaftar di **satu kelompok** saja agar layout cetakan tidak bentrok saat mencetak COA di `ZQM002`.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Pelanggan tidak bisa ditambahkan lewat **Assign customer** | Data pelanggan tersebut berstatus nonaktif / dihapus di sistem SAP. | Pastikan kode pelanggan benar dan masih aktif. |
| Perubahan kolom tidak muncul saat cetak di `ZQM002` | Lupa klik **Simpan**, atau pelanggan tersebut ternyata terdaftar di kelompok lain. | Cek posisi kelompok pelanggan di panel kanan bawah, edit kelompok yang tepat, lalu klik **Simpan**. |
| Tidak bisa menambah kolom baru | Jumlah kolom aktif sudah mencapai batas maksimal (14 untuk Batch List, 16 untuk Header). | Hilangkan centang **Aktif** atau hapus kolom yang tidak terpakai terlebih dahulu. |
