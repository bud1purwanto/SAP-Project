# Design Brief — Status Out Limit dan mapping kosong ZQM003

| Atribut | Isi |
|---|---|
| Status | AGREED dan aktif di sandbox-new (TRS 130). |
| Tanggal | 17 Desember 2026 |
| Sumber | Permintaan Baginda dan tampilan Out Limit ZQM002 |
| Server write | sandbox-new (TRS 130, $TMP) |

## Tujuan dan desain

ZQM003 memakai aturan ikon ZQM002 untuk MIC yang memiliki mapping. Sumber status dan limit mengikuti baris final ZQM002. `Remarks` menampilkan pesan untuk status lot, hasil belum direkam, dan nilai di luar limit.

Jika mapping efektif kosong, report menampilkan satu baris identitas DO, item dan batch dengan ikon peringatan serta pesan mapping yang juga dipakai ZQM002. Kolom hasil dan limit kosong. Baris valid tetap diproses. ZQM002 tetap memakai validasi pemblokiran cetak yang berlaku. Ikon peringatan khusus menggunakan `ICON_MESSAGE_WARNING`.

## Objek dan backup

| Objek | Perubahan | Backup |
|---|---|---|
| ZQMI_COA_F01 | Simpan baris tanpa mapping untuk report dan lanjutkan loop. | [F01 sebelum perubahan](../outputs/zqm003_status_mapping_20261217/ZQMI_COA_F01_before.abap) |
| ZQMI_COA_ALV | Tambahkan `Out Limit` dan `Remarks`, isi baris identitas, gunakan rutin ikon dan pesan ZQM002. | [ALV sebelum perubahan](../outputs/zqm003_status_mapping_20261217/ZQMI_COA_ALV_before.abap) |

## Verifikasi

Syntax check ABAP 7.31. Uji DO normal, campuran mapping dan tanpa mapping, seluruhnya tanpa mapping, serta ikon limit dan status lot. Cek kolom lama terhadap baseline. Verifikasi tidak ada perubahan alur ZQM002.

## Persetujuan

> “Silahkan terapkan, untuk icon lain bisa diterapkan untuk disamakan dengan zqm002 … lalu untuk yang tidak ada mapping pake icon baru …”

> “Ya, push ke sandbox-new.”

### Hasil kandidat

| Verifikasi | Hasil |
|---|---|
| Syntax check kedua include dalam main ZQMI_COA | PASS, `RS_SYNTAX_CHECK RC 0` di sandbox-new. |
| DO 0085004908 dengan mapping | PASS, 39 baris MIC, tanpa baris peringatan mapping. |
| DO sama, satu batch tanpa mapping (simulasi memori) | PASS, 26 baris MIC + 1 baris peringatan dengan pesan dan hasil kosong. |
| DO sama, tiga batch tanpa mapping (simulasi memori) | PASS, 3 baris peringatan dengan pesan dan hasil kosong. |
| Regresi kandidat di data DEV AIX | PASS, 27/27 DO. Seluruh 33.597 baris ALV pada kolom pembanding, 301 baris pembanding ZQM002, dan riwayat override identik dengan snapshot sesudah deploy sebelumnya. |
| Push sandbox-new | PASS. Kedua include tersimpan, readback identik dan syntax check main RC 0. |
| Uji visual SAP GUI | NOT RUN. |

Bukti [uji mapping sandbox-new](../outputs/zqm003_status_mapping_20261217/HASIL_UJI_MAPPING_SBX.txt) dan [regresi kandidat DEV AIX](../outputs/zqm003_status_mapping_20261217/HASIL_REGRESI_DEV_CANDIDATE.txt). Kedua uji berjalan di pool sementara tanpa menyimpan program atau data SAP.


### Aktivasi sandbox-new

Push dalam urutan ALV lalu F01. Pre-push pull cocok dengan backup dan kedua objek memakai paket `$TMP`. `EV_SUCCESS = X` pada kedua objek. Source aktif `ZQMI_COA_ALV` 1.162 baris dan `ZQMI_COA_F01` 8.220 baris identik dengan kandidat. `DWINACTIV = 0` untuk objek yang dicek. Uji ulang setelah aktivasi menghasilkan 39 baris MIC untuk data normal, 26 baris MIC dan 1 peringatan untuk simulasi campuran, serta 3 peringatan untuk simulasi seluruh batch tanpa mapping.

Perubahan terbatas pada kedua include di sandbox-new. Tidak ada perubahan data bisnis atau deploy ke DEV/QA/PRD. [Bukti push dan verifikasi](../outputs/zqm003_status_mapping_20261217/HASIL_PUSH_SBX.txt).

### Label kolom ikon (17 Des 2026)

Label kolom `OUT_ICON` di ZQM003 diganti dari "Out Limit" menjadi **"Status"**, karena kolom ini berisi status lot, limit, dan mapping. ZQM002 tetap "Out Limit". Push sandbox-new: pre-push cocok, `EV_SUCCESS = X`, readback identik (1.163 baris), syntax RC 0, `DWINACTIV = 0`. [Diff](../outputs/zqm003_status_mapping_20261217/ZQMI_COA_ALV_label.diff), [bukti](../outputs/zqm003_status_mapping_20261217/HASIL_PUSH_LABEL_SBX.txt). Uji GUI belum.

### Remarks = tooltip ZQM002 (17 Des 2026)

Remarks ZQM003 kini mengambil teks tooltip ikon Status (`BUILD_OUT_ICON`, sama dengan ZQM002), bukan pesan penolakan Print (`BUILD_LOT_MSG`). Hasil: M "MIC tidak ada di plan JR Base Film - cek ZQM001A", L "MIC tidak ada di lot JR Base Film", T "Lot JR Base Film tidak ditemukan", R "Hasil belum di-record (lot …)", di luar limit "Di luar limit min - max". Baris tanpa mapping tidak berubah. Uji pool sandbox-new DO 0085004908 (normal + simulasi M/L/T) PASS. Push: pre-push cocok, `EV_SUCCESS = X`, readback identik 1.174 baris, syntax RC 0, `DWINACTIV = 0`. [Diff](../outputs/zqm003_status_mapping_20261217/ZQMI_COA_ALV_remark.diff), [uji](../outputs/zqm003_status_mapping_20261217/HASIL_UJI_REMARKS_SBX.txt), [push](../outputs/zqm003_status_mapping_20261217/HASIL_PUSH_REMARK_SBX.txt).

### Batas rentang Delivery Date (17 Des 2026)

ZQM003: bila Nomor ODO kosong, Delivery Date wajib, 1 tanggal atau 1 rentang (sign I, EQ/BT), maksimal 7 hari (konstanta `LC_MAX_DAYS` di FORM `RPT_CHECK_DATE_RANGE`, `ZQMI_COA_ALV`). Bila Nomor ODO diisi, tanggal bebas. Dasar: volume PRD 10–16 Des ±22 ribu roll/minggu, lihat `outputs/zqm003_perf_prd_20261217/README.md`. Uji FORM 10 skenario PASS (`outputs/zqm003_date_range_20261217/HASIL_UJI_RANGE_SBX.txt`). Push sandbox-new: ALV 1.224 baris, F01 8.222 baris, readback identik, syntax RC 0, `DWINACTIV = 0`. GUI belum.
