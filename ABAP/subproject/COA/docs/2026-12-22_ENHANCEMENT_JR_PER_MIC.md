# Enhancement fallback JR 20 sequence per MIC (ZQM002/ZQM003)

Status 2026-12-22 14:12: **terpasang di sandbox-new** (F01 8.461 baris, identik dengan patch, syntax RC 0, inaktif 0). Status DEV pada saat pemasangan sandbox-new: 8.289 baris. Status DEV terkini ada di bagian regresi pascadeploy. Setelah pasang, 54 DO sandbox-new dijalankan ulang dengan program live: 49 identik dengan sebelumnya, 3 berubah sesuai rencana (4999, 5002, 461246), 2 tanpa baris COA (4991, 4995). Screenshot GUI sesudah belum diambil. Rollback: `src/jrprev_mic_20261222/ZQMI_COA_F01_sandbox-new_orig.abap`. Perubahan DO 6289 dan 461246 diterima Baginda, [catatan untuk Aisyah](2026-12-22_CATATAN_TESTING_AISYAH_JR_PER_MIC.md).

## Aturan (jawaban Baginda 22 Desember 2026)

1. MIC tidak ada di lot JR asal, atau ada tetapi hasilnya kosong: cari ke JR sebelumnya.
2. Berhenti di JR terdekat yang punya hasil untuk MIC itu, maksimal 20 sequence. Tiap MIC boleh memakai JR acuan berbeda.
3. Rata-rata DO tetap per lot JR asal.
4. Tidak ada hasil sampai 20 sequence: sama seperti sekarang.

Aturan bulan sebelumnya dan tahun terdekat dari `GET_JR_PREV_LOT` tidak berubah.

## Perubahan di ZQMI_COA_F01

| FORM | Perubahan |
|---|---|
| `GET_MIC` | MIC mapping JR yang tidak ada di lot JR dicari lewat `JR_PREV_MIC`. Lot tampil tetap lot JR asal |
| `GET_JR_AVG` | Langkah 2 memakai `JR_PREV_MIC` (sebelumnya satu lot acuan untuk semua MIC) |
| `GET_JR_PREV_LOT`, `JR_PREV_CHECK` | Mode kumpul (`GV_JRCOL`). Perilaku untuk pemanggil lain tidak berubah |
| `JR_PREV_COLLECT` (baru) | Kumpulkan lot 20 sequence dan hasilnya, sekali per batch JR |
| `JR_PREV_MIC` (baru) | Ambil hasil terdekat per MIC, dihitung dari JR asal roll DO |

Padanan MIC lintas material (TTA / non-TTA) untuk MIC yang tidak ada di lot hanya dipakai bila material lot acuan sama dengan material lot JR asal.

File: [diff](../src/jrprev_mic_20261222/jrprev_mic.diff), [patch DEV](../src/jrprev_mic_20261222/ZQMI_COA_F01_dev_patch.abap), [patch sandbox-new](../src/jrprev_mic_20261222/ZQMI_COA_F01_sandbox-new_patch.abap). F01 live DEV dan sandbox-new identik.

## Hasil DO uji

| DO | Sistem | TS MD | TS TD | EL MD | EL TD |
|---|---|---|---|---|---|
| 0085006322 TTA | DEV | 0 → 21.00 | 0 → 23.00 | 0 → 120 | 0 → 110 |
| 0085005002 TTA | sandbox-new | 0 → 21.00 | 0 → 23.00 | 0 → 120 | 0 → 110 |
| 0085006319 non-TTA | DEV | 0 → 11.36 | 0 → 26.83 | 0 → 157 | 0 → 34 |
| 0085004999 non-TTA | sandbox-new | 0 → 11.36 | 0 → 26.83 | 0 → 157 | 0 → 34 |

MIC lain di empat DO ini tidak berubah.

## Regresi (program live vs patch, data dan waktu sama)

- DEV: 27 DO regresi, **25 identik, 2 berubah** (0085006289 dan 0085461246). Replika 0085006317 dan 0085006318 identik.
- sandbox-new: 54 DO. 51 sama, yang berubah hanya 2 DO uji di atas dan 0085461246. DO 0085004991 dan 0085004995 tidak punya baris COA pada kedua versi, jadi tidak menguji apa pun.
- Waktu DO terbesar (6288): 22,4–23,3 detik sebelum, 22,1–22,4 detik sesudah.

### 0085461246: tensile tidak diuji di sebagian JR (kasus sama dengan DO PRD 0085463572)

| Material | MIC | Sebelum | Sesudah |
|---|---|---|---|
| SRGA1I | PAH6TSMD | 0.00 | 11.29 |
| SRGA1I | PAH6TSTD | 0.00 | 28.79 |
| SRGA1I | PAH6ELMD | 0 | 153 |
| SRGA1I | PAH6ELTD | 0 | 34 |
| SREAII | PW18TSMD | 13.50 | 14.06 |
| SREAII | PW18TSTD | 25.24 | 25.69 |
| SREAII | PW18ELMD | 202 | 199 |
| SREAII | PW18ELTD | 84 | 77 |

SREAII: sebelumnya hanya 1 dari 5 JR yang ikut rata-rata, sekarang kelimanya. Delapan nilai ini cocok dengan hitungan mandiri di luar ABAP (`indep.mjs`).

### 0085006289: MIC tidak ada di lot JR (aturan 1)

JR 4 AAB 063 016 (lot 090000000306) hanya punya MIC AAAB*, jadi dulu tidak dihitung. Sekarang nilainya diambil dari JR 15 sampai 19 sequence sebelumnya, lalu dirata-rata dengan JR kedua (lot 040000013897).

| MIC | Limit | Sebelum | Sesudah |
|---|---|---|---|
| PAABTSMD | 11–18 | 15.22 | 13.11 |
| PAABTSTD | 22–35 | 30.44 | 26.72 |
| PAABELMD | 120–240 | 181 | 146 |
| PAABELTD | 30–90 | 66 | 77 |
| PAABSHMD | 3.0–5.0 | 4.00 | **2.50 (di luar limit)** |
| PAABSHTD | 0.0–2.0 | 1.00 | 0.75 |
| PAABHZ00 | 1.5–3.5 | 1.20 | 1.60 |
| PAABG400 | 85–95 | 95 | **110 (di luar limit)** |
| PAABFDNT | 0.20–0.35 | 0.450 | 0.395 |

Lot acuan 040000009149 (4 AAB 053 021, Mei 2013) berisi Gloss 125 dan Shrinkage MD 1. Lot wakil ZQM002 ikut berubah dari 040000013897 ke 090000000306.

## Belum tercakup data uji

- Padanan MIC lintas material pada MIC yang tidak ada di lot.
- JR asal tanpa lot yang memakai lot pengganti, lalu MIC-nya kosong di lot pengganti itu, tepat di batas 20 sequence.
- Tampilan GUI sesudah patch.

## Pengajuan CR

[Draft permintaan CR ke William](../outputs/GLPI_PERMINTAAN_CR_COA_JR_PER_MIC_20261222.html) sudah disimpan di Outlook Drafts pada thread “RE: Type film SOX-13”, termasuk riwayat teks email dan skenario validasi Aisyah. Satu objek transport `R3TR PROG ZQMI_COA_F01`, package `ZTRD`. CR sebelumnya `TRDK925089` berstatus Released di DEV, terverifikasi di QA dan PRD, serta tercatat pada [GLPI #20558](https://itsm.trst.co.id/front/ticket.form.php?id=20558). Permintaan belum dikirim. Uji Functional DO 0085461246 dan 0085006289 menunggu patch di DEV.

Penerima final sesuai arahan Baginda: To William, CC Siti Aisyah, Budi, dan SAP-ABAP. Gunakan [HTML final](../outputs/GLPI_PERMINTAAN_CR_COA_JR_PER_MIC_20261222.html) karena draft Outlook awal masih memakai CC lama. Email “[TES] RE: Type film SOX-13” terkirim hanya ke Baginda, dan Inbox mengonfirmasi nomor DO, riwayat thread, serta header balasan. Pengiriman final menunggu persetujuan.

Pada 2026-12-22 14:30 WIB, [permintaan final](../outputs/GLPI_PERMINTAAN_CR_COA_JR_PER_MIC_20261222.html) terkirim kepada William dengan CC Aisyah, Budi, dan SAP-ABAP. Email fokus pada nomor CR dan task untuk include ZQMI_COA_F01. Salinan CC di Inbox memverifikasi penerima, riwayat teks, dan header balasan. Message-ID: `<db3f15ea-9b9d-4379-a551-8ea26147cd7e@mcp-email.invalid>`. Detail uji untuk Aisyah ada di [catatan testing](2026-12-22_CATATAN_TESTING_AISYAH_JR_PER_MIC.md).

## Regresi DEV pascadeploy

2026-12-22 14:40 WIB. DEV AIX TRD client 130. F01 aktif cocok baris demi baris dengan kandidat 8.461 baris. [CR TRDK925145, Issue 26080-01, GLPI #20699](https://itsm.trst.co.id/front/ticket.form.php?id=20699).

| Cakupan | DO | Identik dengan before | Perubahan yang diharapkan |
|---|---:|---:|---|
| Regresi lama | 27 | 25 | 0085006289 dan 0085461246 |
| Replika tambahan | 2 | 2 | — |
| Target TTA / non-TTA | 2 | 0 | 0085006322 dan 0085006319 |

Harness in-memory memanggil GET_DATA dan RPT_BUILD menggunakan include aktif. Semua 31 DO menghasilkan data dan selesai tanpa error. 339 baris ZQM002 dan 33.695 baris ZQM003. Seluruh output per DO identik dengan kandidat patch. SAP GUI dan cetak aktual belum diuji pada sesi ini. Tidak ada perubahan program atau data SAP pada pengujian ini. [CSV pembanding](../outputs/regresi_after_jr_per_mic_dev_20261222/compare.csv) dan [log eksekusi](../outputs/regresi_after_jr_per_mic_dev_20261222/run.log).

[Email validasi](../outputs/EMAIL_VALIDASI_AISYAH_COA_JR_PER_MIC_20261222.html) dikirim ke Siti Aisyah dengan subjek RE: Type film SOX-13, melalui email jawaban William. Message-ID `<4ae3f096-a8af-4449-948f-c3bf40f23077@mcp-email.invalid>`. Gateway mengonfirmasi SENT. Salinan tes di Inbox cocok dengan thread, riwayat, dan isi. Salinan final tidak ditemukan di Sent Items melalui gateway. Aisyah diminta memvalidasi nilai dan lot acuan, khususnya yang di luar limit.

## Regresi ulang DEV (2026-12-22 14:55 WIB)

F01 aktif = patch; TOP, F02, ALV tidak berubah. 31 DO (339 baris ZQM002, 33.695 baris ZQM003). Regresi 27 DO: 25 identik di kedua tcode, 0085006289 (9 MIC / 36 baris ZQM003) dan 0085461246 (8 MIC / 112 baris) berubah sesuai aturan. Seluruh output 31 DO sama dengan regresi pascadeploy sebelumnya. Nilai akhir ZQM003 = ZQM002 di semua baris. [CSV](../outputs/regresi_ulang_dev_20261222/compare.csv).

SAP GUI PCR :121: ZQM002 dan ZQM003 untuk 0085006319, 0085006322, 0085006289, 0085461246 cocok dengan harness pada baris yang tampil di [screenshot](../outputs/regresi_ulang_dev_20261222/gui/). ZQM003 0085461246 hanya bagian SRGA1I yang tampil. Save, Print, dan Export tidak dijalankan.

## Status import PRD TRDK925145

2026-12-23 15:02 WIB. Pemeriksaan SAP PRD AIX (PRT client 999) untuk [GLPI #20699](https://itsm.trst.co.id/front/ticket.form.php?id=20699). Belum terimpor. TPALOG dan E070 kosong untuk CR ini. ZQMI_COA_F01 dan ZMAP_COA_MIC masih berbeda dari QA. DWINACTIV kosong untuk kedua objek. 0 write SAP.

| Objek | Baris PRD | Baris QA |
|---|---:|---:|
| ZQMI_COA_F01 | 8289 | 8476 |
| ZMAP_COA_MIC | 7605 | 7745 |

2026-12-23 15:27 WIB, cek ulang. Belum masuk PRD. TPALOG kosong. Source ZQMI_COA_F01 dan ZMAP_COA_MIC masih berbeda dari QA. DWINACTIV kosong. 0 write SAP. Jumlah baris kedua objek masih sama dengan pengecekan sebelumnya.

2026-12-23 16:25 WIB, cek ulang. Belum masuk PRD. TPALOG kosong untuk TRDK925145. Source aktif masih versi lama: ZQMI_COA_F01 8.289 vs QA 8.476, ZMAP_COA_MIC 7.605 vs QA 7.745. 0 write SAP.

2026-12-23 16:34 WIB, cek ulang. Belum masuk PRD. TPALOG kosong untuk CR ini. ZQMI_COA_F01 dan ZMAP_COA_MIC di PRD masih versi lama. 0 write SAP.

2026-12-23 16:37 WIB, verifikasi pascaimport. Import berhasil. TPALOG mencatat 2026-12-23 16:28:07, TARSYSTEM TRP, client 999, step I, RC 0000. Source ZQMI_COA_F01 dan ZMAP_COA_MIC di Production AIX identik dengan QA. DWINACTIV kosong untuk kedua objek. 0 write SAP. ZQMI_COA_F01 8.476 baris dan ZMAP_COA_MIC 7.745 baris di kedua sistem.
