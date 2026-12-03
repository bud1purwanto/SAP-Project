# Panduan Pengguna — `ZQM001A` (Mengatur Data Master Parameter COA)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM001A` |
| **Nama Menu** | Mapping COA |
| **Pengguna** | Tim QA / QC & Admin Data Master |
| **Kegunaan** | Mengatur daftar parameter uji, batas toleransi, satuan, metode uji, dan urutan tampil pada sertifikat COA |

---

## 2. Persiapan Sebelum Memulai

1. Pastikan Anda sudah login ke aplikasi **SAP**.
2. Pastikan akun SAP Anda sudah memiliki hak akses menu `ZQM001A` dari tim IT.
3. Jika ingin mengunggah data massal lewat Excel, siapkan file Excel menggunakan tombol **Download Template** yang ada di dalam menu ini.

---

## 3. Langkah demi Langkah Menggunakan `ZQM001A`

### Langkah 1 — Membuka Menu `ZQM001A`
Klik kotak pencarian menu di pojok kiri atas SAP, ketik **`ZQM001A`**, lalu tekan tombol **Enter** di keyboard.

![Mengetik ZQM001A di kotak menu SAP](screenshots/01a_01_ketik_tcode.png)
*Gambar 1: Ketik `ZQM001A` di kotak pencarian menu pojok kiri atas lalu tekan Enter.*

---

### Langkah 2 — Memilih Mode Pekerjaan
Layar awal **Mapping COA** akan terbuka dengan 4 pilihan pekerjaan:
- **Upload Master Data COA**: mengunggah banyak data sekaligus dari file Excel.
- **Add New Master Data COA**: menambah data baru satu per satu langsung di layar.
- **Edit Master Data COA**: mengubah atau menonaktifkan data yang sudah tersimpan.
- **Display Master Data COA**: melihat data saja tanpa mengubah apa pun.

![Layar awal mode Upload ZQM001A](screenshots/01a_02_menu_upload.png)
*Gambar 2: Layar awal `ZQM001A` saat memilih mode Upload beserta tombol Download Template.*

---

### Langkah 3 — Cara Mengunggah Data Massal dari Excel (`Upload Master Data COA`)
1. Pilih lingkaran **Upload Master Data COA**.
2. Klik tombol **Download Template** untuk mengunduh format file Excel resmi ke komputer Anda.
3. Buka file template di Excel dan isi kolom-kolom berikut sesuai kebutuhan:

| Urutan | Nama Kolom | Wajib Diisi | Contoh Pengisian |
|:-:|:--|:-:|:--|
| 1 | Material Number | Ya | `SRAABI` |
| 2 | Master Insp. Char (Kode Parameter) | Ya | `PAABTH00` |
| 3 | MIC Description (Nama Parameter di COA) | Ya | `Thickness` |
| 4 | Lower Limit (Batas Bawah) | Jika ada | `19.40` |
| 5 | Upper Limit (Batas Atas) | Jika ada | `20.60` |
| 6 | Unit of Measure (Satuan) | Jika ada | `um` |
| 7 | Customer (Kode Pelanggan) | Opsional (kosongkan jika berlaku umum) | `1141000004` |
| 8 | Method Testing (Metode Uji) | Jika ada | `ASTM D 374` |
| 9 | Mapping for Get Insp. (Sumber Data Uji) | Ya | `JR Base Film` |
| 10 | Sequence (Urutan Cetak) | Opsional | `1` |

4. Simpan file Excel dan **tutup** jendela Excel agar file bisa dibaca oleh SAP.
5. Kembali ke SAP, klik tombol kaca pembesar di kanan kotak **Upload File** untuk memilih file Excel Anda, lalu tekan **F8** (ikon jam hijau di kiri atas) untuk memproses.

---

### Langkah 4 — Cara Mengubah Data (`Edit Master Data COA`)
1. Pilih lingkaran **Edit Master Data COA**.
2. Isi kotak pencarian **Material** (contoh di QA: `SRAABI`), atau kosongkan semua kotak jika ingin melihat seluruh data.
3. Tekan **F8** (ikon jam hijau) untuk menampilkan daftar data.

![Mengisi filter pada mode Edit ZQM001A](screenshots/01a_04_mode_edit_filter.png)
*Gambar 3: Mengisi filter Material `SRAABI` pada mode Edit sebelum menekan F8.*

4. Daftar data akan muncul di layar. Pada mode ini Anda bisa:
   - Mengklik tombol **Change Data** untuk mengubah angka batas toleransi, satuan, metode, atau urutan.
   - Memilih baris lalu klik **Delete Data** untuk menonaktifkan baris yang tidak dipakai lagi.
   - Klik **Refresh** untuk memuat ulang tampilan.

![Tampilan daftar data mode Edit ZQM001A](screenshots/01a_03_mode_add.png)
*Gambar 4: Daftar data pada mode Edit beserta tombol Change Data, Delete Data, dan Refresh.*

---

### Langkah 5 — Cara Melihat Data Saja (`Display Master Data COA`)
Jika Anda hanya ingin mengecek data tanpa risiko mengubah apa pun, pilih lingkaran **Display Master Data COA**.

![Mengisi filter pada mode Display ZQM001A](screenshots/01a_06_mode_display_filter.png)
*Gambar 5: Memilih mode Display Master Data COA dengan filter Material `SRAABI`.*

Tekan **F8** (ikon jam hijau) untuk melihat hasilnya. Di layar ini tersedia tombol **Undeletion Flag** jika Anda ingin mengaktifkan kembali data yang sebelumnya sempat dinonaktifkan.

![Tampilan daftar data mode Display ZQM001A](screenshots/01a_05_mode_edit_hasil.png)
*Gambar 6: Hasil tampilan data master COA di SAP QA untuk material `SRA9EI`, `SRAAAI`, `SRAABI`, dan `SRAACI`.*

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Perubahan data di menu `ZQM001A` langsung memengaruhi tampilan parameter pada saat mencetak sertifikat COA di `ZQM002` dan laporan di `ZQM003`.
> 2. Jika ada parameter lama yang tidak dipakai lagi, gunakan tombol **Delete Data** (menonaktifkan) agar riwayat lama tetap aman, dan jangan menimpa data milik pelanggan lain secara sembarangan.
> 3. Pastikan tidak ada baris ganda untuk gabungan **Material + Kode Parameter + Pelanggan** yang sama saat mengunggah file Excel.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Muncul pesan *"Please select a file to upload!"* | Kotak **Upload File** masih kosong saat menekan F8. | Pilih file Excel Anda lewat tombol pencarian file di sebelah kanan kotak **Upload File**. |
| Muncul pesan *"Data not found...!"* | Tidak ada data yang cocok dengan kata kunci filter Anda. | Periksa ulang penulisan kode Material/Parameter, atau centang **Show Deletion Flag** untuk melihat data yang nonaktif. |
| File Excel gagal dibaca saat Upload | File Excel masih terbuka di komputer Anda. | Tutup aplikasi Microsoft Excel terlebih dahulu, lalu ulangi proses Upload. |
| Parameter tidak muncul saat cetak di `ZQM002` | Data belum didaftarkan di `ZQM001A` atau berstatus nonaktif. | Cek di menu `ZQM001A` mode **Display** apakah parameter tersebut sudah ada dan aktif. |
