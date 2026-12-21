# LINGKUP UJI WAJIB PoC: 123 skrip dipilah WAJIB, REALIZE, N/A

**Status: DRAF usulan PMO, menunggu review tim. Daftar skrip final ditetapkan setelah review tim, paling lambat SteerCo 1 (Senin 21 Des 2026, 13:30, durasi 60 menit).**
Tanggal: 19 Des 2026 | Penyusun: AI (Test Manager) | Pemeriksa: Test Lead Functional, Test Lead ABAP, Lead FICO | Pemutus prinsip: Project Sponsor

> **Kotak Activate+**
>
> | Item | Isi |
> |---|---|
> | Fase Activate | Prepare, PoC (persiapan menuju Realize) |
> | Akselerator Activate+ | AK-05 Uji regresi dan parallel close (utama); AK-01 Register nilai dan cek nilai per keputusan (untuk DEC lingkup uji) |
> | Gate terkait | Q-Gate 1 interim dan SteerCo 1 (21 Des 2026) menetapkan lingkup; Go/No-Go di SteerCo 2 (8 Jan 2027) |
> | Ukuran | A2 (Kriteria Go/No-Go v1.1) dihitung dari kelompok WAJIB: persen skrip P1 lulus dan persen skrip terjadwal yang dijalankan |
> | Akselerator SAP asal | S4H_894 Test Management Guide (Explore); Test Suite (Realize: Testsuitexv.pdf, test_suite_04.pdf); Test_Plan_Log_S4_template.xlsx (kit Test Manager); Q-Gate S4H_0271.xlsx |
> | Template dasar | AK05_RegresiParallelClose_ActivatePlus_v1.xlsx (disalin lalu diisi) |
> | **Status penggunaan** | **INTERNAL SAJA** (memuat data proyek Trias; tidak dibagikan ke luar Trias) |
> | **Lingkup deployment** | **ON-PREMISE** (S/4HANA 1909, PoC ADB client 130) |

## 1. Ringkasan untuk tim dan AI

- Buku skrip `skrip_uji_PoC_v2.xlsx` memuat **123 skrip** (Smoke 53, Unit 46, String 22, Gerbang 2) [Fakta, Tinggi]. Project Sponsor menyetujui prinsip: hanya kelompok WAJIB (core) yang diuji di PoC, sisanya ke siklus Realize.
- Usulan PMO: **WAJIB 45**, **REALIZE 74**, **N/A atau DIKELUARKAN 4** (UT-ES-01 N/A lewat DEC-S152; ST-SD-08, UT-SD-06, UT-CO-04 dikeluarkan karena fitur di luar PoC) [Penilaian, Sedang].
- Dari 18 skrip yang sudah resmi dijalankan pada 17 Des, **7** masuk WAJIB (5 Lulus, 2 Lulus dengan catatan) dan **11** masuk REALIZE sebagai bukti yang dibawa. Tiga skrip WAJIB sudah dijalankan tetapi menunggu hasil resmi (PRE-01, UT-FND-01, ST-PP-07).
- A2 dihitung dari WAJIB melalui DEC pengecualian; Kriteria Go/No-Go v1.1 **tidak diedit**.
- Berkas kerja bersama: `LINGKUP_UJI_WAJIB_PoC_v1.xlsx` (sheet Skrip_Regresi memuat kolom review tim) dan `BRIEFING_LINGKUP_UJI_PoC_123_SKRIP_v1.pdf`.

## 2. Hitungan per proses

| Proses | Total | WAJIB | REALIZE | N/A atau DIKELUARKAN | WAJIB sudah dijalankan | WAJIB menunggu hasil resmi | WAJIB belum dijalankan |
|---|---|---|---|---|---|---|---|
| Fondasi | 12 | 5 | 7 | 0 | 3 | 2 | 0 |
| Produksi OC | 30 | 17 | 12 | 1 | 4 | 0 | 13 |
| O2C | 22 | 6 | 14 | 2 | 0 | 0 | 6 |
| P2P | 10 | 4 | 6 | 0 | 0 | 0 | 4 |
| Costing dan FI | 25 | 3 | 21 | 1 | 0 | 1 | 2 |
| Kualitas (QM) | 10 | 4 | 6 | 0 | 0 | 0 | 4 |
| Maintenance (PM) | 5 | 1 | 4 | 0 | 0 | 0 | 1 |
| Gudang (WM) | 5 | 3 | 2 | 0 | 0 | 0 | 3 |
| Lintas rekonsiliasi | 4 | 2 | 2 | 0 | 0 | 0 | 2 |

## 3. Dasar pemilihan (mengapa dipilih, mengapa tidak)

Sebuah skrip WAJIB bila memenuhi salah satu:

1. Menjalankan proses inti dari ujung ke ujung (O2C, P2P, produksi, costing, WM, QM, PM), atau menjadi prasyarat langsung jalur itu (data uji dan gerbang).
2. Membuktikan fungsi yang hanya bisa dibuktikan di S/4HANA 1909: order combination IS-MILL, simplification item penting, MATDOC, ACDOCA.
3. Menjadi syarat keputusan Go/No-Go: langkah manual kritis kriteria baris 6 (kalender ZT, NRIV 35 dari 35, MKAL, sampling QM 16, CT04/CL02, ZPPN via MWST/A002 dan ZSCR), titik pemulihan, string test.

Sebuah skrip masuk REALIZE bila kegagalannya akan langsung terlihat pada string test (misalnya smoke konfigurasi yang sudah Lulus dan dipakai di setiap posting), bila ia mengulang bukti jalur yang sudah ada, atau bila prasyaratnya belum siap dan bukan inti keputusan 8 Jan. Skrip yang sudah Lulus pun bisa masuk REALIZE; hasilnya tetap dibawa sebagai bukti tetapi tidak dihitung di A2.

Skrip pertama yang disarankan ditarik ke WAJIB bila ada alasan: UT-MM-03 (MB1x dan simplification item), WM-04 (stok per bin), ST-FI-03 (ledger 0L dan ACDOCA), ST-MM-06 (batch status management, bila DEC-S135 diaktifkan sebelum string test), UT-SD-01 sampai 03 (jalur O2C mandiri).

## 4. Jalur end-to-end per proses

| Proses | Urutan skrip WAJIB |
|---|---|
| Fondasi | PRE-01, PRE-02, ST-FND-02, ST-FND-03, UT-FND-01 |
| Produksi OC | ST-PP-02, ST-PP-03, UT-PP-01, UT-PP-02, ST-MM-07, DU-03 sampai DU-07, DU-12, STR-18-A, STR-C-05, C-06, C-08, C-10, C-12 |
| O2C | DU-02, DU-13, ST-SD-06, STR-C-04, STR-C-12, STR-C-14, STR-C-15 |
| P2P | DU-01, STR-C-01, STR-C-02, STR-C-03 |
| Costing dan FI | DU-10, ST-PP-07, STR-C-13, STR-C-15, STR-C-16 |
| Kualitas (QM) | ST-QM-03, DU-09, STR-C-02, STR-C-07, STR-C-09, STR-C-11 |
| Maintenance (PM) | UT-PM-02 (notifikasi sampai TECO) |
| Gudang (WM) | WM-01, STR-C-09, WM-02 (belum utuh: menunggu gerbang T320 dan revisi ke Classic WM) |
| Lintas rekonsiliasi | STR-C-16, STR-18-B |

## 5. Dampak ke A2 dan jadwal sampai 8 Jan 2027

| Ukuran | Basis 123 (lama) | Basis WAJIB (usulan) |
|---|---|---|
| Skrip terjadwal (N/A keluar dari penyebut) | 122 | 45 |
| Sudah dijalankan resmi | 18 (14,8 persen) | 7 (15,6 persen) |
| Bila 3 hasil yang menunggu diformalkan | 23 (18,9 persen) | 10 (22,2 persen) |
| Minimal untuk 95 persen | 116 | 43 (boleh tertinggal paling banyak 2) |
| Pekerjaan tersisa | 104 skrip | 38 skrip |
| Skrip P1 terjadwal | 77 | 38 |

Dua cara hitung Lulus dengan catatan (DEC-S160 R2) dilaporkan berdampingan: pada basis WAJIB, P1 lulus murni 5 dari 38, ditambah ST-PP-02 (Lulus dengan catatan) menjadi 6 dari 38.

**Perkiraan jam kerja** (kelompok WAJIB, [Asumsi, Sedang]): pelaksana role fungsional 60 jam (72 jam dengan buffer 20 persen); Test Lead Functional sekitar 21,75 jam skrip ditambah persiapan, bukti, tanda tangan, buffer dan triage T1-T6 menjadi sekitar 43 jam dalam 11 hari kerja; Test Lead ABAP sekitar 8,5 jam saksi (sekitar 11,5 jam dengan review), perlu konfirmasi ketersediaan. Bila Test Lead ABAP berhalangan, saksi pengganti diambil dari luar tim ABAP (independensi DEC-S127).

| Tanggal | Skrip dijadwalkan | Kumulatif dijalankan |
|---|---|---|
| Sen 21 Des | PRE-01, UT-FND-01, ST-PP-07 (diformalkan); triage 12:00; SteerCo 1 13:30 | 10 |
| Sel 22 Des | ST-MM-07, ST-SD-06, ST-QM-03, WM-01 (baca saja); target freeze dicabut | 14 |
| Rab 23 Des | DU-01, DU-02, DU-03, DU-05 | 18 |
| Kam 24 sampai Min 27 Des | Cuti bersama (asumsi), Natal, akhir pekan: buffer | 18 |
| Sen 28 Des | DU-04, DU-06, DU-07 | 21 |
| Sel 29 Des | DU-09, DU-10, DU-12, DU-13, UT-PM-02 | 26 |
| Rab 30 Des | STR-C-01 sampai C-04 | 30 |
| Kam 31 Des | STR-18-A, STR-C-05, STR-C-06 | 33 |
| Jum 1 sampai Min 3 Jan | Libur dan akhir pekan | 33 |
| Sen 4 Jan | STR-C-07, C-08, C-09 | 36 |
| Sel 5 Jan | STR-C-10, C-11, C-12 | 39 |
| Rab 6 Jan | STR-C-13, C-14, C-15, WM-02 | 43 |
| Kam 7 Jan | STR-C-16, STR-18-B (dan bukti, lembar tanda tangan) | 45 |
| Jum 8 Jan | SteerCo 2: penilaian A2 dan Go/No-Go | |

Jadwal tanpa slack. Rantai STR-C-05 sampai C-16 berurutan (sekitar 7 hari kerja), paling lambat dimulai 29 Des. Hasil realistis perkiraan 40 sampai 43 dari 45 pada 7 Jan; 95 persen butuh 43 [Penilaian, Rendah-Sedang]. Syarat: freeze (DEC-S150) dicabut paling lambat 22 Des, perubahan T459K 047 (DEC-S158), keputusan DEC-S135, gerbang WM T320, ZSCR termuat. Kamis 24 Des diasumsikan cuti bersama (verifikasi kalender). Risiko 22: batas jam lisensi ADB sekitar 25 Jan sampai 2 Feb 2027, setelah 8 Jan.

## 6. Yang tidak tercakup pengecualian A2

- Kriteria baris 1 (string test BS18, BS19, BS20 3 dari 3): hanya BS18 yang WAJIB; BS19 dan BS20 ke REALIZE. Pengecualian A2 tidak mengubah baris ini.
- Kriteria baris 5 (smoke P1 per paket 100 persen): 26 skrip smoke P1 ada di REALIZE. Opsi "paket smoke P1 ringan" untuk diputuskan Sponsor.
- Kriteria baris 6 (langkah manual kritis): OMCT dan OC 8888 (CO-PA account-based) belum punya skrip di kelompok WAJIB; skrip pengganti UT-CO-04 perlu ditulis [Fakta, Sedang].
- Kriteria baris 7 sampai 9 (titik pemulihan, rekonsiliasi, master data) tidak diubah oleh pengecualian A2 dan tetap harus dibuktikan sebelum 8 Jan.

## 7. Daftar WAJIB (45)

### Fondasi dan gerbang (5)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| PRE-01 | Snapshot ADB dan reset data uji company code 9999 | Basis | Gerbang | P1 | Menunggu hasil resmi | Gerbang untuk kriteria 7 dan 8: titik pemulihan (backup) dan baseline data 9999. Backup sudah sukses; yang kurang hasil resmi Lead Basis. |
| ST-FND-02 | Kalender pabrik ZT | FND | Smoke | P1 | Lulus | Kalender pabrik ZT adalah langkah manual kritis kriteria 6 dan prasyarat jadwal produksi serta PM. Sudah Lulus. |
| ST-FND-03 | Interval number range objek produksi (NRIV) | FND | Smoke | P1 | Lulus | Interval number range (NRIV 35 dari 35) adalah langkah manual kritis kriteria 6; tanpa interval, order dan PO tidak bisa dibuat. Sudah Lulus. |
| UT-FND-01 | Kurs mata uang (TCURR diblokir loader) | FND | Unit | P1 | Menunggu hasil resmi | Kurs USD/IDR dibutuhkan untuk rekonsiliasi dua mata uang di STR-C-16 (selisih 0.00 USD, kriteria 1). P1, belum berstatus resmi. |
| PRE-02 | Uji tanggal (DEC-S71), sebelum data uji pertama | MM/FI | Gerbang | P1 | Lulus | Aturan tanggal posting 20.11.2023 berlaku untuk semua posting string; sudah Lulus. Menjaga hasil string tidak ditolak karena jam sistem. |

### Produksi dengan order combination IS-MILL (17)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| ST-MM-07 | Karakteristik dan kelas batch | MM | Smoke | P1 | Belum dijalankan | Karakteristik dan kelas batch (CT04, CL02) adalah langkah manual kritis kriteria 6. Insiden XU058 dan OI-17D-57 menunjukkan klasifikasi batch menentukan GR slit roll. |
| ST-PP-02 | Parameter tipe order ZCC2 plant 2000 (T399X, TCO11, TCORU) | PP | Smoke | P1 | Lulus dengan catatan | Parameter tipe order ZCC2 (T399X, TCO11, TCORU) adalah dasar order combination (kriteria 2). Sudah Lulus dengan catatan: T399X 213 lawan 205, yatim tidak bisa dipakai. |
| ST-PP-03 | Konfigurasi IS-MILL order combination | PP | Smoke | P1 | Lulus | Konfigurasi IS-MILL order combination, fungsi inti yang hanya ada di S/4 dengan IS-MILL. Sudah Lulus. |
| UT-PP-01 | COR1 layar awal dan pesan tanpa data master | PP | Unit | P2 | Lulus dengan catatan | Jalur produksi pertama: order, GI 261, konfirmasi COR6N, GR 101 ke stok E, dokumen FI. Sudah Lulus dengan catatan (activity 0, OI-17D-64). P2 tetapi jalur E2E. |
| UT-PP-02 | MILL_OC terbuka dengan profil CPP2 | PP | Unit | P1 | Lulus | MILL_OC terbuka dengan profil CPP2: bukti order combination IS-MILL (kriteria 2). Sudah Lulus. |
| DU-03 | Material baku UJI-RM-OPP dan UJI-RM-CPP (ROH, batch) | MM | Unit | P1 | Belum dijalankan | Material baku UJI-RM (ROH, batch): prasyarat jalur P2P dan produksi. |
| DU-04 | Material UJI-JR-BF, UJI-SR-BF, UJI-JR-MET (HALB), UJI-SR-MET (FERT, batch) | MM | Unit | P1 | Belum dijalankan | Material jumbo roll dan slit roll (HALB, FERT, batch): prasyarat order combination. |
| DU-05 | Work center film (jumbo roll dan slit) | PP | Unit | P1 | Belum dijalankan | Work center film: prasyarat recipe dan order. |
| DU-06 | BOM per material | PP | Unit | P1 | Belum dijalankan | BOM per material: prasyarat order dan costing. |
| DU-07 | Master recipe dan production version | PP | Unit | P1 | Belum dijalankan | Master recipe dan production version (MKAL) adalah langkah manual kritis kriteria 6 dan baris 9. |
| DU-12 | Stok awal RM OPP 1.500 kg dan posting FI | MM | Unit | P1 | Belum dijalankan | Stok awal RM OPP 1.500 kg dan posting FI (MATDOC dan ACDOCA). Prasyarat BS18. |
| STR-C-05 | Jumbo roll base film: 2 order lalu order combination | PP | String | P1 | Belum dijalankan | Jumbo roll base film: dua order lalu order combination. Titik utama kriteria 2. |
| STR-C-06 | Jumbo roll base film: GI, konfirmasi dan GR | PP | String | P1 | Belum dijalankan | Jumbo roll base film: GI, konfirmasi, GR. Jalur produksi OC. |
| STR-C-08 | Slit base film: order, GI, konfirmasi, GR 985 kg | PP | String | P1 | Belum dijalankan | Slit base film: order, GI, konfirmasi, GR 985 kg. Jalur produksi. |
| STR-C-10 | Jumbo roll metallized: combination, GI, konfirmasi, GR 975 kg | PP | String | P1 | Belum dijalankan | Jumbo roll metallized: combination, GI, konfirmasi, GR 975 kg. Titik utama kriteria 2. |
| STR-C-12 | Slit roll metallized terikat SO: GR ke stok SO 960 kg | PP | String | P1 | Belum dijalankan | Slit roll metallized terikat sales order, GR ke stok SO 960 kg. Jalur produksi dan penghubung ke O2C. |
| STR-18-A | BS18: RM OPP sebagian, SLoc sama untuk jumbo roll base film | MM | String | P1 | Belum dijalankan | BS18: RM OPP sebagian pada SLoc yang sama. BS18 dipilih sebagai satu skenario string wakil. |

### Order to cash (O2C) (6)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| ST-SD-06 | Condition record ZPPN dan ZSCR | SD | Smoke | P1 | Belum dijalankan | ZPPN via MWST dan A002 serta ZSCR adalah langkah manual kritis kriteria 6; tabel kondisi custom tidak dipakai. |
| DU-02 | Business Partner customer (FLCU00 dan FLCU01) | SD | Unit | P1 | Belum dijalankan | Business Partner customer (CVI). Prasyarat sales order di STR-C-04. |
| DU-13 | Condition record ZD00 dan ZPPN untuk material uji | SD | Unit | P1 | Belum dijalankan | Condition record ZD00 dan ZPPN untuk material uji: prasyarat pricing dan pajak SD. |
| STR-C-04 | Sales order MTO untuk slit roll Metallized 900 kg | SD | String | P1 | Belum dijalankan | Sales order MTO slit roll Metallized 900 kg. Jalur O2C langkah 1. |
| STR-C-14 | Delivery 900 kg dan PGI | SD | String | P1 | Belum dijalankan | Delivery 900 kg dan PGI. Jalur O2C dan gudang. |
| STR-C-15 | Billing dan posting FI | FI | String | P1 | Belum dijalankan | Billing dan posting FI. Jalur O2C sampai FI (ZPPN via MWST). |

### Procure to pay (P2P) (4)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| DU-01 | Business Partner vendor (role FLVN00 dan FLVN01) | MM | Unit | P1 | Belum dijalankan | Business Partner vendor (CVI): simplification item wajib S/4. Prasyarat PO di STR-C-01. |
| STR-C-01 | Procure: PR dan PO RM CPP 2.000 kg | MM | String | P2 | Belum dijalankan | Procure: PR dan PO RM CPP 2.000 kg. Jalur P2P langkah 1. |
| STR-C-02 | Procure: GR dan inspection lot RM | MM | String | P2 | Belum dijalankan | Procure: GR dan inspection lot RM. Jalur P2P dan QM. |
| STR-C-03 | Procure: MIRO dan hutang | FI | String | P2 | Belum dijalankan | Procure: MIRO dan hutang. Jalur P2P sampai FI. |

### Costing dan keuangan (FI/CO) (3)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| ST-PP-07 | Smoke ulang bagian rujukan CO (setelah G5) | PP | Smoke | P1 | Menunggu hasil resmi | Costing SRAANI (estimate released) sebagai rujukan CO untuk PP: bukti jalur costing. Menunggu lembar verifikasi CK11N bertanda tangan. |
| DU-10 | Standard cost estimate dan release | CO | Unit | P1 | Belum dijalankan | Standard cost estimate dan release: prasyarat jalur costing dan baris 9. |
| STR-C-13 | TECO dan settlement order | CO | String | P1 | Belum dijalankan | TECO dan settlement order (COHVPI). Jalur costing. |

### Kualitas (QM) (4)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| ST-QM-03 | Skema sampling dan prosedur sampling (manual kelas A) | QM | Smoke | P1 | Belum dijalankan | Skema dan prosedur sampling manual kelas A adalah langkah manual kritis kriteria 6 (sampling QM inti 16). Prasyarat inspection lot. |
| DU-09 | Inspection plan dan setup QM material | QM | Unit | P1 | Belum dijalankan | Inspection plan dan setup QM: prasyarat jalur QM (STR-C-02, 07, 11). |
| STR-C-07 | Jumbo roll base film: inspeksi Z02 dan UD | QM | String | P1 | Belum dijalankan | Inspeksi Z02 dan usage decision jumbo roll. Jalur QM. |
| STR-C-11 | Jumbo roll metallized: inspeksi Z02 dan UD | QM | String | P1 | Belum dijalankan | Inspeksi Z02 dan usage decision jumbo metallized. Jalur QM. |

### Maintenance (PM) (1)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| UT-PM-02 | Notifikasi sampai TECO order PM | PM | Unit | P3 | Belum dijalankan | Satu-satunya jalur PM lengkap: notifikasi, order MO01, TECO. MO01 masuk cakupan PoC. Jalur preventif (UT-PM-03) ke REALIZE. |

### Gudang (WM) (3)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| STR-C-09 | Slit base film: inspeksi Z04 dan transfer ke FG warehouse | MM | String | P1 | Belum dijalankan | Inspeksi Z04 dan transfer ke FG warehouse. Jalur QM dan gudang; rantai tidak lanjut tanpa langkah ini. |
| WM-01 | Warehouse number dan storage type | WM | Smoke | P3 | Diblokir | Warehouse number dan storage type Classic WM: gerbang WM. Teks skrip masih berlabel Stock Room Management (DEC-S25 lama) dan perlu direvisi ke Classic WM sebelum dijalankan. |
| WM-02 | Transfer order dari delivery | WM | Unit | P3 | Diblokir | Transfer order dari delivery: satu-satunya jalur gudang lengkap (delivery, TO, PGI). Perlu revisi skrip dan T320 (gerbang WM) dimuat. |

### Lintas proses dan rekonsiliasi (2)

| ID | Judul | Mod | Tk | P | Hasil | Alasan WAJIB |
|---|---|---|---|---|---|---|
| STR-C-16 | Rekonsiliasi MM-FI-CO dan titik verifikasi | Lintas | String | P1 | Belum dijalankan | Rekonsiliasi MM-FI-CO, tujuh titik verifikasi IK, dua mata uang. Titik utama kriteria 1 dan 2. |
| STR-18-B | BS18: E2E rantai penuh | Lintas | String | P1 | Belum dijalankan | BS18: E2E rantai penuh, lembar sign-off Test Lead untuk BS18. |

## 8. Daftar REALIZE (74)

| ID | Proses | Judul | Tk | P | Hasil | Alasan REALIZE |
|---|---|---|---|---|---|---|
| ST-ES-01 | Fondasi | Plant 1000 dan 2000 terbaca | Smoke | P1 | Lulus | Plant terbaca. Sudah Lulus 17 Des. Kegagalan akan langsung terlihat di setiap posting string, jadi tidak dihitung ulang di A2. Hasil dibawa sebagai bukti. |
| ST-ES-02 | Produksi OC | Storage location terbaca | Smoke | P2 | Lulus | SLoc terbaca. Sudah Lulus (label dikunci Test Lead Functional; selisih T001L 13 baris terjelaskan). P2; SLoc F005 dan 2304 terbukti dipakai posting uji. |
| ST-ES-03 | O2C | Struktur sales organization | Smoke | P1 | Lulus | Sales org terbaca. Sudah Lulus; dibuktikan lagi oleh STR-C-04 (sales order). |
| ST-ES-04 | P2P | Purchasing organization dan assignment | Smoke | P1 | Lulus | Purchasing org terbaca. Sudah Lulus; dibuktikan lagi oleh STR-C-01 (PO). |
| ST-ES-05 | O2C | Shipping point dan assignment plant | Smoke | P2 | Lulus | Shipping point (P2). Sudah Lulus; dibuktikan lagi oleh STR-C-14 (delivery). |
| ST-FND-01 | Fondasi | Negara, region, mata uang, satuan ukur | Smoke | P2 | Menunggu hasil resmi | Negara, mata uang, satuan ukur (P2). Kegagalan tertangkap di string. Hasil resmi Lead FICO tetap dikumpulkan sebagai bukti. |
| ST-FND-04 | Produksi OC | Tipe order (T003O) dan order combination AUART | Smoke | P1 | Lulus | Tipe order dan AUART order combination. Sudah Lulus; isi tumpang tindih dengan ST-PP-02 (parameter ZCC2) yang masuk WAJIB. |
| ST-FND-05 | Fondasi | Status profile dan user status | Smoke | P3 | Lulus | Status profile (P3). Sudah Lulus. |
| ST-MM-01 | Fondasi | Tipe material dan material group | Smoke | P1 | Belum dijalankan | Tipe material dan material group (P1 smoke). Kegagalan tertangkap saat MM01 di DU-03 dan DU-04. |
| ST-MM-02 | Fondasi | Movement type dan account grouping | Smoke | P1 | Belum dijalankan | Movement type dan account grouping (P1 smoke). Dipakai langsung MIGO 101, 261, 311 di string; kegagalan tertangkap di sana. |
| ST-MM-03 | Fondasi | Valuation class dan toleransi invoice | Smoke | P2 | Belum dijalankan | Valuation class dan toleransi invoice (P2). |
| ST-MM-04 | P2P | Tipe dokumen pembelian dan interval EINKBELEG | Smoke | P1 | Belum dijalankan | Tipe dokumen pembelian dan EINKBELEG. Interval nomor sudah dibuktikan ST-FND-03 dan dipakai langsung STR-C-01. |
| ST-MM-05 | P2P | Release strategy PR dan PO | Smoke | P2 | Belum dijalankan | Release strategy PR dan PO (P2). Diuji bila strategi aktif di STR-C-01. |
| ST-MM-06 | Produksi OC | Batch status management aktif | Smoke | P1 | Belum dijalankan | Batch status management. Ditahan: aktivasi (ECC aktif, ADB nonaktif) adalah aksi tak terbalik yang menunggu SteerCo 1. Bila diaktifkan sebelum string, naikkan ke WAJIB atau catat penyimpangan di STR-C-02 dan STR-C-07. |
| UT-MM-01 | P2P | PR tanpa material dan release | Unit | P2 | Belum dijalankan | PR tanpa material (P2). PR dengan material dibuktikan di STR-C-01. |
| UT-MM-02 | P2P | PO item teks dan release PO | Unit | P1 | Belum dijalankan | PO item teks dan release (P1 unit). Pembuatan PO dibuktikan di STR-C-01; release mengikuti ST-MM-05. |
| UT-MM-03 | Fondasi | Periode posting MM dan T-code obsolete | Unit | P2 | Belum dijalankan | Perilaku T-code obsolete MB1x (simplification item). Kandidat promosi pertama ke WAJIB bila ada kapasitas, karena string memakai MIGO. |
| UT-MM-04 | Produksi OC | Laporan stok per characteristic batch dengan BMBC (pengganti ZBMBC) | Unit | P2 | Belum dijalankan | Laporan stok per characteristic batch dengan BMBC (pengganti ZBMBC). Gap Z, bukan jalur utama string. |
| ST-QM-01 | Kualitas (QM) | Jenis inspeksi dalam scope (8) dan penyaringan ZE* | Smoke | P1 | Belum dijalankan | Jenis inspeksi dalam scope. Dibuktikan lewat inspection lot di STR-C-02, 07, 11. |
| ST-QM-02 | Kualitas (QM) | Katalog kode, selected set dan code group | Smoke | P2 | Belum dijalankan | Katalog kode dan code group (P2). |
| ST-QM-04 | Kualitas (QM) | Quality notification dan sistem QM | Smoke | P3 | Belum dijalankan | Quality notification dan sistem QM (P3). |
| UT-QM-01 | Kualitas (QM) | Master inspection characteristic (quantitative) | Unit | P1 | Belum dijalankan | Master inspection characteristic. MIC terpakai di inspection plan DU-09 yang masuk WAJIB. |
| UT-QM-02 | Kualitas (QM) | Notifikasi mutu | Unit | P3 | Belum dijalankan | Notifikasi mutu (P3). |
| UT-QM-03 | Kualitas (QM) | Daftar inspection lot kosong dan prosedur sampling | Unit | P3 | Belum dijalankan | Daftar inspection lot kosong dan prosedur sampling (P3). |
| ST-PM-01 | Maintenance (PM) | Konfigurasi PM dasar | Smoke | P2 | Belum dijalankan | Konfigurasi PM dasar (P2). Kegagalan tertangkap di UT-PM-02. |
| ST-PM-02 | Maintenance (PM) | Strategi pemeliharaan ZTR1 (manual kelas A) | Smoke | P2 | Belum dijalankan | Strategi pemeliharaan ZTR1 (manual kelas A, P2). Jalur preventif; bergantung kalender ZT. |
| UT-PM-01 | Maintenance (PM) | Functional location dan equipment | Unit | P3 | Belum dijalankan | Functional location dan equipment sudah dimuat 12 Des (5 FL, 4 equipment) dan dipakai UT-PM-02. P3. |
| UT-PM-03 | Maintenance (PM) | Maintenance plan dan job penjadwalan | Unit | P3 | Belum dijalankan | Maintenance plan dan job penjadwalan (IP30H, P3). Jalur preventif; kandidat promosi bila PM butuh bukti lebih. |
| ST-PP-01 | Produksi OC | Selection profile order combination (MILLOCCUST) | Smoke | P1 | Lulus | Selection profile MILLOCCUST. Sudah Lulus; dibuktikan ulang oleh UT-PP-02 (MILL_OC dengan profil CPP2) yang WAJIB. |
| ST-PP-04 | Produksi OC | Key control T430 dan T-code IS-MILL tersedia | Smoke | P1 | Lulus | Key control T430 dan T-code IS-MILL (P1 smoke). Sudah Lulus; T-code dibuktikan ulang oleh UT-PP-02 dan STR-C-05. |
| ST-PP-05 | Produksi OC | Plant parameter, MRP dan work center | Smoke | P2 | Menunggu hasil resmi | Plant parameter, MRP, work center (P2). Dijalankan Lead FICO; hasil resmi menunggu. MRP di luar string. |
| ST-PP-06 | Produksi OC | PP-PI (TC50, TC51, TC55) tidak dimuat | Smoke | P3 | Lulus dengan catatan | PP-PI tidak dimuat (P3). Sudah Lulus dengan catatan; pembanding ECC dan log muat. Kaitan dengan kriteria 7 dicatat di baris kriteria, bukan A2. |
| UT-PP-03 | Produksi OC | COHVPI dan MD01N terbuka | Unit | P3 | Lulus dengan catatan | COHVPI dan MD01N (P3). Sudah Lulus dengan catatan; COHVPI dipakai lagi di STR-C-13. MD01N (MRP Live) siklus 2. |
| ST-FI-01 | Costing dan FI | Chart of accounts TSCA dan assignment ke 9999 | Smoke | P1 | Belum dijalankan | Chart of accounts TSCA. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-02 | Costing dan FI | Data global company code 9999 (OBY6) dan variant | Smoke | P1 | Belum dijalankan | Data global company code dan variant. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-03 | Costing dan FI | Mata uang company code dan ledger 0L | Smoke | P1 | Belum dijalankan | Mata uang company code dan ledger 0L. Kandidat promosi (ACDOCA dua currency type); sementara dibuktikan STR-C-16 dan PRE-01. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-04 | Costing dan FI | Master G/L TSCA dan tipe akun | Smoke | P1 | Belum dijalankan | Master G/L dan tipe akun. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-05 | Costing dan FI | Document type, posting key, tax dan payment term | Smoke | P1 | Belum dijalankan | Document type, posting key, tax, payment term. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-06 | Costing dan FI | Account determination T030 (OBYC) dan PRL baru | Smoke | P1 | Belum dijalankan | Account determination OBYC. Dipakai langsung setiap posting GR dan MIRO di string. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-FI-07 | Costing dan FI | Number range FI dan FSV | Smoke | P2 | Belum dijalankan | Number range FI dan FSV (P2). Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-CO-01 | Costing dan FI | Controlling area TSCO | Smoke | P1 | Belum dijalankan | Controlling area TSCO. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-CO-02 | Costing dan FI | Cost element sebagai G/L (primer 842, sekunder 31) | Smoke | P1 | Belum dijalankan | Cost element sebagai G/L. Dipakai langsung settlement di STR-C-13. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-CO-03 | Costing dan FI | Costing variant, costing sheet dan settlement profile | Smoke | P1 | Belum dijalankan | Costing variant, costing sheet, settlement profile. Dipakai ST-PP-07 dan STR-C-13. Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-CO-04 | Costing dan FI | Material Ledger tipe 9000 (TCKMHD, TCKM2 tidak dimuat) | Smoke | P1 | Belum dijalankan | Material Ledger tipe 9000 (actual costing keluar siklus 1). Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| ST-CO-05 | Costing dan FI | Number range CO dan settlement | Smoke | P2 | Belum dijalankan | Number range CO dan settlement (P2). Smoke konfigurasi; kegagalan tertangkap di string costing dan rekonsiliasi (STR-C-13, STR-C-16). Cadangan diagnostik bila rekonsiliasi selisih. |
| UT-FI-01 | Costing dan FI | Posting jurnal G/L (FB50) | Unit | P1 | Belum dijalankan | Posting jurnal G/L FB50 (P1 unit). Posting ke ACDOCA terjadi di semua dokumen string; FB50 sendiri bukan jalur inti. |
| UT-FI-02 | Costing dan FI | Reversal dan periode tertutup | Unit | P2 | Belum dijalankan | Reversal dan periode tertutup (P2). |
| UT-FI-03 | Costing dan FI | Laporan saldo G/L | Unit | P2 | Belum dijalankan | Laporan saldo G/L (P2). |
| UT-CO-01 | Costing dan FI | Cost center dan hierarki standar | Unit | P1 | Belum dijalankan | Cost center dan hierarki (P1 unit). Bukan jalur costing order combination. |
| UT-CO-02 | Costing dan FI | Posting biaya ke cost center dan alokasi sekunder | Unit | P1 | Belum dijalankan | Posting biaya ke cost center dan alokasi sekunder (P1 unit). Di luar jalur costing order; kandidat bila Lead FICO butuh bukti alokasi. |
| UT-CO-03 | Costing dan FI | Order internal dan settlement (KO88) | Unit | P2 | Belum dijalankan | Order internal dan settlement KO88 (P2). Settlement order produksi dibuktikan di STR-C-13. |
| UT-CO-05 | Costing dan FI | Actual costing (CKMLCP, CKM3N) | Unit | P2 | Diblokir | Actual costing (CKMLCP, CKM3N). Siklus 1 tanpa actual costing; aktivasi plant 2000 di siklus 2. Diblokir. |
| UT-FI-04 | Costing dan FI | Smoke ulang MM-FI account assignment | Unit | P1 | Belum dijalankan | Smoke ulang MM-FI account assignment (P1). Ditunda ke sesudah master data; cadangan diagnostik untuk STR-C-16. |
| ST-FI-08 | Costing dan FI | Asset Accounting dan house bank (ditunda) | Smoke | P3 | Diblokir | Asset accounting dan house bank. Diblokir; rekening fiktif siklus 2. |
| ST-SD-01 | O2C | Tipe dokumen penjualan, item category dan schedule line | Smoke | P1 | Belum dijalankan | Tipe dokumen penjualan (P1 smoke). Dibuktikan langsung oleh STR-C-04. |
| ST-SD-02 | O2C | Delivery type dan credit group GI | Smoke | P1 | Belum dijalankan | Delivery type (P1 smoke). Dibuktikan oleh STR-C-14. Bagian credit group GI keluar (credit management tidak dibawa). |
| ST-SD-03 | O2C | Billing type dan copying control | Smoke | P1 | Belum dijalankan | Billing type dan copying control (P1 smoke). Dibuktikan oleh STR-C-15. |
| ST-SD-04 | O2C | Copying control order dan routine VOFM Z | Smoke | P1 | Belum dijalankan | Copying control dan routine VOFM Z (P1 smoke). Routine Z adalah jalur Z-code terpisah, bukan inti PoC. |
| ST-SD-05 | O2C | Pricing procedure dan condition technique | Smoke | P1 | Belum dijalankan | Pricing procedure (P1 smoke). Dibuktikan oleh DU-13 dan STR-C-04. |
| ST-SD-07 | O2C | Output determination NAST | Smoke | P2 | Belum dijalankan | Output determination NAST (P2). Cetak tidak diuji siklus 1. |
| ST-SD-09 | O2C | Determinasi shipping dan fast data entry IS-MILL | Smoke | P3 | Belum dijalankan | Determinasi shipping dan fast data entry IS-MILL (P3). Tabel VBMUEH kosong; tidak diuji sampai pemakaian terbukti. |
| UT-SD-01 | O2C | Buat sales order dengan pricing | Unit | P1 | Belum dijalankan | Sales order dengan pricing (P1 unit). Dibuktikan di STR-C-04. Cadangan O2C mandiri bila rantai produksi tertahan. |
| UT-SD-02 | O2C | Delivery, picking dan PGI | Unit | P1 | Belum dijalankan | Delivery, picking, PGI (P1 unit). Dibuktikan di STR-C-14 dan WM-02. Cadangan O2C mandiri. |
| UT-SD-03 | O2C | Billing dan akun pendapatan | Unit | P1 | Belum dijalankan | Billing dan akun pendapatan (P1 unit). Dibuktikan di STR-C-15. Cadangan O2C mandiri. |
| UT-SD-04 | O2C | Pembatalan dan retur | Unit | P3 | Belum dijalankan | Pembatalan dan retur (P3). |
| UT-SD-05 | O2C | Cetak output billing dan delivery | Unit | P3 | Belum dijalankan | Cetak output billing dan delivery (P3). LD00 standar untuk fase 1; surat jalan Z fase 2. |
| DU-08 | Produksi OC | Klasifikasi batch material dan UoM | Unit | P2 | Belum dijalankan | Klasifikasi batch dan UoM (P2). Inti sudah dicakup ST-MM-07. |
| DU-11 | P2P | Info record dan condition harga beli | Unit | P2 | Belum dijalankan | Info record dan condition harga beli (P2). PO bisa dibuat tanpa info record. |
| STR-19-A | Produksi OC | BS19: RM OPP sebagian, SLoc beda untuk jumbo roll base film | String | P1 | Belum dijalankan | BS19 adalah varian cara konsumsi RM OPP pada rantai yang sama dengan BS18. Dijalankan di siklus Realize. Kriteria baris 1 menuntut 3 dari 3 skenario, jadi baris 1 tetap BELUM sampai REALIZE selesai. |
| STR-19-B | Lintas rekonsiliasi | BS19: E2E rantai penuh | String | P1 | Belum dijalankan | BS19 adalah varian cara konsumsi RM OPP pada rantai yang sama dengan BS18. Dijalankan di siklus Realize. Kriteria baris 1 menuntut 3 dari 3 skenario, jadi baris 1 tetap BELUM sampai REALIZE selesai. |
| STR-20-A | Produksi OC | BS20: RM OPP sebagian, Mat to Mat untuk jumbo roll base film | String | P1 | Belum dijalankan | BS20 adalah varian cara konsumsi RM OPP pada rantai yang sama dengan BS18. Dijalankan di siklus Realize. Kriteria baris 1 menuntut 3 dari 3 skenario, jadi baris 1 tetap BELUM sampai REALIZE selesai. |
| STR-20-B | Lintas rekonsiliasi | BS20: E2E rantai penuh | String | P1 | Belum dijalankan | BS20 adalah varian cara konsumsi RM OPP pada rantai yang sama dengan BS18. Dijalankan di siklus Realize. Kriteria baris 1 menuntut 3 dari 3 skenario, jadi baris 1 tetap BELUM sampai REALIZE selesai. |
| WM-03 | Gudang (WM) | Handling unit dan label | Unit | P3 | Diblokir | Handling unit dan label (J01). Gelombang B setelah gerbang WM. |
| WM-04 | Gudang (WM) | Stok per bin | Unit | P3 | Diblokir | Stok per bin. Kandidat promosi pertama untuk gudang bila kapasitas ada. |

## 9. N/A dan DIKELUARKAN (4)

| ID | Judul | Klasifikasi | Alasan |
|---|---|---|---|
| UT-ES-01 | Buat SLoc produksi dan SLoc FG plant 2000 bila belum ada | N/A | Skrip bersyarat 'bila belum ada'. SLoc produksi dan FG plant 2000 sudah ada, jadi syarat skrip tidak berlaku. Keluar dari penyebut dan ditampilkan terpisah. |
| UT-CO-04 | CO-PA dan costing-based (ditunda) | DIKELUARKAN | Skrip menguji CO-PA costing-based, yang tidak dibangun ulang. Pengganti: skrip CO-PA account-based OC 8888 perlu ditulis dan masuk REALIZE. |
| ST-SD-08 | Credit management | DIKELUARKAN | Credit management tidak dibawa ke S/4 dan di luar cakupan PoC. |
| UT-SD-06 | Cek overdue saat PGI | DIKELUARKAN | Cek overdue saat PGI adalah bagian credit management yang tidak dibawa. |

## 10. Pertanyaan review per proses dan cara memberi masukan

**Fondasi dan gerbang**
- PRE-01, UT-FND-01 dan ST-PP-07 sudah dijalankan 17 Des. Apakah hasil resminya bisa diformalkan Senin 21 Des pukul 10:00?
- Adakah gerbang lain yang harus lulus sebelum string test dimulai?

**Produksi dengan order combination IS-MILL**
- Apakah rantai master data (DU-03 sampai DU-07, DU-12) lalu STR-C-05 sampai C-12 cukup membuktikan order combination IS-MILL?
- Apakah ada skrip REALIZE yang sebenarnya harus WAJIB, misalnya ST-MM-06 (batch status management, ditahan DEC-S135) bila diaktifkan sebelum string test?
- Apakah daftar material uji (OI-17D-12) sudah jelas bagi pelaksana?

**Order to cash (O2C)**
- Apakah satu jalur MTO (STR-C-04, C-12, C-14, C-15) cukup, atau UT-SD-01 sampai 03 perlu ditarik sebagai cadangan jalur O2C mandiri?
- Apakah ZSCR sudah termuat sehingga ST-SD-06 bisa dijalankan?

**Procure to pay (P2P)**
- Apakah STR-C-01 sampai C-03 cukup, atau release strategy (ST-MM-05, UT-MM-02) perlu masuk WAJIB?

**Costing dan keuangan (FI/CO)**
- Apakah DU-10, ST-PP-07 dan STR-C-13, C-15, C-16 cukup membuktikan standard costing dan ACDOCA, atau ST-FI-03 (ledger 0L) perlu ditarik?
- Skrip CO-PA account-based OC 8888 pengganti UT-CO-04 perlu ditulis. Siapa yang menulis dan kapan?

**Kualitas (QM)**
- Apakah sampling (ST-QM-03), inspection plan (DU-09) dan tiga inspeksi string (C-07, C-09, C-11) menutup jalur QM?

**Maintenance (PM)**
- Apakah satu skrip notifikasi sampai TECO (UT-PM-02) cukup untuk PM di PoC, mengingat MO01 PM masuk lingkup (DEC-S116)?

**Gudang (WM)**
- Teks skrip WM masih mengacu DEC-S25 lama. Siapa yang merevisi ke Classic WM dengan HU (DEC-S25 rev.1) dan kapan?
- Bagaimana status gerbang T320; apakah WM-01 dan WM-02 bisa jalan sebelum 7 Jan?

**Lintas proses dan rekonsiliasi**
- Apakah BS18 saja sebagai wakil string test dapat diterima, dengan BS19 dan BS20 ke REALIZE? Kriteria baris 1 menuntut 3 dari 3.

Cara memberi masukan: buka sheet `Skrip_Regresi` di `LINGKUP_UJI_WAJIB_PoC_v1.xlsx`, filter kolom Proses atau Usulan PMO, lalu isi kolom milik role Anda (Masukan Test Lead Functional, Masukan Test Lead ABAP, atau Masukan Lead FICO) dengan pilihan Setuju, Ubah ke WAJIB, Ubah ke REALIZE, atau N/A. Tulis alasan singkat di kolom Catatan. PMO mengisi Keputusan final; Klasifikasi berlaku dan semua ringkasan menghitung ulang otomatis. Masukan idealnya masuk Minggu 20 Des dan paling lambat Senin 21 Des pukul 11:00 agar daftar bisa dibawa ke SteerCo 1 [Asumsi, Sedang].

## 11. Jejak belajar: cara memilah skrip tanpa AI

1. Ekspor daftar skrip ke satu tabel dan beri setiap baris satu proses (bukan hanya modul). Skrip SD ikut proses O2C, skrip MM ikut P2P atau produksi.
2. Untuk tiap proses inti, gambar jalur ujung ke ujung di kertas: data master, transaksi, posting keuangan, rekonsiliasi. Tandai skrip yang menjadi setiap kotak.
3. Pilih rantai terpendek yang masih membuktikan jalur itu utuh. Satu jalur lengkap lebih berguna daripada banyak smoke yang berdiri sendiri.
4. Tambahkan skrip yang menjaga syarat keputusan: langkah manual kritis, gerbang dan titik pemulihan, serta fungsi yang hanya ada di 1909.
5. Periksa tumpang tindih. Bila smoke sudah Lulus dan kegagalannya akan terlihat di string test, pindahkan ke REALIZE sambil menyimpan hasilnya sebagai bukti.
6. Hitung ulang aturan: jumlah skrip, persen yang sudah dijalankan, ambang 95 persen, jumlah P1. Pastikan penyebut sudah benar (N/A keluar).
7. Hitung jam kerja per role dan taruh di kalender dengan libur. Bila tidak muat, kembali ke langkah 3 sebelum meminta tambahan waktu.
8. Bawa daftar ke pemilik skrip untuk disetujui atau diubah; catat alasan setiap perubahan.

**Kesalahan umum**

- Memilah per modul sehingga proses lintas modul (O2C, produksi) terpotong.
- Membuang skrip gerbang (backup, tanggal posting) karena tampak teknis, padahal string test bergantung padanya.
- Memindahkan skrip tanpa mengecek kriteria Go/No-Go yang bergantung padanya.
- Memakai penyebut lama setelah lingkup berubah, atau lupa mengeluarkan N/A.
- Menghitung Lulus dengan catatan sebagai Lulus tanpa baris log bertanggal dan berpemilik.
- Menganggap hasil yang sudah dijalankan sama dengan hasil resmi.
- Menjadwalkan rantai berurutan tanpa slack di sekitar libur akhir tahun.

## 12. Catatan penting

- Jumlah skrip: buku skrip v2 = 123; dokumen RENCANA_UJI_PoC menyebut 121 (lebih lama); katalog test_catalog_trias memuat 118 test case tingkat skenario (tingkat berbeda) [Fakta, Tinggi].
- Teks skrip WM-01 sampai WM-04 masih mengacu keputusan lama; DEC-S25 rev.1 (Classic WM dengan HU, disetujui 7 Des) menggantikannya. Revisi perlu sebelum dijalankan; WM menunggu gerbang T320.
- Konsentrasi peran: Test Lead Functional kemungkinan juga Lead functional non-FICO [Inferensi, Sedang]. Test Lead ABAP tetap pemegang peran (DEC-S119); bila berhalangan saksi pengganti dari luar tim ABAP.
- Sheet Referensi Cloud ERP pada berkas xlsx adalah rujukan saja dan tidak berlaku langsung di 1909.
- Peringatan sumber: struktur skrip per skenario dan kolom (!) terinspirasi metode firma (Accenture S37, PwC S15); proprietary, hanya rujukan, tidak dibagikan ke luar Trias.

---
**Catatan Lapis 3 (agency):** AI menyusun usulan klasifikasi, hitungan A2, dan jadwal. Test Lead Functional, Test Lead ABAP dan Lead FICO mereview; PMO menetapkan keputusan final; Project Sponsor memutuskan prinsip lingkup dan Go atau No-Go bersama forum SteerCo. Tanda tangan gate interim tidak didelegasikan ke AI. [Penilaian, Sedang]

**Hand-off:** `s4-transition-pm` (DEC lingkup uji di RAID, risiko 46), `s4-quality-gate-auditor` (Q-Gate 1 interim), `s4-status-board` (angka A2 untuk laporan SteerCo 1).
