# Panduan Pengguna — `ZQM002` (Cetak Certificate of Analysis & Batch List)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM002` |
| **Nama Menu** | Print Certificate of Analysis & Batch List |
| **Pengguna** | Tim QA / QC & Admin Pengiriman |
| **Kegunaan** | Mengambil hasil uji berdasarkan Nomor Surat Jalan (ODO), memeriksa kesesuaian nilai dengan batas toleransi, serta mencetak dokumen COA & Batch List |

---

## 2. Persiapan Sebelum Memulai

1. Pastikan Anda sudah login ke aplikasi **SAP**.
2. Nomor Surat Jalan / **Nomor ODO** sudah dibuat dan nomor roll/batch-nya sudah terisi lengkap.
3. Parameter uji untuk material tersebut sudah terdaftar di **`ZQM001A`**.

---

## 3. Langkah demi Langkah Menggunakan `ZQM002`

### Langkah 1 — Membuka Menu `ZQM002`
Klik kotak pencarian menu di pojok kiri atas SAP, ketik **`ZQM002`**, lalu tekan **Enter**.

![Mengetik ZQM002 di kotak menu SAP](screenshots/02_01_ketik_tcode.png)
*Gambar 1: Ketik `ZQM002` di kotak pencarian menu pojok kiri atas lalu tekan Enter.*

---

### Langkah 2 — Mengisi Nomor ODO (Surat Jalan)
Pada layar pencarian, isi kotak **Nomor ODO** (kotak bertanda centang wajib), misalnya di QA:
- Pengiriman **Domestik**: `0085051549`
- Pengiriman **Export**: `0085051584`

Setelah itu, tekan **F8** (ikon jam hijau di kiri atas) untuk menampilkan data.

![Layar pencarian Nomor ODO pada ZQM002](screenshots/02_02_filter_awal.png)
*Gambar 2: Layar pencarian `ZQM002` dengan kotak wajib `Nomor ODO`.*

---

### Langkah 3 — Memeriksa Daftar Hasil Uji (Contoh Domestik `0085051549`)
Sistem akan menampilkan seluruh daftar parameter uji yang terkait dengan Nomor ODO tersebut.

![Hasil pemeriksaan DO Domestik 0085051549 di ZQM002](screenshots/02_03_hasil_domestik.png)
*Gambar 3: Tampilan daftar hasil uji pada Nomor ODO Domestik `0085051549`.*

#### Mengenal Tombol-Tombol Utama di Bagian Atas:
![Zoom tombol toolbar ZQM002](screenshots/02_04_zoom_tombol.png)
*Gambar 4: Tombol utama di layar `ZQM002`: `Print`, `Save`, `Select All`, `Deselect all`, `Select Mapping`, dan `Export`.*

- **Print**: masuk ke halaman siap cetak (sistem akan memeriksa apakah semua nilai sudah lengkap dan aman).
- **Save**: menyimpan perubahan jika Anda mengetik angka revisi baru pada kolom **Value**.
- **Select All / Deselect all**: mencentang atau menghapus centang seluruh baris sekaligus.
- **Select Mapping**: memilih sumber nilai uji lain apabila tersedia lebih dari satu pilihan.
- **Export**: mengunduh tabel ke file Excel di komputer Anda.

---

### Langkah 4 — Menangani Tanda Lampu Merah (`Out Limit`)
Perhatikan baris yang memiliki **titik merah** pada kolom **Out Limit**. Titik merah berarti nilai hasil uji masih kosong (`0`) atau berada di luar batas **Lower Lim. – Upper Lim.**.

![Zoom tanda lampu merah Out Limit dan kotak Choose](screenshots/02_05_zoom_tanda_merah.png)
*Gambar 5: Baris dengan titik merah di kolom `Out Limit` serta kotak centang `Choose` di sebelah kiri.*

Jika baris bertanda merah masih tercentang di kolom **Choose**, tombol **Print** akan menolak mencetak dan menampilkan pesan peringatan. Anda memiliki 2 cara untuk mengatasinya:
1. **Perbaiki nilai** pada kolom **Value** sesuai hasil uji yang benar, lalu wajib klik tombol **Save** sebelum klik **Print**; **ATAU**
2. **Hilangkan centang** pada kotak **Choose** di sebelah kiri baris bertanda merah jika parameter tersebut tidak perlu ikut dicetak.

---

### Langkah 5 — Contoh Pengiriman Export (`0085051584`)
Untuk pengiriman **Export**, langkah pencariannya sama. Bila produk memakai nama alias (misalnya `HSS-18`), akan muncul pemberitahuan hijau di pojok kiri bawah layar.

![Hasil pemeriksaan DO Export 0085051584 di ZQM002](screenshots/02_06_hasil_export.png)
*Gambar 6: Tampilan Nomor ODO Export `0085051584` dengan keterangan alias di baris status bawah.*

---

### Langkah 6 — Mencetak Dokumen COA & Batch List
1. Setelah semua baris terpilih aman (tidak ada titik merah), klik tombol **Print**.
2. Anda akan masuk ke halaman **Siap Cetak**. Di halaman ini tersedia 3 tombol utama:
   - **Print**: mencetak dokumen **Certificate of Analysis** (khusus Export, akan muncul jendela pilihan isi Header terlebih dahulu sebelum memilih printer).
   - **Batch List**: mencetak lembar **Batch List** (daftar detail roll/batch).
   - **Download**: mengunduh **Batch List** dalam format Excel.
3. Pilih printer atau **Print Preview** untuk melihat hasil cetakan sebelum dicetak ke kertas atau disimpan menjadi PDF.

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Jika Anda mengubah angka pada kolom **Value**, Anda **wajib menekan tombol Save** terlebih dahulu sebelum menekan **Print**.
> 2. Perubahan angka di `ZQM002` tersimpan sebagai **nilai revisi cetakan** (`New Value`) dan **tidak mengubah** data hasil uji asli di bagian Laboratorium/QM.
> 3. Setiap kali dokumen dicetak, waktu cetak terakhir otomatis tercatat dan dapat dipantau oleh atasan/tim QA melalui menu **`ZQM003`**.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Muncul pesan *"Harap Save perubahan nilai (Preview) terlebih dahulu!"* | Anda mengubah angka di kolom `Value` tetapi langsung menekan `Print` tanpa klik `Save`. | Klik tombol **Save** lebih dulu hingga muncul pesan berhasil disimpan, baru klik **Print**. |
| Muncul pesan *"Ada data MIC yang belum di-record (kosong)..."* atau *"Ada value MIC yang keluar dari Lower/Upper Limit..."* | Masih ada baris bertanda titik merah atau bernilai kosong yang tercentang di kolom `Choose`. | Isi nilai yang benar lalu klik **Save**, atau hilangkan centang `Choose` pada baris merah tersebut. |
| Muncul pesan *"Pilih 1 ODO!"* atau *"Tipe film tidak boleh berbeda!"* | Anda memilih lebih dari satu Nomor ODO atau mencampur tipe film berbeda dalam satu kali cetak. | Cetak satu per satu per Nomor ODO dengan tipe film yang sama. |
