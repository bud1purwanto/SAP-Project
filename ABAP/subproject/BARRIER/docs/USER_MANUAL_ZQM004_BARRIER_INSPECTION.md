# Panduan Pengguna — `ZQM004` (Proses Inspeksi Barrier — MVTR & OTR)

## 1. Informasi Singkat

| Keterangan | Detail |
|---|---|
| **Kode Menu** | `ZQM004` |
| **Nama Menu** | Barrier Inspection Process |
| **Pengguna** | Tim Lab QA / QC Barrier (Uji MVTR & OTR) |
| **Kegunaan** | Memantau antrean uji Barrier, mengisi nilai per pengulangan (Cycle 1–4), melihat status OK/NOT OK secara langsung, mengunduh template Excel, mengunggah hasil lab, dan membatalkan hasil bila ada kesalahan |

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
- **Pending List Judgement Barrier**: melihat daftar antrean uji, mengisi nilai langsung di layar, mengunduh template khusus data yang tampil, mengirim keputusan (**Submit**), atau membatalkan hasil (**Delete**).
- **Upload Barrier Judgement**: mengunduh template kosong atau langsung mengunggah file Excel hasil uji lab.

Pilih **Pending List Judgement Barrier** lalu tekan **F8** (ikon jam hijau).

![Menu awal ZQM004](../../COA/docs/user_manual/screenshots/04_02_menu_pending.png)
*Gambar 2: Layar pilihan mode awal pada menu `ZQM004`.*

---

### Langkah 3 — Mengisi Filter Pencarian (`Pending List`)
Pada layar pencarian ini:
- **Batch SR wajib diisi** (contoh data dengan 3 kali pengulangan uji: `0000407203`).
- **Inspection Date** (tanggal uji) boleh dikosongkan.
- **Plant** secara bawaan terisi `2000`.
- Pada bagian **Inspection**, centang **MVTR** dan/atau **OTR**.
- Pada bagian **Status**, centang status yang ingin dicari (`OK`, `Not OK`, atau `Not Yet`).

![Layar filter kosong ZQM004](../../COA/docs/user_manual/screenshots/04_03_filter_kosong.png)
*Gambar 3: Tampilan awal layar pencarian Pending List sebelum diisi.*

![Layar filter terisi Batch SR 0000407203](../../COA/docs/user_manual/screenshots/04_04_filter_terisi.png)
*Gambar 4: Contoh pengisian `Batch SR: 0000407203` (`Plant: 2000`) sebelum menekan F8.*

Tekan **F8** (ikon jam hijau) untuk menampilkan daftar datanya.

---

### Langkah 4 — Melihat Daftar Antrean (Contoh Data `CYCLE = 3`)
Sistem menampilkan daftar uji Barrier per roll. Karena data `0000407203` memiliki **`CYCLE = 3`**, maka otomatis tampil **3 kolom input nilai** (`VALUE1`, `VALUE2`, `VALUE3`).

Perhatikan tampilan terbaru:
- Kolom nilai yang **belum diisi** tampil **kosong bersih** (tidak lagi tertulis `0.000`), sehingga Anda langsung tahu baris mana yang belum diinput.
- Kolom **`Last Value`** (nilai terakhir) juga masih kosong selama belum ada nilai yang dimasukkan.

![Daftar hasil Pending List ZQM004 cycle 3 kondisi awal](../../COA/docs/user_manual/screenshots/04_05_hasil_cycle3_awal.png)
*Gambar 5: Daftar uji Barrier untuk Batch SR `0000407203` (`CYCLE = 3`), kolom `VALUE1`–`VALUE3` dan `Last Value` tampil kosong bersih.*

---

### Langkah 5 — Mengisi Nilai Uji Langsung & Melihat Perubahan Status Otomatis
Anda dapat mengetik hasil pengukuran langsung di kolom `VALUE1`, `VALUE2`, atau `VALUE3`, lalu tekan **Enter**:
1. Kolom **`Last Value`** otomatis menampilkan angka terakhir yang Anda isi.
2. Kolom **`STATUS`** langsung berubah otomatis menjadi **`OK`** (jika masuk batas toleransi) atau **`NOT OK`** (jika di luar batas toleransi) sebelum Anda menekan **Submit**.

![Input nilai yang masuk batas toleransi sehingga status OK](../../COA/docs/user_manual/screenshots/04_06_edit_value_ok.png)
*Gambar 6: Saat mengisi `VALUE1 = 0.100` dan `VALUE2 = 0.120`, kolom `Last Value` otomatis menjadi `0.120` dan `STATUS` langsung berubah menjadi `OK`.*

Jika angka yang dimasukkan berada di luar batas toleransi (contoh `0.200`), kolom `STATUS` langsung berubah menjadi **`NOT OK`** sebagai peringatan awal.

![Input nilai di luar batas toleransi sehingga status NOT OK](../../COA/docs/user_manual/screenshots/04_07_edit_value_notok.png)
*Gambar 7: Contoh input nilai `0.200` yang di luar toleransi — `STATUS` langsung berubah menjadi `NOT OK`.*

#### Fungsi Tombol-Tombol di Atas Tabel:
1. **Submit**: menyimpan nilai hasil uji dan keputusan inspeksi secara resmi ke sistem SAP.
   - Centang/pilih baris yang nilainya sudah terisi → klik **Submit** → masukkan konfirmasi NIK bila diminta → cek kolom **Indicator** (lampu hijau = berhasil) dan **Message Log**.
2. **Template**: mengunduh daftar yang sedang tampil menjadi file Excel siap isi (jumlah kolom nilai otomatis mengikuti nilai `CYCLE`).
3. **Upload**: berpindah cepat ke layar unggah file Excel.
4. **Delete**: membatalkan nilai uji dan keputusan inspeksi yang sudah tersimpan jika terjadi kesalahan input.
   - Pilih baris yang berasal dari **1 kelompok lot yang sama** → klik **Delete** → pilih **Yes** pada jendela konfirmasi.

---

### Langkah 6 — Mengunggah Hasil Uji Massal lewat Excel (`Upload Barrier Judgement`)
Jika Anda memilih **Upload Barrier Judgement** di menu awal (atau menekan tombol **Upload** dari tabel Pending List), layar unggah file akan terbuka:

![Layar Upload Barrier Judgement ZQM004](../../COA/docs/user_manual/screenshots/04_08_layar_upload.png)
*Gambar 8: Layar `Upload Barrier Judgement` beserta tombol `Download Template`.*

1. Klik **Download Template** untuk mengunduh format file Excel resmi.
2. Isi kolom pada file Excel: **Batch SR**, **Inspection Type** (`MVTR` atau `O2TR`), serta **Value 1** (dan **Value 2–4** sesuai kebutuhan sampling).
3. Simpan lalu **tutup** file Excel.
4. Klik ikon pencarian file di sebelah kanan kotak **Filename** untuk memilih file Excel Anda, lalu tekan **F8**.
5. Layar pratinjau akan menampilkan isi file Excel Anda lengkap dengan **`Last Value`** dan **`STATUS`** hasil pengecekan otomatis. Periksa kembali angkanya, pilih baris yang siap diproses, lalu klik **Submit** untuk menyimpan ke sistem.

> **Catatan:** Jika di file Excel ada Batch SR yang belum memiliki data inspeksi di SAP, sistem akan menolaknya dengan pesan peringatan agar tidak terjadi salah simpan.

---

## 4. Peringatan Penting

> **MOHON DIPERHATIKAN:**
> 1. Menekan tombol **Submit** akan langsung menyimpan hasil pengukuran dan **keputusan akhir inspeksi** secara resmi ke sistem SAP. Pastikan angka, `STATUS`, dan Batch SR sudah benar sebelum menekan Submit.
> 2. Menekan tombol **Delete** akan **menghapus nilai hasil uji** dan **membatalkan keputusan inspeksi** yang sudah ada. Gunakan fitur ini hanya bila benar-benar diperlukan koreksi.
> 3. Saat menggunakan tombol **Delete**, hanya boleh memilih baris-baris yang berasal dari **1 nomor inspeksi (lot) yang sama** dalam satu kali klik.

---

## 5. Tips Praktis & Jika Menemui Kendala

| Kendala yang Sering Terjadi | Penyebab | Cara Mengatasinya |
|---|---|---|
| Muncul pesan *"Please input Batch SR !!"* | Kotak **Batch SR** masih kosong saat menekan F8. | Isi minimal satu nomor **Batch SR** (contoh: `0000407203`) lalu tekan F8 lagi. |
| Muncul pesan *"Data not found!"* | Kode **Plant** atau tanggal uji tidak sesuai dengan data Batch SR. | Periksa ulang `Plant` atau kosongkan kotak tanggal uji. |
| Muncul pesan *"File cannot be opened!"* | File Excel hasil pengukuran masih terbuka di layar komputer. | Tutup aplikasi Microsoft Excel terlebih dahulu, lalu pilih ulang file di kotak **Filename**. |
| Muncul pesan *"Penghapusan (Delete) hanya dapat dilakukan dalam 1 Inspection Lot yang sama!"* | Anda memilih baris dari dua kelompok inspeksi berbeda sekaligus saat klik Delete. | Pilih baris dari satu kelompok inspeksi saja, klik **Delete**, baru lanjutkan ke kelompok berikutnya. |
