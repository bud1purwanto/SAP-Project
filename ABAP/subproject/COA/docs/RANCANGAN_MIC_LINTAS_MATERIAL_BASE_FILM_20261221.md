# Rancangan ZQM002: MIC Base Film lintas material (tracker no.26)

Tanggal: 21 Des 2026. Status: **rancangan, belum dipatch**.
Kasus: DO PRD 0085463349 (Pak Hadi, email "RE: COA PLE" 18 Des 2026).
Analisa PRD: `outputs/zqm002_do85463349_prd_20261221/HASIL_ANALISA_DO85463349_PRD.md`.

## 1. Kasus

| Tahap | Material | Batch / lot | Plan | MIC di lot |
|---|---|---|---|---|
| DO | SRAPHI (PLE7.-20) | batch 0034278082/83/84 | - | - |
| SR Base Film | SRAPHI | lot SR | - | SAPH… |
| JR Base Film (aktual) | **JRATBI** | batch 0034280899, lot 040001078434 (Z02) | PL7.20J | **PATB…** |
| JR normal SRAPHI | JRAPHI | - | PLE7.-20 | PAPH… |

ZMAP_COA SRAPHI (umum, tanpa limit) berisi 10 MIC JR Base Film **PAPH…** + 1 MIC SR Base Film SAPHSTTR.
Karena JR aktual JRATBI, 10 MIC PAPH… tidak ada di lot JR, sehingga tampil **0.00**.

## 2. As-is (`GET_MIC`, F01 sandbox-new ±1300–1360)

1. Lot tahap dipilih dari kolom Mapping (SR/JR Base Film → `LOT_SR_BASE`/`LOT_JR_BASE`).
2. **TTA saja** (`GV_TTA = 'X'`): MIC diterjemahkan dengan `TTA_MAP_MIC` memakai material TTA.
3. Multi-level (`GT_MT_LOT`): MIC persis dicari di lot silsilah yang lebih dalam.
4. `SELECT QAMV … VERWMERKM = LV_QMIC` (persis). Bila tidak ketemu, baris ditandai SEQ 99 dan value 0.

`TTA_MAP_MIC` (F01 ±7245) bersifat umum:
- **RULE:** `MIC(1) + MATNR+2(3) + MIC+4(4)`.
- **SUFFIX:** satu-satunya MIC dengan huruf awal dan 4 huruf akhir yang sama.
- **DESC:** satu-satunya MIC dengan deskripsi QPMT yang sama.
- Hasil terjemahan **wajib ada di lot**. Bila tidak ada, MIC tidak diubah.

Jalur hilir yang sudah mendukung MIC terjemahan (dibuat untuk TTA):
- `GT_TTAMIC` (LMIC = MIC lot → MMIC = MIC mapping).
- Value dibaca lewat INSLOT + MERKNR.
- Tampil `COA_MIC` = MIC mapping.
- Method dan alias dibaca memakai `COA_MIC`.

## 3. Prinsip (permintaan user)

| No | Permintaan | Cara dipenuhi |
|---|---|---|
| 1 | Dinamis, tanpa masalah baru | Tanpa data atau mapping baru. Material diambil dari lot aktual (QALS-MATNR), MIC dicari di lot itu sendiri. Hasil harus unik dan ada di lot; kalau tidak, perilaku tetap as-is |
| 2 | Tidak mengganggu flow as-is dan TTA | Hanya jalan sebagai **jalur terakhir**: setelah pencarian persis dan multi-level gagal. TTA (`GV_TTA = 'X'`) dilewati |
| 3 | Tidak mengganggu regresi | Hanya baris yang as-is-nya 0 (SEQ 99) **dan** tipe film lot ≠ tipe film MIC mapping. Baris yang sekarang sudah ada nilainya tidak tersentuh |
| 4 | Rancangan dulu | Dokumen ini. Patch setelah disetujui |

## 4. Logika baru

Sisip di `GET_MIC`, **setelah** blok multi-level dan **sebelum** `IF INS IS NOT INITIAL. SELECT … QAMV`:

```abap
" 21/12/2026 (no.26): Base Film lintas material (non-TTA)
IF GV_TTA <> 'X' AND INS IS NOT INITIAL AND
   ( IT_ZMAP-MAPPING CS 'SR Base Film'  OR
     IT_ZMAP-MAPPING CS 'JR Base Film'  OR
     IT_ZMAP-MAPPING CS 'SR Converting' OR
     IT_ZMAP-MAPPING CS 'JR Converting' ).
  PERFORM XMAT_MAP_MIC USING IT_ZMAP-MIC INS
                       CHANGING LV_QMIC.
ENDIF.
```

FORM baru `XMAT_MAP_MIC USING P_MIC P_LOT CHANGING P_QMIC`:

| Langkah | Syarat | Jika gagal |
|---|---|---|
| G1 | MIC persis **tidak** ada di QAMV lot `P_LOT` | keluar (as-is) |
| G2 | `STRLEN( P_MIC ) = 8` | keluar |
| G3 | `LV_LMAT` = QALS-MATNR lot `P_LOT` tidak kosong | keluar |
| G4b | MIC bukan barrier (tidak mengandung MVTR/WVTR/OTR/O2TR) | keluar. Barrier tetap lewat jalur pencocokan barrier yang sudah ada (SEQ 5, GET_BAR_AVG) |
| G4 | Tipe film beda: `P_MIC+1(3) <> LV_LMAT+2(3)` (contoh APH ≠ ATB) | keluar. Tipe sama berarti masalahnya mapping/plan, jadi tetap SEQ 99 (status no.15) |
| T | `PERFORM TTA_MAP_MIC USING P_MIC LV_LMAT P_LOT CHANGING P_QMIC` | `TTA_MAP_MIC` tidak mengubah MIC bila tidak ketemu atau tidak unik |

Bila `LV_QMIC <> IT_ZMAP-MIC`, jalur yang sudah ada berjalan: QAMV dibaca dengan MIC lot, dicatat ke `GT_TTAMIC`, dan tampil dengan MIC mapping.

Cache per (MIC, lot) dalam `XMAT_MAP_MIC` agar DO dengan banyak roll tidak mengulang SELECT.

## 5. Yang tidak berubah

- Pencarian MIC persis, multi-level, dan TTA (urutan dan hasilnya sama).
- Mapping SR/JR Converting (di luar cakupan; lihat §8 Q2).
- MVTR/OTR barrier, rata-rata SR sibling, GET_JR_PREV_LOT, alias (ALIAS_TRANSLATE_GROUP), status lot no.15.
- Tabel, layar, mapping ZQM001A/B, Smart Form.

## 6. Hasil yang diharapkan DO 0085463349

| MIC mapping (tampil) | MIC lot | Langkah | Value |
|---|---|---|---|
| PAPHTH00 | PATBTH00 | RULE | 20.03 |
| PAPHTSMD | PATBTSMD | RULE | 15.33 |
| PAPHTSTD | PATBTSTD | RULE | 30.83 |
| PAPHELMD | PATBELMD | RULE | 195.48 |
| PAPHELTD | PATBELTD | RULE | 67.33 |
| PAPHSHMD | PATBSHMD | RULE | 4.43 |
| PAPHSHTD | PATBSHTD | RULE | 0.24 |
| PAPHHZ00 | PATBHZ00 | RULE | 1.31 |
| PAPHG400 | PATBG400 | RULE | 93.39 |
| PAPHFDNT | PATBFDNT | RULE | 0.348 |
| SAPHSTTR | SAPHSTTR | persis (as-is) | 39 |

## 7. Risiko dan mitigasi

| Risiko | Mitigasi |
|---|---|
| Terjemahan salah karakteristik | Hasil wajib unik dan ada di lot. RULE (deterministik) didahulukan, SUFFIX/DESC hanya bila hasilnya tepat satu |
| DO lama berubah nilai | Hanya baris yang as-is-nya 0 dan tipe film lot berbeda. Dibuktikan dengan regresi (§9) |
| Kode material tidak berpola `xx` + 3 huruf tipe | G4 + RULE gagal → SUFFIX/DESC → tidak unik → as-is |
| Performa | Hanya jalan untuk baris yang gagal. Cache per MIC+lot. Plan dibaca sekali per material (`GT_APLAN_DONE`) |

## 8. Keputusan user 21 Des 2026

- Q1 Limit: **ikut lot aktual** (aturan TTA / Opsi D). Sisi limit yang kosong di ZMAP diisi dari spec lot.
- Q3: nilai JRATBI **boleh** dicetak di COA SRAPHI.
- Q2: **Base Film + Converting** (keputusan Aisyah via user, 21 Des). Kondisi mapping di §4 menjadi SR/JR Base Film **dan** SR/JR Converting; MIC barrier dikecualikan (G4b).

## 8a. Analisa Converting (data PRD ZMAP_COA, 21 Des)

Kode tipe film di MIC dibandingkan dengan kode tipe film material DO (MIC+1(3) vs MATNR+2(3)):

| Mapping | Baris | Tipe film sama | Beda |
|---|---|---|---|
| JR Base Film | 4.394 | 2.999 | 1.395 (normal: JR dasar produk converting memang tipe lain, mis. SRIAUI → PAKI…) |
| SR Base Film | 1.164 | 1.090 | 74 |
| JR Converting | 657 | 613 | 44 |
| SR Converting | 791 | 775 | 16 |

Artinya:
- Pembanding G4 **harus material lot**, bukan material DO. Kalau memakai material DO, 1.395 baris JR Base Film yang normal akan ikut diterjemahkan. Rancangan sudah memakai QALS-MATNR lot.
- Logika untuk Converting **sama** (FORM yang sama). Bedanya ada di risiko dan uji:
  - Lot SR Converting = lot batch DO itu sendiri. Lintas material hanya bila lot diambil dari batch asal (change grade ZQM0016) atau sibling.
  - Rata-rata SR sibling dikunci MERKNR lot SR Converting. Tidak berubah, karena MERKNR hasil terjemahan berasal dari lot yang sama.
  - MIC barrier (MVTR/OTR) banyak di Converting. Dikecualikan lewat G4b.
  - Regresi lebih luas: semua skenario converting/multi-level (L-QM, ML-QM, TTA conv 6286).

## 8c. Bukti PRD: pemakaian roll lintas material (scan baca saja, 21 Des)

Sumber: DO 0085455000–0085463899 (Okt–Des 2026), 266 material SR, sampel 12 batch per material, dilacak 3 tingkat (batch → order MSEG 101 → komponen 261/901), dibandingkan dengan BOM (MAST/STPO).
Hasil: `outputs/zqm002_do85463349_prd_20261221/scan_bom_result.txt`. Angka = jumlah sampel, bukan total.

| Temuan | Contoh |
|---|---|
| Lintas material **diizinkan BOM** (item alternatif) | BOM SRAPHI berisi JRAPHI, **JRATBI**, SRATBI, JRABNI, SRABNI. Sampel: SRAPHI ← SRATBI, SRAPHI ← SRABNI |
| Converting, SR ← JR di luar BOM | SRCBCI ← JRCGBI (12), SRAOFI ← JRAO3I (12), SREWAI ← JREWEI |
| Converting, JR ← JR / JR ← SR di luar BOM | JRRPCI ← JRRFGI (65), JREASI ← SRAISI (32), JRGIDI ← SRALVI (61), JRKF9I ← SRCGAI (82) |

Kesimpulan:
- Kasus DO 0085463349 bukan anomali. Konsumsi material pengganti sah menurut BOM dan juga terjadi di Converting.
- Pendekatan dinamis (material lot aktual, bukan daftar BOM atau material DO) tetap tepat: tidak perlu memelihara tabel pasangan material.

## 8b. Keputusan terbuka lama (riwayat)


- **Q1 Limit.** ZMAP SRAPHI tidak punya limit.
  - As-is (baris 0): limit diambil dari plan material DO. Contoh TSTD 22–40.
  - Setelah terjemahan, limit ikut aturan yang sudah ada: sisi kosong diambil dari spec lot. Contoh JRATBI TSTD 28–35.
  - Pilihan:
    - (a) ikut lot aktual, sama seperti TTA dan Opsi D (tanpa kode tambahan);
    - (b) tetap spec plan material DO.
  - Saran: (a) agar konsisten dengan aturan yang sudah berlaku. Bila QA ingin limit tetap, QA bisa mengisi limit di ZMAP.
- **Q2 Cakupan.** Hanya SR/JR Base Film (seperti TTA), atau juga SR/JR Converting? Saran: Base Film dulu, sesuai kasus.
- **Q3 Konfirmasi QA.** Nilai JRATBI (PL7.20J) boleh dicetak di COA SRAPHI (PLE7.-20)?
- **Q4 Penanda di layar.** Tidak ditambahkan kecuali diminta. MIC tampil tetap MIC mapping, dan nomor lot tetap terlihat di popup lot ZQM003.

## 9. Rencana uji

| Uji | Target |
|---|---|
| Regresi harness 24 DO standar | value + limit 0 selisih vs acuan terakhir |
| TTA DO 0085006285 / 0085006286 | 0 selisih (jalur TTA tidak tersentuh) |
| Alias + MZOB (DO 0085006290 DEV, 0085004996 sandbox) | 0 selisih |
| Replika DO 0085463349 di sandbox-new (data PRD disalin seperti kasus MZOB) | 10 MIC JR = tabel §6 |
| Unit `XMAT_MAP_MIC` | tipe film sama → tidak diterjemahkan; hasil tidak unik → tidak diterjemahkan; TTA → dilewati |
| (Opsional) Scan PRD baca saja | daftar DO sejak go-live dengan lot Base Film beda tipe film dari mapping, untuk mengukur dampak |

Urutan: patch sandbox-new → uji di atas → laporan → DEV (deploy user) → CR.

## 10. Status implementasi dan persiapan release

- Patch F01: blok pemanggil `XMAT_MAP_MIC` di GET_MIC (sebelum simpan lot tahap mapping no.15) + FORM `XMAT_MAP_MIC` setelah `TTA_MAP_MIC`. Source: `src/xmat_mic_20261221/ZQMI_COA_F01_sandbox-new_patch.abap` (8.289 baris, +67).
- **Terpasang di sandbox-new** 21 Des (INSERT REPORT, tanpa commit ABAP Git). Sebelum pasang: live = salinan orig (8.222 baris), backup `src/xmat_mic_20261221/backup/ZQMI_COA_F01_sandbox-new_before_push_20261221_1113.abap`. Readback identik, SYNTAX-CHECK ZQMI_COA RC 0, GENERATE RC 0.
- **Terpasang di DEV** oleh Baginda pada 21 Des 2026. Hasil deploy dan regresi di bawah.

### Regresi harness

| Sistem | DO | Hasil |
|---|---|---|
| DEV (patch in-memory) | 32 DO | 28 identik; berubah: 6317, 6318 (replika no.26), 6289, 6290 |
| sandbox-new (live sesudah vs sebelum) | 52 DO (3757, 3759, 85461246, 4950–4998) | 49 identik (46 DO tanpa data); berubah: 4996, 4997, 4998 |

Penjelasan yang berubah (semua roll-nya dari JR/SR bermaterial lain, sesuai rancangan):
- DEV 6289 (Limit mapping customer, SRAABI ← JRABDI lot 040000013897): 9 MIC PAAB* 0 → terisi; limit tetap limit mapping customer.
- DEV 6290 / sandbox 4996 (MZOB, SREASI ← JRAHSI PAHS*, SRGJBI ← lot PAIS*): 7 MIC PAH8* 0 → terisi; kelompok tetap 1 COA SREASI, 4 roll. Label jalur baris ringkasan ALIAS → NOALIAS karena diambil dari lot pertama yang bernilai (logika lama), limit sama.
- DEV 6317/6318, sandbox 4997/4998: replika kasus DO PRD 0085463349; 9/10 MIC JR terisi (FDNT tidak ada di lot JR), limit ikut lot bila mapping tanpa limit.

### Deploy DEV (21 Des 2026, oleh user)

- DEV ZQMI_COA_F01 dicek = file patch (8.289 baris).
- Regresi live DEV 29 DO (program DEV apa adanya, `src/xmat_mic_20261221/out_dev_live/`): 0 error/GENERR; **29/29 identik dengan hasil harness patch**. Dibanding sebelum deploy: 25 identik, berubah 6289, 6290, 6317, 6318 (sama dengan penjelasan di atas).
- Uji GUI ZQM002 DEV pada display :121 lulus 4/4 untuk DO 0085006318, 0085006290, 0085006289 dan 0085006286. Uji cetak dan QA/PRD masih terbuka.

- Regresi skenario vs acuan 17 Des (runner resmi ZQM003, 27 DO): 24 DO 0 selisih; 6289/6290 berubah karena patch; 6286 +PSEFFDTR karena data mapping (bukan patch, dibuktikan dengan F01 v148). Bukti `outputs/regresi_xmat_dev_20261221/`.

## 11. Persiapan release DEV (22 Des 2026)

- Issue `26077-01`, GLPI #20558, CR `TRDK925089`, task `TRDK925090`. Readback E070 menunjukkan status `D/D`. E071 mengonfirmasi empat entri `R3TR PROG` terkunci (`LOCKFLAG = X`): `ZQMI_COA_F01`, `ZQMI_COA`, `ZQMI_COA_ALV`, dan `ZMAP_COA_MIC`.
- Source empat objek (8.289, 19, 1.231, dan 7.605 baris) serta include TOP dan F02 cocok dengan sandbox-new. Title `T0003` dan status `SEL1000` tercatat di kedua sistem. DWINACTIV kosong untuk empat objek. SYNTAX-CHECK DEV RC 0 untuk `ZQMI_COA` dan `ZMAP_COA_MIC`.
- Regresi DEV 21 Desember selesai tanpa dump pada program COA. Pemeriksaan SNAP terhadap tiga akun uji pada 21 Desember menemukan entri program lain. Percobaan awal membaca E071 untuk memeriksa CR prasyarat pada 22 Desember ditolak parser RFC karena format filter. Pembacaan ulang berhasil dengan filter CR, lalu pemilahan objek di klien.
- CR Management mengonfirmasi relasi Issue, GLPI, CR, task, serta data sinkronisasi CR sebelumnya di QA dan PRD. GLPI langsung gagal dibaca ulang. Penandaan tiga objek tambahan memakai [catatan pembacaan tiket 17 Desember](2026-12-17_BASELINE_REGRESI_ZQM003_DEV_AIX.md#5-pengikatan-cr-di-dev-aix), yang mencatat daftar awal hanya berisi F01.
- [Draft balasan GLPI](../outputs/GLPI_RELEASE_CR_TRDK925089_20261222.html) disimpan lokal. Status GLPI dan SAP CTS tidak berubah.

- Revisi atas arahan Baginda: balasan GLPI menjelaskan CR awal untuk Case 15 yang batal dan pengalihan ke Case 26. Keterangan ZQM001A dibatasi pada Upload Edit, berdasarkan uji GUI DEV 17 Desember (6 langkah PASS, Simpan belum diuji). Daftar objek CTS internal tetap sesuai readback.
- Readback ulang SAP DEV TRD 130: E071 pada request induk kosong. Seluruh empat entri R3TR PROG ada di task TRDK925090 dengan LOCKFLAG X. E070 menunjukkan satu task dan status D untuk request serta task. Draft kembali mencantumkan seluruh objek, termasuk ZMAP_COA_MIC dengan keterangan Upload Edit.
- 2026-12-22 08:42 WIB: pembacaan ulang Issue ID 1056 di MCP CR Management menunjukkan satu tiket utama, #20558, dan relasi utama CR TRDK925089. GLPI Get Ticket mengembalikan not found dan pencarian GLPI timeout. [Tautan yang tercatat](https://itsm.trst.co.id/front/ticket.form.php?id=20558) belum terverifikasi langsung.
- 2026-12-22 09:00 WIB: pembacaan SAP DEV E070 dan MCP CR Management mengonfirmasi task TRDK925090 Released pukul 08:46:40 WIB dan CR TRDK925089 Released pukul 08:46:48 WIB pada 22 Des 2026. QA dan PRD masih pending di CR Management. Balasan William di GLPI belum terverifikasi karena lookup #20558 mengembalikan not found.
- 2026-12-22 09:04 WIB: SAP DEV kembali mengonfirmasi E070 Released untuk request dan task. Setelah release, E071 request induk memuat empat program R3TR dan satu penanda administratif CORR RELE. CR Management mencatat TRDK924626, TRDK924983, dan TRDK924987 sudah di QA dan PRD (RC 0), sedangkan TRDK925089 masih pending. [Draft transport ke Tim Basis](../outputs/GLPI_PERMINTAAN_TRANSPORT_QA_PRD_TRDK925089_20261222.html) meminta QA lebih dulu dan PRD setelah QA lulus. Draft memakai status release SAP. Balasan GLPI #20558 belum terverifikasi dan draft belum diposting.
- 2026-12-22 09:30 WIB: [draft singkat ke Basis untuk QA](../outputs/GLPI_PERMINTAAN_TRANSPORT_QA_TRDK925089_20261222.html) memuat CR TRDK925089 sesuai arahan Baginda.
- 2026-12-22 09:32 WIB: CR Management masih mencatat QA pending untuk TRDK925089. Pembacaan QA tidak menemukan CR ini di E070 dan lookup TPALOG kosong. Source aktif ZQMI_COA_F01 di QA berjumlah 8.197 baris tanpa FORM XMAT_MAP_MIC, berbeda dari versi DEV teruji 8.289 baris. [Draft QA](../outputs/GLPI_PERMINTAAN_TRANSPORT_QA_TRDK925089_20261222.html) menggunakan format email biasa dengan konteks singkat dan hanya nomor request yang diimpor.
- 2026-12-22 09:52 WIB: CR Management mengonfirmasi import QA 22 Desember 2026 pukul 09:35:07 WIB (RC 0000). Readback QA TRQ menunjukkan E070 berisi TRDK925089 dan F01 aktif 8.289 baris dengan FORM XMAT_MAP_MIC. PRD masih Pending. Readback Production AIX PRT menunjukkan E070 tanpa entri TRDK925089 dan F01 aktif 8.197 baris tanpa FORM XMAT_MAP_MIC. Pemeriksaan read-only.
- 2026-12-22 09:54 WIB: [Draft transport PRD](../outputs/GLPI_PERMINTAAN_TRANSPORT_PRD_TRDK925089_20261222.html) dibuat untuk Tim Basis. CR Management mencatat QA import RC 0, PRD pending, dan tanggal uji QA belum terisi. Draft meminta import setelah konfirmasi uji QA lulus, dan belum diposting.
- 2026-12-22 09:59 WIB: pengecekan ulang read-only di Production AIX dan MCP CR Management. PRD tetap Pending; E070 PRD tidak menemukan TRDK925089 dan ZQMI_COA_F01 masih 8.197 baris tanpa FORM XMAT_MAP_MIC. Import QA tetap tercatat RC 0000 pada 09:35:07 WIB.
- 2026-12-22 10:03 WIB: verifikasi langsung Production AIX. E070 memuat TRDK925089. TPALOG menunjukkan import client 999 pada 22 Desember 2026 pukul 09:52:02 WIB, TRSTEP I, RC 0000, diikuti generate pukul 09:54:03 WIB RC 0000. Source aktif ZQMI_COA_F01 8.289 baris dan identik dengan file patch teruji setelah normalisasi whitespace akhir baris. CR Management masih Pending ketika dibaca. Verifikasi read-only, tanpa eksekusi uji bisnis di PRD.
