# Panduan Pengguna — `ZQM003` (Laporan Monitoring & Riwayat COA)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM003` |
| **Nama Menu** | Report COA |
| **Pengguna** | Supervisor / Manager QA, Admin QC & Auditor |
| **Kegunaan** | Memantau daftar lengkap data COA per surat jalan (ODO), membandingkan nilai asli dengan nilai revisi (`New Value`), dan mengecek waktu cetak terakhir (`Last Print`) |

---

## 2. Persiapan Sebelum Memulai

1. Pastikan Anda sudah login ke aplikasi **SAP**.
2. Pastikan akun SAP Anda sudah memiliki hak akses menu `ZQM003` dari tim IT.
3. Siapkan Nomor ODO, tanggal kirim, atau nomor Batch yang ingin diperiksa.

---

## 3. Langkah demi Langkah Menggunakan `ZQM003`

### Langkah 1 — Membuka Menu `ZQM003`
Klik kotak pencarian menu di pojok kiri atas SAP, ketik **`ZQM003`**, lalu tekan **Enter**.

![Mengetik ZQM003 di kotak menu SAP](screenshots/03_01_ketik_tcode.png)
*Gambar 1: Ketik `ZQM003` di kotak pencarian menu pojok kiri atas lalu tekan Enter.*

---

### Langkah 2 — Mengisi Filter Pencarian Laporan
Pada layar pencarian, isi kriteria data yang ingin Anda lihat (minimal isi **Nomor ODO** atau **Delivery Date** agar pencarian cepat).
- Kotak **Plant** secara bawaan terisi `2000` (ubah menjadi `1000` jika ingin melihat data Plant 1000).
- Setelah filter terisi, tekan **F8** (ikon jam hijau) untuk menampilkan laporan.

![Layar filter laporan ZQM003](screenshots/03_02_filter_laporan.png)
*Gambar 2: Layar pencarian laporan `ZQM003`.*

> **Catatan:** Judul di bagian atas layar `ZQM003` saat ini masih tertulis *"Print Certificate of Analysis & Batch List"*, namun menu ini khusus untuk **melihat laporan saja** dan tidak mengubah data.

---

### Langkah 3 — Membaca Hasil Laporan (Contoh Nomor ODO `0085051549`)
Tabel laporan akan menampilkan rincian per baris: Nomor ODO, Kode & Nama Pelanggan, Nomor Batch, Nomor Roll SR, Tipe Film, Material, Kode & Nama Parameter, Batas Toleransi, hingga Nilai Uji.

![Hasil laporan ZQM003 untuk DO 0085051549](screenshots/03_03_hasil_do549.png)
*Gambar 3: Hasil laporan `ZQM003` untuk Nomor ODO `0085051549`.*

---

### Langkah 4 — Mengecek Kolom `Value`, `New Value`, dan `Last Print`
Geser tabel ke sebelah kanan untuk melihat tiga kolom penting di ujung kanan:
- **`Value`**: nilai asli hasil uji dari bagian Laboratorium/QM.
- **`New Value`**: nilai revisi yang pernah diubah dan disimpan oleh operator lewat menu `ZQM002` (kosong berarti tidak pernah diubah).
- **`Last Print`**: tanggal dan jam terakhir dokumen COA tersebut dicetak di `ZQM002`.

![Tampilan bagian kanan laporan DO 0085051549 tanpa revisi](screenshots/03_04_do549_kanan.png)
*Gambar 4: Bagian kanan laporan DO `0085051549` menunjukkan kolom `New Value` dan `Last Print` kosong karena belum pernah direvisi atau dicetak.*

---

### Langkah 5 — Memeriksa Nomor ODO yang Memiliki Revisi Nilai (Contoh: `0085051582` & `0085051571`)
Pada Nomor ODO yang nilainya pernah disesuaikan di `ZQM002`, angka revisinya akan tampil jelas di kolom **`New Value`**.

![Tampilan New Value pada DO 0085051582](screenshots/03_05_do582_perubahan.png)
*Gambar 5: Contoh laporan DO `0085051582` yang menampilkan angka revisi `43` dan `0.465` di kolom `New Value`.*

![Tampilan New Value pada DO 0085051571](screenshots/03_06_do571_contoh.png)
*Gambar 6: Contoh laporan DO `0085051571` dengan beberapa parameter yang memiliki `New Value`.*

---

### Langkah 6 — Mengunduh Laporan ke Excel
Untuk keperluan rekap atau audit, Anda dapat mengklik ikon **Export / Spreadsheet** di deretan tombol bagian atas tabel laporan untuk menyimpan seluruh data ke file Excel.

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Menu `ZQM003` hanya bersifat **melihat laporan** (tidak bisa mengubah data maupun mencetak sertifikat COA).
> 2. Selalu isi minimal satu filter (seperti **Nomor ODO**, **Batch**, atau **Delivery Date**) sebelum menekan F8 agar sistem menampilkan data dengan cepat.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Kolom `New Value` kosong | Nilai pada Nomor ODO tersebut belum pernah diubah melalui tombol `Save` di `ZQM002`. | Kondisi normal; artinya nilai yang berlaku adalah nilai asli pada kolom `Value`. |
| Kolom `Last Print` kosong | Nomor ODO tersebut belum pernah dicetak menggunakan tombol `Print` di `ZQM002`. | Cetak terlebih dahulu di `ZQM002` agar riwayat cetaknya tercatat. |
| Data tidak muncul setelah menekan F8 | Kode `Plant` (bawaan `2000`) tidak sesuai atau tanggal pengiriman tidak cocok. | Periksa ulang `Plant` atau kosongkan tanggal lalu cari langsung memakai **Nomor ODO**. |
