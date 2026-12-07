# Review FM ZMM_CHARACTERISTIC_MKG / ZMM_CHARACTERISTIC_LB (FG ZMMCHAR) — S/4 ADB

Tanggal: 7 Des 2026 · Sistem: **S/4 ADB client 130** (gateway target `S4-HANA`) · Sumber dibaca read-only lewat gateway Hermes. Tidak ada objek yang diubah.

## 1. Lokasi objek

| Sistem | FG ZMMCHAR (TADIR) | FM di dalam FG | Catatan |
|---|---|---|---|
| **S/4 ADB 130** | `$TMP`, author TRST-FUNCT11, 27-12-2020 | Z_MMUR_ROUND_FOR_FRACT5 (U01), **Z_RFC_WRITE_REPORT2** (U02, RFC), ZMM_CHARACTERISTIC_LB (U03), ZMM_CHARACTERISTIC_MKG (U04) | Objek review ada di sini |
| ECC DEV TRD | `ZTRD` | ZMM_CHARACTERISTIC_MKG, Z_MMUR_ROUND_FOR_FRACT5, Z_CHECK_CONS_KT_PC | Sudah transportable |
| ECC PRD TRP 999 | — | sama dengan TRD | `ZMM_CHARACTERISTIC_LB` ada di **FG sendiri** `ZMM_CHARACTERISTIC_LB`; ada juga `ZMM_CHARACTERISTIC_MKG1` (FG ZMMCHAR1) |

Jadi yang di `$TMP` hanya ada di S/4 ADB. Di S/4, LB digabung ke ZMMCHAR, padahal di ECC LB ada di FG sendiri. Ini hanya dicatat, tidak perlu diubah.

## 2. Fungsi kedua FM (disimpulkan dari kode)

Keduanya adalah **variant function** untuk dependency classification/VC. Interface standarnya `GLOBALS TYPE CUOV_00`, `QUERY/MATCH STRUCTURE CUOV_01`, dan sudah terdaftar di `CUVFUN` dengan status 1 (released) di ADB (VFINT 361/362) dan PRD (383/387). Argumennya (`CUVFUN_PAR`) dan format karakteristiknya (`CABN`) sama di ADB dan PRD.

| FM | Input (QUERY) | Output (MATCH) | Logika |
|---|---|---|---|
| **MKG** | ZZPEMBILANGASAL, ZZPENYEBUTASAL (NUM 15,0) | ZZPEMBILANGBARU, ZZPENYEBUTBARU (NUM 15,0) | rasio = pembilang/penyebut, lalu dibulatkan 2 desimal dan diubah ke pecahan 5 digit lewat `Z_MMUR_ROUND_FOR_FRACT5` (ROUND + CONVERT_TO_FRACT5). Kemungkinan dipakai untuk faktor konversi satuan (pola UMREZ/UMREN, mis. M↔KG). Tidak ada hubungannya dengan "marking". |
| **LB** | ZZORDERQTY (NUM 15,3) | ZZORDERQTYSET (NUM 15,3) | `ROUND` 3 desimal dari order qty. Bukan label/batch. |

Logika S/4 sama dengan PRD. Satu-satunya beda: interface MKG di S/4 menambah exception `OVERFLOW` yang tidak pernah di-raise.

## 3. Temuan per FM

### ZMM_CHARACTERISTIC_MKG (LZMMCHARU04)

| # | Tingkat | Temuan | Usulan perbaikan |
|---|---|---|---|
| M1 | **Tinggi** | `I_VALUE = VALUE1 / VALUE2` tanpa cek nol. Kalau ZZPENYEBUTASAL = 0 → dump `CX_SY_ZERODIVIDE` di layar classification/konfigurasi. | `IF VALUE2 = 0. RAISE FAIL. ENDIF.` sebelum pembagian. |
| M2 | **Tinggi** | `sy-subrc` setelah `Z_MMUR_ROUND_FOR_FRACT5` diabaikan (blok IF kosong, sama dengan ECC). Kalau overflow/invalid, VALUE3/VALUE4 tetap 0 dan **ZZPEMBILANGBARU/ZZPENYEBUTBARU diisi 0 tanpa pesan**. | `CASE sy-subrc. WHEN 3. RAISE OVERFLOW. WHEN OTHERS. RAISE INTERNAL_ERROR.` (exception OVERFLOW sudah ada di interface S/4). |
| M3 | Sedang | `VALUE3/VALUE4 LIKE CALE-ABSDATE` (tipe tanggal absolut, INT4) dipakai untuk pembilang/penyebut. Secara angka masih jalan (≤ 99999), tetapi tipenya salah makna. | Ganti ke `TYPE MARM-UMREZ` / `MARM-UMREN` sesuai output helper. |
| M4 | Rendah | Hasil `CUOV_SET_FUNCTION_ARGUMENT` tidak dicek. `EXISTING_VALUE_REPLACED` hanya informasi, jadi masih bisa diterima. | Opsional, cukup diberi komentar. |
| M5 | Rendah | Hardcode nama karakteristik dan `I_DECIMALS = 2`. Ini wajar untuk variant function (nama argumen terikat ke CUVFUN_PAR). | Opsional: jadikan `CONSTANTS`. |
| M6 | Info | Argumen kosong → `RAISE INTERNAL_ERROR` (pola contoh SAP). User melihat error dependency kalau pembilang/penyebut belum diisi. | Tetap. Kalau ingin "diam saja" saat belum lengkap, pakai `RAISE FAIL`. Ini keputusan fungsional. |

### ZMM_CHARACTERISTIC_LB (LZMMCHARU03)

| # | Tingkat | Temuan | Usulan perbaikan |
|---|---|---|---|
| L1 | Rendah | Pembulatan 3 desimal pada karakteristik yang sudah 3 desimal (`ANZDZ = 3`). Efeknya hanya membersihkan sisa float (FLTP). Logikanya benar dan sama dengan PRD. | Tidak perlu diubah. |
| L2 | Rendah | `DECIMALS = '3'` literal char, hardcode argumen. | Opsional: `CONSTANTS`. |
| L3 | OK | `sy-subrc` dicek setelah GET (INTERNAL_ERROR) dan ROUND (OVERFLOW). | — |

### Aspek umum (kedua FM)

| Aspek | Hasil |
|---|---|
| Performa | **Tidak ada SELECT** sama sekali, jadi tidak ada SELECT dalam loop atau SELECT *. Helper hanya loop ROUND paling banyak 3 kali. |
| Kompatibilitas S/4 | Tidak memakai MATNR atau tabel. `CUOV_GET/SET_FUNCTION_ARGUMENT`, `ROUND`, `CONVERT_TO_FRACT5` masih tersedia di S/4. Variant function tetap didukung LO-VC. Tidak ada objek obsolete yang ditemukan. |
| Hardcode | Hanya nama argumen dan jumlah desimal (lihat M5/L2). |

## 4. Temuan di luar 2 FM tapi berdampak ke pemindahan package

| # | Tingkat | Temuan | Dampak |
|---|---|---|---|
| X1 | **Tinggi (security)** | FG yang sama berisi **`Z_RFC_WRITE_REPORT2`**: RFC-enabled (`FMODE = R`) yang menjalankan `INSERT REPORT iv_program FROM it_source` **tanpa authority check**. Siapa pun yang punya S_RFC ke FG ini bisa menimpa program apa saja. | Package berlaku untuk **seluruh FG**. Kalau FG ZMMCHAR dipindah ke package transportable, FM ini ikut masuk TR. **Keputusan user/lead:** pisahkan atau hapus dulu FM ini sebelum pemindahan. Belum ada yang diubah. |
| X2 | Info | `Z_MMUR_ROUND_FOR_FRACT5` dipakai MKG. Karena satu FG, FM ini ikut pindah. Ini memang diperlukan. | — |
| X3 | Info | Komentar source "Dibangun ulang dari TRP 999 (06-12-2026)", tetapi TRDIR UDAT include U03/U04 = 27-12-2020. | Sebelum release, cek versi aktif di SE37 (Utilities → Versions) agar yang di-transport memang versi terbaru. |
| X4 | Info | Definisi variant function (`CUVFUN`, `CUVFUN_PAR`, CU65/CU67) **bukan objek workbench** dan tidak ikut TR FG. Di ADB definisinya sudah ada dan released. | Kalau nanti ke sistem lain, definisi ini perlu dibuat atau didistribusikan terpisah. |

## 5. Usulan package dan transport request (BELUM dibuat)

### Kondisi CTS di S/4 ADB (hasil cek)

| Item | Nilai |
|---|---|
| `TCESYST` | ADB, **transport layer kosong** |
| `TCETRAL` | hanya layer `SAP` |
| `TCEDELI` (route) | kosong |
| Package Z yang ada | `Z001` (default SAP), `ZFIORI` (SC HOME, tanpa layer) |
| TR ADBK yang ada | 51, semuanya `TARSYSTEM` kosong (local) |

Artinya ADB saat ini **single-system tanpa route**. Package yang dibuat sekarang tidak punya transport layer customer, dan TR-nya tidak punya target export.

### Konvensi di ECC TRD (acuan)

Package per sistem, misalnya `ZTRD` "Package for TRD" dan `ZTRD2`. Software component `HOME`, transport layer `ZTRD`. Format deskripsi TR ABAP: `AB - <deskripsi>`.

### Usulan

| Item | Usulan utama | Alternatif |
|---|---|---|
| Package | **`ZADB`**, text "Package for ADB", SC `HOME`, transport layer **`ZADB`** (meniru `ZTRD`) | `ZS4_MM` "S4 MM custom objects", kalau lead ingin package per modul |
| Prasyarat | Basis membuat transport layer `ZADB` dan route di STMS. Tanpa ini, package dibuat dengan layer kosong dan TR menjadi local. | — |
| TR | Workbench request (K), deskripsi: **`AB - S4: Move FG ZMMCHAR (ZMM_CHARACTERISTIC_MKG/LB) to ZADB`** | — |
| Isi TR | `R3TR FUGR ZMMCHAR` (+ `R3TR DEVC ZADB` kalau package dibuat di TR yang sama) | — |

**Keputusan sebelum eksekusi:**

1. Setujui nama package dan deskripsi TR, atau pilih alternatif.
2. Penanganan `Z_RFC_WRITE_REPORT2` (X1): pisahkan ke FG `$TMP` lain, hapus, atau biarkan ikut.
3. Lanjut walaupun belum ada transport layer (TR local), atau minta Basis menyiapkan layer `ZADB` dulu.
4. Perbaikan M1–M3 dimasukkan ke TR yang sama atau tidak.

Setelah disetujui, TR dibuat lewat gateway `create_transport_request`. Package dan pemindahan objek (SE80 → Change package assignment) dilakukan user, karena gateway tidak punya tool untuk membuat package.

### Status 7 Des 2026 — usulan disetujui user, TR belum bisa dibuat lewat gateway

- User menyetujui package **`ZADB`** dan deskripsi TR **`AB - S4: Move FG ZMMCHAR (ZMM_CHARACTERISTIC_MKG/LB) to ZADB`**.
- Tool gateway `create_transport_request` memanggil RFC custom `ZRFC_TRANSPORT_REQUEST_CREATE` (FG `ZFRFC`). RFC ini **hanya ada di ECC DEV TRD** dan tidak ada di S/4 ADB (`TFDIR` kosong). Uji `IV_MODE = PREFLIGHT` ke target `S4-HANA` ditolak dengan error `FL 046` (function module tidak ditemukan). Tidak ada TR yang terbuat.
- RFC ini di ECC juga di-hardcode `IV_PACKAGE = 'ZTRD'` dan source package `$TMP`/`ZTRD`. Jadi walaupun RFC-nya disalin ke ADB, package `ZADB` tetap akan ditolak sampai kode RFC-nya diubah.
- **Jalan keluar:** TR dan package dibuat manual oleh user di ADB 130:
  1. SE80/SE21: buat package `ZADB` ("Package for ADB", SC `HOME`, transport layer `ZADB` setelah disiapkan Basis; kalau belum ada, kosong).
  2. SE80 → FG `ZMMCHAR` → *Change package assignment* → `ZADB`. Muncul prompt TR → buat Workbench request dengan deskripsi di atas.
  3. Sebelum langkah 2, putuskan dulu penanganan `Z_RFC_WRITE_REPORT2` (X1).
