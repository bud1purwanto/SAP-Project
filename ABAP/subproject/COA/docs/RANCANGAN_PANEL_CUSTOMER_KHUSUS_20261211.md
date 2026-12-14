# Rancangan panel Customer khusus – ZMAP_COA_MIC_NEW (11 Des 2026)

Rancangan saja, **belum dipasang** di sistem mana pun. Program yang diubah nanti hanya `ZMAP_COA_MIC_NEW` (sandbox-new). Tabel tetap `ZMAP_COA`, tidak ada tabel atau field baru. Logika cetak ZQM002 tidak diubah.

## 1. Latar belakang

Tracker after go-live no.8 (Pak Yopi): material SRAUWI sudah di-mapping untuk customer khusus tanpa Thickness, tapi COA tetap mencetak Thickness.

- **Aturan lama** (yang masih ada di PRD): ZQM002 memakai mapping umum sebagai dasar. Baris customer hanya menimpa atau menambah per MIC, jadi MIC yang hanya ada di mapping umum tidak bisa dihilangkan.
- **Aturan baru** (CR TRDK924987, sudah di DEV dan QA, dikonfirmasi Aisyah 9 Des): mapping customer **berdiri sendiri**. Kalau untuk pasangan material + customer ada minimal satu baris yang tidak ditandai hapus, ZQM002 hanya memakai baris customer itu. Mapping umum tidak ikut.
- Kalau semua baris customer ditandai hapus, ZQM002 kembali memakai mapping umum.
- Bukti di kode: `ZQMI_COA_F01` DEV versi 10 Des, form `CUS_MAP_ON` dan `IT_ZMAP[] = IT_ZMAP_CUS[]` saat baris customer ada.

> **Catatan PRD:** selama CR TRDK924987 belum masuk PRD, PRD masih memakai aturan lama. Teks di layar baru dalam rancangan ini mengikuti aturan baru. Jadi panel baru sebaiknya baru dipakai di PRD bersamaan atau setelah CR itu.

## 2. Masalah di layar sekarang

| No | Masalah | Akibat untuk user QA |
|---|---|---|
| 1 | Di popup Tambah customer, semua MIC umum belum tercentang, dan judulnya "Pilih MIC yang **dioverride**". | User cenderung mencentang 1 MIC saja, lalu COA customer itu hanya berisi 1 MIC. Kasus ini sudah muncul di regresi 9 Des (DO 6280/6282/6284, 9 MIC menjadi 1). |
| 2 | Judul panel berbunyi "menimpa mapping umum per MIC". | Ini aturan lama, kebalikan dari perbaikan no.8. |
| 3 | Baris semua customer bercampur di satu grid. | Sulit melihat isi lengkap satu customer. |
| 4 | Tidak ada cara melihat MIC umum yang **tidak** ikut tercetak untuk customer. | Pertanyaan seperti no.8 ("kok Thickness masih/tidak muncul?") tidak bisa dijawab dari layar. |

## 3. Rancangan

### A. Popup Tambah customer = salin dari umum

**Alur** (langkah 1 sama seperti sekarang):

1. Klik **Tambah customer**, lalu pilih satu atau beberapa customer di popup.
2. Popup MIC terbuka dengan **semua MIC umum aktif sudah tercentang**:

```
┌ MIC yang dicetak untuk customer ini (SRAABI) – hapus centang yang tidak mau dicetak ┐
│ Pilih Urut MIC       Deskripsi            Lower Upper UoM    Method      Mapping      │
│ [x]    1   PAABTH00  Thickness                        um     ASTM D 374  JR Base Film │
│ [x]    2   PAABTSMD  Tensile Strength MD              kg/mm2 ASTM D 882  JR Base Film │
│ [x]    3   PAABTSTD  Tensile Strength TD              kg/mm2 ASTM D 882  JR Base Film │
│  ...                                                                                  │
└───────────────────────────────────────────────────────────────── [OK] [Batal] ────────┘
```

3. Kasus no.8: hapus centang Thickness, lalu OK.
4. Setelah OK, muncul pesan status, misalnya: `11 baris customer ditambah. Tidak dicetak untuk customer ini: PAABTH00. Cek lalu Simpan.`

**Aturan**

| Kasus | Perilaku |
|---|---|
| Semua centang dihapus | Ditolak dengan pesan "Pilih minimal 1 MIC. Customer tanpa mapping khusus otomatis memakai MIC umum." Tidak ada baris ditambah. |
| Customer sudah punya baris aktif untuk material ini | Tetap seperti sekarang: MIC yang sudah ada dilewati, yang belum ada ditambah. Pesan menyebut jumlah yang dilewati. |
| Material belum punya MIC umum | Tetap seperti sekarang: dibuat 1 baris kosong per customer untuk diisi manual. |
| Urut | Ikut Urut MIC umum, lalu bisa digeser di panel customer. |

**Titik ubah:** `NV_CST_ADD`, yaitu isi `SEL = 'X'` saat mengumpulkan `LT_MIC_PICK`, mengganti judul popup, menambah validasi minimal 1, dan menyusun pesan "Tidak dicetak". Judul popup dibatasi 70 karakter (`LVC_TITLE`), jadi untuk material yang namanya panjang pakai versi pendek: `MIC dicetak utk customer (<MAT>) – hapus centang yg tdk dicetak`.

### B. Judul panel dan teks petunjuk mengikuti aturan baru

| Tempat | Sekarang | Usulan |
|---|---|---|
| Judul panel MIC umum | `MIC SRAABI - 11 aktif, 0 ditandai hapus (umum, semua customer)` | `MIC umum SRAABI - 11 aktif, 0 hapus (customer tanpa mapping khusus)` |
| Judul panel customer | `Customer khusus SRAABI - 19 baris (menimpa mapping umum per MIC)` | `Customer khusus SRAABI - 2 customer, 19 baris (MIC umum tidak ikut)` |
| Teks petunjuk (79 karakter) | `Klik material untuk lihat MIC & customer khusus. Simpan di toolbar atas.` | `Customer di panel bawah hanya cetak MIC miliknya. Cek dgn Pratinjau cetak.` |

- Jumlah customer = jumlah KUNNR berbeda yang punya baris aktif.
- Kalau ada customer yang semua barisnya ditandai hapus, judul ditambah `, 1 customer kembali ke umum`, selama masih muat 70 karakter.

**Titik ubah:** `NV_SET_TITLES` dan teks `NVHINT` di `NV_PBO_9000`. Hanya teks, tanpa perubahan logika.

### C. Panel customer dikelompokkan per customer

Grid customer sudah diurutkan berdasarkan `KUNNR, SEQ_NO, MIC`. Tambahannya:

1. **Pita warna selang-seling per customer.** Blok customer ke-1 polos, ke-2 abu muda (`C200`), ke-3 polos, dan seterusnya. Warna status tetap menang: baris belum disimpan kuning, error merah, ditandai hapus warna hapus.
2. **Garis pemisah antar customer** memakai sort ALV dengan `GROUP = 'UL'` pada kolom Customer.
3. **Pilih customer dengan sekali klik:** klik nomor customer (hotspot) untuk menandai seluruh baris customer itu. Ini memudahkan tombol Tandai hapus, Undelete, Pratinjau (D), dan Salin (E).

```
Customer khusus SRAABI - 2 customer, 19 baris (MIC umum tidak ikut)
Customer    Nama                  MIC       Urut Deskripsi MIC
1141000026  ATLANTIC BIRURAYA     PAABTH00   1   Thickness          ┐ pita polos
1141000026  ATLANTIC BIRURAYA     PAABTSMD   2   Tensile Strength MD│
...                                                                 ┘
──────────────────────────────────────────────────────────────────── garis pemisah
1141100244  (nama)                SAABDTTR   0   ...                ┐ pita abu muda
...                                                                 ┘
```

**Titik ubah:** `NV_BUILD_VIEWS` (isi `ROWCOLOR` pita setelah warna status), `NV_CREATE_CONTROLS` (sort dan hotspot pada grid K), dan event `HOTSPOT_CLICK` di `LCL_NV_HANDLER`.

**Catatan:** angka Urut 000 di beberapa customer (misalnya 1141100244) adalah data lama. Untuk urutan cetak, Urut sebaiknya diisi. Tombol Naik/Turun di panel customer belum ada, dan tidak termasuk rancangan ini kecuali diminta.

### D. Tombol Pratinjau cetak

Tombol baru `K_PRV` **Pratinjau cetak** (ikon kaca pembesar) di toolbar panel customer.

**Alur**

1. Kalau ada baris customer yang dipilih, langsung pakai customer itu. Kalau tidak, muncul popup pilihan customer berisi daftar customer di panel ditambah satu baris "Customer tanpa mapping khusus (umum)".
2. Muncul popup hanya-baca:

```
┌ Pratinjau COA SRAUWI – NAVIS INDUSTRIES (1800000002) – mapping khusus customer  ┐
│ Status        Urut MIC       Deskripsi           Lower Upper UoM  Catatan          │
│ ● Dicetak       1  PAUWTSMD  Tensile Strength MD             ...                   │
│ ● Dicetak       2  PAUWTSTD  Tensile Strength TD             ...  Beda: Lower 3→4  │
│ ● Dicetak       3  PAUWELMD  Elongation MD                   ...  Belum disimpan   │
│ ○ Tdk dicetak   –  PAUWTH00  Thickness                       ...  Hanya di umum    │
└──────────────────────────────────────────────────────────────────────────── [Tutup] ┘
```

**Aturan isi** (meniru `CUS_MAP_ON` di ZQM002):

| Kondisi customer untuk material ini | Yang tampil sebagai "Dicetak" | Bagian "Tidak dicetak" |
|---|---|---|
| Punya ≥1 baris customer aktif | Baris customer aktif saja, urut `SEQ_NO, MIC` | MIC umum aktif yang tidak ada di daftar customer |
| Semua baris customer ditandai hapus | MIC umum aktif, dengan judul "kembali ke mapping umum" | Kosong |
| Pilihan "umum" | MIC umum aktif | Kosong |

**Kolom Catatan**

- `Beda: <field> <umum>→<customer>` kalau Lower, Upper, UoM, Method, atau Mapping berbeda dari MIC umum yang sama. Ini membantu mendeteksi salinan customer yang tertinggal saat mapping umum diubah.
- `Belum disimpan` kalau baris berubah tapi belum disimpan. Pratinjau memakai data di layar, termasuk yang belum disimpan.
- `Hanya di umum` di bagian Tidak dicetak.

**Batasan yang ditulis di judul atau pesan:** pratinjau hanya menunjukkan **MIC mana yang dipakai** menurut mapping. Nilai hasil uji, lot, dan urutan per item DO tetap ditentukan ZQM002 saat cetak.

**Titik ubah:** baru `FORM NV_PREVIEW` (menyusun tabel dari `GT_NV_ALL`) dan `TY_NV_PRV` (status, urut, MIC, deskripsi, limit, UoM, method, mapping, catatan). Tampilannya memakai `REUSE_ALV_GRID_DISPLAY_LVC` hanya-baca, dengan ukuran popup sama seperti `NV_POPUP_GRID_PICK`. Ditambah tombol di `ON_TOOLBAR` dan `NV_UCOMM`.

### E. Tombol Salin ke customer lain

Tombol baru `K_CPY` **Salin ke customer** di toolbar panel customer. Tombol ini terlihat saat ada mapping customer di material ini.

**Alur**

1. Pilih baris salah satu customer sumber (atau klik nomornya, lihat C). Seluruh baris aktif customer itu menjadi sumber.
2. Muncul popup pilihan customer tujuan (popup yang sama dengan Tambah customer, bisa pilih banyak, customer sumber tidak ikut ditampilkan).
3. Baris sumber disalin ke tiap customer tujuan dengan status baru dan nilai yang sama (Urut, MIC, deskripsi, limit, UoM, method, mapping).

| Kasus | Perilaku |
|---|---|
| Lebih dari satu customer terpilih sebagai sumber | Ditolak: "Pilih baris dari satu customer saja." |
| Customer tujuan sudah punya MIC yang sama | MIC itu dilewati, jumlahnya disebut di pesan. |
| Customer tujuan punya MIC lain yang tidak ada di sumber | **Dibiarkan** (tidak dihapus otomatis). Pesan memberi peringatan: "Customer X punya MIC lain di luar salinan, cek dengan Pratinjau cetak." |

Salin ke **material lain** tetap memakai tombol Copy di panel Material yang sudah ada, dan tidak diubah di rancangan ini.

**Titik ubah:** baru `FORM NV_CST_COPY` (memakai ulang popup customer dari `NV_CST_ADD`), ditambah tombol di `ON_TOOLBAR` dan `NV_UCOMM`.

## 4. Ringkasan perubahan kode (hanya ZMAP_COA_MIC_NEW)

| Bagian | Jenis | A | B | C | D | E |
|---|---|---|---|---|---|---|
| `NV_CST_ADD` | ubah | ✓ | | | | |
| `NV_SET_TITLES`, `NV_PBO_9000` (NVHINT) | ubah teks | | ✓ | | | |
| `NV_BUILD_VIEWS` | ubah warna pita | | | ✓ | | |
| `NV_CREATE_CONTROLS`, `LCL_NV_HANDLER` (hotspot) | ubah | | | ✓ | | |
| `ON_TOOLBAR`, `NV_UCOMM` | tambah tombol | | | | ✓ | ✓ |
| `NV_PREVIEW`, `TY_NV_PRV` | baru | | | | ✓ | |
| `NV_CST_COPY` | baru | | | | | ✓ |

Tidak ada perubahan pada `ZMAP_COA`, ZQM002/ZQM003, atau mode lama (screen 100). Kalau nanti teks atau toolbar baru ditambah, GUI status MAIN101–104 tidak terpengaruh, karena tombol panel adalah toolbar ALV, bukan CUA.

## 5. Skenario uji (sandbox-new, GUI :120)

| No | Skenario | Hasil yang diharapkan |
|---|---|---|
| 1 | Tambah customer baru di material dengan 11 MIC umum, langsung OK | 11 baris customer, pesan tanpa "Tidak dicetak" |
| 2 | Sama, hapus centang Thickness | 10 baris, pesan "Tidak dicetak: …TH00"; Pratinjau menampilkan Thickness di bagian Tidak dicetak |
| 3 | Hapus semua centang | Ditolak, 0 baris ditambah |
| 4 | Pratinjau customer yang semua barisnya ditandai hapus | Judul "kembali ke mapping umum", isi = MIC umum |
| 5 | Ubah Lower satu baris customer lalu Pratinjau sebelum Simpan | Catatan "Beda: Lower …" dan "Belum disimpan" |
| 6 | Salin customer A (10 MIC) ke B yang kosong | B mendapat 10 baris dengan nilai sama |
| 7 | Salin A ke C yang sudah punya 3 MIC (2 sama, 1 lain) | 8 ditambah, 2 dilewati, peringatan MIC lain di C |
| 8 | Judul dan petunjuk dengan material bernama panjang | Teks tidak terpotong di tengah kata (≤70 dan ≤79 karakter) |
| 9 | Cocokkan Pratinjau dengan cetak ZQM002 untuk 1 DO yang customernya punya mapping khusus | Daftar MIC sama, dengan acuan ZQM002 versi DEV (aturan baru) |

## 6. Keputusan yang perlu dari user / QA

1. **E, customer tujuan yang punya MIC lain:** dibiarkan dengan peringatan (usulan), atau ditawarkan opsi "Ganti seluruh" yang menandai hapus MIC lain?
2. **D, akses dari panel MIC umum:** perlu tombol Pratinjau juga di panel atas untuk melihat cetak customer tanpa mapping khusus, atau cukup lewat pilihan "umum" di popup?
3. **C, Naik/Turun di panel customer:** perlu ditambahkan (sekarang belum ada), atau Urut cukup diketik manual?
4. **Pemakaian di PRD:** panel baru dipakai setelah CR TRDK924987 masuk PRD?
5. **Kata-kata di layar:** apakah istilah "Dicetak / Tidak dicetak", "mapping khusus", dan "kembali ke umum" sudah pas untuk QA, atau ada istilah yang biasa dipakai Pak Yopi?
