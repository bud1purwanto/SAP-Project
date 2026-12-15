# Analisa standar COA saat Quality Spec berbeda dari SAP

| Atribut | Isi |
|---|---|
| Tanggal | 15 Desember 2026 |
| Modul | QM |
| Server | DEV AIX TRD 130, QA TRQ 320, sandbox-new TRS 130. Baca saja |
| Objek | ZQM002, ZQM001A, ZMAP_COA, email Standard COA, Final Blueprint Confirmation, EUT/UAT |

## 1. Ringkasan

Menurut email Pak Mugi, COA manual mengikuti Quality Spec (QS). ZQM002 sudah mendahulukan limit dari mapping COA yang terisi, lalu memakai spesifikasi SAP untuk sisi batas yang kosong. Koreksi master data COA bisa menyelesaikan selisih angka yang sudah disahkan QA. Penyebab pada DO yang dilaporkan masih perlu direproduksi.

## 2. Pertanyaan dan bukti

| Pertanyaan | Temuan | Bukti |
|---|---|---|
| Apa yang dipakai sebelum enhancement? | Proses manual mengikuti QS menurut QA. Program SAP lama `ZQMI_CERTIFICATE` sendiri membaca toleransi inspection lot dari `QAMV` dan master MIC `QPMK` pada jalur fallback yang ditinjau. `ZTMAP_COA` lama dipakai untuk mapping tipe film/MIC, metode, satuan, dan urutan. | Email *Standard COA*, 14 Des 17.24 WIB. RFC live DEV `ZQMI_CERTIFICATE_F01` baris 157–165, 210–239, 292–400. [Baseline dan rollback ZQM002 lama](KEBUTUHAN_RILIS_PRD_COA_20261130.md) |
| Apa yang dipakai sekarang? | Untuk jalur reguler, sisi `LOWER_LIMIT` dan `UPPER_LIMIT` yang diisi di `ZMAP_COA` menimpa limit SAP. Sisi yang kosong memakai fallback per karakteristik, dari lot `QAMV`, lalu inspection plan `PLMK` atau master `QPMK` pada jalur fallback. Hasil inspeksi dibaca terpisah. Limit yang efektif juga dipakai untuk `Out Limit`. | RFC live `ZQMI_COA_F01` DEV/QA/TRS, 8.197 baris, bagian GET_DATA, GET_MIC, ALIAS_APPLY_LIMIT. [Panduan master data ZQM001A](user_manual/USER_MANUAL_ZQM001A_MAPPING_COA.md), [EUT/UAT v2](02_EUT_UAT_SAP_Enhancement_for_COA_Automation_v2.pptx) slide 11, 78, 92 dan 109 |
| Apa yang pernah dibahas? | Email 7 Oktober merujuk Blueprint Confirmation 25 September dan sudah meminta template final per tipe film/customer termasuk Lower/Upper Limit. Agenda reconfirmation 25 November mengulangnya. Materi EUT/UAT v2 menjelaskan prioritas mapping dan fallback SAP. | Thread *Final Blueprint Confirmation - SAP Enhancement Streamlined COA*, pesan 7 Okt dan 25 Nov, terkutip dalam balasan 1 Des. [Catatan revisi deck v3 ke EUT/UAT](CATATAN_REVISI_EUT_UAT_20261127.md) |
| Kenapa selisih baru terlihat? | Pada 8 Des thread go-live membahas input standard yang salah, misalnya upper di bawah lower, serta pasangan MIC dan sumber inspeksi. Pada 14 Des email *Standard COA* yang ditemukan menyebut langsung QS versus SAP dan melampirkan cross-check. Checklist UAT yang ditinjau membuktikan alur hasil inspeksi, cetak dan Out Limit. Checklist itu tidak mencantumkan perbandingan khusus atas DO yang sama ketika QS dan limit SAP berbeda. | Thread *Go Live Enhancement*, kutipan 8 Des pada email 14 Des 16.27 WIB. [EUT/UAT v2](02_EUT_UAT_SAP_Enhancement_for_COA_Automation_v2.pptx) slide 109. [Checklist go-live 3 Des](CHECKLIST_GOLIVE_COA_20261203.md) |

## 3. Analisa kasus

- **Contoh mekanisme terverifikasi di QA.** `ZMAP_COA` untuk `SRCASI / PCASFDOT` punya lower limit umum **19**, sementara baris customer `1141100485` aktif dengan kedua limit kosong. Source DEV/QA memilih set customer secara utuh bila ada dan memakai fallback SAP untuk batas yang kosong. Audit historis 9 Des mencatat kondisi serupa untuk tiga MIC COF pada customer yang sama. Nilai QS, lot dan output cetak untuk contoh Pak Mugi masih perlu dikonfirmasi. [Audit dampak mapping customer 8–9 Des](../outputs/custmic_20261208/HASIL_CUSTMIC_ITEM_20261208.md)
- **Kasus alias.** Cocokkan mapping material dan MIC asli roll wakil. Opsi D yang disepakati pada 17 Nov memakai limit material asli. Bila material dalam alias ternyata punya QS resmi berbeda, asumsi limit sama perlu dibahas dengan QA sebelum cetak gabungan. [Keputusan Opsi D](BLUEPRINT_ALIAS_MAPPING_ZQM002.md#36-limit-diputuskan-17-nov-2026)
- **Klasifikasi sementara.** Mapping kosong, salah customer/MIC, atau versi QS belum dimuat merupakan hipotesis data. Jika limit QS sudah benar di baris yang efektif dan cetakan masih berbeda, telusuri jalur alias, aturan Customer Number (`LIKP-KUNAG` pada source), format dan versi aktif. Bila aturan bisnis mewajibkan pemilihan QS otomatis berdasarkan revisi/tanggal berlaku atau blok saat QS wajib belum diisi, catat kebutuhan tersebut secara eksplisit.

## 4. Rekomendasi

| Tindakan | PIC | Hasil yang diharapkan |
|---|---|---|
| Rekonsiliasi contoh per DO, material, customer, MIC, lot, satuan, batas SAP, batas QS, serta nomor revisi dan tanggal berlaku QS. Bandingkan COA manual dan preview SAP pada DO yang sama. | QA + SAP QM | Tahu sumber selisih dan batas yang sah |
| Jika selisih hanya standar cetak, isi batas QS yang disetujui di `ZQM001A`. Gunakan mapping umum jika berlaku untuk semua customer atau set customer lengkap jika khusus. Verifikasi tanggal penerapan, sisi batas kosong, dan alias yang terdampak. | QA/Data Master | Cetakan sesuai QS dan daftar MIC lengkap |
| Uji batas, satuan, daftar MIC, dan blok `Out Limit` melalui `ZQM002`. Cocokkan hasil uji dengan lot melalui `ZQM005` dan batas cetak dengan QS. Tahan pengiriman COA terdampak sampai QA memverifikasi. | QA Delivery + SAP QM | Nilai uji tetap dapat ditelusuri dan sertifikat valid |
| Bila QA menetapkan QS juga menjadi batas inspeksi internal, review dan koreksi MIC/inspection plan melalui proses master data QM. Evaluasi lot yang sudah terbentuk secara terpisah. | QA + SAP QM | Perubahan limit internal terkontrol |

Jangan mengubah hasil inspeksi agar lolos cetak. Mengubah limit COA juga mengubah penilaian `Out Limit` pada sertifikat, jadi batas wajib disetujui QA sebelum diterapkan.

## 5. Batas bukti

Deck Blueprint Confirmation v3 asli dan berita acara sign-off lengkap belum tersedia. Source live dicek di DEV, QA dan sandbox. Versi production dan data DO yang dilaporkan belum dibaca ulang. Bukti yang ada menunjukkan kapan pertanyaan eksplisit muncul dalam email yang ditemukan. Waktu pertama kali QA mengetahui selisih dan alasan keterlambatan pelaporan belum dapat ditetapkan.

## 6. Hasil pemeriksaan workbook Pak Mugi

Baginda memberikan [workbook asli](attachments/Cross%20cek%20COA%20SAP%20vs%20Manual.xlsx). Sheet `data` memuat 1.110 baris dengan tipe film dan nama parameter, mencakup 98 label tipe film. Perbandingan memakai kolom E–F (`STD SAP`) dan G–H (`STD QS`). Sel hasil formula I–J yang berisi boolean konsisten dengan perbandingan tersebut. Hitungan berdasarkan baris, termasuk 36 kemunculan duplikat setelah baris pertama. [Daftar per baris dengan nomor Excel](../outputs/CROSS_CEK_COA_SAP_QS_20261215.csv)

| Temuan | Baris | Tindakan |
|---|---:|---|
| Batas SAP dan QS sama | 620 | Cek hanya bila ada bukti output cetak berbeda |
| Batas numerik berbeda | 463 | Kandidat isi Lower/Upper di `ZQM001A` setelah cocokkan material, MIC, customer, satuan dan QS resmi |
| QS satu sisi (`≤` atau `≥`) | 11 | Tetapkan representasi dan validasi batas satu sisi. Tool mapping DEV/QA menerima angka dan pemisah desimal. Sisi kosong bisa mengambil batas SAP |
| Kedua nilai STD SAP kosong di workbook | 16 | Periksa keberadaan MIC, hasil inspeksi dan mapping. Terdiri dari 15 parameter `PSL-30` dan Sealing Strength `SMZ-35` baris 216 |
| Nama parameter tidak terisi | 1 tambahan | Identifikasi parameter pada `LC03-18`, baris 969, sebelum dimasukkan ke mapping |

- **Kandidat override** — `KZMB-12` Tensile Strength MD (baris 5), SAP **18–26** dan QS **16–26**. `WA62-70` Thickness (baris 75), SAP **67,9–72,1 µ** dan QS **66,5–73,5 µ**.
- **Batas satu sisi** — `SMZ -25` MVTR (baris 93), SAP **0,05–0,30** dan QS **≤ 0,25**. Mengisi upper **0,25** dan mengosongkan lower dapat membuat batas efektif menjadi **0,05–0,25**. Jika QS memang hanya membatasi nilai maksimum, cek apakah perlu dukungan eksplisit untuk meniadakan batas bawah dan uji cetak serta `Out Limit`.
- **Perlu klarifikasi** — `HHK08-25` Shrinkage TD (baris 171), SAP **0–2%** dan QS **≥ 38%**. Angka **38** juga muncul pada Surface Tension Treated side tiga baris di bawah, dengan satuan **Dyne/cm**. Konfirmasi parameter dan satuan ke sumber QS sebelum digunakan. `MSO-50` punya dua baris `COF` dengan batas SAP berbeda (823–824), sehingga nama parameter saja tidak cukup untuk memilih MIC.
- **Batas negatif** — `HHK08-25` Shrinkage MD (baris 170) sama di kedua kolom (**−1–0%**). Tidak masuk selisih, tetapi validasi manual/upload `ZQM001A` yang dikonfirmasi live di DEV dan QA tidak menerima tanda minus pada nilai override.

Workbook belum memuat nomor DO, nomor material SAP, kode MIC, customer atau revisi QS. Daftar selisih adalah bahan rekonsiliasi. Validasi mapping dan preview `ZQM002` untuk dokumen nyata masih terbuka. Perubahan batas dapat mengubah hasil `Out Limit`, sehingga daftar ini tidak digunakan langsung untuk upload.

## 7. Tindak lanjut internal

Draf untuk Pak Mugi dikirim 2026-12-15 08:52 WIB ke Aisyah dengan CC Baginda sebagai reply pada thread Standard COA. Draf meminta validasi QS dan DO perwakilan sebelum penyesuaian mapping dan uji cetak. Untuk balasan lanjutan terkait email yang sudah ada, gunakan reply agar konteks thread tetap tersedia. [Draf HTML](../outputs/DRAFT_BALASAN_STANDARD_COA_PAK_MUGI_20261215.html)
