# Design Brief — Goto → Panel Terpadu ZMAP_TYPE

| Atribut | Isi |
|---|---|
| Status | AGREED |
| Tanggal | 2026-12-22 |
| Sumber | [Analisa dan mockup](2026-12-22_ANALISA_PANEL_TERPADU_ZMAP_TYPE.md) |
| Server write | sandbox-new TRS 130, sesuai package objek aktif |

## Desain dan objek

`ZMAP_TYPE` (REPS dan CUAD) mendapat menu Goto → Panel Terpadu, menggunakan salinan status `SEL1000` dari `ZMAP_COA_MIC`. Menu membuka screen 9000 dengan filter T-code, Program, Type, Option, ALV mode Tampilan, dan tombol Mode Klasik. Tombol Muat menampilkan mapping dan status hapus dalam konteks yang diminta. Jalur Create/Change/Display klasik tetap memakai screen 100.

Backup source dan CUA, cek syntax kandidat ECC 7.31, bandingkan ulang base, aktifkan, verifikasi source dan CUA, lalu uji navigasi dan pemuatan data. Panel baru tidak menulis mapping SAP.

## Persetujuan

> “Setuju, aktifkan di sandbox-new”, menjawab konfirmasi aktivasi report dan GUI status ZMAP_TYPE untuk menu Goto → Panel Terpadu dan layar mapping mode Tampilan.

## Implementasi dan verifikasi

Aktif pada sandbox-new client 130, package $TMP. Buka SE38, jalankan ZMAP_TYPE, pilih **Goto → Panel Terpadu**. Isi T-code atau Program. Type dan Option bersifat opsional. Pilih **Muat mapping**. Tombol **Mode Klasik** kembali ke layar pilihan awal. Batas tampilan 1.000 baris per muat.

| Cek | Hasil |
|---|---|
| Syntax ECC 7.31 | PASS. Kandidat final lolos SAP syntax check. |
| Aktivasi source | PASS. Z_RFC_PROGRAM_UPDATE EV_SUCCESS=X. Readback 1.543 baris cocok setelah normalisasi spasi akhir. |
| Aktivasi CUA | PASS. SEL1000 dan NV_OPEN aktif. Readback CUA memastikan menu Goto berisi Panel Terpadu. DWINACTIV kosong. |
| Regresi repository | PASS. Tiga status klasik, seluruh entri CUA klasik, dan 17 text elements bahasa Inggris dipertahankan. D020S berisi screen 0100, 1000, dan 9000. |
| Data pembanding | PASS melalui baca tabel. Program ZQMI_BARRIER_PASS_FAIL_CP, Type BARRIER, Option JUDGEMENT berisi FAIL, NCR, NOT YET, PASS. |
| Uji navigasi dan pemuatan SAP GUI | NOT RUN. Layar virtual :99 berada di logon. Sesi PCR :121 yang terlihat terhubung ke DEV. |
| Perubahan data mapping | 0 write. Panel mode Tampilan. |

Backup [source](../outputs/ZMAP_TYPE_sandbox-new_before_panel_20261222.abap) dan [GUI status / text pool](../outputs/ZMAP_TYPE_sandbox-new_before_panel_repository.xml). [Readback GUI status](../outputs/ZMAP_TYPE_sandbox-new_after_panel_repository.xml).

## Koreksi dump saat membuka report

Bukti ST22 dari Baginda menunjukkan `CALL_FUNCTION_PARM_MISSING` pada layar awal `ZMAP_TYPE`. Panggilan `RS_SET_SELSCREEN_STATUS` untuk `SEL1000` belum mengirim parameter tabel wajib `P_EXCLUDE`. Panggilan dipindahkan ke `MP_PBO_1000` dan mengikuti pola ZQM001A dengan meneruskan daftar pengecualian FC01–FC05.

- PASS syntax SAP 7.31 dan uji runtime RFC atas FORM yang sama dengan GUI status aktif `ZMAP_TYPE/SEL1000`. Uji mengembalikan `PBO_1000 PASS`.
- PASS aktivasi sandbox-new dengan `EV_SUCCESS=X`. Readback 1.556 baris cocok. `DWINACTIV` kosong. CUA dan text pool identik dengan readback sebelum koreksi. 0 perubahan data mapping.
- NOT RUN uji klik SAP GUI setelah koreksi. [Backup sebelum perbaikan](../outputs/ZMAP_TYPE_sandbox-new_before_p_exclude_20261222.abap).

## Susunan tiga panel seperti ZQM001A

Baginda meminta tampilan dirapikan dan setara ZQM001A. Form filter dan satu ALV mentah diganti tiga ALV yang saling terhubung. Layar tetap mode tampilan.

- **Kiri:** T-code / Program, jumlah aktif dan hapus, deskripsi. Klik nama untuk memilih.
- **Kanan atas:** mapping terpilih. Baris hapus berwarna merah.
- **Kanan bawah:** Type / Option. Klik untuk menyaring mapping di atas. `(SEMUA)` mengembalikan seluruh baris.
- **Toolbar:** Muat ulang dan Mode Klasik.

| Cek | Hasil |
|---|---|
| Syntax dan aktivasi sandbox-new | PASS. `EV_SUCCESS=X`, readback 1.893 baris cocok, `DWINACTIV` kosong, CUA dan text pool identik |
| Logika pilih konteks dan Type/Option lewat RFC | PASS. 72 konteks, 1.456 baris, 0 selisih jumlah |
| Tampilan dan klik di SAP GUI | NOT RUN. Sesi :99 di layar logon, sesi :121 terhubung ke DEV |

[Backup sebelum perubahan](../outputs/ZMAP_TYPE_sandbox-new_before_layout_20261222.abap)

## Tambah mapping dari panel

Baginda mengonfirmasi susunan tiga panel tampil lewat screenshot, lalu meminta tambah data seperti ZQM001A.

- **Tambah** (panel mapping) membuka baris hijau yang bisa diisi. Type/Option terisi otomatis bila sedang disaring. **Batal tambah** membuang baris yang belum disimpan.
- **Baru** (panel kiri) untuk T-code/Program yang belum punya mapping.
- **Simpan** memvalidasi semua baris baru dengan aturan Create klasik. Satu error membatalkan seluruh simpan. Audit pembuatan diisi. Keluar dengan baris belum disimpan memunculkan Simpan/Buang/Cancel.
- Baris tersimpan tetap terkunci. Change, Delete, Undelete lewat Mode Klasik.

| Cek | Hasil |
|---|---|
| Aktivasi sandbox-new | PASS. Readback 2.353 baris cocok, syntax RC 0, CUA dan text pool identik |
| Validasi dan INSERT lewat RFC | PASS. Kembar, sudah ada, berstatus hapus, Type kosong, T-code tidak ada ditolak. INSERT percobaan di-ROLLBACK, selisih baris 0 |
| Tombol, isi grid, popup, Simpan dengan COMMIT di SAP GUI | NOT RUN |

[Backup sebelum perubahan](../outputs/ZMAP_TYPE_sandbox-new_before_tambah_20261222.abap)

## Banding dengan DEV AIX (22 Desember 2026, hanya baca)

Versi sandbox-new sebelum panel **tidak sama** dengan DEV AIX, walau sama-sama 1.354 baris. Belum disinkronkan. [Source DEV](../outputs/ZMAP_TYPE_DEV_AIX_20261222.abap)

| Bagian | DEV AIX | sandbox-new |
|---|---|---|
| Mode Display | GUI status `MAIN104` dan fungsi `CANC` | `MAIN103`, tanpa `CANC` |
| Pesan sukses Create | Memakai nama Program bila T-code kosong | Selalu T-code |
| `TERMINAL_ID_GET` (4 tempat) | Tanpa `EXCEPTIONS` | Dengan `EXCEPTIONS OTHERS = 1` |
| Struktur tabel | 19 field | Identik |
| Isi tabel | 1.042 baris, 280 hanya di DEV | 1.456 baris, 694 hanya di sandbox. 38 kunci sama dengan teks berbeda |

Isi flow logic screen 0100 belum dibandingkan. Sebelum naik ke DEV, basis source dan GUI status perlu disamakan dulu.

## Samakan dengan DEV, lalu Ubah / Hapus / Undelete di panel

Disetujui Baginda ("lanjut dulu", "Buatkan sekalian nanti"). Target sandbox-new, DEV hanya dibaca.

**Sinkron DEV.** Fungsi `CANC`, pesan sukses Create, dan `MAIN104` diambil dari DEV. `EXCEPTIONS` pada `TERMINAL_ID_GET` dipertahankan. GUI status = seluruh isi DEV + `SEL1000`. Fungsi `REFRESH2` dan `SD` di `MAIN102` sandbox dilepas karena tidak ada di DEV dan tidak ditangani program. Screen 0100 identik. Isi mapping tidak disamakan.

**Panel.** Text 1-5 baris aktif bisa diubah langsung, kunci tetap terkunci. Hapus dan Undelete menandai baris. Batalkan membuang perubahan baris terpilih. Semua ditulis saat Simpan dengan konfirmasi ringkasan. Baris yang sudah diubah sesi lain menolak seluruh simpan. Muat ulang meminta konfirmasi bila ada perubahan.

| Cek | Hasil |
|---|---|
| Aktivasi, readback, `DWINACTIV` | PASS. Source cocok, kosong |
| GUI status | PASS. Readback sama dengan gabungan, semua entri DEV termuat, SEL1000 dan MAIN104 bisa dipasang |
| Tambah, ubah, hapus, undelete, konflik, batalkan lewat RFC | PASS. Seluruh write di-ROLLBACK, isi tabel identik |
| Klik, popup, dan Simpan dengan COMMIT di SAP GUI | NOT RUN. Sesi sandbox di layar logon |

Backup: [source](../outputs/ZMAP_TYPE_sandbox-new_before_ubah_20261222.abap), [GUI status](../outputs/ZMAP_TYPE_sandbox-new_before_sync_cua_dynpro_20261222.xml). Untuk naik ke DEV, source dan [GUI status gabungan](../outputs/ZMAP_TYPE_cua_gabungan_20261222.xml) harus dibawa bersama.

## Uji GUI sungguhan di PCR :121 dan perbaikannya (22 Desember 2026)

Source akhir 3.146 baris, aktif di sandbox-new. Bukti layar: [folder uji](../outputs/uji_gui_pcr121_20261222/).

| Temuan | Perbaikan |
|---|---|
| Text 1-5 dipaksa huruf besar | Kolom Text tidak lagi memakai referensi DDIC. Huruf campuran tersimpan apa adanya |
| Pesan sukses hilang setelah Simpan | Refresh stabil, dan pesan ditampilkan ulang bila ada event susulan dari sel aktif |
| Panel Type/Option tanpa tombol | Tambah, Ubah, Hapus, Undelete, Batalkan |
| Baris tidak langsung kuning | Warna diperbarui begitu isi sel berubah (`DATA_CHANGED_FINISHED`, form `MP_CHANGED`) |
| Tidak ada legenda | Tombol Legenda (FC03) |
| Teks petunjuk jauh dari panel | Baris petunjuk dihapus, panel mengisi layar, petunjuk masuk judul panel |
| Back (F3) menutup program tanpa tanya simpan | `ON EXIT-COMMAND` layar 9000 kembali lewat `MP_OPEN`, popup Simpan/Buang/Cancel muncul |

**Warna:** hijau muda = baru; kuning = diubah, ditandai hapus, atau undelete (semua belum disimpan); merah = berstatus hapus; merah tua = error saat Simpan; hijau tua = dipilih. Baris terpilih yang punya perubahan tetap kuning/hijau muda, hanya sel namanya hijau tua.

**Ubah Type/Option** membuat baris baru dengan nama baru dan menandai baris lama terhapus. Baris lama masih bisa di-undelete.

Baris baru tanpa Value dan Text dianggap kosong dan dibuang saat Simpan atau keluar.

**Verifikasi:** Tambah, Ubah, Hapus, Undelete, Batalkan (baris dan grup), Simpan, penolakan duplikat, Muat ulang, Baru, popup keluar, Mode Klasik, dan Display klasik PASS di layar. Tiga baris uji (`VF03` / `ZZTEST`, `ZZGRP`) sudah dihapus. Tabel 1.456 baris identik dengan kondisi awal. Tidak ada dump baru dari ZMAP_TYPE. Create dan Edit klasik NOT RUN di GUI.

## Alur Type/Option sebelum Value

Status **AGREED**. Baginda menjawab “sesuaikan” pada usulan implementasi dan uji PCR :121 di sandbox-new.

- Objek yang diubah hanya source report `ZMAP_TYPE` di sandbox-new (TRS client 130).
- Kiri T-code/Program, kanan atas Type/Option, kanan bawah Value dan Text. Satu grup otomatis terpilih saat masuk konteks. Beberapa grup diawali dari (SEMUA).
- Dalam grup, kolom Type/Option disembunyikan. Tambah dari (SEMUA) dan Baru dari panel kiri meminta Type/Option sebelum membuat baris, lalu fokus ke Value. Option boleh kosong sesuai aturan yang berlaku.
- Baris sementara mengikuti filter yang sama dengan baris tersimpan. (SEMUA) menampilkan semua perubahan di konteks itu.
- Uji GUI menggunakan baris sementara tanpa Simpan. Backup [source sebelum penyesuaian](../outputs/ZMAP_TYPE_sandbox-new_before_ux_order_20261222.abap).

| Cek | Hasil |
|---|---|
| SAP 7.31 dan aktivasi sandbox-new | PASS. RC 0, EV_SUCCESS=X, readback 3.214 baris cocok, DWINACTIV kosong, CUA dan text pool identik |
| Alur di PCR :121 | PASS. VF03 langsung memilih grup tunggal. ZEQM044 membuka (SEMUA), klik BARRIER/JUDGEMENT menyaring Value dan Text. Type dan Option kembali di depan saat pilih (SEMUA) |
| Input di PCR :121 | PASS. Tambah di grup aktif langsung ke Value. Tambah dari (SEMUA) membuka popup Type/Option. Baru dari kiri diuji dengan MM03 dan Option kosong, lalu fokus ke Value. Baris sementara tetap ada saat pindah grup dan muncul kembali di (SEMUA) |
| Buang dan cek data | PASS. Uji dibuang lewat popup keluar. Tabel 1.456 baris, 0 baris uji. Simpan dengan COMMIT NOT RUN pada revisi ini |

[Bukti layar](../outputs/ZMAP_TYPE_panel_alur_type_option_20261222.png)

## Label dan ikon Undo

Permintaan Baginda “Ganti ke undo logonya juga sama dengan zqm001a”. Tombol **Batalkan** di panel Type/Option dan Value menjadi **Undo** dengan `ICON_SYSTEM_UNDO`, sesuai tombol Undo pada source aktif ZQM001A. Fungsi `MG_CAN` dan `MP_CAN` mengembalikan perubahan yang belum disimpan.

Syntax, aktivasi sandbox-new, readback 3.214 baris, dan uji kedua tombol di PCR :121 PASS. Kedua tombol membuang baris percobaan di layar tanpa Simpan. CUA dan text pool identik. [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_undo_label_20261222.abap) · [Bukti layar](../outputs/ZMAP_TYPE_panel_undo_20261222.png)

## Usulan penanda pemakaian mapping

Status **DRAFT**. Tombol **Cek pemakaian** menganalisis konteks T-code/Program terpilih. Tampilkan kolom **Pemakaian** di Value, dengan status **Dirujuk**, **Tidak ditemukan**, dan **Belum pasti**. Panel Type/Option dapat menampilkan jumlah baris yang perlu diperiksa. Detail menunjukkan objek dan baris sumber. Analisis hanya baca.

**Sampel live sandbox-new.** `ZEQM044 / ZQMR_BARRIER_SUMMARY` memuat grup `BARRIER / ESTDATE` pada baris 1050. Baris 1159, 1164, 1334, dan 1383 mencari `WVTR` atau `OTR` secara eksplisit. `MVTR` aktif di tabel dan tidak terlihat dibaca dari internal table tersebut. Ini kandidat review pada program terkait. Lookup dari input runtime atau helper yang belum ditelusuri harus ditandai **Belum pasti**.

Risiko data: hasil analisis hanya menunjukkan rujukan yang bisa dibuktikan dalam lingkup cek. Program lain atau jalur runtime masih dapat memakai mapping yang sama. Tidak ada penghapusan otomatis.

### Persetujuan implementasi

Status **AGREED**. Baginda menyetujui dengan “terapkan” setelah menjelaskan bahwa source harus merujuk kunci mapping yang sama. Target report `ZMAP_TYPE` di sandbox-new. Analisis berjalan saat tombol ditekan, membaca source aktif dan menampilkan hasil di ALV tanpa menulis tabel. Backup [source sebelum penanda](../outputs/ZMAP_TYPE_sandbox-new_before_usage_20261222.abap).

### Hasil implementasi dan uji

- **Cek pemakaian** di toolbar Type/Option menganalisis konteks yang dipilih. Klik status di kolom **Pemakaian** untuk melihat program/baris sumber atau alasan kenapa hasil belum pasti.
- Pemeriksa memakai token ABAP, source aktif, include statis, dan isi function module custom yang dipanggil dengan nama literal. Program diambil dari field Program atau TSTC. Source hanya dibaca jika lolos otorisasi `S_DEVELOP` display. Analisis dialog dibatasi 100 objek.
- Pencocokan mendukung SELECT langsung dengan kunci tetap, serta SELECT ke internal table yang kemudian dibaca dengan `READ TABLE ... WITH KEY`. Lookup dinamis atau pengisian tabel dari beberapa SELECT diberi **Dinamis**. Cabang helper yang belum tertelusuri diberi **Belum pasti** bila belum ada bukti positif. Pemeriksa belum menelusuri semua method class, PERFORM eksternal, atau aliran variabel antarrutin.
- **PASS** syntax SAP 7.31, aktivasi, generate RC 0, readback 3.651 baris, DWINACTIV kosong, CUA dan text pool identik. **PASS** tujuh skenario RFC yang meliputi Value cocok, Value berbeda, Option berbeda, T-code berbeda, Value dinamis, beberapa SELECT ke satu tabel, dan source parsial.
- **PASS** GUI PCR :121. `ZEQM044 / BARRIER / ESTDATE` menunjukkan `OTR` dan `WVTR` **Dirujuk** (baris 1164 dan 1159), `MVTR` **Belum pasti** karena FORM dari function module pendukung belum tertelusuri. Klik hasil OTR menampilkan sumber di status bar. Tidak ada penyimpanan data.

[Bukti layar](../outputs/ZMAP_TYPE_cek_pemakaian_20261222.png)

### Visibilitas kolom Pemakaian

Baginda meminta kolom disembunyikan saat panel dibuka, ditampilkan setelah **Cek pemakaian**, dan disembunyikan lagi bila pindah T-code/Program atau Type/Option. Hasil cek lama dibuang saat pindah pilihan atau Muat ulang. Target tetap sandbox-new. [Backup source](../outputs/ZMAP_TYPE_sandbox-new_before_usage_visibility_20261222.abap)

**Verifikasi.** Syntax SAP 7.31 dan aktivasi PASS. Readback 3.689 baris cocok, generate RC 0, DWINACTIV kosong, CUA dan text pool identik. PCR :121 PASS untuk kolom tersembunyi saat buka, muncul langsung di sebelah Value setelah cek, hilang saat ganti grup atau konteks, dan tetap tersembunyi saat kembali ke grup lama. Hasil source tampil setelah cek ulang. Tidak ada perubahan data mapping.

### Klik Pemakaian membuka source

Klik status **Pemakaian** membuka program rujukan di barisnya, Back (F3) kembali ke panel dengan pilihan, hasil cek, dan perubahan belum disimpan tetap ada (form `MP_USE_OPEN`).

| SAP GUI | Yang dibuka |
|---|---|
| Windows | Editor ABAP mode Display (`RS_TOOL_ACCESS`, operasi SHOW). **NOT RUN**, belum ada uji di Windows |
| Java (PCR) | Penampil source layar 9100, baris rujukan kuning. Dipakai karena editor ABAP tidak jalan di SAP GUI Java |

**Belum pasti** dan **Rujukan tidak ditemukan** tidak punya baris rujukan, jadi program utama dibuka dari baris 1. Otorisasi `S_DEVELOP` display tetap dicek.

**Verifikasi.** Syntax 7.31 dan 7 skenario RFC PASS, readback 3.910 baris cocok, CUA dan text pool identik. PCR :121 PASS: Dirujuk (baris 1159 dan 1164), Dinamis (`ZMM061`, baris 110), Belum pasti, dan Back dengan edit belum disimpan. Tabel 1.456 baris tidak berubah. [Bukti layar](../outputs/ZMAP_TYPE_buka_source_20261222.png) · [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_opensrc_20261222.abap)

### Deteksi mapping yang belum diisi

| Fitur | Cara kerja |
|---|---|
| **Cek pemakaian** | Selain kolom Pemakaian, menambah baris oranye untuk Type/Option yang diminta program tetapi belum ada. Klik **Keterangan** membuka source, klik Type/Option lalu **Tambah** mengisi Type/Option otomatis |
| **Cek mapping kosong** (panel T-code/Program) | Daftar semua program Z/Y pemakai tabel (layar 9200), klik **Source** membuka kodenya |

**Aturan.** Hanya kunci tetap yang dilaporkan (Type literal, `SY-TCODE`, `SY-REPID`, `SY-CPROG`). Bila ada SELECT cadangan yang kena, atau kuncinya baru diketahui saat jalan, kunci tidak dilaporkan. Option variabel dilaporkan hanya bila Type itu kosong total. Value literal yang tidak ada dilaporkan sebagai **Value belum ada**. SELECT dengan OR, JOIN, NOT dilewati. Pemindaian semua program tidak mengikuti function module.

**Verifikasi.** Syntax dan readback 4.537 baris PASS, CUA identik, tabel 1.456 baris identik. Pemindaian semua program 1,5 detik, 33 temuan, mencakup semua temuan prototipe. Level Value diuji dengan source buatan (belum ada kasus nyata di sandbox). PCR :121 PASS: daftar, Source, Back dua tingkat, baris oranye, Tambah terisi, Undo. [Daftar](../outputs/ZMAP_TYPE_cek_mapping_kosong_20261222.png) · [Baris oranye](../outputs/ZMAP_TYPE_belum_ada_mapping_20261222.png) · [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_pending_20261222.abap)

### Value help di popup

| Kolom | Isi F4 |
|---|---|
| T-code, Program | Objek Z beserta deskripsi. Ketik awalan dulu (mis. `VF0`) untuk yang lain |
| Type | Type yang sudah dipakai di ZMAP_TYPE |
| Option | Option yang sudah dipakai untuk Type yang diisi, atau semua bila Type kosong |

Form `MP_POPUP_F4`, callback `POPUP_GET_VALUES_USER_HELP`. Nama baru tetap boleh diketik manual. PCR :121 PASS. [Bukti layar](../outputs/ZMAP_TYPE_f4_option_20261222.png) · [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_f4_20261222.abap)

### Judul Panel Terpadu

Baginda menyetujui aktivasi **Mapping Program** di sandbox-new. Form `MP_OPEN` mengisi `MP_TITLE` untuk layar 9000. Perubahan satu baris.

Aktif di sandbox-new. Syntax RC 0 dan readback 4.725 baris cocok. GUI NOT RUN. Layar bersama hanya membuka TRD saat dicek. Data mapping utuh. [Backup source](../outputs/ZMAP_TYPE_sandbox-new_before_title_20261223.abap)

### Penyempurnaan alur Panel Terpadu

Baginda menyetujui empat revisi dan aktivasi report `ZMAP_TYPE` di sandbox-new.

- **Cari** pada panel kiri membuka kolom pencarian T-code, Program, dan deskripsi. Kosongkan isian untuk reset. Penyaringan mempertahankan konteks aktif sampai pengguna memilih hasil.
- **Simpan (n)** menghitung baris siap simpan dari seluruh sesi, termasuk konteks lain. Draft kosong dikecualikan. Setelah simpan, status menunjukkan jumlah baris tersimpan.
- **Isi mapping** di daftar Cek mapping kosong membuka konteks yang bisa ditentukan, mengisi Type/Option, dan menyiapkan draft pada panel Value. Value tetap dari source ikut terisi jika ditemukan. Temuan dengan beberapa kemungkinan kunci, Option variabel, atau semua baris berstatus hapus tetap tersedia untuk review source. Simpan dilakukan lewat tombol yang sama.
- Judul panel Value menampilkan T-code atau Program dan Type/Option aktif. Tampilan (SEMUA) memakai teks **Semua Type/Option**.

Syntax ABAP 7.31, aktivasi, dan readback 4.889 baris PASS. Uji logika RFC PASS untuk pencarian nama/deskripsi dan reset, hitungan lintas konteks tanpa draft kosong, serta kelayakan Isi mapping pada kunci tunggal dan kunci ambigu. GUI NOT RUN karena sesi bersama membuka TRD. Data mapping utuh. [Backup source](../outputs/ZMAP_TYPE_sandbox-new_before_ux_20261223.abap)

### Cek pemakaian untuk kunci bernama tabel

Sandbox-new menyimpan `PROG=ZTMAP_SHIFT / TYPE=SHIFT / OPT=CUTOFF / VALUE=1` dengan Text 1 `20261231` dan Text 2 `230000`. DD02L mengonfirmasi tabel transparan, TRDIR kosong. Form `MP_USE_CHECK` memakai isi PROG sebagai nama report, sehingga klik hasil mengarah ke `READ REPORT` pada nama tabel dan memunculkan pesan source tidak bisa dibaca.

Source aktif `ZMMF_LABEL_SHR` baris 134 dan `ZMMF_SCARP` baris 227 membaca langsung tabel `ZTMAP_SHIFT`. Itu membuktikan pemakaian tabel jadwal. Pemakaian baris cut off perlu bukti pembacaan `ZMAP_TYPE` dengan kunci tersebut. [Status integrasi cut off](../../SHIFT_PRODUKSI_2027/CHECKPOINT.md).

Usulan panel mengenali nama tabel, mencari source pemakai dari indeks tabel `ZMAP_TYPE`, dan menandai hasil berdasarkan kunci yang benar-benar dibaca. Analisa saja. Tidak ada perubahan SAP.

**Implementasi disetujui Baginda dan aktif di sandbox-new.** Jika nama pada PROG terdaftar sebagai tabel atau view dan TRDIR tidak punya report itu, pemeriksaan menelusuri maksimal 150 program terindeks yang mengakses `ZMAP_TYPE`. Bukti untuk mode ini mensyaratkan predikat PROG literal yang cocok. Klik hasil tanpa rujukan menampilkan keterangan. Alur report biasa dan Mode Klasik tetap pada jalur semula.

Uji ABAP 7.31 dan readback 4.995 baris PASS. Skenario RFC lulus untuk kunci cocok, Value berbeda, PROG berbeda, dan report biasa. Data nyata `ZTMAP_SHIFT / SHIFT / CUTOFF / 1` sekarang **Dirujuk**, dengan bukti `ZMMF_SCARP` baris 233. Source aktif sudah membaca cut off dari mapping. Pengecekan mengenali `TCODE = SPACE` sebagai kunci kosong. GUI NOT RUN. [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_table_usage_20261223.abap)

### Daftar program pemakai

Baginda menyetujui daftar pilihan source untuk lebih dari satu program dan aktivasi di sandbox-new. Satu bukti membuka source langsung. **Dirujuk (n)** membuka popup dengan program pemakai, T-code terkait, serta source dan nomor baris. F3 dari source kembali ke daftar. Popup menampilkan satu bukti per program pemakai.

Pemeriksaan menelusuri hingga 150 program dari indeks `ZMAP_TYPE`. Pemakai tambahan diuji terhadap predikat literal untuk T-code dan/atau PROG sesuai kunci mapping, bersama Type, Option, dan Value. T-code terkait memakai kunci mapping bila terisi atau daftar transaksi yang menunjuk ke program bila kunci T-code kosong. Penelusuran source aktif mengikuti batas pemeriksa yang ada.

Syntax ABAP 7.31 dan readback 5.134 baris PASS. Uji RFC PASS untuk kunci gabungan, penolakan T-code/PROG berbeda, hitungan program unik, dan 11 program pemakai `ZTMAP_SHIFT / SHIFT / CUTOFF / 1` dengan source masing-masing. Contoh `ZMMF_SCARP` baris 233 dan `ZPPR_SLITTING_REKAP_PC_V2_F01` baris 1173. GUI NOT RUN. Data mapping utuh. [Backup](../outputs/ZMAP_TYPE_sandbox-new_before_usage_list_20261223.abap)
