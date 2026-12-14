# Rancangan layout: ringkasan customer + panel MIC per pilihan – ZMAP_COA_MIC_NEW (11 Des 2026)

Ini rancangan saja dan **belum dipasang** di sistem mana pun. Yang diubah nanti hanya program `ZMAP_COA_MIC_NEW` di sandbox-new.

- Tabel tetap `ZMAP_COA`, tanpa tabel atau field baru.
- Logika cetak ZQM002 tidak berubah. Aturannya tetap: customer khusus berdiri sendiri (CR TRDK924987).
- Rancangan ini melanjutkan `RANCANGAN_PANEL_CUSTOMER_KHUSUS_20261211.md` (A–E). Fitur A–E tetap dipakai, hanya letaknya yang berubah.

## 1. Latar belakang

Masukan user (11 Des, dari screenshot SRAACI):

1. Panel atas sebaiknya khusus untuk MIC. Panel bawah berisi daftar customer yang di-mapping, **1 baris per customer**, dengan hitungan MIC terdaftar, MIC khusus, dan MIC umum.
2. Hitungan di panel Material masih menghitung MIC umum saja, bukan customer.

Masalah di layout sekarang:

| No | Masalah | Akibat |
|---|---|---|
| 1 | Panel Customer mengulang nama customer di setiap baris MIC (ATLANTIC 12 baris). | Kalau customer banyak, panel panjang dan sulit dibandingkan. |
| 2 | Tidak terlihat sekilas customer mana yang MIC-nya lebih sedikit dari umum. | Kasus seperti CANOPUS di SRAACI sandbox (hanya 1 MIC, padahal umum 9) tidak ketahuan tanpa Pratinjau. |
| 3 | Di panel Material, kolom "Cust." menghitung **baris** customer, bukan jumlah customer. Kolom "MIC" hanya menghitung MIC umum. | Angka menyesatkan. Contoh: SRAABI (sandbox) punya 19 baris customer aktif dari 2 customer, dan kolom Cust. menghitung barisnya. |
| 4 | Panel MIC umum dan panel Customer punya toolbar sendiri-sendiri (Naik/Turun hanya ada di umum). | Urutan MIC customer tidak bisa diatur dengan Naik/Turun. |

## 2. Data PRD sebagai dasar (dibaca 11 Des, hanya baca)

| Item | Jumlah |
|---|---|
| Baris `ZMAP_COA` | 6.953 (aktif 6.949) |
| Material yang punya mapping | 586 |
| Material dengan customer khusus | 37 |
| Pasangan material–customer khusus | 40 (paling banyak 3 customer per material, SRVCUI) |
| Pasangan dengan MIC umum lengkap | 20 |
| Pasangan dengan sebagian MIC umum tidak dicetak | 17 (1–3 MIC; 15 dari 23 MIC yang hilang adalah Thickness, sengaja) |
| Customer khusus di material tanpa MIC umum | 3 (SREWLI, SRAOII, SRAODI) |

Hampir semua baris customer di PRD **nilainya berbeda** dari umum. Jadi customer khusus dipakai sebagai set MIC lengkap dengan batas sendiri, bukan pengecualian per MIC.

Kesimpulan untuk desain:
- Daftar customer per material pendek, jadi ringkasan 1 baris per customer muat di panel bawah.
- MIC umum yang tidak tercetak kebanyakan **disengaja**. Tandanya cukup berupa informasi, tidak boleh memblokir Simpan.

## 3. Layout baru

```
┌ Material (29) ───────────────┐┌ MIC untuk: UMUM – SRAACI (9 aktif)                 [Tambah MIC][Naik][Turun][Hapus][Undelete] ┐
│ Material Deskripsi MIC Cust ⓘ││ Urut MIC       Deskripsi            Lower  Upper  UoM    Method     Mapping      Catatan            │
│ SRAABI   PLE-20    11   2  1 ││  1   PAACTH00  Thickness                          um     ASTM D 374 JR Base Film                    │
│ SRAACI   PLE-22     9   1  1 ││  2   PAACTSMD  Tensile Strength MD                kg/mm2 ASTM D 882 JR Base Film                    │
│ ...                          ││  3   PAACTSTD  Tensile Strength TD  25.00  35.00  kg/mm2 ASTM D 882 JR Base Film                    │
│                              │└───────────────────────────────────────────────────────────────────────────────────────────────────┘
│                              │┌ Siapa pakai apa – SRAACI     [Tambah customer][Salin][Pratinjau][Hapus customer][Undelete]        ┐
│                              ││ Customer    Nama                    Dicetak  Beda nilai  Tambahan  Umum tdk dicetak  Status           │
│                              ││ (UMUM)      Customer lain              9        -          -           -                              │
│                              ││ 11410005..  PT. CANOPUS KONVERTA       1        1          0           8 ⓘ          Belum disimpan   │
└──────────────────────────────┘└───────────────────────────────────────────────────────────────────────────────────────────────────┘
```

Ketika user mengklik baris CANOPUS di panel bawah, judul panel atas berubah dan isinya menjadi MIC milik CANOPUS:

```
┌ MIC untuk: CANOPUS KONVERTA (11410005..) – SRAACI, 1 dicetak, 8 MIC umum tidak ikut ┐
│ Urut MIC       Deskripsi            Lower  Upper  ...  Catatan                       │
│  3   PAACTSTD  Tensile Strength TD  26.00  34.00       Beda dari umum (25.00–35.00)  │
```

### 3.1 Panel bawah: ringkasan customer (baru)

- Panel ini **tidak bisa diedit**. Satu baris per customer, sudah termasuk baris yang semuanya ditandai hapus.
- Baris pertama selalu **(UMUM)**, artinya berlaku untuk customer lain yang tidak punya mapping khusus.
- Klik nama customer (hotspot) untuk memilih customer itu. Baris yang dipilih diberi warna C510, sama dengan pilihan material.

| Kolom | Isi (baris tidak ditandai hapus) |
|---|---|
| Customer, Nama | KUNNR, NAME1. Baris umum: "(UMUM)" / "Customer lain". |
| Dicetak | Jumlah MIC customer yang aktif. Untuk baris umum: jumlah MIC umum aktif. |
| Beda nilai | MIC yang juga ada di umum, tapi Lower, Upper, UoM, Method, atau Mapping-nya berbeda. |
| Tambahan | MIC yang tidak ada di umum. |
| Umum tdk dicetak | MIC umum aktif yang tidak ada di set customer. Kalau lebih dari 0, diberi ikon info ⓘ (bukan error). |
| Status | "Belum disimpan" (C300) kalau ada baris yang berubah. "Kembali ke umum" (C600) kalau semua baris ditandai hapus. "Error" (C610) kalau ada baris error. |

Kolom "Sama umum" tidak dibuat, karena di PRD nilainya hampir selalu 0. Angkanya juga bisa dihitung sendiri: Dicetak − Beda nilai − Tambahan.

Toolbar panel bawah (hanya di mode edit, kecuali Pratinjau):

| Tombol | Fungsi | Asal |
|---|---|---|
| Tambah customer | Popup customer, lalu popup MIC dengan semua tercentang (A). Setelah itu customer baru langsung terpilih. | A, sudah ada |
| Salin | Salin set MIC customer terpilih ke customer lain (E). | E, sudah ada |
| Pratinjau | Popup isi COA customer terpilih, termasuk MIC umum yang tidak dicetak (D). | D, sudah ada |
| Hapus customer | Tandai hapus **semua** baris customer terpilih, sehingga COA kembali ke umum. Ada popup konfirmasi. | Baru (pengganti hapus per baris di panel K) |
| Undelete | Batalkan tanda hapus semua baris customer terpilih. | Ubahan dari K_UND |

### 3.2 Panel atas: MIC untuk pilihan

- Isi panel ikut pilihan di panel bawah. Kalau (UMUM) dipilih, isinya baris `KUNNR` kosong. Kalau customer X dipilih, isinya baris `KUNNR = X`.
- Kolom panel ini sama dengan panel MIC umum sekarang. Kolom Customer dan Nama tidak perlu, karena sudah ada di judul.
- **Toolbar sama untuk umum dan customer**: Tambah MIC, Naik, Turun, Hapus, dan Undelete. Jadi urutan MIC customer sekarang juga bisa diatur.
- Untuk pilihan customer, Tambah MIC mengisi `KUNNR` secara otomatis dengan customer terpilih (`PANEL = 'K'`).
- Kolom **Catatan** hanya diisi saat customer dipilih:
  - "Beda dari umum (Lower–Upper umum)" kalau nilainya berbeda.
  - "Tambahan (tidak ada di umum)" kalau MIC-nya tidak ada di umum.
- MIC umum yang tidak tercetak **tidak ditampilkan** di panel atas. Kalau ditampilkan sebagai baris abu-abu, baris tampilan dan baris data bisa tertukar saat Naik/Turun atau Hapus. Informasi ini tetap tersedia lewat angka "Umum tdk dicetak" di panel bawah dan lewat Pratinjau.
- Judul panel:
  - Umum: "MIC umum SRAACI – 9 aktif, 0 hapus (customer tanpa mapping khusus)".
  - Customer: "MIC untuk CANOPUS KONVERTA – SRAACI: 1 dicetak, 8 MIC umum tidak ikut".

### 3.3 Pindah pilihan

- Pindah customer **tidak memunculkan popup**, walaupun ada perubahan yang belum disimpan. Semua perubahan tetap ada di `GT_NV_ALL`, dan Simpan menyimpan semuanya sekaligus, sama seperti saat pindah material sekarang.
- Sebelum pindah, isi grid atas dibaca dulu dengan `CHECK_CHANGED_DATA` dan `NV_SYNC_VIEWS`, supaya ketikan yang belum di-Enter tidak hilang.
- Saat pindah material, pilihan otomatis kembali ke (UMUM).

### 3.4 Panel Material (kiri)

| Kolom sekarang | Kolom baru | Isi |
|---|---|---|
| MIC (`N_MIC`) | **MIC umum** | Jumlah MIC umum aktif (tetap). |
| Cust. (`N_CST`, menghitung baris) | **Cust khusus** | Jumlah **customer** khusus aktif (distinct KUNNR, minimal 1 baris tidak ditandai hapus). |
| – | **Cust ⓘ** (baru) | Jumlah customer khusus yang "Umum tdk dicetak"-nya lebih dari 0. Hanya informasi, tanpa warna merah. |
| Hapus, Keterangan | Tetap | – |

Angka MIC umum dan MIC customer **tidak dijumlahkan**. Customer berdiri sendiri, jadi totalnya tidak bermakna.

### 3.5 Hubungan MIC umum dan customer (poin 1–5, keputusan user 11 Des)

Toolbar panel atas sesuai pilihan:

| Tombol | Pilihan (UMUM) | Pilihan customer | Mode lihat |
|---|---|---|---|
| Tambah MIC | Ya, ditambah tawaran ke customer khusus (3.5.3) | Ya, dengan sumber "Mapping umum" (3.5.1) | – |
| Naik / Turun | Ya | Ya | – |
| Hapus / Undelete | Ya | Ya | – |
| **Samakan dgn umum** (baru) | – | Ya (3.5.4) | – |
| **Ke umum** (baru) | – | Ya (3.5.2) | Ya |

#### 3.5.1 Tambah MIC untuk customer, bisa dari mapping umum (poin 1)

- Tombol tetap **Tambah MIC**, dengan popup yang sama seperti sekarang. Bedanya, popup diberi satu sumber tambahan.
- Sumber baru **"Mapping umum"**: MIC umum aktif yang belum ada di set customer. Baris ini tampil paling atas dengan warna biru-hijau (C410). Kolom Lower dan Upper ikut tampil.
- Urutan sumber di popup: Mapping umum, lalu Inspection Plan (hijau), lalu Master QPMK.
- Tidak ada yang tercentang otomatis. User memilih sendiri.

Kalau yang dipilih dari **Mapping umum**:
- Deskripsi, Lower, Upper, UoM, Method, dan Mapping disalin dari baris umum.
- Urut memakai urut di umum, kecuali nomor itu sudah dipakai di set customer. Kalau sudah dipakai, urutnya menjadi nomor terakhir + 1.
- Contoh: Thickness yang tadinya tidak dicentang kembali ke urutan 1 dengan nilai umum.

Kalau yang dipilih dari **Inspection Plan** atau **Master QPMK**, perilakunya sama seperti sekarang: Lower/Upper kosong dan harus diisi.

Aturan lain:
- MIC yang sudah ada di set customer, termasuk yang ditandai hapus, tidak ditawarkan. MIC yang ditandai hapus dikembalikan lewat Undelete.
- Judul popup: "Tambah MIC untuk <nama customer> <material> (Biru = mapping umum, Hijau = Inspection Plan)".
- Untuk material tanpa MIC umum, sumber Mapping umum memang kosong.

#### 3.5.2 Tombol Ke umum (poin 2)

- Tombol ini hanya muncul di panel atas saat customer dipilih, juga di mode lihat.
- Fungsinya sama dengan mengklik baris (UMUM) di panel bawah: hanya pindah tampilan, data tidak berubah.

#### 3.5.3 Tambah MIC di umum, tawarkan ke customer khusus (poin 3)

Setelah MIC baru ditambahkan ke umum, kalau material punya customer khusus aktif, muncul popup daftar customer tersebut:
- Semua customer sudah tercentang. Judulnya: "MIC baru tidak tercetak untuk customer khusus ini. Hapus centang yang tidak perlu".
- Tombol Cancel berarti MIC tidak ditambahkan ke customer mana pun.
- Untuk customer yang dicentang, dibuat baris baru dengan nilai sama seperti baris umum yang baru. Urutnya nomor terakhir + 1 di set customer itu.
- MIC yang sudah ada di customer itu dilewati.
- Customer yang semua barisnya ditandai hapus tidak ditawarkan, karena COA-nya sudah memakai mapping umum.

Pesan setelahnya, contoh: "2 MIC ditambah ke umum dan 4 baris ke 2 customer khusus. Lengkapi Limit lalu Simpan."

Lower/Upper MIC baru biasanya masih kosong. Kalau Limit diisi belakangan di umum, nilainya tidak ikut ke customer (lihat 3.5.5). Untuk menyalinnya, pakai Samakan dgn umum.

#### 3.5.4 Samakan dgn umum (poin 4)

- Tombol ini ada di panel atas saat customer dipilih. Bekerja untuk baris terpilih, boleh lebih dari satu.
- Ada popup konfirmasi: "Timpa nilai N baris customer dengan nilai MIC umum?". Popup ini perlu karena nilai lama hanya bisa kembali lewat Muat ulang, yang membuang semua perubahan yang belum disimpan.
- Yang disalin dari baris umum aktif dengan MIC sama: Deskripsi, Lower, Upper, UoM, Method, dan Mapping.
- Urut dan status hapus tidak diubah.
- Baris yang MIC-nya tidak ada di umum (Tambahan) dilewati.
- Pesan: "3 baris disamakan dengan umum, 1 dilewati (tidak ada di umum). Cek lalu Simpan."

#### 3.5.5 Info saat MIC umum diubah (poin 5)

Info muncul kalau, saat pilihan (UMUM), user mengubah sel, menekan Hapus/Undelete, atau menggeser Naik/Turun, dan material punya customer khusus aktif. Isinya di baris status (tidak memblokir): "Perubahan MIC umum tidak berlaku untuk 2 customer khusus (ATLANTIC, ABADI). Pakai Samakan dgn umum bila perlu."

- Tidak ada sinkron otomatis, karena bisa menimpa nilai customer yang sengaja dibedakan.
- Judul panel atas saat (UMUM) ikut menyebut jumlahnya, contoh: "MIC umum SRAABI – 11 aktif (2 customer khusus tidak ikut)".

## 4. Titik perubahan di kode `ZMAP_COA_MIC_NEW`

| Bagian | Perubahan |
|---|---|
| Tipe data | Tipe baru `TY_NV_CSUM` (KUNNR, NAME1, N_PRT, N_DIFF, N_EXTRA, N_MISS, STATUS, ROWCOLOR) dan tabel `GT_NV_CSUM`. Variabel baru `GV_NV_CTX` (KUNNR terpilih, kosong = umum). Field `N_CSTX` di `TY_NV_MAT` untuk kolom Cust ⓘ. |
| `NV_BUILD_VIEWS` | `GT_NV_MIC` diisi dari baris `KUNNR = GV_NV_CTX`, dengan kolom Catatan untuk customer. `GT_NV_CSUM` dibangun dari semua KUNNR material. Pita warna per customer dibuang karena tidak dipakai lagi. |
| `NV_REFRESH_MAT` | `N_CST` menghitung customer distinct, bukan baris. Ditambah `N_CSTX`. |
| `NV_FCAT_MAT` | Judul kolom "MIC umum", "Cust khusus", "Cust ⓘ". |
| `NV_FCAT_ROW` / fcat baru | Fcat panel atas ditambah kolom Catatan. Fcat baru `NV_FCAT_CSUM` untuk panel bawah (hotspot di Nama). |
| `NV_CREATE_CONTROLS` | `GO_NV_GRID_K` memakai `GT_NV_CSUM`, bukan `GT_NV_CST`, dan tanpa edit. |
| `LCL_NV_HANDLER` | `ON_HOTSPOT_K` menjadi `NV_PICK_CTX` (sinkron grid atas, set `GV_NV_CTX`, rebuild). Toolbar I dipakai untuk umum dan customer. Toolbar K diganti sesuai 3.1. |
| `TY_NV_V` | Field baru `NOTE` (Catatan, 40). |
| `TY_NV_PICK_QPMK` | Field baru `SEQ_NO`, `LOWER_LIMIT`, `UPPER_LIMIT` untuk sumber Mapping umum. |
| `NV_MIC_ADD` | MIC yang dikecualikan adalah MIC yang sudah ada di set pilihan (`KUNNR = GV_NV_CTX`), bukan selalu panel I. Untuk customer: sumber Mapping umum (prio 0, C410), kolom Lower/Upper di popup, nilai disalin, aturan urut 3.5.1. Baris baru mendapat `KUNNR = GV_NV_CTX`, `PANEL = 'K'`, dan NAME1. Untuk umum: setelah tambah, panggil `NV_MIC_TO_CUST` (3.5.3). Cek "tidak ada MIC" dipindah ke setelah sumber digabung. |
| Baru: `NV_MIC_TO_CUST` | Popup customer khusus aktif (tercentang semua), lalu salin MIC umum baru ke customer terpilih (3.5.3). |
| Baru: `NV_SAME_GEN` | Tombol `I_SAME`: konfirmasi, salin nilai umum ke baris customer terpilih (3.5.4). |
| Baru: `NV_GEN_INFO` + flag `GV_NV_GCHG` | Flag diisi di `NV_SYNC_ROW`, `NV_ROW_DEL`, dan `NV_MOVE` kalau yang berubah baris umum. Dicek setelah event, lalu muncul pesan info 3.5.5. |
| Tombol `I_GEN` | "Ke umum": `GV_NV_CTX` dikosongkan, lalu rebuild (3.5.2). Toolbar panel atas dibangun ulang (`SET_TOOLBAR_INTERACTIVE`) setiap pilihan berganti. |
| `NV_MOVE` | Tidak berubah, karena sudah bekerja pada `GT_NV_MIC`, yang sekarang berisi set pilihan. |
| `NV_ROW_ADD` | Tidak dipakai di mana pun, jadi tidak diubah. |
| `NV_CST_ADD`, `NV_CST_COPY`, `NV_PREVIEW` | Customer sumber adalah pilihan aktif (`GV_NV_CTX`), bukan baris terpilih di grid. Salin saat (UMUM) dipilih memberi pesan "Pilih customer dulu". Pratinjau saat (UMUM) dipilih menampilkan mapping umum. Setelah Tambah customer, pilihan pindah ke customer baru. |
| Baru: `NV_CST_DEL` | Hapus atau Undelete semua baris customer terpilih, dengan popup konfirmasi untuk Hapus. |
| `NV_SET_TITLES` | Judul panel atas dan bawah sesuai 3.2. |
| `NV_SYNC_VIEWS`, `NV_CHECK_GRIDS` | Loop `GT_NV_CST` dibuang, karena panel bawah tidak bisa diedit. |
| Dibuang | `GT_NV_CST` (diganti `GT_NV_CSUM`), `NV_SEL_CUST`, pita warna per customer, dan handler K_DEL/K_UND per baris. |

Yang tidak berubah: `NV_SAVE`, `NV_VALIDATE`, `NV_LOAD`, Upload/Download Template, lock, mode klasik, dan GUI status (CUA). Semuanya tetap bekerja di `GT_NV_ALL`.

Perkiraan: sekitar 550–700 baris berubah atau ditambah, semuanya di bagian panel baru. Backup sebelum koding: `outputs/ZMAP_COA_MIC_NEW_sandbox_new_TRS_before_csum_20261211.abap`.

## 5. Skenario uji (sandbox-new, tanpa Simpan kecuali disebut)

| No | Langkah | Harapan |
|---|---|---|
| 1 | Pilih SRAABI. | Panel bawah: (UMUM) 11; ATLANTIC dicetak 12, tambahan 1, umum tdk dicetak 0; customer 1141100244 dicetak 7; AGUS status "Kembali ke umum". Panel Material: SRAABI MIC umum 11, Cust khusus 2 (AGUS tidak dihitung karena semua barisnya ditandai hapus). |
| 2 | Klik ATLANTIC. | Panel atas berisi 12 MIC ATLANTIC. PAABFDTR bercatatan "Tambahan". Judul ikut berubah. |
| 3 | Ubah Lower satu MIC ATLANTIC tanpa Enter, lalu klik (UMUM), lalu klik ATLANTIC lagi. | Nilai yang diketik tetap ada. Baris ATLANTIC di panel bawah berstatus "Belum disimpan". |
| 4 | Naik/Turun di ATLANTIC. | Urut berubah hanya untuk ATLANTIC. MIC umum tidak ikut berubah. |
| 5 | Tambah MIC saat ATLANTIC dipilih. | Baris baru dengan KUNNR ATLANTIC. Popup hanya menawarkan MIC yang belum ada di set ATLANTIC. |
| 5a | Customer baru tanpa Thickness (skenario 6), lalu Tambah MIC, pilih Thickness dari sumber Mapping umum. | Thickness kembali ke urut 1 dengan nilai umum. "Umum tdk dicetak" menjadi 0. |
| 6 | Tambah customer (A), hapus centang Thickness. | Customer baru muncul di panel bawah dengan umum tdk dicetak 1 ⓘ, lalu otomatis terpilih. |
| 7 | Hapus customer, lalu Undelete. | Semua baris ditandai hapus, status "Kembali ke umum". Undelete mengembalikan semuanya. |
| 8 | Salin (E) ke customer lain. | Customer tujuan muncul di ringkasan dengan angka sama. |
| 9 | Simpan di material uji (atas izin user), lalu cetak DO lewat ZQM002. | Isi COA sama dengan isi panel atas untuk customer itu. |
| 10 | Mode lihat (lock dipegang user lain). | Pilihan customer dan Pratinjau tetap jalan. Semua tombol edit hilang. |
| 11 | Material tanpa MIC umum, customer saja (seperti SREWLI di PRD). | (UMUM) 0. Customer tampil normal. Kolom "Umum tdk dicetak" bernilai 0. |
| 12 | Saat ATLANTIC dipilih, klik Ke umum. | Panel atas menampilkan MIC umum dan baris (UMUM) terpilih. Data tidak berubah. |
| 13 | Saat (UMUM) dipilih, Tambah MIC 1 buah di SRAABI. | Popup menampilkan ATLANTIC dan 1141100244 tercentang, tanpa AGUS. Setelah OK, masing-masing customer bertambah 1 baris. Cancel berarti hanya umum yang bertambah. |
| 14 | Pilih 2 baris ATLANTIC yang beda nilai, klik Samakan dgn umum, lalu Ya. | Nilai sama dengan umum, catatan "Beda dari umum" hilang, angka Beda nilai turun 2. Kalau PAABFDTR (Tambahan) ikut dipilih, baris itu dilewati. |
| 15 | Saat (UMUM) dipilih, ubah Lower satu MIC lalu Enter. | Muncul pesan info "tidak berlaku untuk 2 customer khusus". Nilai customer tidak berubah. |
| 16 | Hal yang sama di material tanpa customer khusus. | Tidak ada pesan info. |

## 6. Keputusan terbuka

| No | Pertanyaan | Usulan |
|---|---|---|
| 1 | Apakah perlu kolom "Sama umum" di panel bawah? | Tidak (lihat 3.1). |
| 2 | Apakah Simpan perlu memberi peringatan kalau ada customer dengan "Umum tdk dicetak" > 0? | Tidak. Di PRD kasus ini kebanyakan disengaja (Thickness). Cukup ikon ⓘ. |
| 3 | Apakah tombol Pratinjau masih perlu? | Tetap ada. Ini satu-satunya tempat melihat MIC umum yang tidak tercetak per nama MIC. |
| 4 | Apakah mode klasik ikut diubah? | Tidak. Mode klasik tetap seperti `ZMAP_COA_MIC`. |
| 5 | Kapan dipasang ke DEV/PRD? | Setelah uji sandbox-new disetujui. Pemasangan ke PRD bersamaan dengan atau setelah CR TRDK924987, karena teks layar mengikuti aturan customer berdiri sendiri. |
| 6 | Di popup 3.5.3, apakah semua customer tercentang otomatis? | Ya, dengan judul "hapus centang yang tidak perlu", sama seperti popup A. Cancel = tidak ditambah ke customer mana pun. |
| 7 | Apakah Samakan dgn umum perlu popup konfirmasi? | Ya (lihat 3.5.4). |
| 8 | Apakah info 3.5.5 cukup di baris status? | Ya. Tidak memblokir, tidak ada popup. |
