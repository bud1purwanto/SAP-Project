# Baseline regresi ZQM003 sebelum deploy

| Atribut | Isi |
|---|---|
| Waktu | 17 Desember 2026, 13:23–13:24 WIB |
| Sistem | DEV AIX, TRD client 130 |
| Objek | ZQM003 ALV dan hasil GET_DATA ZQM002 sebagai pembanding |
| Versi DEV saat diambil | ZQMI_COA_F01 8.214 baris, ZQMI_COA_ALV 825 baris |
| Bukti | [Fingerprint source aktif](../outputs/zqm003_regresi_dev_aix_20261217/before/source.json), [snapshot per DO](../outputs/zqm003_regresi_dev_aix_20261217/before/), [daftar input](../outputs/zqm003_regresi_dev_aix_20261217/cases.json) |

## 1. Ringkasan

Baseline live terkumpul untuk **27 DO, 33.597 baris ZQM003 dan 301 baris ZQM002**. Cakupan memakai [25 DO regresi MZOB-18](../outputs/test_data_mzob18_20261216/fix/REGRESI_FIX_MZOB18.md) dengan tambahan DO `0085006288` untuk override 1x/2x dan `0085006289` untuk limit khusus customer. Pengambilan memakai source aktif DEV lewat pool sementara, satu sesi per DO. Data dan program SAP dibaca tanpa penyimpanan.

## 2. Baseline per DO

Kolom kunci log menghitung riwayat per inspection lot, MIC dan customer dalam DO, termasuk baris yang sudah diganti. Satu kunci dapat muncul pada banyak baris ALV.

| DO | Skenario | MIC ZQM002 | Baris ZQM003 | New Value terisi | Kunci log 1x | Kunci log 2+ |
|---|---|---:|---:|---:|---:|---:|
| `0085006234` | L-QM01, L-QM15 | 10 | 120 | 0 | 0 | 0 |
| `0085006235` | L-QM02 | 11 | 220 | 0 | 0 | 0 |
| `0085006240` | L-QM03 | 9 | 441 | 0 | 0 | 0 |
| `0085006241` | L-QM04 | 13 | 260 | 0 | 0 | 0 |
| `0085006242` | L-QM05, L-QM06 | 12 | 60 | 0 | 0 | 0 |
| `0085006243` | L-QM07, L-QM08 | 10 | 170 | 0 | 0 | 0 |
| `0085006244` | L-QM09 | 11 | 110 | 0 | 0 | 0 |
| `0085006245` | L-QM10 | 10 | 140 | 0 | 0 | 0 |
| `0085006270` | L-QM11 | 12 | 168 | 14 | 1 | 0 |
| `0085006271` | L-QM12 | 11 | 154 | 0 | 0 | 0 |
| `0085006272` | L-QM13 | 10 | 230 | 138 | 6 | 0 |
| `0085006276` | ML-QM01 | 14 | 168 | 0 | 0 | 0 |
| `0085006277` | ML-QM02 | 14 | 252 | 0 | 0 | 0 |
| `0085006278` | ML-QM03 (A/B/C) | 10 | 100 | 50 | 5 | 0 |
| `0085006279` | ML-QM04 | 10 | 100 | 0 | 0 | 0 |
| `0085006280` | AL-STRUKTUR | 1 | 6 | 0 | 0 | 0 |
| `0085006281` | AL-MIXED | 11 | 22 | 0 | 0 | 0 |
| `0085006282` | AL-VALUE1 | 1 | 3 | 0 | 0 | 0 |
| `0085006284` | AL-VALUE2 | 1 | 4 | 0 | 0 | 0 |
| `0085006285` | TTA-OUTSOURCE | 10 | 30 | 0 | 0 | 0 |
| `0085006286` | TTA-CONVERTING | 10 | 20 | 2 | 1 | 0 |
| `0085003759` | JR-NOLOT | 11 | 55 | 0 | 0 | 0 |
| `0085003757` | JR-NOLOT-1MIC | 11 | 66 | 0 | 0 | 0 |
| `0085461246` | AL-BASEFILM (MZOB-18) | 23 | 330 | 0 | 0 | 0 |
| `0085006288` | PERF-DO-BESAR | 38 | 30300 | 27000 | 33 | 1 |
| `0085006290` | AL-BASEFILM (MZOB-50) | 7 | 28 | 0 | 0 | 0 |
| `0085006289` | Limit mapping customer | 10 | 40 | 0 | 0 | 0 |

Snapshot 27/27 DO. 33.597 baris ZQM003. 301 baris ZQM002. 0 DO kosong.

## 3. Pembanding utama setelah deploy

| DO dan MIC | Baseline DEV | Hasil yang diharapkan setelah deploy |
|---|---|---|
| `0085006288` / `PAAAELMD`, material `SRAAAI` | New Value `180`, 1 log | Tetap `180`, teks biasa dan popup tidak terbuka. |
| `0085006288` / `SA9JO2TR` | New Value `40`, SEQ 1 `20` diganti, SEQ 2 `40` aktif | `40` bergaris bawah. Klik buka riwayat dua baris, terbaru di atas, dengan status dan user SAP. |
| `0085006270` / `PAABTH00` | New Value `20.53`, 1 log | Tetap `20.53` tanpa garis bawah. |
| `0085006289` / `PAABTSMD` | ZQM003 `0.00 / 0.00`. ZQM002 `11 / 18`. | ZQM003 `11 / 18`. Cocokkan juga sembilan MIC lain ke record `D` pada snapshot DO yang sama. |
| `0085006286` / `PEYATH00` | ZQM003 `12 / 12`. ZQM002 `11.64 / 12.35`. | ZQM003 `11.64 / 12.35`. |
| GUI `/nZQM003` | Snapshot teknis hanya sampai tabel ALV. | Judul layar seleksi dan layar hasil `Report Certificate of Analysis`. Uji klik Insp. Lot dan Last Printed By, misalnya di `0085006270`. |

## 4. Cara compare

Sesudah patch aktif di DEV, jalankan [capture.mjs](../outputs/zqm003_regresi_dev_aix_20261217/capture.mjs) dengan argumen `after`, lalu jalankan [compare.py](../outputs/zqm003_regresi_dev_aix_20261217/compare.py) dengan `--compare` dari folder bukti. Hasilnya tabel Markdown per DO untuk kunci baris, limit, method, Value/New Value, lot dan detail ALV, pembanding ZQM002, riwayat override, serta pemeriksaan jumlah style per sel.

Pembanding teknis mempertahankan duplikat dan mengabaikan urutan baris. Hitungan perubahan untuk tiap kelompok memakai jumlah baris yang tidak menemukan pasangan pada proyeksi field yang sama, dengan pencocokan berdasarkan DO, material COA, MIC, item, batch, customer dan material item. Bandingkan Value/New Value dengan target 0 selisih jika data sumber masih sama. Telusuri perubahan riwayat override atau keluaran ZQM002 sebelum mengaitkan selisih dengan patch.

Status sesudah deploy dan uji tampilan SAP GUI masih **NOT RUN**. Skenario dipanggil per DO. Uji multi-DO sekali eksekusi, penyimpanan override, dan cetak berada di luar baseline ini.

## 5. Pengikatan CR di DEV AIX

CR `TRDK925089`, task `TRDK925090`, issue `26077-01`. `TR_APPEND_TO_COMM_OBJS_KEYS` dan `TR_SORT_AND_COMPRESS_COMM` RC 0. E070 menunjukkan CR dan task masih Modifiable (`D`). E071 task menunjukkan semua objek berikut terikat dengan `LOCKFLAG = X`.

| Entri CTS | Keterangan |
|---|---|
| `R3TR PROG ZQMI_COA_F01` | Sudah terikat dan tercantum di tiket awal. Memuat penetapan titlebar layar seleksi. |
| `R3TR PROG ZQMI_COA_ALV` | Tambahan untuk limit dan method, hotspot New Value, popup riwayat, serta judul layar ALV. |
| `R3TR PROG ZQMI_COA` | Tambahan program induk, mencakup GUI title `T0003` saat CUA dipasang di DEV. Entri ini juga memenuhi pemeriksaan CR program induk di ABAP Git. |
| `R3TR PROG ZMAP_COA_MIC` | Entri terdahulu untuk ZQM001A, tambahan terhadap tiket awal. |

Source DEV sama dengan snapshot sebelum pengikatan. DWINACTIV COA kosong dan SNAP tidak mencatat dump TRSTDEV sejak eksekusi pengikatan. Readback CUA mengonfirmasi `T0003` ada di sandbox-new dan masih absen di DEV. Deploy dan verifikasi GUI tetap menunggu. Daftar awal GLPI hanya memuat `ZQMI_COA_F01`. [GLPI #20558](https://itsm.trst.co.id/front/ticket.form.php?id=20558)

## 6. Hasil regresi setelah deploy (2026-12-17 13:33 WIB)

Source DEV = sandbox-new (F01 8.215, ALV 1.079, TOP/F02/main identik). GUI title `T0003` ada di DEV (RSMPTEXTS). Capture `after` 27/27 DO lewat pool sementara, baca saja. Hasil compare lengkap: [COMPARE_AFTER.md](../outputs/zqm003_regresi_dev_aix_20261217/COMPARE_AFTER.md).

### Kesimpulan regresi

**Dari 27 DO, yang berubah hanya Lower/Upper Limit di 2 DO, yaitu `0085006286` dan `0085006289`. Keduanya memang target perbaikan.** Di 25 DO lainnya tidak ada kolom yang berubah. Di 27 DO, Value, New Value, Method, Insp. Lot, Last Printed By, dan riwayat override tidak berubah. Setelah deploy, Lower/Upper Limit dan Method ZQM003 sama dengan ZQM002 di 33.597/33.597 baris.

Rincian MIC yang nilainya berubah:

| DO | MIC | Baris ZQM003 | Lower / Upper sebelum | Lower / Upper sesudah | ZQM002 |
|---|---|--:|---|---|---|
| `0085006286` | `PEYAHZ00` | 2 | 2 / 3 | 1.50 / 2.50 | 1.50 / 2.50 |
| `0085006286` | `PEYASHTD` | 2 | 0 / 1 | 0.00 / 0.50 | 0.00 / 0.50 |
| `0085006286` | `PEYATH00` | 2 | 12 / 12 | 11.64 / 12.35 | 11.64 / 12.35 |
| `0085006289` | `PAABELMD` | 4 | 0 / 0 | 120 / 240 | 120 / 240 |
| `0085006289` | `PAABELTD` | 4 | 0 / 0 | 30 / 90 | 30 / 90 |
| `0085006289` | `PAABFDNT` | 4 | 0.000 / 0.000 | 0.20 / 0.35 | 0.20 / 0.35 |
| `0085006289` | `PAABG400` | 4 | 0 / 0 | 85 / 95 | 85 / 95 |
| `0085006289` | `PAABHZ00` | 4 | 0.00 / 0.00 | 1.5 / 3.5 | 1.5 / 3.5 |
| `0085006289` | `PAABSHMD` | 4 | 0.00 / 0.00 | 3.0 / 5.0 | 3.0 / 5.0 |
| `0085006289` | `PAABSHTD` | 4 | 0.00 / 0.00 | 0.0 / 2.0 | 0.0 / 2.0 |
| `0085006289` | `PAABTSMD` | 4 | 0.00 / 0.00 | 11 / 18 | 11 / 18 |
| `0085006289` | `PAABTSTD` | 4 | 0.00 / 0.00 | 22 / 35 | 22 / 35 |

Catatan hitungan kolom Limit di tabel compare:
- `0085006289` = 36 baris (9 MIC × 4 baris). Sebelumnya limit tidak ada di inspection lot sehingga tampil 0, sekarang ikut mapping customer `1141000506`.
- `0085006286` = 12 baris. Sebanyak 6 baris (`PEYAHZ00`, `PEYASHTD`, `PEYATH00`) berubah nilai. Sebelumnya ZQM003 membulatkan limit ke 0 desimal atau memakai lot roll, sekarang ikut ZQM002. Sebanyak 6 baris lain (`PEYASHMD` 1 / 3, `PEYATSMD` 16 / 26, `PEYATSTD` 18 / 30) nilainya sama dan hanya berubah format desimal menjadi 1.00 / 3.00, 16.00 / 26.00, 18.00 / 30.00, sama dengan ZQM002.

| DO | Baris sebelum → sesudah | Kunci ALV | Limit | Method | Value/New Value | Lot/Detail lainnya | ZQM002 | Log override | Style tidak cocok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0085006234` | 120 → 120 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006235` | 220 → 220 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006240` | 441 → 441 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006241` | 260 → 260 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006242` | 60 → 60 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006243` | 170 → 170 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006244` | 110 → 110 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006245` | 140 → 140 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006270` | 168 → 168 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006271` | 154 → 154 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006272` | 230 → 230 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006276` | 168 → 168 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006277` | 252 → 252 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006278` | 100 → 100 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006279` | 100 → 100 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006280` | 6 → 6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006281` | 22 → 22 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006282` | 3 → 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006284` | 4 → 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006285` | 30 → 30 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006286` | 20 → 20 | 0 | 12 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085003759` | 55 → 55 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085003757` | 66 → 66 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085461246` | 330 → 330 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006288` | 30300 → 30300 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006290` | 28 → 28 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006289` | 40 → 40 | 0 | 36 | 0 | 0 | 0 | 0 | 0 | 0 |

- Lower/Upper Limit dan Method ZQM003 setelah deploy = ZQM002 di **33.597/33.597** baris.

| DO / MIC | Hasil setelah deploy | Status |
|---|---|---|
| `0085006289` / `PAABTSMD` | 11 / 18 (= ZQM002) | OK |
| `0085006286` / `PEYATH00` | 11.64 / 12.35 (= ZQM002) | OK |
| `0085006288` / `SA9JO2TR` | New Value 40, 2 log, style hotspot 1 | OK |
| `0085006288` / `PAAAELMD` | New Value 180, 1 log, tanpa style | OK |
| `0085006270` / `PAABTH00` | New Value 20.53, 1 log, tanpa style | OK |

Uji tampilan SAP GUI (judul layar seleksi dan ALV, klik popup New Value) belum dijalankan.
