# Rancangan Revisi Dokumen Shift Produksi Jan 2027 (As-Is / To-Be)

- Dibuat: 15 Des 2026
- Status: **RANCANGAN, belum di-generate**. Word dan Excel IT v2 belum diubah. Generate setelah Baginda setuju.
- Berlaku untuk:
  - `outputs/Ringkasan_Dampak_Shift_Jan2027_untuk_User.docx` (script `scripts/build_user_docx.py`)
  - `outputs/Dampak_Shift_Produksi_Jan2027_IT_v2.xlsx` (script `scripts/build_it_xlsx_v2.py`; blok revisi sudah disiapkan dengan `APPLY_REVISI=False`)

## 1. Istilah

| Istilah | Arti |
|---|---|
| **As-Is** | Jadwal sekarang: Shift I 00:00–07:00, Shift II 07:00–15:30, Shift III 15:30–23:59, dengan program yang ada sekarang. |
| **To-Be** | Jadwal baru mulai Januari 2027: Shift I 23:00–07:00, Shift II 07:00–15:00, Shift III 15:00–23:00, dengan program yang sudah disesuaikan. |
| **As-Is (program belum diubah)** | Hanya dipakai di tabel contoh. Hasilnya bila ZGROUP sudah diisi jadwal To-Be tetapi program belum diubah. |

## 2. Penggantian kata

### Word (user)

| Bagian | Teks sekarang | Diganti |
|---|---|---|
| 1. Jadwal shift (header tabel) | Jam sekarang / Jam baru (mulai Januari 2027) | **As-Is** / **To-Be (mulai Januari 2027)** |
| 2. Ringkasan (kolom Perlu perubahan) | Jadwal Januari harus memakai jam baru | Jadwal Januari harus memakai jam To-Be |
| 3. Label recycle (judul subbagian) | Contoh setelah jadwal baru | Contoh As-Is dan To-Be |
| 3. Label recycle (header tabel) | Tercetak sekarang / Tercetak dengan jadwal baru | **As-Is (program belum diubah)** / **To-Be** |
| 3. Label recycle (paragraf simulasi) | Jika jadwal baru berlaku pada data November–Desember… | Jika aturan To-Be berlaku pada data November–Desember… |
| 4. ZPP011 (header tabel) | Tampil sekarang / Seharusnya (jadwal baru) | **As-Is (program belum diubah)** / **To-Be** |
| 5. Rekap slitting (header tabel) | Masuk kolom sekarang / Seharusnya (jadwal baru) | **As-Is (program belum diubah)** / **To-Be** |
| 7. ZGROUP (paragraf) | …terisi sampai 31 Desember 2026 dengan jam lama | …terisi sampai 31 Desember 2026 dengan jam As-Is |
| 7. ZGROUP (paragraf celah) | Di data sekarang, jam keluar 23:59… | Di data As-Is, jam keluar 23:59… |
| 8. Keputusan no. 3 (pilihan) | Jam Execute di ZPP_RE (seperti sekarang) | Jam Execute di ZPP_RE (seperti As-Is) |

### Excel IT v2

| Lokasi | Teks sekarang | Diganti |
|---|---|---|
| Ringkasan B5 / C5 | Jam lama (program + ZGROUP) / Jam baru (mulai 1 Jan 2027) | **As-Is (program + ZGROUP)** / **To-Be (mulai 1 Jan 2027)** |
| Ringkasan G12 | Isi ulang jadwal Jan 2027 dengan jam baru | Isi ulang jadwal Jan 2027 dengan jam To-Be |
| Klasifikasi_TCode F5 | Terdampak jadwal baru? | Terdampak To-Be? |
| Klasifikasi_TCode G25 | Upload jadwal Jan 2027 jam baru | Upload jadwal Jan 2027 jam To-Be |
| Temuan_PRD B6 | Simulasi data yang sama dengan jadwal baru | Simulasi data yang sama dengan aturan To-Be |
| Kolom "Dampak jadwal baru" (14 sheet) | Dampak jadwal baru | **Dampak To-Be** |
| ZPP_RE_Label B37 | Tercetak jika program tidak diubah | **As-Is (program belum diubah)** |
| ZPP011 / ZEPP011 / ZTPP011 kolom B | Tampil jika program tidak diubah | **As-Is (program belum diubah)** |
| ZPP016N / ZEPP016N B14 | Masuk kolom sekarang | **As-Is (program belum diubah)** |
| Kolom "Seharusnya (jadwal baru)" (6 sheet) | Seharusnya (jadwal baru) | **To-Be** |
| ZPP_RE_Label B41 | "-" (sudah terjadi sekarang) | "-" (sudah terjadi di As-Is) |

## 3. Contoh isi ZGROUP To-Be (dari Baginda, 15 Des 2026)

Shift I terdiri dari 2 baris dengan Group yang sama: tanggal D pukul 23:00–23:59 dan tanggal D+1 pukul 00:00–07:00. Warna mengikuti contoh Baginda (selang-seling per hari produksi).

| Tanggal | Jam Masuk | Jam Pulang | Group | Keterangan |
|---|---|---|---|---|
| 01.01.2027 | 23:00:00 | 23:59:00 | A | Hari produksi 02.01, Shift I (sebelum tengah malam) |
| 02.01.2027 | 00:00:00 | 07:00:00 | A | Hari produksi 02.01, Shift I (setelah tengah malam) |
| 02.01.2027 | 07:00:00 | 15:00:00 | B | Hari produksi 02.01, Shift II |
| 02.01.2027 | 15:00:00 | 23:00:00 | D | Hari produksi 02.01, Shift III |
| 02.01.2027 | 23:00:00 | 23:59:00 | A | Hari produksi 03.01, Shift I (sebelum tengah malam) |
| 03.01.2027 | 00:00:00 | 07:00:00 | A | Hari produksi 03.01, Shift I (setelah tengah malam) |
| 03.01.2027 | 07:00:00 | 15:00:00 | C | Hari produksi 03.01, Shift II |
| 03.01.2027 | 15:00:00 | 23:00:00 | D | Hari produksi 03.01, Shift III |
| 03.01.2027 | 23:00:00 | 23:59:00 | A | Hari produksi 04.01, Shift I (sebelum tengah malam) |
| 04.01.2027 | 00:00:00 | 07:00:00 | A | Hari produksi 04.01, Shift I (setelah tengah malam) |
| 04.01.2027 | 07:00:00 | 15:00:00 | C | Hari produksi 04.01, Shift II |
| 04.01.2027 | 15:00:00 | 23:00:00 | D | Hari produksi 04.01, Shift III |

### Catatan batas jam (dicek dari source PRD)

1. **Jam Pulang 23:59:00.** Transaksi pukul 23:59:01–23:59:59 tidak mendapat Group di semua program. Usul: isi **23:59:59**.
2. **Detik batas 07:00:00, 15:00:00, 23:00:00** ada di dua baris:
   - Label ZPP_RE, ZPP011 family dan ZTPP_RE (`<=` dan `>=`) mengambil salah satu dari dua baris (SELECT SINGLE).
   - ZPP060 family (`<` dan `>`) tidak menemukan Group, sehingga kolom Group berisi kode line.
   - Hanya terjadi tepat di detik batas.
3. Format ini cocok dengan cara program mencari Group (tanggal kalender + jam). Contoh: Execute 02.01 pukul 23:30 mendapat baris 02.01 23:00–23:59, yaitu Group A (Shift I hari produksi 03.01).

## 4. Contoh As-Is dan To-Be memakai ZGROUP di atas

### 4.1 Label recycle (ZPP_RE)

| Kejadian | As-Is (program belum diubah) | To-Be |
|---|---|---|
| Execute 02.01.2027 06:58 | IA | IA |
| Roll selesai 02.01.2027 06:55, Execute 07:05 | IIB | Pilihan A: IIB (jam Execute). Pilihan B: IA (operator isi shift selesai) |
| Execute 02.01.2027 15:10 | IID | **IIID** |
| Execute 02.01.2027 15:45 | -D | **IIID** |
| Execute 02.01.2027 23:30 | -A (baris 02.01 23:00–23:59) | **IA** (Shift I hari produksi 03.01) |
| Execute 03.01.2027 10:00 | IIC | IIC |

Kolom As-Is dihitung dari logika ZMMF_SCARP yang sama di DEV, QA dan PRD. Bukti As-Is jadwal lama di QA ada di `outputs/QA_label_ZPP_RE_20261215.tsv`: 50 GR, 14 tercetak "-"+Group.

### 4.2 Laporan jumbo roll (ZPP011, ZEPP011, ZTPP011)

Shift diambil dari jam selesai roll. Group dicari dari tanggal GR + jam selesai roll.

| Kejadian | As-Is (program belum diubah) | To-Be |
|---|---|---|
| Roll selesai 02.01.2027 06:55, GR 02.01 07:05 | Shift1 + A | Shift1 + A (sudah benar) |
| Roll selesai 02.01.2027 15:10, GR 02.01 15:20 | Shift2 + D | **Shift3 + D** |
| Roll selesai 02.01.2027 23:30, GR 03.01 00:10 | Shift3 + A, dari baris 03.01 23:00–23:59 (milik hari produksi 04.01; Group sama hanya kebetulan) | **Shift1 + A**, dari baris 02.01 23:00–23:59 (hari produksi 03.01) |
| Roll selesai 02.01.2027 23:30, GR 02.01 23:45 | Shift3 + A, masuk laporan 02.01 | **Shift1 + A**, masuk laporan 02.01 atau 03.01 sesuai keputusan no. 2 |

### 4.2a Contoh ZPP011 dengan Group terisi (data QA TRQ 320, dicek 15 Des 2026)

Screenshot ZPP011 di DEV (`06_zpp011_hasil_shift_group.png`) kolom Group-nya kosong karena ZGROUP DEV hanya terisi sampai 07.01.2026. Pengganti dari QA:

- Seleksi ZPP011: Plant **1000**, Posting Date **16.04.2025**, Material Group default 400001–400099.
- ZGROUP QA 16.04.2025: 00:00–07:00 **D**, 07:00–15:30 **A**, 15:30–23:59 **C**.
- 13 jumbo roll, semua Group terisi, ketiga shift muncul:

| GR | Order | Material | Batch | Jam selesai (IEDZ) | Shift | Group |
|---|---|---|---|---|---|---|
| 5000766309 | 100000776418 | JRWCNI | 0003879262 | 03:07:06 | Shift1 | D |
| 5000766314 – 5000766326 (8 GR) | 100000776415 / 418 / 434 / 435 | JRWCNI | 0003879267 – 0003879289 | 03:21 – 04:54 | Shift1 | D |
| 5000766338 | 100000776416 | JRWCNI | 0003879309 | 08:52:57 | Shift2 | A |
| 5000766356 | 100000776523 | JRWCZI | 0003879318 | 19:23:17 | Shift3 | C |
| 5000766367 | 100000776526 | JRWCYI | 0003879354 | 20:01:35 | Shift3 | C |
| 5000766373 | 800000001942 (ZTRD) | JRWCNI | 0003879360 | 21:32:43 | Shift3 | C |

Screenshot sudah diambil 15 Des 2026 (PCR 122, QA client 320, Display to screen, hanya tampil, lalu logout): `outputs/screenshot_dev_20261214/06b_zpp011_group_qa.png`. Hasil layar sama dengan tabel di atas: kolom Group D/A/C dan Shift1/2/3 terisi semua. Akan menggantikan `06_zpp011_hasil_shift_group.png` di Word bagian 4 dan sheet ZPP011 setelah rancangan disetujui.

### 4.3 Rekap slitting per shift (ZPP016N, ZPP016A, ZEPP016N)

| Jam GR slitting | As-Is (program belum diubah) | To-Be |
|---|---|---|
| 02.01.2027 06:55 | Shift 1 | Shift 1 |
| 02.01.2027 07:05 | Shift 2 | Shift 2 |
| 02.01.2027 15:10 | Shift 2 | **Shift 3** |
| 02.01.2027 23:15 | Shift 3 | **Shift 1** (hari produksi 03.01 bila keputusan no. 2 = hari berikutnya) |

### 4.4 Feeding ZPP060 (tambahan baru di Word bagian 6)

Program tidak perlu diubah. Group ikut ZGROUP.

| Jam selesai konfirmasi JR | Kolom Group |
|---|---|
| 03.01.2027 10:00 | C |
| 02.01.2027 23:30 | A |
| 03.01.2027 07:00:00 tepat | Kode line (batas `<` `>`) |
| 02.01.2027 23:59:30 | Kode line (celah 23:59:00), hilang bila Jam Pulang diisi 23:59:59 |

## 5. Perubahan yang akan dibuat setelah disetujui

**Word dan Excel: semua screenshot DEV/sandbox diganti versi QA sesuai bagian 7.**

**Word**
- Ganti istilah sesuai bagian 2.
- Bagian 3, 4 dan 5: tabel contoh diganti dengan tabel 4.1–4.3.
- Bagian 4: screenshot ZPP011 diganti versi QA (bagian 4.2a) dengan Group terisi.
- Bagian 5: langkah ZPP016N 1–4 dengan screenshot sampai Global by Shift (bagian 7.1).
- Bagian 6: tambah tabel 4.4.
- Bagian 7: tabel usulan ZGROUP diganti dengan 12 baris contoh Baginda (bagian 3) beserta catatan batas jam.

**Excel IT v2**
- Ganti istilah sesuai bagian 2.
- Sheet ZGROUP: tabel contoh diganti 12 baris (warna kuning/biru) dan catatan batas jam. Screenshot DEV digeser ke bawah.
- Sheet ZPP_RE_Label, ZPP011, ZEPP011, ZTPP011, ZPP016N, ZEPP016N: tabel contoh memakai tanggal 02.01–03.01.2027.
- Sheet Pertanyaan no. 9:
  - Jawaban: contoh format dari user.
  - Status: Sebagian (sisa usul 23:59:59).

## 6. Perlu konfirmasi Baginda

1. Jam Pulang tetap 23:59:00 seperti contoh, atau diganti 23:59:59?
2. Huruf Group di contoh dipakai apa adanya (ilustrasi), atau sudah jadwal Group sebenarnya Januari 2027?

## 7. Screenshot dari QA (pengganti screenshot DEV)

Diambil 15 Des 2026 di PCR 122, SAP QA TRQ client 320. Semua langkah hanya tampil:
- Tidak ada Execution atau posting.
- Label hanya dibuka di Print preview, tidak dicetak.
- Output selalu Display to screen, tidak Insert to OLAP.
- Setelah selesai, logout.

Folder: `outputs/screenshot_qa_20261215/`. Screenshot DEV di `outputs/screenshot_dev_20261214/` tidak dipakai lagi setelah rancangan ini disetujui.

| File QA | Mengganti (DEV) | Isi | Dipakai di |
|---|---|---|---|
| 01_label_recycle_qa.png | 01_label_recycle_dev.png | Label QA GR 5000770686 (Entry 09:20:54) tercetak **IIA**; GR 5000770688 (Entry 16:02:36) tercetak **-B** | Word 3, ZPP_RE_Label |
| 02_zpp_re_menu_qa.png | (baru) | Menu ZPP_RE: Create Order & Execution, tombol Report Table Log | Word 3 langkah 1 |
| 03_zpp_re_recycle_execution_qa.png | 03_zpp_re_recycle_execution.png | Layar Recycle Execution (kosong, tidak di-Execute) | Word 3, ZPP_RE |
| 13_zpp_re_report_qa.png | 13_zppr_rec_exec_report.png, 13b_zpp_re_report_print_user.png | Report Recycle Execution 16.11.2026 plant 2000: Entry Time + Print Label | Word 3, ZPP_RE_Report |
| 04_zgroup_isi_tabel_qa.png | 04_zgroup_isi_tabel.png | SE16 ZGROUP 14–20.11.2026 (16.11: D/A/B) | Word 7, ZGROUP |
| 05_zpp011_layar_pilihan_qa.png | 05_zpp011_layar_pilihan.png | ZPP011 plant 1000, 16.04.2025, Display to screen | ZPP011 |
| 06_zpp011_hasil_shift_group_qa.png | 06_zpp011_hasil_shift_group.png | 13 JR, Shift1/2/3 + Group D/A/C terisi | Word 4, ZPP011 |
| 07_zpp060_group_qa.png | 07b_zpp060_group_letter.png (sandbox) | JR 4 ANE 095 001, GR 01.09.2025 10:16, **Group A** | Word 6, ZPP060 |
| 07b_zpp060_line_qa.png | 07_zpp060_group.png (L2) | GR 12.01.2024 line 4, jadwal 2024 kosong, Group berisi kode line **4** | Word 6, ZPP060 |
| 08_ztpp_re_layar_qa.png | 08_ztpp_re_layar.png | Layar ZTPP_RE (tidak dijalankan) | ZTPP_RE (Excel saja) |
| 09a_zpp016n_layar_pilihan_qa.png | (baru) | ZPP016N langkah 1: plant 2000, Production Date 12.05.2026 | Word 5, ZPP016N |
| 09b_zpp016n_rekap_qa.png | 09_zpp016n_rekap.png | ZPP016N langkah 2–3: rekap per roll, Entry Time, tombol Global by Shift | Word 5, ZPP016N |
| 10_zpp016n_global_by_shift_qa.png | 10_zpp016n_per_shift.png | ZPP016N langkah 4: Global Report By Shift (Prod. Line, Qty/Roll Shift 1–3, Total) | Word 5, ZPP016N |
| 11a_zepp016n_layar_pilihan_qa.png | (baru) | ZEPP016N plant TTE, 23.04.2026 | ZEPP016N |
| 11b_zepp016n_rekap_qa.png | 11_zepp016n_rekap.png | Rekap TTE, Entry Time 15:01–15:05 | ZEPP016N |
| 12_zepp016n_global_by_shift_qa.png | 12_zepp016n_per_shift.png | Global Report By Shift TTE | ZEPP016N |

### 7.1 Word bagian 5 (rekap slitting): urutan langkah dengan screenshot

Usulan teks:

1. Buka **ZPP016N**. Isi Plant dan Production Date, lalu tekan F8 (`09a`).
2. SAP menampilkan rekap per roll. Kolom **Entry Time** adalah jam GR slitting dicatat (`09b`).
3. Klik tombol **Global by Shift** di toolbar (`09b`, kotak biru).
4. Muncul popup **Global Report By Shift**. Satu baris per line produksi + material, dengan kolom Qty/Roll Shift 1, Shift 2, Shift 3 dan Total. Geser ke kanan untuk melihat kolom shift (`10`).

Contoh dari QA 12.05.2026 plant 2000, line KR CONVERTING, 6 roll:

| Entry Time GR | As-Is (program belum diubah) | To-Be |
|---|---|---|
| 15:28:13 | Shift 2 | **Shift 3** |
| 15:30:27, 15:31:51, 15:33:05, 15:36:27, 15:37:59 | Shift 3 | Shift 3 |
| **Hasil di popup** | Roll Shift 2 = 1, Roll Shift 3 = 5 | Roll Shift 3 = 6 |

Data yang sama untuk TTE (ZEPP016N, 23.04.2026): GR pukul 15:01–15:05 masuk Shift 2 di As-Is, dan menjadi Shift 3 di To-Be.

### 7.2 Contoh tabel memakai data QA

Contoh As-Is di Word dan Excel diganti dengan data QA di atas: label IIA/-B 16.11.2026, ZPP011 16.04.2025, ZPP060 01.09.2025 dan 12.01.2024, ZPP016N 12.05.2026. Contoh To-Be (bagian 4) tetap memakai jadwal ZGROUP contoh Baginda (01–04.01.2027), karena data Januari 2027 belum ada di QA.

## 8. Usulan Baginda 15 Des 2026 sore: tabel perbandingan diberi kolom jadwal

Setiap tabel contoh di Word dipecah jadi 5 kolom: kejadian, **Jadwal As-Is**, **Tercetak/Tampil As-Is**, **Jadwal To-Be**, **Tercetak/Tampil To-Be**. Kolom jadwal hanya berisi rentang jam shift (tanpa nama shift), sesuai arahan Baginda 15 Des 2026.

- Jadwal As-Is: Shift I 00:00–07:00, Shift II 07:00–15:30, Shift III 15:30–24:00.
- Jadwal To-Be: Shift I 23:00–07:00, Shift II 07:00–15:00, Shift III 15:00–23:00.
- "Tercetak As-Is" = hasil program sekarang dengan jadwal lama (termasuk bug "-" Shift III).
- "Tercetak To-Be" = hasil setelah program diubah dan ZGROUP diisi jadwal baru.

### 8.1 Word bagian 3, label recycle (ZPP_RE)

| Jam Execute di ZPP_RE | Jadwal As-Is | Tercetak As-Is | Jadwal To-Be | Tercetak To-Be |
|---|---|---|---|---|
| 06:58 | 00:00–07:00 | I + Group Shift I | 23:00–07:00 | I + Group Shift I (tetap) |
| 09:15 | 07:00–15:30 | II + Group Shift II | 07:00–15:00 | II + Group Shift II (tetap) |
| 15:10 | 07:00–15:30 | II + Group Shift II | 15:00–23:00 | III + Group Shift III |
| 15:45 | 15:30–24:00 | "-" + Group (Shift III tidak tercetak) | 15:00–23:00 | III + Group Shift III |
| 23:30 tanggal 31 Des | 15:30–24:00 | "-" + Group | 23:00–07:00 | I + Group Shift I tanggal 1 Jan |

### 8.2 Word bagian 4, laporan jumbo roll (ZPP011, ZEPP011)

| Kejadian | Jadwal As-Is | Tampil As-Is | Jadwal To-Be | Tampil To-Be |
|---|---|---|---|---|
| Roll selesai 06:55, GR 07:05 | 00:00–07:00 | Shift1 + Group Shift I | 23:00–07:00 | Shift1 + Group Shift I (tetap) |
| Roll selesai 15:10 | 07:00–15:30 | Shift2 + Group Shift II | 15:00–23:00 | Shift3 + Group Shift III |
| Roll selesai 23:30 tgl 31 Des, GR 00:10 tgl 1 Jan | 15:30–24:00 | Shift3, Group diambil dari tanggal 1 Jan (salah hari) | 23:00–07:00 | Shift1 + Group Shift I yang mulai 31 Des 23:00 |

Catatan: shift dihitung dari jam selesai roll, bukan jam GR.

### 8.3 Word bagian 5, rekap slitting (ZPP016N, ZPP016A, ZEPP016N)

| Jam GR slitting | Jadwal As-Is | Tampil As-Is | Jadwal To-Be | Tampil To-Be |
|---|---|---|---|---|
| 06:55 | 00:00–07:00 | Shift 1 | 23:00–07:00 | Shift 1 |
| 07:05 | 07:00–15:30 | Shift 2 | 07:00–15:00 | Shift 2 |
| 15:10 | 07:00–15:30 | Shift 2 | 15:00–23:00 | Shift 3 |
| 23:15 | 15:30–24:00 | Shift 3 tanggal yang sama | 23:00–07:00 | Shift 1 (ikut tanggal shift berikutnya) |

### 8.4 Word bagian 6, jadwal Group (ZGROUP)

Bukan tabel perbandingan hasil, jadi dibuat dua tabel berurutan:

**Jadwal As-Is** (isi SAP Production sekarang, 31.12.2026):

| Tanggal | Jam masuk | Jam keluar | Group | Shift |
|---|---|---|---|---|
| 31.12.2026 | 00:00 | 07:00 | A | Shift I |
| 31.12.2026 | 07:00 | 15:30 | B | Shift II |
| 31.12.2026 | 15:30 | 23:59 | C | Shift III |

**Jadwal To-Be** (usulan isi file pergantian tahun, huruf Group hanya contoh): tabel 31.12.2026 23:00 sampai 01.01.2027 23:00 yang sudah ada di Word, judul kolom tetap.

Status: Word di-generate 15 Des 2026 (rev3). Excel belum.

## 9. DIBATALKAN — Penyesuaian dengan objek project 47 (implementasi opsi B, 15 Des 2026)

> **Dibatalkan 15 Des 2026 malam.** Baginda meminta project 47 di ABAP Git disesuaikan dengan analisa Excel/Word, bukan sebaliknya. ZPP060, ZPP060N1, ZTPP060 dan ZSF_SCARP sudah dikeluarkan dari project 47. Bagian ini hanya arsip.

- Ditambahkan: 15 Des 2026 malam, atas permintaan Baginda ("project di ABAP Git ketambahan, Excel dan Word belum berubah").
- Status: **RANCANGAN, belum di-generate**.
- Target generate setelah disetujui:
  - Word: `outputs/Ringkasan_Dampak_Shift_Jan2027_untuk_User_rev5.docx`, dari rev4.
  - Excel: `outputs/Dampak_Shift_Produksi_Jan2027_IT_rev2.xlsx`, dari rev1.
  - File rev4/rev1 tetap utuh.

### 9.1 Selisih analisa dengan isi project 47

| Objek di project 47 | Ditulis di Word rev4 / Excel rev1 | Kenyataan di implementasi opsi B |
|---|---|---|
| `ZPPI_CHANGE_BOM_PO` (ZPP060 + 36 varian) | Tidak perlu ubah program, cukup update ZGROUP | Program diubah: pencocokan jam Group (FORM `F_GET_SHIFT_2027_GROUP`, 2 titik di `_F01`) |
| `ZPPI_CHANGE_BOM_PO_BC` (ZPP060N1) | Sama | Sama, 2 titik di `_BC_F01` |
| `ZTPPI_CHANGE_BOM_PO` (ZTPP060, OLAP) | Sama | Sama, 2 titik di program |
| Smart Form `ZSF_SCARP` (label ZPP_RE) | Hanya disebut sebagai form label, tanpa perubahan | Form diubah: parameter kode Shift+Group `VAR1` dari 3 menjadi 4 karakter, supaya `IIID` (Shift III + Group D) tidak terpotong |

`ZTPP060_AGS` (`ZTPPI_RM_CONS_AGS`) tidak diubah. Tindakannya tetap "Uji".

### 9.2 Aturan baru ZPP060 / ZPP060N1 / ZTPP060 (dari source yang dipush)

| Waktu selesai konfirmasi JR | Cara mencari Group |
|---|---|
| Sampai 31.12.2026 22:59:58 | Tetap seperti As-Is: batas `<` dan `>` (jam tepat di batas tidak dapat Group) |
| Mulai 31.12.2026 22:59:59 | Batas `<=` dan `>=`. Group dipakai hanya bila tepat **1 baris** ZGROUP cocok |
| Tidak ada baris cocok, atau 2 baris cocok | Kolom Group tetap berisi kode line (perilaku sama dengan As-Is) |

Akibat untuk isi ZGROUP:
- Bila Jam Pulang satu baris sama dengan Jam Masuk baris berikutnya (mis. 07:00:00 di dua baris), detik itu cocok 2 baris. Kolom Group kembali berisi kode line.
- Bila jadwal disusun tanpa tumpang tindih (Jam Pulang 06:59:59, 14:59:59, 22:59:59, 23:59:59), semua detik mendapat Group. Ini menguatkan konfirmasi no. 1 di bagian 6.

### 9.3 Perubahan Word (rev4 → rev5)

| Bagian | Teks rev4 | Diganti |
|---|---|---|
| 2. Ringkasan, baris Feeding, kolom "Perlu perubahan program?" | Tidak. Cukup update jadwal di tabel ZGROUP | **Ya, penyesuaian kecil cara mencocokkan jam dengan jadwal Group. Jadwal di tabel ZGROUP tetap harus diupdate.** |
| 3. Label recycle, paragraf pembuka | …contohnya IIC. Shift dan Group diambil dari jam saat Execution. | Ditambah kalimat: **"Kotak Shift + Group di label diperlebar menjadi 4 karakter agar Shift III dengan Group tercetak utuh, contohnya IIID."** |
| 6. Feeding (ZPP060), setelah paragraf contoh QA | (belum ada) | Paragraf baru: **"Mulai jadwal baru, ZPP060 juga mencocokkan jam yang tepat di batas shift. Syaratnya jadwal Group tidak saling tumpang tindih. Jika jadwal tidak ditemukan atau ada dua jadwal yang cocok, kolom Group tetap berisi kode line seperti sekarang."** |
| 6. Feeding (ZPP060) | (belum ada) | Tabel kecil As-Is / To-Be (bagian 9.5) |

Word tetap tanpa nama program dan tanpa T-code ZT* (aturan dokumen user).

### 9.4 Perubahan Excel IT (rev1 → rev2)

| Sheet / sel | Teks rev1 | Diganti |
|---|---|---|
| Ringkasan, baris ZPP_RE, kolom Tindakan | Ubah ZMMF_SCARP: perlu dimapping ke ZGROUP | Ubah ZMMF_SCARP: perlu dimapping ke ZGROUP **+ Smart Form ZSF_SCARP (VAR1 3 → 4 karakter)** |
| Ringkasan, baris ZPP060 / ZPP060N1 / ZTPP060, kolom Sumber Shift | - (hanya Group) | tetap |
| Ringkasan, baris ZPP060 / ZPP060N1 / ZTPP060, kolom Tindakan | Cukup update jadwal di tabel ZGROUP | **Ubah program: pencocokan jam Group (batas inklusif, 1 baris unik) + update jadwal ZGROUP** |
| Ringkasan, warna 3 baris itu | Tanpa warna | Merah (program diubah) |
| Ringkasan, keterangan warna | Merah = Hardcode, program perlu diubah dan dimapping ke ZGROUP | Merah = **program perlu diubah** (hardcode shift, atau cara pencocokan Group) |
| Klasifikasi_TCode, ZPP_RE, kolom Tindakan | Ubah ZMMF_SCARP | Ubah ZMMF_SCARP **+ ZSF_SCARP** |
| Klasifikasi_TCode, ZPP060 / ZPP060N1 / ZTPP060, kolom Terdampak To-Be? | Group ikut ZGROUP | **Ya: pencocokan jam Group** |
| Klasifikasi_TCode, ZPP060 / ZPP060N1 / ZTPP060, kolom Tindakan | Uji setelah ZGROUP Jan diisi / Uji | **Ubah program (F_GET_SHIFT_2027_GROUP) + uji setelah ZGROUP Jan diisi** |
| Sheet ZPP060, ZPP060N1, ZTPP060, kolom "Usulan perubahan" (2 baris per sheet) | Uji setelah ZGROUP Jan 2027 diisi; opsional ganti ke <= / < | **Diubah (opsi B): ganti SELECT dengan PERFORM F_GET_SHIFT_2027_GROUP. Sebelum 31.12.2026 22:59:59 tetap < >; mulai itu <= >= dan hanya Group bila 1 baris cocok; selain itu kode line** |
| Sheet ZPP_RE_Label, baris B4 | ZMMF_SCARP, Smart Form ZSF_SCARP | ZMMF_SCARP, Smart Form ZSF_SCARP **(diubah: VAR1 CHAR3 → CHAR4)** |
| Sheet ZPP_RE_Label, baris baru di tabel Titik program | (belum ada) | `ZSF_SCARP`, interface import `VAR1`: CHAR3 memotong kode 4 karakter (`IIID` → `III`). Usulan: CHAR4, layout kotak tetap muat (diuji 14/14 PASS) |

### 9.5 Contoh As-Is / To-Be ZPP060 untuk Word bagian 6 dan sheet ZPP060

Memakai jadwal To-Be tanpa tumpang tindih (Jam Pulang :59:59):

| Jam selesai konfirmasi JR | Kolom Group As-Is (program belum diubah) | Kolom Group To-Be |
|---|---|---|
| 03.01.2027 10:00 | C | C |
| 02.01.2027 23:30 | A | A |
| 03.01.2027 06:59:59 | Kode line (batas `>`) | **A** |
| 03.01.2027 23:00:00 | Kode line (batas `<`) | **Group Shift I berikutnya** |
| Jadwal tanggal itu belum diupload | Kode line | Kode line (tetap) |

### 9.6 Perlu konfirmasi Baginda

1. Isi bagian 9.3–9.5 disetujui untuk di-generate jadi Word rev5 dan Excel IT rev2?
2. Di Word bagian 2, kolom ZPP060 ditulis "Ya (penyesuaian kecil)" seperti usulan, atau cukup "Ya"?
