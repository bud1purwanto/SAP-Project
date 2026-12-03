# Panduan Pengguna — `ZQM004` (Proses Inspeksi Barrier — MVTR & OTR)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM004` |
| **Nama Menu** | Barrier Inspection Process |
| **Pengguna** | Tim Lab QA / QC Barrier (Uji MVTR & OTR) |
| **Kegunaan** | Memantau antrean uji Barrier, mengunduh template Excel, mengunggah hasil uji lab, menyimpan keputusan inspeksi, serta membatalkan hasil bila terjadi kesalahan input |

---

## 2. Persiapan Sebelum Memulai

1. Pastikan Anda sudah login ke aplikasi **SAP**.
2. Pastikan akun SAP Anda sudah memiliki hak akses menu `ZQM004` dari tim IT.
3. Siapkan nomor **Batch SR** yang akan diperiksa atau diinput hasilnya, serta **NIK** Anda untuk konfirmasi saat menyimpan atau menghapus data.

---

## 3. Langkah demi Langkah Menggunakan `ZQM004`

### Langkah 1 — Membuka Menu `ZQM004`
Klik kotak pencarian menu di pojok kiri atas SAP, ketik **`ZQM004`**, lalu tekan **Enter**.

![Mengetik ZQM004 di kotak menu SAP](../../COA/docs/user_manual/screenshots/04_01_ketik_tcode.png)
*Gambar 1: Ketik `ZQM004` di kotak pencarian menu pojok kiri atas lalu tekan Enter.*

---

### Langkah 2 — Memilih Mode Pekerjaan
Di layar awal **Barrier Inspection Process**, terdapat 2 pilihan mode:
- **Pending List Judgement Barrier**: melihat daftar antrean uji, mengunduh template khusus data yang tampil, mengisi/mengirim keputusan (**Submit**), atau membatalkan hasil (**Delete**).
- **Upload Barrier Judgement**: mengunduh template kosong atau langsung mengunggah file Excel hasil uji lab.

Pilih **Pending List Judgement Barrier** lalu tekan **F8** (ikon jam hijau).

![Menu awal ZQM004](../../COA/docs/user_manual/screenshots/04_02_menu_pending.png)
*Gambar 2: Layar pilihan mode awal pada menu `ZQM004`.*

---

### Langkah 3 — Mengisi Filter Pencarian (`Pending List`)
Pada layar pencarian ini:
- **Batch SR wajib diisi** (contoh di QA: `0002081006`).
- **Inspection Date** (tanggal uji) boleh dikosongkan.
- **Plant** secara bawaan terisi `2000` (untuk contoh data QA lama tahun 2013, ubah menjadi `1000`).
- Pada bagian **Inspection**, centang **MVTR** dan/atau **OTR**.
- Pada bagian **Status**, centang status yang ingin dicari (`OK`, `Not OK`, atau `Not Yet`).

![Layar filter kosong ZQM004](../../COA/docs/user_manual/screenshots/04_03_filter_kosong.png)
*Gambar 3: Tampilan awal layar pencarian Pending List sebelum diisi.*

![Layar filter terisi contoh QA ZQM004](../../COA/docs/user_manual/screenshots/04_04_filter_terisi.png)
*Gambar 4: Contoh pengisian filter di QA (`Plant: 1000`, `Batch SR: 0002081006`) sebelum menekan F8.*

Tekan **F8** (ikon jam hijau) untuk menampilkan daftar datanya.

---

### Langkah 4 — Melihat Daftar Antrean & Menggunakan Tombol Aksi
Sistem menampilkan daftar uji Barrier per roll beserta kolom **Indicator** (lampu status), **Inspection Date**, **Inspection** (`MVTR`/`O2TR`), **No. Roll JR/SR**, **Batch SR**, **Status**, **Cycle** (jumlah pengulangan uji), **Value 1**, dan **Message Log**.

![Daftar hasil Pending List ZQM004 di QA](../../COA/docs/user_manual/screenshots/04_05_hasil_pending.png)
*Gambar 5: Daftar hasil uji Barrier untuk Batch SR `0002081006` (`MVTR` & `O2TR`, status `NOT YET`).*

#### Fungsi Tombol-Tombol di Atas Tabel:
1. **Template**: mengunduh daftar yang sedang tampil menjadi file Excel siap isi (jumlah kolom `Value 1..4` otomatis menyesuaikan nilai `CYCLE`).
2. **Upload**: berpindah cepat ke layar unggah file Excel.
3. **Submit**: menyimpan nilai hasil uji dan keputusan inspeksi ke sistem SAP.
   - Centang/pilih baris yang nilainya sudah terisi → klik **Submit** → masukkan konfirmasi NIK bila diminta → cek kolom **Indicator** (lampu hijau = berhasil) dan **Message Log**.
4. **Delete**: membatalkan nilai uji dan keputusan inspeksi yang sudah tersimpan jika terjadi kesalahan input.
   - Pilih baris yang berasal dari **1 kelompok lot yang sama** → klik **Delete** → pilih **Yes** pada jendela konfirmasi.

---

### Langkah 5 — Mengunggah Hasil Uji Massal lewat Excel (`Upload Barrier Judgement`)
Jika Anda memilih **Upload Barrier Judgement** di menu awal (atau menekan tombol **Upload** dari tabel Pending List), layar unggah file akan terbuka:

![Layar Upload Barrier Judgement ZQM004](../../COA/docs/user_manual/screenshots/04_06_layar_upload.png)
*Gambar 6: Layar `Upload Barrier Judgement` beserta tombol `Download Template`.*

1. Klik **Download Template** untuk mengunduh format file Excel resmi.
2. Isi kolom pada file Excel: **Batch SR**, **Inspection Type** (`MVTR` atau `O2TR`), serta **Value 1** (dan **Value 2–4** sesuai kebutuhan sampling).
3. Simpan lalu **tutup** file Excel.
4. Klik ikon pencarian file di sebelah kanan kotak **Filename** untuk memilih file Excel Anda, lalu tekan **F8**.
5. Layar pratinjau akan menampilkan isi file Excel Anda. Periksa kembali angkanya, pilih baris yang siap diproses, lalu klik **Submit** untuk menyimpan ke sistem.

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Menekan tombol **Submit** akan langsung menyimpan hasil pengukuran dan **keputusan akhir inspeksi** secara resmi ke sistem SAP. Pastikan angka dan Batch SR sudah benar sebelum menekan Submit.
> 2. Menekan tombol **Delete** akan **menghapus nilai hasil uji** dan **membatalkan keputusan inspeksi** yang sudah ada. Gunakan fitur ini hanya bila benar-benar diperlukan koreksi.
> 3. Saat menggunakan tombol **Delete**, hanya boleh memilih baris-baris yang berasal dari **1 nomor inspeksi (lot) yang sama** dalam satu kali klik.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Muncul pesan *"Please input Batch SR !!"* | Kotak **Batch SR** masih kosong saat menekan F8. | Isi minimal satu nomor **Batch SR** (contoh QA: `0002081006`) lalu tekan F8 lagi. |
| Muncul pesan *"Data not found!"* | Kode **Plant** (bawaan `2000`) atau tanggal uji tidak sesuai dengan data Batch SR. | Ubah `Plant` sesuai lokasi data (misal `1000`) atau kosongkan kotak tanggal uji. |
| Muncul pesan *"File cannot be opened!"* | File Excel hasil pengukuran masih terbuka di layar komputer. | Tutup aplikasi Microsoft Excel terlebih dahulu, lalu pilih ulang file di kotak **Filename**. |
| Muncul pesan *"Penghapusan (Delete) hanya dapat dilakukan dalam 1 Inspection Lot yang sama!"* | Anda memilih baris dari dua kelompok inspeksi berbeda sekaligus saat klik Delete. | Pilih baris dari satu kelompok inspeksi saja, klik **Delete**, baru lanjutkan ke kelompok berikutnya. |
