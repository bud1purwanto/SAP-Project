# Knowledge Base & Baseline Skenario Testing COA (Certificate of Analysis)

Dokumen ini merupakan referensi resmi (*Golden Knowledge Base*) skenario pengujian Program Cetak COA (`ZQMI_COA` / `ZQMI_COA_F01` / `ZQM002`). Ada **dua set skenario** yang nomornya sama-sama dimulai dari `QM01`, jadi selalu tulis dengan prefix set-nya:

| Set | Prefix | Isi | Sumber Excel |
| :--- | :--- | :--- | :--- |
| **Skenario Lama (Baseline)** | `L-QM01` – `L-QM15` | Basefilm/Converting normal, change grade, secondary slitting, join, multi-DO, edit value | `docs/SKENARIO/SEMUA SKENARIO LAMA SEBELUM + MULTI LEVEL.xlsm` (asal: *Copy of Scenario Test COA v3.xlsm*) |
| **Skenario Baru Multi-Level** | `ML-QM01` – `ML-QM04` | Alias, multi-alias, produksi 4 tahap, outsource base film | `docs/SKENARIO/SKENARIO BARU CONVERTING LEVEL MUTLI.xlsm` (versi terbaru user punya sheet `QM04` & `QM04 all (2)`; file di repo masih versi lama tanpa sheet QM04) |

Setiap pembaruan kode ABAP COA **wajib** dibandingkan dengan **semua** skenario di bawah (lihat **BAGIAN 0**) agar **Zero Regression** pada skenario lama dan akurat pada skenario baru.

---

## 📌 BAGIAN 0: Peta Skenario → DO → Baseline (Checklist Regresi)

### 0.1 Daftar DO uji lengkap

| Skenario | Judul singkat | DO (DEV) | Material | Baseline nilai | Status data |
| :--- | :--- | :---: | :---: | :--- | :--- |
| L-QM01 | BF normal, 1 JR sama dalam 1 DO | `0085006234` | SRCADI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM02 | BF normal, beda JR dalam 1 DO | `0085006235` | SRAABI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM03 | Conv normal, 1 JR Conv sama dalam 1 DO | `0085006240` | SRGIDI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM04 | Conv normal, beda JR Conv dalam 1 DO | `0085006241` | SREWEI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM05 | SR BF inspeksi dulu → change grade | `0085006242` | SRVC2I | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM06 | SR BF change grade dulu → inspeksi | `0085006242` | SRVC2I | Golden file + data_inspeksi | ✅ Lengkap (DO sama dengan L-QM05) |
| L-QM07 | SR Conv inspeksi dulu → change grade | `0085006243` | SREASI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM08 | SR Conv change grade dulu → inspeksi | `0085006243` | SREASI | Golden file + data_inspeksi | ✅ Lengkap (DO sama dengan L-QM07) |
| L-QM09 | SR BF di secondary slitting | `0085006244` | SRAABI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM10 | SR Conv di secondary slitting | `0085006245` | SRGJBI | Golden file + data_inspeksi | ✅ Lengkap |
| L-QM11 | Join 2 input JR (1 DO 1 JR) + **mapping khusus customer** ATLANTIC BIRURAYA, PT. (`1141000026`) | `0085006270` | SRAABI | Golden file + data_inspeksi | ✅ 12 MIC cocok dengan ALV user; urutan ikut `SEQ_NO` mapping customer |
| L-QM12 | Join 2 JR (1 DO 2 JR), cari inspeksi seq ≥ 20 | `0085006271` | SRAABI | Golden file + data_inspeksi | ✅ 11 MIC cocok; MVTR/O2TR diabaikan (mapping diubah Aisyah saat testing) |
| L-QM13 | 1 DO 3 JR beda line | `0085006272` | SREASI | Golden file + data_inspeksi | ✅ 10 MIC cocok dengan ALV user (item 20) |
| L-QM14 | Banyak DO sekali cetak | Semua DO di tabel ini | — | Hasil per DO = hasil saat dicetak sendiri | ✅ Diuji lewat run suite (1 sesi RFC per DO) dan ALV multi-DO |
| L-QM15 | Ubah value di Print Certificate | `0085006234` (`ZLOG_COA`, `PCADELMD = 75`) | SRCADI | Nilai editan tidak tertimpa saat print | ⚠️ Uji manual di layar |
| **ML-QM01** | Alias, 1 DO 1 alias (Customer Export) | `0085006276` | SRACBI | Golden file (§0.3) | ✅ Lengkap |
| **ML-QM02** | 1 DO lebih dari 1 alias (Customer Export) | `0085006277` | SRACBI | Golden file (§0.3) | ✅ Lengkap |
| **ML-QM03** (A/B/C) | Produksi 4 tahap BF → Coat → Metz → Coat (juga contoh **tanpa alias**) | `0085006278` | SRGLBI | Golden file + BAGIAN 1 | ✅ Lengkap |
| **ML-QM04** | Outsource base film SR*X (tanpa JR BF di SAP) | `0085006279` | SREC7I | Golden file + §0.3 | ✅ Lengkap (baseline = hasil program DEV 11 Nov) |
| **AL-STRUKTUR** | Alias 2 material (SRAABI + SRABDI) → PLE-22 / SRAACI, value 0 | `0085006280` | SRAABI, SRABDI | §0.6.2 | ✅ Struktur saja (lot JR tanpa hasil, JR punya Z03) |
| **AL-MIXED** | Alias + tanpa alias dalam 1 grup → fallback as-is | `0085006281` | SRAABI | §0.6.2 | ✅ Sama dengan before alias |
| **AL-VALUE1** | Alias 1 material, 3 roll / 3 JR, value asli | `0085006282` | SRAABI | §0.6.2 | ✅ 9/9 = rata-rata manual QAMR |
| **AL-VALUE2** | Alias 2 material (SRAABI + SRAAAI), value asli | `0085006284` | SRAABI, SRAAAI | §0.6.2 | ✅ 9/9 = rata-rata manual QAMR |
| **TTA-OUTSOURCE** | Outsource TTA (batch 9* + Z3): base film dari lot TTA lewat vendor batch | `0085006285` | SRCBUX | §0.6.2 | ✅ 10/10 = lot JR TTA, SR Base Film 0 |
| **TTA-CONVERTING** | SRCBUX TTA (9*, Z3) sebagai SR Base Film, jadi input JR converting, lalu SR converting, lalu DO | `0085006286` | SREYAI | §0.6.2 | ✅ 10/10 = lot JR TTA `040000015885` (patch converting; sandbox-new dan DEV 18 Nov, terverifikasi) |
| **JR-NOLOT** | JR tanpa lot inspeksi sama sekali → ambil lot sequence sebelumnya (bulan sama) | `0085003759` (data lama DEV, 2016) | SRAAAI | §0.6.2 + `outputs/test_data_jrnolot_20261127/MT_jrnolot_existing.txt` | ✅ JR `5 AAA 076 002` (batch `0000353010`, tanpa lot) → lot `040000009481` (`5 AAA 076 001`), 10/10 = QAMR. Program lama: semua 0 |
| **JR-NOLOT-1MIC** | JR tanpa lot → lot sebelumnya hanya punya hasil 1 MIC di luar mapping | `0085003757` (data lama DEV, 2016) | SRAAAI | §0.6.2 + `outputs/test_data_jrnolot_20261127/MT_jrnolot_existing.txt` | ✅ JR `5 AAA 066 010` (batch `0000352995`) → lot `040000009460` (`5 AAA 066 002`, hasil hanya PAAATH00). Pencarian berhenti di lot ini, nilai COA tetap 0 |
| **AL-BASEFILM (MZOB-18)** | Alias roll converting beda material (SRE1AI, ZZALIAS `MZOB-18` → SREAII), MIC base film `PW18*` hanya ada di mapping, tidak di plan SR/JR converting. Replika persis DO PRD (nomor DO/SO/batch/lot sama PRD), customer PRIMAPLAS | `0085461246` (sandbox-new + DEV) | SRGA1I, SREAII, SRE1AI | §0.6.2 + `outputs/test_data_mzob18_20261216/` | ⚠️ As-is (= PRD): 3 kelompok, 7 MIC `PW18*` NONE → SRE1AI tidak tergabung. Usulan fix `ALIAS_TRANSLATE_GROUP` (cek `ZMAP_COA` material batch, HOW=`MAP`) → 2 kelompok; simulasi pool DEV 17 Des; **sandbox-new 17 Des** (dipasang ulang setelah review user, tanpa commit ABAP Git; readback identik, live GET_DATA = 2 kelompok = simulasi). **DEV 17 Des (deploy user)**: regresi live 25 DO, 23 DO standar identik, DO ini = simulasi |
| **PERF-DO-BESAR** | DO besar untuk uji performa ZQM002 + Batch List XLSX (2.300 batch, 7 kolom EXP-G, material SRA9JI + SRAAAI, 3 item) | `0085006288` | SRA9JI, SRAAAI | §0.5 riwayat 30 Nov (GET_DATA) + `outputs/baseline_batchlist_skenario_dev_20261204/raw/0085006288.json` (isi Batch List) | ✅ GET_DATA DEV ±17,5 dtk + siapkan Batch List ±1,2 dtk (4 Des). Batch List XLSX versi lama ±121.900 round trip OLE (>7 menit, laporan Aisyah); patch `NO FLUSH` (sandbox-new 4 Des) = 20 round trip, emulasi sel 0 beda (`outputs/regresi_blfast_20261204/`). Waktu Excel riil belum diukur (perlu SAP GUI Windows) |

> Tabel ini dipetakan lewat batch: sheet `ML-QM01`/`ML-QM02` di Excel memakai batch BF `0000406862`–`0000406919`, sesuai dengan DO 76/77 (SR `0000406885`). Sheet `ML-QM03` memakai batch `0000406686`–`0000406852`, yaitu silsilah DO 78. Di Excel sendiri tidak tertulis nomor DO-nya.
>
> Baris **AL-*** adalah data uji alias buatan Claude di DEV (bukan dari Excel user). Log data dan rollback: `docs/DATA_UJI_ALIAS_DEV_20261113.md`.

### 0.2 Golden baseline file

- **Acuan aktif (16 Nov 2026)**: §0.6 + [`outputs/MT_20261116_before_alias.txt`](../outputs/MT_20261116_before_alias.txt) (ZQM002) dan [`outputs/ALV_20261116_before_alias.txt`](../outputs/ALV_20261116_before_alias.txt) (ZQM003). Golden lama di bawah disimpan untuk riwayat.
- **Run lengkap terbaru (17 Nov 2026, program DEV alias_v2 + kolom Material alias)**: [`outputs/MT_20261117_regresi_all.txt`](../outputs/MT_20261117_regresi_all.txt), 19 DO (15 skenario + AL-*), ZQM002 + EXEC + ZQM003. Identik dengan acuan per DO (lihat §0.5).
- **Golden lama — hasil program (semua DO)**: [`outputs/MT_qm04_C_fix.txt`](../outputs/MT_qm04_C_fix.txt) (19 Okt 2026). Format per baris: `|VBELN|MATNR|CHK|NUM|MIC|NILAI|INSLOT`.
  - File ini dipilih, bukan `MT_v2_DU.txt` (17 Okt). Di `MT_v2_DU.txt`, DO 43 `PEASFDUZ` bernilai `0.543`, padahal `data_inspeksi` menyebut `-` (belum diisi, jadi seharusnya `0.000`).
- **Nilai inspeksi SAP (screenshot)**: [`docs/data_inspeksi_sap_gabungan.md`](data_inspeksi_sap_gabungan.md) untuk DO 34 sampai 72. DO 76–79 **tidak** ada di sini.
- **Urutan MIC (SEQ_NO)**: [`outputs/seq_check_20261103/ALV_fix.txt`](../outputs/seq_check_20261103/ALV_fix.txt) (fix ZQM003, 3 Nov 2026).
  - Golden file Oktober masih berisi `NUM = 999` untuk DO lama. Kolom `NUM` untuk DO tersebut **jangan** dianggap regresi jika berubah mengikuti `SEQ_NO` mapping.

### 0.3 Nilai baseline skenario baru (dari golden file)

**ML-QM01: DO `0085006276` (SRACBI, alias `HSB-18`)**. Lot JR `040000021076`, lot SR `050000014308`:

| SEQ | MIC | Nilai | | SEQ | MIC | Nilai |
| :-: | :--- | ---: | - | :-: | :--- | ---: |
| 1 | PACBTH00 | 17.95 | | 8 | SACBHZ00 | 2.21 |
| 2 | PACBTSMD | 14.51 | | 9 | SACBG400 | 88 |
| 3 | PACBTSTD | 28.15 | | 10 | SACBSIIN | 111 |
| 4 | PACBELMD | 160 | | 11 | SACBSIOT | 110 |
| 5 | PACBELTD | 49 | | 12 | PACBSSIN | 294 |
| 6 | SACBSHMD | 4.84 | | 13 | PACBSSOT | 267 |
| 7 | SACBSHTD | 7.01 | | 14 | SACBFDIN | 0.265 |

**ML-QM02: DO `0085006277` (SRACBI, alias per batch `HSS-18` × 12 roll dan `HSP-18` × 6 roll)**. Lot JR `040000021077`, lot SR `050000014311`:

| SEQ | MIC | Nilai | | SEQ | MIC | Nilai |
| :-: | :--- | ---: | - | :-: | :--- | ---: |
| 1 | PACBTH00 | 17.87 | | 8 | SACBHZ00 | 1.72 |
| 2 | PACBTSMD | 15.81 | | 9 | SACBG400 | 91 |
| 3 | PACBTSTD | 25.75 | | 10 | SACBSIIN | 108 |
| 4 | PACBELMD | 185 | | 11 | SACBSIOT | 107 |
| 5 | PACBELTD | 56 | | 12 | PACBSSIN | 294 |
| 6 | SACBSHMD | 6.93 | | 13 | PACBSSOT | 267 |
| 7 | SACBSHTD | 8.83 | | 14 | SACBFDIN | 0.275 |

- Header sertifikat memakai alias batch pertama yang terisi. Batch List menampilkan alias per batch. Untuk Export, Product Name bisa diubah di pop-up header.

**ML-QM03: DO `0085006278` (SRGLBI, tanpa alias, Product Name = `MB51-50`)**:

| SEQ | MIC | Nilai | Lot | Tahap |
| :-: | :--- | ---: | :---: | :--- |
| 1–4 | PAH8TSMD / PAH8TSTD / PAH8ELMD / PAH8ELTD | 0.00 / 0.00 / 0 / 0 | `040000021013` | 1 · JR BF `JRAH8I` |
| 5–6 | PGLASHMD / PGLASHTD | 2.62 / 0.34 | `040000021042` | 3 · JR Metz `JRGLAI` |
| 7–8 | SGLASTCD / SGLASTMZ | 42 / 52 | `050000014297` | 3 · SR Metz `SRGLAI` |
| 9 | PGLAG6CD | 636 | `040000021042` | 3 · JR Metz `JRGLAI` |
| 10 | PGLBOD00 | 2.38 (Excel: 2.378) | `040000021052` | 4 · JR Coat `JRGLBI` |

- Nilai per batch di Batch List (mis. `0000406850`: OD `2.41`, ST `41/51`) memang berbeda dengan rata-rata DO. Itu **bukan** regresi.

**ML-QM04: DO `0085006279` (SREC7I, outsource base film)**. Mapping: SR Conv, JR Conv, SR BF (tidak ada JR BF). JR Conv `0000407183` (`JREC7I`). SR BF outsource `SRVLCX` `0000407171`–`0000407174`. Product Name `MZUBD-18`.

| SEQ | Item | MIC | Deskripsi | Lower | Upper | Out Limit (ALV) | ALV user (sebelum input hasil) | **Baseline (program DEV 11-11)** | Lot (harness) |
| :-: | :-: | :--- | :--- | ---: | ---: | :-: | ---: | ---: | :---: |
| 1 | 10 | SVLCTSMD | Tensile Strength MD | 12.00 | 0.00 | X | 16.15 | 16.15 | `050000014331` |
| 2 | 10 | SVLCTSTD | Tensile Strength TD | 22.00 | 0.00 | X | 24.17 | 24.17 | `050000014331` |
| 3 | 10 | SVLCELMD | Elongation MD | 0 | 300 | | 237 | 237 | `050000014331` |
| 4 | 10 | SVLCELTD | Elongation TD | 0 | 80 | | 73 | 73 | `050000014331` |
| 5 | 10 | SVLCSHMD | Shrinkage MD | 0.00 | 5.00 | | 0.00 | 0.00 | `050000014331` |
| 6 | 10 | SVLCSHTD | Shrinkage TD | 0.00 | 4.00 | | 0.00 | 0.00 | `050000014331` |
| 7 | 20 | SEC7STCD | Surface Tension Corona side | 38 | 42 | | 39 | 39 | `050000014339` |
| 8 | 20 | PEC7FDCD | COF Corona Side Dyn | 0.300 | 0.800 | | 0.540 | 0.540 | `040000021127` |
| 9 | 20 | SEC7MVTR | MVTR | 0.05 | 0.15 | X | 0.00 | **0.07** | `050000014339` |
| 10 | 20 | SEC7O2TR | O2TR | 0.05 | 0.15 | X | 0.00 | **0.07** | `050000014339` |

Catatan ML-QM04 (perlu dikonfirmasi):
- **MVTR / O2TR: baseline = `0.07` (ikut program, disepakati user 2026-11-11).** Hasil barrier diinput oleh **TRST-AISYAH** pada 05.11.2026, untuk lot SREC7I `050000014335`–`…339`, dan tidak pernah diubah. Screenshot ALV `0.00` / X diambil sebelum hasil itu diinput. `ZLOG_COA` DO 79 kosong.
  - Catatan teknis (tidak dianggap bug): `0.07` = nilai lot `…339` ÷ 2. Rata-rata sederhana lot item 20 akan ≈ 0.11 / 0.12. Kalau suatu saat program berubah dan nilai ini ikut berubah, laporkan sebagai **BERUBAH**.
  - Batch DO: item 10 = `0000407199`–`…202`, item 20 = `0000407207`–`…212`. Lot SR BF outsource `050000014330`–`…333` = batch `0000407171`–`…174` (SRVLCX).
- **Tensile MD/TD bertanda Out Limit `X`** padahal nilainya ≥ lower. Penyebabnya upper limit `0.00` di mapping. Perlu dipastikan apakah upper `0` berarti "tanpa batas atas" (jadi flag ini salah) atau mapping-nya yang belum diisi.
- Lot di harness (`050000014331`, `040000021127`) berbeda dengan slide flow internal (`050000014330`, `040000021124`). Penyebabnya, program memilih lot SR/JR saudara. Pastikan lot mana yang benar sesuai Excel.

**Catatan L-QM11 – L-QM13 (dari screenshot ALV DEV, sheet `QM11-85006270`, `QM12-85006271`, `QM13-85006272`)**
- **L-QM11 (DO 70)**: memakai **mapping khusus customer** ATLANTIC BIRURAYA, PT. (`1141000026`) di ZQM001, dengan Mapping for Get Insp. = `JR Base Film` dan Sequence 1..n. Urutan tampil di ALV: TH00, TSMD, TSTD, ELMD, ELTD, SHMD, SHTD, HZ00, G400, STTR, FDNT, FDTR. Out Limit `X`: Thickness 22.40 (> 20.60) dan Gloss 89 (< 90).
- **L-QM12 (DO 71)**: ALV user hanya menampilkan 11 MIC, sedangkan golden file punya 13 MIC (ada `SAABMVTR 0.58` dan `SAABO2TR 69.50`, lot `050000014265`). **Diabaikan (keputusan user 2026-11-11):** penyebabnya mapping diubah oleh Aisyah saat testing (terlacak 16 Nov: mapping customer 1141100304 untuk SRAABI di-flag DELETION 05.11.2026, sehingga DO 71 memakai mapping umum yang tidak punya MVTR/O2TR, lihat §0.6.1). Jika `SAABMVTR`/`SAABO2TR` muncul atau hilang di hasil regresi DO 71, jangan dilaporkan sebagai REGRESI. Cukup dicatat sebagai "efek mapping testing".
- **L-QM13 (DO 72, item 20)**: Out Limit `X` pada TSMD, TSTD, ELMD, ELTD, SHMD, SHTD. Ini memang nilai lot `040000020690` (out of spec), bukan bug.
- Tab **`QM16`** dan **`QM17`** di Excel: **di-skip** dulu (keputusan user 2026-11-11), tidak termasuk regresi.

### 0.4 Prosedur wajib saat ada perubahan kode COA

1. Ambil ulang source DEV AIX terbaru. Uji patch lewat **subroutine pool** (`tests/mt_pool_*.abap` + `tests/mt_harness_final.abap`), tanpa mengubah program asli.
2. Jalankan suite untuk **semua DO** di §0.1 (satu sesi RFC per DO):
   ```bash
   DOS="0085006234 0085006235 0085006240 0085006241 0085006242 0085006243 0085006244 0085006245 0085006270 0085006271 0085006272 0085006276 0085006277 0085006278 0085006279" node scripts/mt_run_suite.mjs tests/mt_harness_final.abap outputs/MT_<tgl>_<nama>.txt "Development AIX"
   ```
3. Bandingkan hasilnya:
   - dengan acuan aktif: `diff outputs/MT_20261116_before_alias.txt outputs/MT_<tgl>_<nama>.txt` (harus 0 selisih untuk 15 DO skenario), lalu cek nilai/MIC/lot per skenario di §0.6. ZQM003: `diff outputs/ALV_20261116_before_alias.txt outputs/ALV_<tgl>_<nama>.txt`
   - dengan nilai SAP: `python3 scripts/mt_compare_expected.py outputs/MT_<tgl>_<nama>.txt`
   - untuk ML-QM01–03, cocokkan dengan tabel §0.3
4. Laporkan per skenario (L-QM01…L-QM15, ML-QM01…ML-QM04) dengan status **SAMA / BERUBAH (disengaja) / REGRESI**. Setiap perbedaan harus disertai alasannya.
5. Kalau perubahan memang disengaja dan sudah disetujui, perbarui acuan (§0.6 + file acuan aktif), lalu catat tanggalnya di §0.5. Kalau selisih berasal dari data (mapping/ZLOG/hasil inspeksi diubah tim functional), catat nilai sebelum dan sesudah, siapa, dan kapan di §0.6.1 dan tabel §0.6.2.

### 0.5 Riwayat baseline

| Tanggal | Perubahan | Dampak ke baseline |
| :--- | :--- | :--- |
| 2026-10-16 | Multi-level dynamic genealogy (DO 78) | Tambah ML-QM03 |
| 2026-10-19 | Fix QM04/QM07 (`MT_qm04_C_fix.txt`) | Jadi golden file |
| 2026-11-03/04 | ZQM003 urutan `SEQ_NO` + DO-or-date (pushed sandbox-new) | Kolom `NUM` mengikuti `SEQ_NO`; acuan `seq_check_20261103/ALV_fix.txt` |
| 2026-11-11 | L-QM11/12/13 = DO 70/71/72 (dari sheet Excel user) | Tidak ada perubahan nilai |
| 2026-11-11 | Peta dua set skenario (L-QM vs ML-QM) + DO 76–79; ML-QM04 = outsource DO 79 | Baseline DO 79 (`outputs/MT_ml_qm04_do79_dev_20261111.txt`) ditambahkan ke golden file `MT_qm04_C_fix.txt`; MVTR/O2TR = 0.07 ikut program (hasil input TRST-AISYAH 05.11.2026) |
| 2026-11-16 | Regresi "before" alias (program tidak diubah), laporan `docs/REGRESI_BEFORE_ALIAS_20261116.md` | Tidak ada regresi program. DO 34/35/42/44/45/72 BERUBAH karena data DEV diubah TRST-AISYAH (mapping 02 & 05 Nov, ZLOG 05 & 09 Nov). Acuan baru §0.6 (nilai asli + override + log mapping), golden aktif = `MT_20261116_before_alias.txt`. Temuan: ZQM003 DO 77 SI 106 vs ZQM002 108/107 |
| 2026-11-16 | Patch alias tanpa limit (harness DEV, belum push), laporan `docs/IMPLEMENTASI_ALIAS_HARNESS_20261116.md` | 15 DO skenario + DO 6281: ZQM002, ZQM003, EXEC **0 selisih** vs program asli. DO 6280 berubah sesuai tujuan (COA alias PLE-22). Nilai jalur alias (paksa HSS-18, DO 76/77) 14/14 = §0.3 |
| 2026-11-16 | Fix ZQM003 = nilai print ZQM002, deploy user ke DEV (`docs/FIX_ZQM003_NILAI_20261116.md`) | ZQM003 DO 77/78: 5 nilai berubah = print (§0.6.3), 14 baris format nol. ZQM002/EXEC 0 selisih |
| 2026-11-16 | Alias_v2 (alias di atas fix ZQM003), deploy user ke DEV (`docs/IMPLEMENTASI_ALIAS_HARNESS_20261116.md` §9–10) | 15 DO skenario + DO 6281 **0 selisih**; DO 6280 jadi COA alias PLE-22 |
| 2026-11-17 | Kolom Material ZQM002 = material alias untuk baris alias, deploy user ke DEV (`docs/BLUEPRINT_ALIAS_MAPPING_ZQM002.md` §11) | Hanya tampilan layar + Export; 17 DO 0 selisih |
| 2026-11-17 | **Rollback DEV AIX ke fix ZQM003 tanpa alias** (perintah eksplisit user: alias belum pasti, uji di sandbox-new dulu). Push backup `*_backup_before_alias_v2_20261116.abap`; backup sebelum rollback `outputs/ZQMI_COA_*_Development AIX_backup_before_rollback_alias_20261117.abap`. Sandbox-new tetap alias | Regresi `outputs/MT_20261117_dev_rollback_alias.txt`: 15 DO skenario + DO 6280/6281 **0 selisih** vs `MT_20261116_dev_after_zqm003fix.txt` (DO 6280 kembali STOP). DO 6282/6284 tanpa alias: lihat §0.6.2 |
| 2026-11-17 | **Logika outsource TTA** (`docs/RANCANGAN_PROGRAM_TTA_OUTSOURCE.md` §8), deploy user ke DEV; program DEV apa adanya 20 DO `outputs/MT_20261117_dev_after_tta.txt`, `outputs/LIMIT_20261117_dev_after_tta.txt` | 15 DO skenario + 4 DO AL-*: value dan limit **0 selisih** vs DEV sebelum TTA; limit 178 baris = acuan 16 Nov; ZQM003 limit = ZQM002. DO 6285 10/10. Identik dengan harness TTA |
| 2026-11-17 | Kolom Material ZQM002 kembali material asli (sandbox, lalu ikut deploy) | Hanya tampilan |
| 2026-11-17 | **User deploy versi sandbox (alias + kolom Material + Opsi D) ke DEV AIX**; source DEV dicek identik (TOP 470, F01 5586, F02 1169, ALV 399); program DEV apa adanya 19 DO `outputs/MT_20261117_dev_after_limitD.txt`, `outputs/LIMIT_20261117_dev_after_limitD.txt` | **Identik** dengan live test (value, lot, EXEC, ZQM003, limit) → sama dengan data testing §0.6 dan tabel AL-*. Tanpa error/dump |
| 2026-11-18 | **Patch converting TTA** (`docs/RANCANGAN_PROGRAM_TTA_OUTSOURCE.md` §9), push sandbox-new (TOP 486, F01 5923, syntax check RC 0, readback identik); harness DEV `outputs/MT_20261118_tta_conv.txt`, `outputs/LIMIT_20261118_tta_conv.txt` | 20 DO lama: value dan limit **0 selisih** vs `MT_20261117_dev_after_tta.txt`. DO 6286 (baru) value 10/10 = lot JR TTA. DEV belum memuat patch (deploy oleh user) |
| 2026-11-18 | **TTA ikut ZEQM015: sambungan batch vendor lewat MSEG 601** (`docs/RANCANGAN_PROGRAM_TTA_OUTSOURCE.md` §9.4), push sandbox-new (F01 5924); `outputs/MT_20261118_tta_601.txt`, `outputs/LIMIT_20261118_tta_601.txt` | 21 DO value dan limit **0 selisih** vs `MT_20261118_tta_conv.txt`; DO 6285 dan 6286 10/10. DEV memuat versi converting sebelum 601 |
| 2026-11-18 | **TTA_TRACE sama penuh dengan ZEQM015** (GR 101 sah, MILL_OC, semua komponen 261, 601 dan 543; `docs/RANCANGAN_PROGRAM_TTA_OUTSOURCE.md` §9.5), push sandbox-new (F01 6042); `outputs/MT_20261118_tta_543.txt`, `outputs/LIMIT_20261118_tta_543.txt` | 21 DO value dan limit **0 selisih**; DO 6285 dan 6286 10/10. Cabang 543 diuji pada dokumen subcontract DEV `5000043037` |
| 2026-11-18 | **User deploy versi ZEQM015 ke DEV AIX** (TOP 486, F01 6042, identik dengan `tests/tta`); program DEV apa adanya 21 DO `outputs/MT_20261118_dev_after_543.txt`, `outputs/LIMIT_20261118_dev_after_543.txt` | 20 DO lama value dan limit **0 selisih** vs DEV 17 Nov; identik dengan harness; DO 6285 dan 6286 10/10. Tanpa error/dump |
| 2026-11-19 | **Fix tombol Print COA**: pengecekan MIC kosong/0 dan di luar limit (`ZQMI_COA_F02`, WHEN 'PRNT') hanya memeriksa baris yang dicentang (`CHK = 'X'`), sama dengan `F_PRINT`. Sebelumnya baris yang tidak dicentang tetap memblok cetak (kasus DO 0085006285/86, PCADSTNT/PEYASTNT bernilai 0). Patch `tests/printchk/ZQMI_COA_F02.abap`, push sandbox-new (1165 baris, syntax check RC 0, readback identik); logika loop diuji di sandbox (baris 0 tidak dicentang: lama blok, baru lolos; dicentang: tetap blok). **Belum di DEV**, deploy oleh user; belum diuji di layar Print COA |
| 2026-11-25 | **Batch List hanya Excel** (keputusan functional): `F_PRINT` tidak lagi memanggil smartform `ZQMF_COA_BATCH` (blok cari FM dan blok cetak lampiran dihapus, deklarasi `LV_BATCH_FM` dihapus). Excel (`BATLIST`, `DOWNLOAD_BATCH_LIST_XLSX`) tidak berubah. Patch `tests/batchxls/ZQMI_COA_F01.abap`, push sandbox-new (5993 baris, syntax check RC 0, readback identik). Regresi 21 DO harness: ZQM002, EXEC, ZQM003 **identik** dengan DEV as-is (`outputs/test_batchxls_20261125/`). Catatan: fix Print COA 19 Nov sudah di DEV (deploy user). **Sudah di DEV** (deploy user, terverifikasi fetch 25 Nov: DEV F01 = patch batchxls); cetak spool belum diuji |
| 2026-11-25 | **Message arahkan ke Tim QA**: 6 teks message diganti agar user menghubungi Tim QA (mapping ZMAP_COA kosong, MIC belum di-record, value di luar limit, MIC campur kualitatif/kuantitatif, kolom Batch List belum diatur, kolom Batch List > 14). Hanya teks, logika tidak berubah. Patch `tests/qamsg/ZQMI_COA_F01.abap` + `ZQMI_COA_F02.abap` (di atas batchxls + printchk), push sandbox-new (RC 0, readback identik). Regresi 21 DO (basis DEV 25 Nov, `dev_25nov_b`): 0 GENERR, ZQM002/EXEC/ZQM003 **identik** dengan DEV as-is dan dengan hasil batchxls (`outputs/test_qamsg_20261125/`). **Belum di DEV** |
| 2026-11-26 | **Ikon merah Out Limit (screen 0200)**: kolom Out Limit di layar Print COA kini menampilkan ikon `ICON_LED_RED` bila value di luar Lower/Upper Limit (sebelumnya hanya `X`). TOP: `TYPE-POOLS ICON` + field `IT_DETAIL-OUT_ICON`. F02: module PBO `TDETAIL_SET_ICON` (isi ikon dari `RANGE_FLAG`). Screen 0200: kolom `IT_DETAIL-RANGE_FLAG` diganti `IT_DETAIL-OUT_ICON` (atribut *As icon*), flow logic PBO tambah `MODULE TDETAIL_SET_ICON.` setelah `TDETAIL_GET_LINES`. Patch `tests/outicon/` (di atas qamsg), push sandbox-new (syntax RC 0, readback identik, dynpro generate RC 0; backup `outputs/dynpro_0200_sandbox-new_rpy_pre_icon.txt`). Logika nilai tidak berubah. **Belum di DEV**, belum diuji visual (sandbox tanpa data DO) |
| 2026-11-26 | **Ikon merah Out Limit screen 0100 (layar utama)**: uji GUI DEV DO 0085006243 masih `X` karena layar utama Print COA adalah screen 0100 (`TCERTI`/`IT_DATA`), bukan 0200. Ditambah: TOP field `IT_DATA-OUT_ICON`; F02 module PBO `TCERTI_SET_ICON`; screen 0100 kolom `IT_DATA-RANGE_FLAG` → `IT_DATA-OUT_ICON` (*As icon*), flow logic PBO `MODULE TCERTI_SET_ICON.` setelah `TCERTI_GET_LINES`. Push sandbox-new (RC 0, readback identik, dynpro generate RC 0; backup `outputs/dynpro_0100_sandbox-new_rpy_pre_icon.txt`). **Belum di DEV** (DEV sudah punya versi 0200) |
| 2026-11-30 | **Message mapping pakai tcode**: message ZQM002 saat mapping kosong diganti dari `Material COA belum dimapping di ZMAP_COA...` menjadi `Material <MATNR> belum ada di Mapping COA (ZQM001). Silakan hubungi Tim QA.` (user tidak punya akses tabel). Hanya teks, logika tidak berubah. Patch `tests/msgtcode/ZQMI_COA_F01.abap` (basis F01 sandbox-new = DEV 30 Nov), push sandbox-new (RC 0, readback identik). **Belum di DEV** |
| 2026-11-30 | **Performa GET_DATA (DO besar)**: ST12 DEV DO 0085006288 (2.303 roll, ~18.900 baris roll×MIC) ±60 dtk; QAMR 56.648× dan ZMAP_COA 37.766× SELECT SINGLE redundan, plus `LOOP AT IT_MIC1 WHERE` scan penuh per roll. Patch uji `tests/perf6288/ZQMI_COA_F01.abap` (basis DEV `dev_30nov_b`): LOOP FROM index binary search + EXIT saat roll berganti (kunci roll disimpan dulu karena `GET_BAR_AVG` me-LOOP `IT_LOT` dan menimpa header), cache hashed QAMR per lot+MIC, cache METHOD ZMAP_COA per material+MIC+customer. Live test harness (program DEV tidak diubah): GET_DATA DO 6288 **53,5 → 17,3 dtk**, output identik; regresi 21 DO (`runner_time`, EXEC+ZQM003) 0 GENERR, **identik**, semua DO ≤ waktu as-is (`outputs/test_perf_20261130/`). Temuan: header `IT_LOT` tertimpa di `GET_BAR_AVG` → MIC setelah MIC barrier memakai material roll lain (bug laten, perilaku dipertahankan). Push sandbox-new 30 Nov (sandbox = DEV sebelum push, syntax RC 0, readback identik; snapshot `outputs/ZQMI_COA_F01_sandbox-new_sbx_pre_perf.abap`). ABAP-Git F01 v126. **Sudah di DEV** (deploy user 30 Nov, F01 DEV = patch): regresi 21 DO + DO 6288 dari source DEV identik dgn as-is, GET_DATA DO 6288 18,3 dtk; ST12 GUI DO 6288 60,2 → **20,2 dtk** (`outputs/st12_20261130/*_setelah_patch.png`). Sisa terberat: QPMK 30.338× (4,8 dtk) + 12.300× (1,6 dtk), QALS 9.200×, ZBATCHISTORY 6.900× + 4.600×, MSEG/AUFM 4.600×. Regresi nilai asli 23 DO (QM_CMICMIT, tanpa override): 247/247 MIC sama as-is vs DEV, tercetak = acuan `MT_20261127_dev_after_decade.txt` (`outputs/test_perf_20261130/REGRESI_VALUE_ASLI_20261130.md/.xlsx`) |
| 2026-11-17 | **Live test DEV dengan program versi sandbox** (alias + kolom Material + Opsi D, in-memory; program DEV tetap tanpa alias) `outputs/MT_20261117_live_sbxver.txt`, `outputs/LIMIT_20261117_live_sbxver.txt` | Value/lot/EXEC/ZQM003 15 DO skenario + DO 6281 **0 selisih** vs acuan (`MT_20261116_dev_after_zqm003fix.txt`); limit 178 baris = `LIMIT_20261116_before.txt`; limit ZQM003 = ZQM002; DO 6282/6284 value 9/9 = tabel AL-VALUE; limit DO 6280/6282/6284 9/9 = Opsi D |
| 2026-11-17 | Opsi D limit alias (sandbox-new, harness DEV) `outputs/MT_20261117_limitD.txt` | 15 DO skenario + DO 6281 0 selisih; DO 6280/6282/6284 hanya limit berubah (value tetap) |
| 2026-11-17 | Data uji AL-VALUE1 (DO 6282) dan AL-VALUE2 (DO 6284); regresi lengkap 19 DO `outputs/MT_20261117_regresi_all.txt` | 15 DO skenario + DO 6280/6281 **identik** dengan DEV terverifikasi 16 Nov; ZQM002 + EXEC identik dengan program asli sebelum semua perubahan. DO 6282/6284 = rata-rata manual 9/9 |
| 2026-11-26 | Lot JR dari 20 sequence sebelumnya lintas 1 bulan (`GET_JR_PREV_LOT`, sandbox-new; DEV belum), `docs/RANCANGAN_JR_20_SEQ_SEBELUMNYA_20261126.md`, `outputs/MT_20261126_jrprev_new.txt` | 19 DO 0 selisih vs program asli `MT_20261126_jrprev_orig.txt`. **BERUBAH disengaja:** DO 6270 (JR `4 AAB 086 003` ambil `4 AAB 076 009`, Thickness 22.40 → 20.99, 11 MIC) dan DO 6279 (JR `V EC7 116 001/002` ambil `V EC7 106 001`, PEC7FDCD 0.540 → 0.470). Acuan baru berlaku setelah deploy DEV |
| 2026-11-26 | **User deploy `GET_JR_PREV_LOT` ke DEV AIX** (F01 6293, identik patch); program DEV apa adanya 21 DO `outputs/MT_20261126_dev_after_jrprev.txt` | = harness patch (0 selisih). Acuan aktif baru: DO 6270 dan 6279 memakai nilai lintas bulan; 19 DO lain sama dengan acuan sebelumnya |
| 2026-11-27 | Data uji JR tanpa lot sama sekali: DO lama DEV `0085003759` dan `0085003757` (tidak ada data baru dibuat, read-only). Output `outputs/test_data_jrnolot_20261127/MT_jrnolot_existing.txt` (program DEV) dan `MT_jrnolot_existing_orig.txt` (program sebelum patch) | DO 3759: lama 0 semua → baru = lot `040000009481` (10 MIC). DO 3757: lot `040000009460` terpilih, nilai tetap 0. 21 DO skenario tidak tersentuh. Lintas bulan untuk JR tanpa lot: tidak ada data di DEV |
| 2026-11-27 | Tambalan beda dekade di `GET_JR_PREV_LOT`/`JR_PREV_CHECK`: batch roll dengan selisih ERSDA > 5 tahun dari JR dilewati (sandbox-new, DEV belum). `outputs/MT_20261127_jrprev_decade.txt` | 23 DO **SAMA** dengan acuan aktif. Tidak ada perubahan acuan |
| 2026-11-27 | **User deploy tambalan beda dekade ke DEV AIX** (F01 6303, identik patch); program DEV apa adanya 23 DO `outputs/MT_20261127_dev_after_decade.txt` | 23 DO **SAMA** dengan acuan aktif dan harness. File ini jadi acuan raw aktif untuk 23 DO |
| 2026-11-27 | **User deploy ke DEV AIX: header COA Export per customer (INDX), header Batch List (screen 9001), versi MIC jalur cadangan (`GET_MIC_VER`/`READ_MIC_MASTER`/`GET_MIC_TEXT`), Smart Form `ZQMF_COA_EXPORT` baris utama dinamis** (TOP 548, F01 6777; F02/ALV/main = sandbox). Program DEV apa adanya 23 DO `outputs/MT_20261127_dev_after_micver.txt` + kolom lengkap (deskripsi, method, limit, UOM, desimal) `outputs/MT_20261127_dev_after_micver_full.txt` | Data `IT_DATA` 23 DO (247 baris) **SAMA** dengan acuan aktif `MT_20261127_dev_after_decade.txt`. Kolom lengkap vs live 18 Nov (21 DO, 225 baris): 212 sama, 13 beda semuanya perubahan disengaja yang sudah tercatat (DO 6270 11 MIC dan 6279 PEC7FDCD dari lot JR lintas bulan 26 Nov; DO 6286 PEYASTNT lot 040000015885 karena mapping ZMAP_COA diubah TRST-AISYAH 24 Nov, lihat §0.6.1). Tidak ada beda deskripsi/method/limit akibat versi MIC. Acuan tetap |
| 2026-11-27 | **User rollback versi MIC jalur cadangan di sandbox + DEV** (TOP 538 / F01 6661 = `src/exp_hdr_bl_sbx`, header export & Batch List tetap). Program DEV apa adanya 23 DO `outputs/MT_20261127_dev_after_rollback_micver.txt` + kolom lengkap `outputs/MT_20261127_dev_after_rollback_micver_full.txt` | `IT_DATA` 23 DO (247 baris) **SAMA** dengan acuan aktif `MT_20261127_dev_after_decade.txt`; kolom lengkap **SAMA** dengan run sebelum rollback. Vs tabel §0.6.2 (227 MIC): 218 sama, 9 beda yang sudah diketahui: DO 6282/6284 limit TSTD/ELMD/SHTD/G400 = nilai Opsi D (catatan di bawah tabel AL-VALUE, kolom tabel masih versi alias_v2); DO 6286 PEYASTNT 47 (lot 040000015885, limit 44–50) karena mapping ZMAP_COA PEYASTNT = JR Base Film (TRST-AISYAH 24 Nov). Tabel §0.6.2 dan log §0.6.1 diperbarui 27 Nov: kini 227/227 MIC sama. Tanpa error. Acuan tetap |
| 2026-12-02 | **ZQM003 New Value pakai lot wakil ZQM002** (laporan Aisyah DO 6272, `docs/INVESTIGASI_ZQM003_NEW_VALUE_DO6272_20261202.md`): RPT_BUILD membaca ZLOG_COA dengan `IT_DATA-INSLOT` baris ZQM002 (DO+material COA+MIC), cadangan lot roll. Patch `tests/newval/ZQMI_COA_ALV.abap` (618 baris), push sandbox-new 2 Des (syntax RC 0, readback identik; backup `outputs/ZQMI_COA_ALV_sandbox-new_sbx_pre_newval.abap`). Catatan: `Z_RFC_PROGRAM_UPDATE` melapor sukses tapi perubahan include ter-rollback, push memakai `scripts/_adhoc/sbx_insert_commit_20261202.mjs` | Regresi 23 DO harness (`outputs/test_newval_20261202/`): ZQM002 dan semua kolom ZQM003 **identik**; hanya New Value yang tadinya kosong terisi: DO 6272 84 baris (14 roll item 10 × 6 MIC), DO 6270 8 baris PAABTH00. 152/152 New Value = nilai print ZQM002, Value tetap nilai asli. DEV belum (deploy user) |
| 2026-12-07 | **CR TRDK924983 (task TRDK924984) di DEV, deploy user**: `ZQMI_COA_F01` perf cache trace JR/SR (`CACHED_JR_BY_SR`/`CACHED_SR_BY_JR`), CABN sekali di INITIALIZATION (`GT_SRJR_CABN` → `T_CABN`), rata-rata SR sibling sekali per pasangan lot (kasus PRD DO 85462027/28 multi-level SS 302–504 dtk). Ikut CR yang sama: SSFO `ZQMF_COA` dan `ZQMF_COA_EXPORT` dengan template `%KOP45` 4,5 cm di awal MAIN (kop surat hanya di halaman 1, tidak memengaruhi data). F01 DEV = sandbox-new; TOP/F02/ALV tidak berubah. Laporan `outputs/regresi_perf_kop45_dev_20261207/HASIL_REGRESI_PERF_KOP45_DEV_20261207.md` | **Before vs after** (harness, F01 DEV sebelum patch `now20261207` vs source DEV sekarang `after20261207`, 24 DO = 23 DO skenario + 6288, 2 run bergantian): ZQM002 285 baris **0 selisih**, ZQM003 33.303 baris **0 selisih**. Waktu total 24 DO ZQM002 **48,3 → 35,5 dtk**, ZQM003 **55,5 → 42,5 dtk**; terbesar DO 6240 5,35 → 0,85 dtk dan DO 6243 3,20 → 0,76 dtk; DO 6288 18,3 → 18,0 dtk. **Vs acuan aktif** `MT_20261127_dev_after_rollback_micver.txt`: 241/247 sama. 6 baris beda adalah **perubahan data override ZLOG_COA, diabaikan** (lihat §0.6.1): DO 6234 5 MIC (PCADELMD 75 → 0, ELTD 110 → 0, SHTD 0.43 → 0.81, TSMD 17.5 → 0.00, TSTD 22.5 → 0.00) karena override 05.11 sudah tidak ada di ZLOG_COA, jadi nilai kembali asli; DO 6270 PAABTH00 20.99 → 20.53 karena override baru 01.12. Beda yang sama juga muncul di program **before**. **Nilai asli tanpa override** (`QM_CMICMIT` + limit, runner `runner_q*.abap`): before vs after 285/285 sama; vs acuan nilai asli 30 Nov `outputs/test_perf_20261130/reg23_value_asli_dev.txt` **247/247 sama** (0 beda di 23 DO), DO 6288 38 MIC before = after. GET_DATA murni (GET RUN TIME, rata-rata 2 run) 24 DO **31,8 → 20,2 dtk**. Matrix per skenario/DO/MIC: `outputs/regresi_perf_kop45_dev_20261207/MATRIX_REGRESI_PERF_20261207.md`. Raw: `outputs/MT_20261207_dev_after_perfsrjr.txt` (24 DO, termasuk 6288). Acuan nilai tidak diubah |
| 2026-12-08 | **Evaluasi perf fase 2 `ZQMI_COA_F01` (sandbox-new 7.422 baris, belum di DEV)**: cache QAMV (`CACHED_QAMV_READ`), ZBATCHISTORY (GET_NEWEST/ORIGINAL_BATCH), QALS Z04 (`CACHED_QALS_Z04`, `PRELOAD_SR_BATCHES`), LIKP, GT_TRACE_DATA hashed. Harness DEV: before = DEV `now20261208` (fase 1), after = DEV + F01 sandbox. Laporan `outputs/regresi_perf2_20261208/HASIL_REGRESI_PERF2_20261208.md` | 24 DO, 2 run: ZQM002 285 baris, nilai asli 285, ZQM003 33.303 baris **0 selisih**. GET_DATA 23 DO 3,33 → 2,62 dtk, DO 6288 16,99 → 14,53 dtk (−14%). Rekomendasi: tidak ikut CR TRDK924983; tunggu SAT PRD setelah fase 1; bila naik, tambah `ORDER BY` di SELECT QAMV per lot dan QALS Z04 FOR ALL ENTRIES |
| 2026-12-08 | **Regresi live 24 DO `DEV` pasca deploy `width_all` (`11:47`) & pembaruan acuan data**: update barrier `L-QM04` (`SEWEMVTR`/`SEWEO2TR` DO `0085006241` dari edit `QASE` `TRST-AISYAH` `08.12.2026`) serta pemisahan acuan **Opsi 1 (Utama: Nilai asli tanpa override)** vs **Opsi 2 (Opsional: Override `ZLOG_COA`)** termasuk 38 MIC `0085006288` | 24 DO `DEV` **0 regresi kode** (`ZQM002` `263/285` + `ZQM003` `33.263/33.303` identik vs pagi `08:30`; selisih hanya data `0085006241` & `0085006288`), `SYNTAX-CHECK RC 0`, 0 dump `ST22` |
| 2026-12-08 | **Regresi patch Width semua size (before = backup DEV sebelum width_all, after = DEV sekarang = sandbox, termasuk ALPHA VBELN)**, harness pool 24 DO. Laporan `outputs/regresi_width_20261208/HASIL_REGRESI_WIDTH_20261208.md` | Before vs after: ZQM002 285, nilai asli + limit 309, ZQM003 33.303 baris **0 beda**. Vs acuan pagi (nilai asli QM tanpa ZLOG_COA): hanya **L-QM04** DO 6241 `SEWEMVTR 0.19 → 0.06`, `SEWEO2TR 0.21 → 0.09` (data QASE, sudah di §0.6.1/§0.6.2); limit sama. Raw acuan nilai asli: `outputs/Q_20261208_dev_after_width_asli.txt` |
| 2026-12-17 | **Kasus MZOB-18 PRIMAPLAS (DO PRD `0085461246`)**: replika persis DO PRD di sandbox-new + DEV (`outputs/test_data_mzob18_20261216/exact/README.md`, 34/35 MIC = PRD; PEAIFDUZ 0.622 vs PRD 0.620 karena urutan baris DB `ZQM_GET_BATCH_JR_BY_SR` tanpa ORDER BY). Usulan fix `ALIAS_TRANSLATE_GROUP`: MIC alias yang ada di `ZMAP_COA` material batch (umum/customer) dipakai apa adanya (HOW=`MAP`) sebelum RULE. Regresi harness pool DEV 25 DO (23 DO standar + 0085461246 + 0085006290), laporan `outputs/test_data_mzob18_20261216/fix/REGRESI_FIX_MZOB18.md` | 23 DO standar orig vs fix **0 beda**; current DEV = regresi 15 Des (`outputs/regresi_dev_item15_20261215/off.txt`) **223/223 sama**. Berubah sesuai tujuan: DO 0085461246 (3 → 2 kelompok) dan DO uji 0085006290 (SRGJBI alias MZOB-50 gabung SREASI). Dipasang di sandbox-new 17 Des setelah review user (tanpa commit ABAP Git, readback identik, live sandbox = simulasi). DEV deploy user 17 Des: F01 DEV = patch, regresi live 25 DO program DEV asli: 23 DO standar identik dengan sebelum patch, 0085461246/0085006290 = prediksi pool (`fix/REG_dev_live.txt`) |


### 0.6 Data acuan per skenario (before alias, 16 Nov 2026) — **acuan compare utama**

- **Opsi 1 — Acuan Utama / Default (Nilai asli tanpa override `ZLOG_COA`)**: keputusan user 16 Nov 2026 (ditegaskan ulang 08 Des 2026), bandingkan dengan kolom **Nilai asli** (`QM_CMICMIT`, hasil inspeksi SAP tanpa override `ZLOG_COA`) per skenario/DO/MIC/lot.
- **Opsi 2 — Opsional (Override `ZLOG_COA`)**: nilai cetak `ZQM002` dan kolom `NEW_VALUE` `ZQM003` yang berasal dari tabel `ZLOG_COA`. **Hanya diuji jika user meminta secara eksplisit** (mis. `L-QM15` atau uji cetak `PERF-DO-BESAR` DO `0085006288`); selisih dari `ZLOG_COA` atau perubahan mapping dilaporkan terpisah, bukan sebagai regresi hasil.

Diambil dari program DEV yang aktif 16 Nov 2026 (harness read-only, source = fetch 12 Nov), file mentah `outputs/MT_20261116_before_alias.txt` (ZQM002) dan `outputs/ALV_20261116_before_alias.txt` (ZQM003). Laporan: `docs/REGRESI_BEFORE_ALIAS_20261116.md`.

**Update 26 Nov 2026 (aturan lot JR 20 sequence sebelumnya):** L-QM11 (DO 6270) dan ML-QM04 (DO 6279) punya tabel **Acuan aktif 26 Nov** di bawah tabel lama. Tabel lama disimpan sebagai riwayat. 19 DO lain tetap memakai tabel 16 Nov. Raw acuan 26 Nov: `outputs/MT_20261126_dev_after_jrprev.txt`.

Arti kolom:
- **Nilai asli**: nilai dari hasil inspeksi SAP tanpa override (untuk MIC yang di-override diambil dari golden 19 Okt; sama dengan `data_inspeksi_sap_gabungan.md` dan dengan kolom nilai ZQM003).
- **Override ZLOG_COA**: nilai yang diketik user di Print Certificate (VALUE2), siapa dan kapan. ZQM002 mencetak nilai ini; ZQM003 menampilkannya di kolom NEW_VALUE.
- **ZQM003**: `=` sama dengan print, `= asli` sama dengan nilai asli (override ada di NEW_VALUE), angka lain = berbeda (lihat 0.6.3).
- Baris ~~coret~~: MIC yang dulu ada di golden 19 Okt tapi sekarang tidak tampil karena mapping berubah.

#### 0.6.1 Log perubahan data DEV setelah golden 19 Okt

| Tanggal | User | Objek | Perubahan | Skenario terdampak |
|---|---|---|---|---|
| 02.11.2026 | TRST-AISYAH | ZMAP_COA SRAABI (umum) | Tambah PAABTH00 (SEQ 001), SEQ_NO MIC lain diisi ulang | L-QM02, L-QM09 (MIC baru Thickness 19.58) |
| 02.11.2026 | TRST-AISYAH | ZMAP_COA SRVC2I (umum) | SVC2FDNS di-flag DELETION | L-QM05/06 (SVC2FDNS 0.147 tidak tampil) |
| 02.11.2026 | TRST-AISYAH | ZMAP_COA semua material skenario lama | SEQ_NO diisi (sebelumnya 999) | Kolom SEQ semua L-QM (bukan regresi) |
| 05.11.2026 | TRST-AISYAH | ZMAP_COA SRGJBI (umum) | PGJBFDNC, SGJBSTNC di-flag DELETION; tambah PGJBHZ00 (008), SGJBSTCD (009), PGJBFDCD (010) | L-QM10 |
| 05.11.2026 | TRST-AISYAH | ZMAP_COA SRAABI customer 1141100304 | Semua 13 baris di-flag DELETION → DO 71 pakai mapping umum | L-QM12 (SAABMVTR/SAABO2TR tidak tampil) |
| 05.11.2026 | TRST-AISYAH | ZLOG_COA DO 0085006234, lot 040000020662 | Override 5 MIC (ELMD, ELTD, SHTD, TSMD, TSTD) | L-QM01, L-QM15 |
| 09.11.2026 | TRST-AISYAH | ZLOG_COA DO 0085006272, lot 040000020690 | Override 6 MIC (TSMD, TSTD, ELMD, ELTD, SHMD, SHTD) | L-QM13 |
| 01.12.2026 | TRST-AISYAH | ZLOG_COA DO 0085006270, lot 040000020867 | Override PAABTH00 = 20.53 (acuan 27 Nov 20.99) | L-QM11 |
| s.d. 07.12.2026 | (tidak tercatat) | ZLOG_COA DO 0085006234, lot 040000020662 | Override 5 MIC tanggal 05.11 sudah tidak ada di ZLOG_COA (dicek 7 Des). ZQM002 kembali ke nilai asli: ELMD 0, ELTD 0, SHTD 0.81, TSMD 0.00, TSTD 0.00 | L-QM01, L-QM15 |
| 13 & 16.11.2026 | Claude (TRSTDEV) | ZMAP_COA SRAACI baru, ZZALIAS 7 roll, DO 6280/6281 | Data uji alias, lihat `docs/DATA_UJI_ALIAS_DEV_20261113.md` | Tidak ada (skenario di atas identik dengan 12 Nov) |
| 16.11.2026 | User (Mas) | UD lot 040000009270, 040000015420 (JR DO 6280) | UD di-reset (status REL + UDRE), posting stok tidak dibalik | Tidak ada (lot bukan milik skenario) |
| 17.11.2026 | Claude (TRSTDEV) | ZMAP_COA SRCBUX baru (10 MIC PCAD*), SO 7209, DO 6285 | Data uji TTA, lihat `docs/DATA_UJI_TTA_DEV_20261117.md` | Tidak ada (19 DO identik) |
| 17.11.2026 | Claude (TRSTDEV) | ZZALIAS 5 roll, SO 7207/7208, DO 6282/6284 (DO 6283 dibuat lalu dihapus) | Data uji AL-VALUE1/AL-VALUE2, lihat `docs/DATA_UJI_ALIAS_DEV_20261113.md` | Tidak ada (19 DO identik, §0.5) |
| 18.11.2026 | Claude (TRSTDEV) | Order JR conv 100000073548 (ZP04), SR conv A29000009001 (PPA2) + 100000073549 (ZCA2), batch JREYAI 0000407417, SREYAI 0000407419/0000407420, GI 4900436266/4900436267, GR 5000077820/5000077822, ZMAP_COA SREYAI (10 MIC), SO 7210, DO 6286 | Data uji TTA-CONVERTING, lihat `docs/DATA_UJI_TTA_DEV_20261117.md`. Order liar 100000073547 sudah diberi flag hapus | Tidak ada (20 DO lain identik) |
| 24.11.2026 | TRST-AISYAH | ZMAP_COA SREYAI (umum) MIC PEYASTNT | MAPPING diubah menjadi `JR Base Film` (AEDAT 24.11.2026). Ditemukan 27 Nov lewat regresi DEV | TTA-CONVERTING DO 6286: PEYASTNT 0 → **47** (lot JR TTA `040000015885`, PSEFSTNT), limit 0–0 → 44–50. Bukan perubahan program (program sebelum aturan JR 26 Nov sudah memberi 47) |
| 03 & 08.12.2026 | TRST-AISYAH (03.12), TRST-BUDI (08.12) | ZLOG_COA DO 0085006288 (`PRUEFLOS 000000000000`, `KUNNR 1141000416`) | Override Opsi 2: 14 MIC `SRA9JI` (03.12) + 20 MIC `SRAABI`/`SRAAAI` (08.12) | PERF-DO-BESAR DO 6288 (hanya Opsi 2; nilai utama Opsi 1 tetap nilai asli `0`) |
| 08.12.2026 | TRST-AISYAH | QASE/QAMR lot `050000014210` (DO 0085006241, batch `0000405611`) | Nilai barrier `0130` (`MVTR`) & `0140` (`O2TR`) `DETAILERG 00000003` diubah menjadi `0.01` (`AENDERDAT 08.12.2026`) | L-QM04 (`SEWEMVTR` `0.19 → 0.06`, `SEWEO2TR` `0.21 → 0.09`) |
| 08.12.2026 14:44 | TRST-AISYAH | Save manual Print COA DO 0085006278, lot `040000021013` (PAH8TSMD 13, PAH8TSTD 26, PAH8ELMD 170, PAH8ELTD 70) + lot `040000021042` (PGLASHMD 3.62) | 5 MIC berubah dari nilai lot (0 / 0.00 / 2.62); QAMR lot tidak berubah (terakhir 08.10.2026) | ML-QM03 |
| 08.12.2026 14:44 | TRST-AISYAH | Save manual Print COA DO 0085006286, lot `040000015885` (PEYAELTD 113) | PEYAELTD 123 → 113 | TTA-CONVERTING |
| 09.12.2026 (program) | CR TRDK924987 | Aturan mapping customer berdiri sendiri (dikonfirmasi Aisyah 9 Des); mapping customer DEV SRAACI × `1141000514` hanya 1 baris (PAACTSTD) | DO 0085006280/6282/6284: 9 MIC → 1 MIC (PAACTSTD) | AL-STRUKTUR, AL-VALUE1, AL-VALUE2 |
| 09.12 16:04 – 10.12.2026 11:54 | (tidak tercatat) | QASE lot barrier Z04 `050000010863` (batch `0000353052`, SRAAAI) tidak ada lagi di DEV (dicek 17 Des: QASE & QAMR kosong, lot masih ada) | DO 0085003759 SAAASTTR 55 → 0, lot `000000000000` | JR-NOLOT |

#### 0.6.2 Nilai dan limit per skenario

Kolom **Lower / Upper** = limit yang tercetak di COA (ZQM002, setelah limit mapping ZMAP_COA). **ZQM003 limit** `=` kalau sama dengan ZQM002; kalau berbeda ditulis limitnya. Per 16 Nov 2026 semua 178 MIC sama. Sumber: `outputs/LIMIT_20261116_before.txt`; hasil after patch alias `outputs/LIMIT_20261116_after_alias.txt` identik untuk semua DO di tabel ini.


#### L-QM01, L-QM15: DO `0085006234` (SRCADI), customer 1141000514, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PCADELMD | `040000020662` | 0 | 75 (TRST-AISYAH 05.11.2026) | **75** | 70 | 150 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 2 | PCADELTD | `040000020662` | 0 | 110 (TRST-AISYAH 05.11.2026) | **110** | 60 | 120 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 3 | PCADSHMD | `040000020662` | 1.36 |  | **1.36** | 1.00 | 3.00 | = | = |  |
| 4 | PCADSHTD | `040000020662` | 0.81 | 0.43 (TRST-AISYAH 05.11.2026) | **0.43** | 0.00 | 0.50 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 5 | PCADHZ00 | `040000020662` | 2.95 |  | **2.95** | 1.50 | 3.00 | = | = |  |
| 6 | PCADG400 | `040000020662` | 127 |  | **127** | 120 | 140 | = | = |  |
| 7 | PCADSTTR | `040000020662` | 58 |  | **58** | 55 | 58 | = | = |  |
| 8 | PCADFDNT | `040000020662` | 0.480 |  | **0.480** | 0.200 | 0.600 | = | = |  |
| 9 | PCADTSMD | `040000020662` | 0.00 | 17.5 (TRST-AISYAH 05.11.2026) | **17.5** | 16.00 | 26.00 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 10 | PCADTSTD | `040000020662` | 0.00 | 22.5 (TRST-AISYAH 05.11.2026) | **22.5** | 18.00 | 30.00 | = asli | = | ZQM003 kolom NEW_VALUE = override |

#### L-QM02: DO `0085006235` (SRAABI), customer 1800000002, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `040000020753` | 19.58 |  | **19.58** | 19.40 | 20.60 | = | = | MIC baru: mapping SRAABI ditambah TRST-AISYAH 02.11.2026 |
| 2 | PAABTSMD | `040000020753` | 12.92 |  | **12.92** | 11.00 | 18.00 | = | = |  |
| 3 | PAABTSTD | `040000020753` | 27.71 |  | **27.71** | 22.00 | 35.00 | = | = |  |
| 4 | PAABELMD | `040000020753` | 151 |  | **151** | 120 | 240 | = | = |  |
| 5 | PAABELTD | `040000020753` | 46 |  | **46** | 30 | 90 | = | = |  |
| 6 | PAABSHMD | `040000020753` | 4.33 |  | **4.33** | 3.00 | 5.00 | = | = |  |
| 7 | PAABSHTD | `040000020753` | 2.05 |  | **2.05** | 0.00 | 3.00 | = | = |  |
| 8 | PAABHZ00 | `040000020753` | 1.75 |  | **1.75** | 1.00 | 2.00 | = | = |  |
| 9 | PAABG400 | `040000020753` | 97 |  | **97** | 90 | 100 | = | = |  |
| 10 | SAABSTTR | `050000014208` | 39 |  | **39** | 38 | 42 | = | = |  |
| 11 | PAABFDNT | `040000020753` | 0.265 |  | **0.265** | 0.300 | 0.500 | = | = |  |

#### L-QM03: DO `0085006240` (SRGIDI), customer 1800000002, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PALZTH00 | `040000020676` | 69.97 |  | **69.97** | 67.90 | 72.10 | = | = |  |
| 2 | PGIDTSMD | `040000020757` | 0.64 |  | **0.64** | 6.00 | 8.00 | = | = |  |
| 3 | PGIDTSTD | `040000020757` | 16.00 |  | **16.00** | 10.00 | 17.00 | = | = |  |
| 4 | PGIDELMD | `040000020757` | 138 |  | **138** | 130 | 170 | = | = |  |
| 5 | PGIDELTD | `040000020757` | 45 |  | **45** | 30 | 70 | = | = |  |
| 6 | PGIDSHMD | `040000020757` | 3.25 |  | **3.25** | 1.00 | 4.00 | = | = |  |
| 7 | PGIDSHTD | `040000020757` | 2.87 |  | **2.87** | 1.00 | 3.00 | = | = |  |
| 8 | SGIDSTCD | `050000014206` | 40 |  | **40** | 38 | 44 | = | = |  |
| 9 | PGIDFDG2 | `040000020757` | 67 |  | **67** | 50 | 80 | = | = |  |

#### L-QM04: DO `0085006241` (SREWEI), customer 1800000002, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PCGATH00 | `040000020693` | 12.17 |  | **12.17** | 11.64 | 12.36 | = | = |  |
| 2 | PCGATSMD | `040000020693` | 27.00 |  | **27.00** | 18.00 | 26.00 | = | = |  |
| 3 | PCGATSTD | `040000020693` | 26.00 |  | **26.00** | 20.00 | 30.00 | = | = |  |
| 4 | PCGAELMD | `040000020693` | 95 |  | **95** | 90 | 150 | = | = |  |
| 5 | PCGAELTD | `040000020693` | 85 |  | **85** | 75 | 120 | = | = |  |
| 6 | PCGASHMD | `040000020693` | 1.40 |  | **1.40** | 0.00 | 2.00 | = | = |  |
| 7 | PCGASHTD | `040000020693` | 0.32 |  | **0.32** | 0.00 | 0.60 | = | = |  |
| 8 | SEWESTUZ | `050000014215` | 55 |  | **55** | 55 | 58 | = | = |  |
| 9 | PEWEFDUZ | `040000020771` | 0.690 |  | **0.690** | 0.500 | 1.000 | = | = |  |
| 9 | SEWESTMZ | `050000014215` | 55 |  | **55** | 50 | 58 | = | = |  |
| 10 | SEWEMVTR | `050000014215` | 0.06 |  | **0.06** | 0.00 | 0.20 | = | = | Update 08.12.2026: QASE lot `050000014210` diubah TRST-AISYAH `(0.01+0.10)/2`; lama `0.19` |
| 11 | SEWEO2TR | `050000014215` | 0.09 |  | **0.09** | 0.00 | 0.20 | = | = | Update 08.12.2026: QASE lot `050000014210` diubah TRST-AISYAH `(0.01+0.16)/2`; lama `0.21` |
| 12 | SEWEODMZ | `050000014215` | 3.14 |  | **3.14** | 3.00 | 3.50 | = | = |  |

#### L-QM05, L-QM06: DO `0085006242` (SRVC2I), customer 1141000004, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PVC2TH00 | `040000020671` | 25.07 |  | **25.07** | 24.25 | 25.75 | = | = |  |
| 2 | PVC2TSMD | `040000020671` | 6.48 |  | **6.48** | 5.53 | 6.11 | = | = |  |
| 3 | PVC2TSTD | `040000020671` | 2.73 |  | **2.73** | 3.78 | 4.18 | = | = |  |
| 4 | PVC2ELMD | `040000020671` | 389 |  | **389** | 617 | 681 | = | = |  |
| 5 | PVC2ELTD | `040000020671` | 640 |  | **640** | 725 | 801 | = | = |  |
| 6 | PVC2SHMD | `040000020671` | -0.32 |  | **-0.32** | -1.00 | 0.00 | = | = |  |
| 7 | PVC2SHTD | `040000020671` | 1.39 |  | **1.39** | 0.00 | 2.00 | = | = |  |
| 8 | SVC2HZ00 | `050000014216` | 5.85 |  | **5.85** | 5.50 | 6.50 | = | = |  |
| 9 | PVC2G400 | `040000020671` | 79 |  | **79** | 70 | 90 | = | = |  |
| 10 | SVC2STNS | `050000014216` | 39 |  | **39** | 36 | 40 | = | = |  |
| 11 | SVC2SSSS | `050000014216` | 2185 |  | **2185** | 1900 | 2300 | = | = |  |
| 12 | SVC2FDSS | `050000014216` | 0.136 |  | **0.136** | 0.050 | 0.150 | = | = |  |
| – | ~~SVC2FDNS~~ | `050000014216` | 0.147 |  | tidak tampil | – | – | – | – | Hilang: mapping SRVC2I di-flag DELETION TRST-AISYAH 02.11.2026 |

#### L-QM07, L-QM08: DO `0085006243` (SREASI), customer 1141000004, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAH8TH00 | `040000020683` | 50.09 |  | **50.09** | 48.50 | 51.50 | = | = |  |
| 2 | PAH8TSMD | `040000020683` | 3.27 |  | **3.27** | 12.00 | 18.00 | = | = |  |
| 3 | PAH8TSTD | `040000020683` | 0.36 |  | **0.36** | 25.00 | 32.00 | = | = |  |
| 4 | PAH8ELMD | `040000020683` | 1 |  | **1** | 150 | 220 | = | = |  |
| 5 | PAH8ELTD | `040000020683` | 92 |  | **92** | 50 | 80 | = | = |  |
| 6 | PAH8SHMD | `040000020683` | 0.58 |  | **0.58** | 3.00 | 5.00 | = | = |  |
| 7 | PAH8SHTD | `040000020683` | 0.59 |  | **0.59** | 0.50 | 1.50 | = | = |  |
| 8 | SEASSTUZ | `050000014211` | 38 |  | **38** | 38 | 44 | = | = |  |
| 9 | PEASFDUZ | `040000020763` | 0.000 |  | **0.000** | 0.400 | 0.700 | = | = |  |
| 10 | SEASODMZ | `050000014211` | 2.65 |  | **2.65** | 2.20 | 2.70 | = | = |  |

#### L-QM09: DO `0085006244` (SRAABI), customer 1141000004, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `040000020754` | 19.58 |  | **19.58** | 19.40 | 20.60 | = | = | MIC baru: mapping SRAABI ditambah TRST-AISYAH 02.11.2026 |
| 2 | PAABTSMD | `040000020754` | 12.92 |  | **12.92** | 11.00 | 18.00 | = | = |  |
| 3 | PAABTSTD | `040000020754` | 27.71 |  | **27.71** | 22.00 | 35.00 | = | = |  |
| 4 | PAABELMD | `040000020754` | 151 |  | **151** | 120 | 240 | = | = |  |
| 5 | PAABELTD | `040000020754` | 46 |  | **46** | 30 | 90 | = | = |  |
| 6 | PAABSHMD | `040000020754` | 4.33 |  | **4.33** | 3.00 | 5.00 | = | = |  |
| 7 | PAABSHTD | `040000020754` | 2.05 |  | **2.05** | 0.00 | 3.00 | = | = |  |
| 8 | PAABHZ00 | `040000020754` | 1.75 |  | **1.75** | 1.00 | 2.00 | = | = |  |
| 9 | PAABG400 | `040000020754` | 97 |  | **97** | 90 | 100 | = | = |  |
| 10 | SAABSTTR | `050000014222` | 37 |  | **37** | 38 | 42 | = | = |  |
| 11 | PAABFDNT | `040000020754` | 0.265 |  | **0.265** | 0.300 | 0.500 | = | = |  |

#### L-QM10: DO `0085006245` (SRGJBI), customer 1141000004, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAH8TH00 | `040000020687` | 50.09 |  | **50.09** | 48.50 | 51.50 | = | = |  |
| 2 | PAH8TSMD | `040000020687` | 3.27 |  | **3.27** | 12.00 | 18.00 | = | = |  |
| 3 | PAH8TSTD | `040000020687` | 0.36 |  | **0.36** | 25.00 | 32.00 | = | = |  |
| 4 | PAH8ELMD | `040000020687` | 1 |  | **1** | 150 | 220 | = | = |  |
| 5 | PAH8ELTD | `040000020687` | 92 |  | **92** | 50 | 80 | = | = |  |
| 6 | PAH8SHMD | `040000020687` | 0.58 |  | **0.58** | 3.00 | 5.00 | = | = |  |
| 7 | PAH8SHTD | `040000020687` | 0.59 |  | **0.59** | 0.50 | 1.50 | = | = |  |
| 8 | PGJBHZ00 | `040000020773` | 2.04 |  | **2.04** | 1.80 | 3.00 | = | = | MIC baru: mapping SRGJBI 05.11.2026 |
| 9 | SGJBSTCD | `050000014224` | 45 |  | **45** | 40 | 44 | = | = | Pengganti SGJBSTNC (mapping SRGJBI 05.11.2026) |
| 10 | PGJBFDCD | `040000020773` | 0.600 |  | **0.600** | 0.300 | 0.600 | = | = | Pengganti PGJBFDNC (mapping SRGJBI 05.11.2026) |
| – | ~~PGJBFDNC~~ | `040000020773` | 0.480 |  | tidak tampil | – | – | – | – | Hilang: mapping SRGJBI di-flag DELETION 05.11.2026 (diganti PGJBFDCD) |
| – | ~~SGJBSTNC~~ | `050000014224` | 42 |  | tidak tampil | – | – | – | – | Hilang: mapping SRGJBI di-flag DELETION 05.11.2026 (diganti SGJBSTCD) |

#### L-QM11: DO `0085006270` (SRAABI), customer 1141000026, mapping customer 1141000026

**Acuan lama (16 Nov 2026, sebelum aturan JR 26 Nov). Disimpan sebagai riwayat, jangan dipakai untuk compare setelah 26 Nov.**

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `040000020867` | 22.40 |  | **22.40** | 19.40 | 20.60 | = | = |  |
| 2 | PAABTSMD | `040000020867` | 14.00 |  | **14.00** | 11.00 | 18.00 | = | = |  |
| 3 | PAABTSTD | `040000020867` | 26.90 |  | **26.90** | 22.00 | 35.00 | = | = |  |
| 4 | PAABELMD | `040000020867` | 180 |  | **180** | 120 | 240 | = | = |  |
| 5 | PAABELTD | `040000020867` | 65 |  | **65** | 30 | 90 | = | = |  |
| 6 | PAABSHMD | `040000020867` | 4.65 |  | **4.65** | 3.00 | 5.00 | = | = |  |
| 7 | PAABSHTD | `040000020867` | 1.78 |  | **1.78** | 0.00 | 3.00 | = | = |  |
| 8 | PAABHZ00 | `040000020867` | 1.00 |  | **1.00** | 1.00 | 2.00 | = | = |  |
| 9 | PAABG400 | `040000020867` | 89 |  | **89** | 90 | 100 | = | = |  |
| 10 | SAABSTTR | `050000014263` | 40 |  | **40** | 38 | 42 | = | = |  |
| 11 | PAABFDNT | `040000020867` | 0.450 |  | **0.450** | 0.300 | 0.500 | = | = |  |
| 12 | PAABFDTR | `040000020867` | 0.562 |  | **0.562** | 0.300 | 0.600 | = | = |  |

**Acuan aktif (26 Nov 2026, setelah `GET_JR_PREV_LOT` di DEV)**, `outputs/MT_20261126_dev_after_jrprev.txt`. JR `4 AAB 086 003` (awal Agustus, tanpa hasil) sekarang mengambil lot `040000020752` = `4 AAB 076 009` (Juli). JR `4 AAB 086 022` tetap dari `4 AAB 086 006` (lot `040000020851`). Lot tampil tetap `040000020867`. Detail: `docs/REGRESI_JR_PREV_SEQ_20261126.md`.

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `040000020867` | 20.99 |  | **20.99** | 19.40 | 20.60 | = | = | Rata-rata JR 022 (dari 006: 22.40) + JR 003 (dari Juli 076 009: 19.58); lama 22.40 |
| 2 | PAABTSMD | `040000020867` | 13.46 |  | **13.46** | 11.00 | 18.00 | = | = | Rata-rata JR 022 (dari 006: 14.00) + JR 003 (dari Juli 076 009: 12.92); lama 14.00 |
| 3 | PAABTSTD | `040000020867` | 27.31 |  | **27.31** | 22.00 | 35.00 | = | = | Rata-rata JR 022 (dari 006: 26.90) + JR 003 (dari Juli 076 009: 27.71); lama 26.90 |
| 4 | PAABELMD | `040000020867` | 166 |  | **166** | 120 | 240 | = | = | Rata-rata JR 022 (dari 006: 180) + JR 003 (dari Juli 076 009: 151); lama 180 |
| 5 | PAABELTD | `040000020867` | 56 |  | **56** | 30 | 90 | = | = | Rata-rata JR 022 (dari 006: 65) + JR 003 (dari Juli 076 009: 46); lama 65 |
| 6 | PAABSHMD | `040000020867` | 4.49 |  | **4.49** | 3.00 | 5.00 | = | = | Rata-rata JR 022 (dari 006: 4.65) + JR 003 (dari Juli 076 009: 4.33); lama 4.65 |
| 7 | PAABSHTD | `040000020867` | 1.92 |  | **1.92** | 0.00 | 3.00 | = | = | Rata-rata JR 022 (dari 006: 1.78) + JR 003 (dari Juli 076 009: 2.05); lama 1.78 |
| 8 | PAABHZ00 | `040000020867` | 1.38 |  | **1.38** | 1.00 | 2.00 | = | = | Rata-rata JR 022 (dari 006: 1.00) + JR 003 (dari Juli 076 009: 1.75); lama 1.00 |
| 9 | PAABG400 | `040000020867` | 93 |  | **93** | 90 | 100 | = | = | Rata-rata JR 022 (dari 006: 89) + JR 003 (dari Juli 076 009: 97); lama 89 |
| 10 | SAABSTTR | `050000014263` | 40 |  | **40** | 38 | 42 | = | = | Tidak berubah |
| 11 | PAABFDNT | `040000020867` | 0.358 |  | **0.358** | 0.300 | 0.500 | = | = | JR 022 0.450 + JR 003 0.265; lama 0.450 |
| 12 | PAABFDTR | `040000020867` | 0.467 |  | **0.467** | 0.300 | 0.600 | = | = | JR 022 0.562 + JR 003 0.371; lama 0.562 |

#### L-QM12: DO `0085006271` (SRAABI), customer 1141100304, mapping umum (mapping customer 1141100304 di-flag DELETION 05.11.2026)

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `040000020892` | 21.25 |  | **21.25** | 19.40 | 20.60 | = | = |  |
| 2 | PAABTSMD | `040000020892` | 15.05 |  | **15.05** | 11.00 | 18.00 | = | = |  |
| 3 | PAABTSTD | `040000020892` | 27.45 |  | **27.45** | 22.00 | 35.00 | = | = |  |
| 4 | PAABELMD | `040000020892` | 183 |  | **183** | 120 | 240 | = | = |  |
| 5 | PAABELTD | `040000020892` | 60 |  | **60** | 30 | 90 | = | = |  |
| 6 | PAABSHMD | `040000020892` | 4.05 |  | **4.05** | 3.00 | 5.00 | = | = |  |
| 7 | PAABSHTD | `040000020892` | 1.67 |  | **1.67** | 0.00 | 3.00 | = | = |  |
| 8 | PAABHZ00 | `040000020892` | 1.23 |  | **1.23** | 1.00 | 2.00 | = | = |  |
| 9 | PAABG400 | `040000020892` | 93 |  | **93** | 90 | 100 | = | = |  |
| 10 | SAABSTTR | `050000014265` | 41 |  | **41** | 38 | 42 | = | = |  |
| 11 | PAABFDNT | `040000020892` | 0.399 |  | **0.399** | 0.300 | 0.500 | = | = |  |
| – | ~~SAABMVTR~~ | `050000014265` | 0.58 |  | tidak tampil | – | – | – | – | Hilang: mapping customer 1141100304 di-flag DELETION 05.11.2026 |
| – | ~~SAABO2TR~~ | `050000014265` | 69.50 |  | tidak tampil | – | – | – | – | Hilang: mapping customer 1141100304 di-flag DELETION 05.11.2026 |

#### L-QM13: DO `0085006272` (SREASI), customer 1141000265, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAH8TH00 | `040000020690` | 50.14 |  | **50.14** | 48.50 | 51.50 | = | = |  |
| 2 | PAH8TSMD | `040000020690` | 3.27 | 13.27 (TRST-AISYAH 09.11.2026) | **13.27** | 12.00 | 18.00 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 3 | PAH8TSTD | `040000020690` | 0.36 | 27.36 (TRST-AISYAH 09.11.2026) | **27.36** | 25.00 | 32.00 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 4 | PAH8ELMD | `040000020690` | 1 | 178 (TRST-AISYAH 09.11.2026) | **178** | 150 | 220 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 5 | PAH8ELTD | `040000020690` | 92 | 72 (TRST-AISYAH 09.11.2026) | **72** | 50 | 80 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 6 | PAH8SHMD | `040000020690` | 1.90 | 4.90 (TRST-AISYAH 09.11.2026) | **4.90** | 3.00 | 5.00 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 7 | PAH8SHTD | `040000020690` | 0.37 | 1.37 (TRST-AISYAH 09.11.2026) | **1.37** | 0.50 | 1.50 | = asli | = | ZQM003 kolom NEW_VALUE = override |
| 8 | SEASSTUZ | `050000014269` | 42 |  | **42** | 38 | 44 | = | = |  |
| 9 | PEASFDUZ | `040000020894` | 0.543 |  | **0.543** | 0.400 | 0.700 | = | = |  |
| 10 | SEASODMZ | `050000014269` | 2.56 |  | **2.56** | 2.20 | 2.70 | = | = |  |

#### ML-QM01: DO `0085006276` (SRACBI), customer 1141100239, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PACBTH00 | `040000021076` | 17.95 |  | **17.95** | 17.46 | 18.54 | = | = |  |
| 2 | PACBTSMD | `040000021076` | 14.51 |  | **14.51** | 11.00 | 18.00 | = | = |  |
| 3 | PACBTSTD | `040000021076` | 28.15 |  | **28.15** | 22.00 | 35.00 | = | = |  |
| 4 | PACBELMD | `040000021076` | 160 |  | **160** | 120 | 240 | = | = |  |
| 5 | PACBELTD | `040000021076` | 49 |  | **49** | 30 | 90 | = | = |  |
| 6 | SACBSHMD | `050000014308` | 4.84 |  | **4.84** | 6.00 | 8.00 | = | = |  |
| 7 | SACBSHTD | `050000014308` | 7.01 |  | **7.01** | 7.00 | 9.00 | = | = |  |
| 8 | SACBHZ00 | `050000014308` | 2.21 |  | **2.21** | 1.50 | 2.50 | = | = |  |
| 9 | SACBG400 | `050000014308` | 88 |  | **88** | 85 | 100 | = | = |  |
| 10 | SACBSIIN | `050000014308` | 111 |  | **111** | 102 | 108 | = | = |  |
| 11 | SACBSIOT | `050000014308` | 110 |  | **110** | 102 | 108 | = | = |  |
| 12 | PACBSSIN | `040000021076` | 294 |  | **294** | 200 | 400 | = | = |  |
| 13 | PACBSSOT | `040000021076` | 267 |  | **267** | 200 | 400 | = | = |  |
| 14 | SACBFDIN | `050000014308` | 0.265 |  | **0.265** | 0.200 | 0.400 | = | = |  |

#### ML-QM02: DO `0085006277` (SRACBI), customer 1141100081, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PACBTH00 | `040000021077` | 17.87 |  | **17.87** | 17.46 | 18.54 | = | = |  |
| 2 | PACBTSMD | `040000021077` | 15.81 |  | **15.81** | 11.00 | 18.00 | = | = |  |
| 3 | PACBTSTD | `040000021077` | 25.75 |  | **25.75** | 22.00 | 35.00 | = | = |  |
| 4 | PACBELMD | `040000021077` | 185 |  | **185** | 120 | 240 | = | = |  |
| 5 | PACBELTD | `040000021077` | 56 |  | **56** | 30 | 90 | = | = |  |
| 6 | SACBSHMD | `050000014311` | 6.93 |  | **6.93** | 6.00 | 8.00 | = | = |  |
| 7 | SACBSHTD | `050000014311` | 8.83 |  | **8.83** | 7.00 | 9.00 | = | = |  |
| 8 | SACBHZ00 | `050000014311` | 1.72 |  | **1.72** | 1.50 | 2.50 | = | = |  |
| 9 | SACBG400 | `050000014311` | 91 |  | **91** | 85 | 100 | = | = |  |
| 10 | SACBSIIN | `050000014311` | 108 |  | **108** | 102 | 108 | = (fix) | = | Sebelum fix ZQM003 106 (rata-rata nilai unik, lihat 0.6.3) |
| 11 | SACBSIOT | `050000014311` | 107 |  | **107** | 102 | 108 | = (fix) | = | Sebelum fix ZQM003 106 (rata-rata nilai unik, lihat 0.6.3) |
| 12 | PACBSSIN | `040000021077` | 294 |  | **294** | 200 | 400 | = | = |  |
| 13 | PACBSSOT | `040000021077` | 267 |  | **267** | 200 | 400 | = | = |  |
| 14 | SACBFDIN | `050000014311` | 0.275 |  | **0.275** | 0.200 | 0.400 | = | = |  |

#### ML-QM03: DO `0085006278` (SRGLBI), customer 1141000131, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAH8TSMD | `040000021013` | 0.00 |  | **0.00** | 12.00 | 18.00 | = | = |  |
| 2 | PAH8TSTD | `040000021013` | 0.00 |  | **0.00** | 25.00 | 32.00 | = | = |  |
| 3 | PAH8ELMD | `040000021013` | 0 |  | **0** | 150 | 220 | = | = |  |
| 4 | PAH8ELTD | `040000021013` | 0 |  | **0** | 50 | 80 | = | = |  |
| 5 | PGLASHMD | `040000021042` | 2.62 |  | **2.62** | 3.00 | 5.00 | = | = |  |
| 6 | PGLASHTD | `040000021042` | 0.34 |  | **0.34** | 0.00 | 2.00 | = | = |  |
| 7 | SGLASTCD | `050000014297` | 42 |  | **42** | 40 | 44 | = (fix) | = | Sebelum fix ZQM003 41 (lihat 0.6.3) |
| 8 | SGLASTMZ | `050000014297` | 52 |  | **52** | 38 | 58 | = (fix) | = | Sebelum fix ZQM003 51 (lihat 0.6.3) |
| 9 | PGLAG6CD | `040000021042` | 636 |  | **636** | 600 | 660 | = | = |  |
| 10 | PGLBOD00 | `040000021052` | 2.38 |  | **2.38** | 2.20 | 2.80 | = (fix) | = | Sebelum fix ZQM003 2.41 (lihat 0.6.3) |

#### ML-QM04: DO `0085006279` (SREC7I), customer 1141100236, mapping umum

**Acuan lama (16 Nov 2026, sebelum aturan JR 26 Nov). Disimpan sebagai riwayat, jangan dipakai untuk compare setelah 26 Nov.**

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | SVLCTSMD | `050000014331` | 16.15 |  | **16.15** | 12.00 | 0.00 | = | = |  |
| 2 | SVLCTSTD | `050000014331` | 24.17 |  | **24.17** | 22.00 | 0.00 | = | = |  |
| 3 | SVLCELMD | `050000014331` | 237 |  | **237** | 0 | 300 | = | = |  |
| 4 | SVLCELTD | `050000014331` | 73 |  | **73** | 0 | 80 | = | = |  |
| 5 | SVLCSHMD | `050000014331` | 0.00 |  | **0.00** | 0.00 | 5.00 | = | = |  |
| 6 | SVLCSHTD | `050000014331` | 0.00 |  | **0.00** | 0.00 | 4.00 | = | = |  |
| 7 | SEC7STCD | `050000014339` | 39 |  | **39** | 38 | 42 | = | = |  |
| 8 | PEC7FDCD | `040000021127` | 0.540 |  | **0.540** | 0.300 | 0.800 | = | = |  |
| 9 | SEC7MVTR | `050000014339` | 0.07 |  | **0.07** | 0.05 | 0.15 | = | = |  |
| 10 | SEC7O2TR | `050000014339` | 0.07 |  | **0.07** | 0.05 | 0.15 | = | = |  |

**Acuan aktif (26 Nov 2026, setelah `GET_JR_PREV_LOT` di DEV)**, `outputs/MT_20261126_dev_after_jrprev.txt`. JR `V EC7 116 001` dan `002` (awal November, tanpa hasil) sekarang mengambil lot `040000021117` = `V EC7 106 001` (Oktober, COF 0.400). `R EC7 106 001` tetap kosong. Detail: `docs/REGRESI_JR_PREV_SEQ_20261126.md`.

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | SVLCTSMD | `050000014331` | 16.15 |  | **16.15** | 12.00 | 0.00 | = | = | Tidak berubah |
| 2 | SVLCTSTD | `050000014331` | 24.17 |  | **24.17** | 22.00 | 0.00 | = | = | Tidak berubah |
| 3 | SVLCELMD | `050000014331` | 237 |  | **237** | 0 | 300 | = | = | Tidak berubah |
| 4 | SVLCELTD | `050000014331` | 73 |  | **73** | 0 | 80 | = | = | Tidak berubah |
| 5 | SVLCSHMD | `050000014331` | 0.00 |  | **0.00** | 0.00 | 5.00 | = | = | Tidak berubah |
| 6 | SVLCSHTD | `050000014331` | 0.00 |  | **0.00** | 0.00 | 4.00 | = | = | Tidak berubah |
| 7 | SEC7STCD | `050000014339` | 39 |  | **39** | 38 | 42 | = | = | Tidak berubah |
| 8 | PEC7FDCD | `040000021127` | 0.470 |  | **0.470** | 0.300 | 0.800 | = | = | Rata-rata R116 001 0.540, R116 002 0.540, V116 001 0.400, V116 002 0.400 (V dari Okt `V EC7 106 001`); lama 0.540 |
| 9 | SEC7MVTR | `050000014339` | 0.07 |  | **0.07** | 0.05 | 0.15 | = | = | Tidak berubah |
| 10 | SEC7O2TR | `050000014339` | 0.07 |  | **0.07** | 0.05 | 0.15 | = | = | Tidak berubah |

#### Data uji alias (MIXED): DO `0085006281` (SRAABI), customer 1141000512, mapping umum

| SEQ | MIC | Lot (INSLOT) | Nilai asli | Override ZLOG_COA | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:-:|--:|--:|--:|--:|--:|--:|:-:|:--|
| 1 | PAABTH00 | `000000000000` | 0.00 |  | **0.00** | 19.40 | 20.60 | = | = |  |
| 2 | PAABTSMD | `000000000000` | 0.00 |  | **0.00** | 11.00 | 18.00 | = | = |  |
| 3 | PAABTSTD | `000000000000` | 0.00 |  | **0.00** | 22.00 | 35.00 | = | = |  |
| 4 | PAABELMD | `000000000000` | 0 |  | **0** | 120 | 240 | = | = |  |
| 5 | PAABELTD | `000000000000` | 0 |  | **0** | 30 | 90 | = | = |  |
| 6 | PAABSHMD | `000000000000` | 0.00 |  | **0.00** | 3.00 | 5.00 | = | = |  |
| 7 | PAABSHTD | `000000000000` | 0.00 |  | **0.00** | 0.00 | 3.00 | = | = |  |
| 8 | PAABHZ00 | `000000000000` | 0.00 |  | **0.00** | 1.00 | 2.00 | = | = |  |
| 9 | PAABG400 | `000000000000` | 0 |  | **0** | 90 | 100 | = | = |  |
| 10 | SAABSTTR | `000000000000` | 0 |  | **0** | 38 | 42 | = | = |  |
| 11 | PAABFDNT | `000000000000` | 0.000 |  | **0.000** | 0.300 | 0.500 | = | = |  |


#### Data uji alias: DO `0085006280` (SRAABI + SRABDI, alias PLE-22)

Before alias: ZQM002 dan ZQM003 **kosong**, program STOP "Material belum dimapping di ZMAP_COA" (SRABDI tanpa mapping). Expected setelah alias: `docs/DATA_UJI_ALIAS_DEV_20261113.md`. Hasil after patch alias (9 MIC, limit per MIC): `docs/IMPLEMENTASI_ALIAS_HARNESS_20261116.md` §3, mentah di `outputs/LIMIT_20261116_after_alias.txt`.

After alias (DEV 17 Nov): 1 COA PLE-22 / SRAACI, 9 MIC PAAC* (RULE dari PAAB*/PABD*), semua value 0 dan INSLOT kosong: lot JR Z02 tanpa hasil dan program memilih lot Z03 (Surface Tension saja), lihat `docs/ANALISIS_PEMILIHAN_LOT_JR_20261116.md`. Header EXEC PLE-22, width 1,000;500. Kolom Material ZQM002 = SRAACI.

#### Data uji AL-VALUE1: DO `0085006282` (SRAABI × 3 roll, alias PLE-22 → SRAACI), customer 1141000514

Roll 0000361723 / 0000361460 / 0000361563 → lot JR 040000000189 / 040000000635 / 040000006674 (masing-masing hanya Z02). Lot wakil ZQM002 = 040000006674. Header EXEC PLE-22, width 830;870;985.

| SEQ | MIC COA | MIC batch | Lot 189 | Lot 635 | Lot 6674 | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:--|--:|--:|--:|--:|--:|--:|:-:|:-:|:--|
| 1 | PAACTH00 | PAABTH00 | 19.9788 | 19.8890 | 20.2908 | **20.05** | 19.40 | 20.60 | = | = | |
| 2 | PAACTSMD | PAABTSMD | 13.81 | 12.85 | 14.06 | **13.57** | 11.00 | 18.00 | = | = | |
| 3 | PAACTSTD | PAABTSTD | 31.77 | 31.50 | 34.25 | **32.51** | 22.00 | 35.00 | = | = | Method mapping customer; limit master SRAABI (Opsi D) |
| 4 | PAACELMD | PAABELMD | 188.26 | 170.08 | 178.04 | **179** | 120 | 240 | = | = | Limit master SRAABI (Opsi D) |
| 5 | PAACELTD | PAABELTD | 46.66 | 41.57 | 42.31 | **44** | 30 | 90 | = | = | |
| 6 | PAACSHMD | PAABSHMD | 3.8933 | 4.2900 | 3.3800 | **3.85** | 3.00 | 5.00 | = | = | |
| 7 | PAACSHTD | PAABSHTD | 1.0267 | 1.6133 | 1.2567 | **1.30** | 0.00 | 3.00 | = | = | Limit master SRAABI (Opsi D) |
| 8 | PAACHZ00 | PAABHZ00 | 1.6787 | 2.0627 | 1.3880 | **1.71** | 1.00 | 2.00 | = | = | |
| 9 | PAACG400 | PAABG400 | 95.9667 | 94.2667 | 96.3444 | **96** | 90 | 100 | = | = | Limit master SRAABI (Opsi D) |

#### Data uji AL-VALUE2: DO `0085006284` (SRAABI + SRAAAI, alias PLE-22 → SRAACI), customer 1141000514

SRAABI roll 0000401403 → lot JR 040000006594; SRAAAI roll 0000362398 (PLE-18) → lot JR 040000007777. Masing-masing 2 baris split ZB (batch sama). Lot wakil ZQM002 = 040000007777 (SRAAAI). Header EXEC PLE-22, width 700;860.

| SEQ | MIC COA | SRAABI (lot 6594) | SRAAAI (lot 7777) | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|--:|--:|--:|--:|--:|:-:|:-:|:--|
| 1 | PAACTH00 | PAABTH00 19.9100 | PAAATH00 18.1031 | **19.01** | 17.46 | 18.54 | = | = | **Out limit**: limit dari spec lot wakil SRAAAI (18 µm) |
| 2 | PAACTSMD | 14.0600 | 12.9989 | **13.53** | 11.00 | 18.00 | = | = | |
| 3 | PAACTSTD | 34.2500 | 32.5311 | **33.39** | 22.00 | 35.00 | = | = | Method mapping customer; limit master wakil SRAAAI (Opsi D) |
| 4 | PAACELMD | 178.04 | 180.5333 | **179** | 120 | 240 | = | = | Limit master (Opsi D) |
| 5 | PAACELTD | 42.31 | 43.7778 | **43** | 30 | 90 | = | = | |
| 6 | PAACSHMD | 3.7567 | 3.7600 | **3.76** | 3.00 | 5.00 | = | = | |
| 7 | PAACSHTD | 2.5533 | 2.6800 | **2.62** | 0.00 | 3.00 | = | = | Limit master (Opsi D); tidak lagi out limit (dulu upper mapping 2.00) |
| 8 | PAACHZ00 | 1.4340 | 1.3120 | **1.37** | 1.00 | 2.00 | = | = | |
| 9 | PAACG400 | 96.70 | 96.6667 | **97** | 90 | 100 | = | = | Limit master (Opsi D) |

Kolom Lower/Upper di tabel AL-VALUE1/2 di atas **sudah versi Opsi D** (diperbarui 27 Nov 2026 dari regresi DEV `outputs/MT_20261127_dev_after_rollback_micver_full.txt`; versi alias_v2 sebelumnya: TSTD 26.00–34.00, ELMD 140.00–230.00, SHTD upper 2.00, G400 lower 92.00). **Sejak Opsi D (sandbox 17 Nov 2026)** limit = master data material asli roll wakil: DO 6282 TSTD 22.00–35.00, ELMD 120–240, SHTD 0.00–3.00, G400 90–100 (lainnya sama); DO 6284 sama tetapi TH00 17.46–18.54 (wakil SRAAAI) dan SHTD 2.62 tidak lagi out limit; DO 6280 dari QPMK SRABDI (TSTD 28.00–35.00, ELMD 150–220, SHTD 0.50–1.50, G400 90–99). Rincian `docs/IMPLEMENTASI_ALIAS_HARNESS_20261116.md` §13. Menurut QA, material dalam 1 alias pasti punya spec sama; DO 6280/6284 sengaja memakai material dengan spec berbeda.

#### AL-VALUE1/2 tanpa alias (DEV AIX setelah rollback 17 Nov 2026)

Program DEV = fix ZQM003 tanpa alias, sehingga ZZALIAS diabaikan dan tiap material memakai mapping ZMAP_COA material aslinya. Output `outputs/MT_20261117_dev_rollback_alias.txt` (DO 6282) dan `outputs/MT_20261117_dev_rollback_do6284.txt` (DO 6284, tanpa EXEC). Value = rata-rata lot yang sama dengan tabel di atas.

**DO 0085006282 (SRAABI, mapping umum SRAABI, 11 MIC):** PAABTH00 20.05 · PAABTSMD 13.57 · PAABTSTD 32.51 · PAABELMD 179 · PAABELTD 44 · PAABSHMD 3.85 · PAABSHTD 1.30 · PAABHZ00 1.71 · PAABG400 96 (9 MIC ini sama dengan versi alias), ditambah SAABSTTR 40 (lot SR 050000007570) dan PAABFDNT 0.390. Limit dari spec lot SRAABI (mis. TSTD 22.00–35.00, ELMD 120–240), method mapping SRAABI. EXEC header PLE-22 (header lama memakai ZZALIAS), width 870 (roll wakil saja).

**DO 0085006284 (SRAABI + SRAAAI):** ZQM002 menampilkan 2 kelompok material terpisah. EXEC **ditolak** program: "Tipe film tidak boleh berbeda!" (perilaku as-is, inilah yang diselesaikan alias).

| Material | Lot | MIC dan value (ZQM002 = ZQM003) |
|---|---|---|
| SRAABI (mapping SRAABI, 11 MIC, SEQ 001–011) | 040000006594 | PAABTH00 19.91 · TSMD 14.06 · TSTD 34.25 · ELMD 178 · ELTD 42 · SHMD 3.76 · SHTD 2.55 · HZ00 1.43 · G400 97 · SAABSTTR 40 (050000007532) · PAABFDNT 0.390 |
| SRAAAI (mapping SRAAAI, 11 MIC, SEQ_NO kosong → 999) | 040000007777 | PAAATSMD 13.00 · TSTD 32.53 · ELMD 181 · ELTD 44 · SHMD 3.76 · SHTD 2.68 · HZ00 1.31 · G400 97 · SAAASTTR 40 (050000010402) · PAAAFDNT 0.380 · PAAAFDTR 0.500. **Tanpa Thickness** (tidak ada di mapping SRAAAI) |

Semua value = nilai lot di tabel AL-VALUE2 di atas (dibulatkan sesuai desimal MIC).
#### Data uji TTA-OUTSOURCE: DO `0085006285` (SRCBUX, 3 roll TTA), customer 1141000514

Roll 9000377390 / 391 / 392 (ZZPRODLINE Z3, ZZALIAS AZ-12 → SREZAI tanpa mapping → as-is SRCBUX) → SRCBUO (PO, vendor batch) → SRSEFI di TTA2 (tanpa lot) → JRSEFI 0000371969 → lot JR `040000015885`. Mapping SRCBUX umum (data uji). Header EXEC AZ-12, width 100.

| SEQ | MIC COA | Stage | MIC lot | Nilai lot | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|:--|:--|--:|--:|--:|--:|:-:|:-:|:--|
| 1 | PCADTH00 | JR BF | PSEFTH00 | 12.0000 | **12.00** | 11.64 | 12.35 | = | = | |
| 2 | PCADTSMD | JR BF | PSEFTSMD | 23.0000 | **23.00** | 16.00 | 26.00 | = | = | |
| 3 | PCADTSTD | JR BF | PSEFTSTD | 27.0000 | **27.00** | 18.00 | 30.00 | = | = | |
| 4 | PCADELMD | JR BF | PSEFELMD | 132.6667 | **133** | 70 | 150 | = | = | |
| 5 | PCADELTD | JR BF | PSEFELTD | 122.6667 | **123** | 60 | 120 | = | = | Out limit |
| 6 | PCADSHMD | JR BF | PSEFSHMD | 2.0000 | **2.00** | 1.00 | 3.00 | = | = | |
| 7 | PCADSHTD | JR BF | PSEFSHTD | 0.3000 | **0.30** | 0.00 | 0.50 | = | = | |
| 8 | PCADHZ00 | JR BF | PSEFHZ00 | 2.0000 | **2.00** | 1.50 | 2.50 | = | = | |
| 9 | PCADG400 | JR BF | PSEFG400 | 127.6667 | **128** | 120 | 140 | = | = | |
| 10 | PCADSTNT | SR BF | – | – | **0** | 44 | 50 | = | = | SR TTA tanpa lot (keputusan QA); limit QPMK |

Sebelum logika TTA: semua value 0, lot kosong (`outputs/test_data_tta_20261117/MT_do6285_baseline.txt`).

#### Data uji TTA-CONVERTING: DO `0085006286` (SREYAI, 2 roll SR converting), customer 1141000514

Rantai: SRCBUX TTA `9000377412`–`414` (9*, Z3) dikonsumsi order JR conv `100000073548` (ZP04, JREYAI, batch `0000407417`, lot Z02 `040000021140`) lewat GI 261 (doc `4900436266`). JR itu dikonsumsi order ZCA2 `100000073549` (GI doc `4900436267`) yang terhubung ke order PPA2 `A29000009001` lewat `AFPO-MILL_OC_AUFNR_U`; SR conv SREYAI batch `0000407419` / `0000407420` di-GR 101. Pasangan GR 101 dan GI 261 dicocokkan program lewat `MKPF-BKTXT` yang sama (level JR = nomor roll JR, level SR = nomor order gabungan). Nilai base film diambil dari lot JR TTA `040000015885` (jalur SRCBUX, vendor batch, SRSEFI, JRSEFI). Mapping SREYAI umum (data uji, 10 MIC). Header EXEC KEZ-11, width 460.

| SEQ | MIC COA | Nilai lot | **Nilai print ZQM002** | **Lower** | **Upper** | ZQM003 nilai | ZQM003 limit | Catatan |
|:-:|:--|--:|--:|--:|--:|:-:|:-:|:--|
| 1 | PEYATH00 | 12.00 | **12.00** | 11.64 | 12.35 | = | = | ZQM002 menampilkan limit bulat 12\|12, lihat catatan |
| 2 | PEYATSMD | 23.00 | **23.00** | 16.00 | 26.00 | = | = | |
| 3 | PEYATSTD | 27.00 | **27.00** | 18.00 | 30.00 | = | = | |
| 4 | PEYAELMD | 133 | **133** | 70 | 150 | = | = | |
| 5 | PEYAELTD | 123 | **123** | 60 | 120 | = | = | Out limit |
| 6 | PEYASHMD | 2.00 | **2.00** | 1.00 | 3.00 | = | = | |
| 7 | PEYASHTD | 0.30 | **0.30** | 0.00 | 0.50 | = | = | ZQM002 limit tampil 0\|1 |
| 8 | PEYAHZ00 | 2.00 | **2.00** | 1.50 | 2.50 | = | = | ZQM002 limit tampil 2\|3 |
| 9 | PEYAG400 | 128 | **128** | 120 | 140 | = | = | |
| 10 | PEYASTNT | 47 | **47** | 44 | 50 | belum dicek | belum dicek | Sejak 24.11.2026 mapping ZMAP_COA = JR Base Film (TRST-AISYAH): nilai dari lot JR TTA `040000015885` (PSEFSTNT 47). Sebelumnya 0 (lot Z04 SR conv kosong), lihat §0.6.1 |

Catatan:
- ZQM002 = EXEC = ZQM003 untuk value (10/10) per 18 Nov. PEYASTNT setelah perubahan mapping 24 Nov (47) baru dicek di ZQM002 (harness), ZQM003/EXEC belum. Header EXEC KEZ-11.
- Limit ZQM002 enam baris (PEYATH00, PEYATSMD, PEYATSTD, PEYASHMD, PEYASHTD, PEYAHZ00) tampil bulat, sedangkan ZQM003/EXEC tampil desimal. Penyebabnya MIC PEYA* tidak ada di QPMK DEV, sehingga desimal MIC (STELLEN) 0. Bukan bug program. DO lama memakai MIC yang ada di QPMK (STELLEN 2) dan tetap desimal.
- Sebelum patch converting: lot dan value base film salah/0 (`outputs/test_data_tta_20261118/MT_do6286_baseline.txt`); sesudah patch: `MT_do6286_tta.txt`.
- Hasil inspeksi lot JR conv `040000021140` dan lot Z04 SR conv sengaja belum diisi.

#### Data uji JR-NOLOT: DO `0085003759` (SRAAAI, 5 roll), customer 1141000033, mapping umum

Data lama DEV (Juli 2016), tidak ada data baru dibuat. Roll SR `0000353057`–`0000353061` berasal dari JR `5 AAA 076 002` (batch `0000353010`) yang **tidak punya lot Z02/Z03 sama sekali**. Program mencari ke sequence sebelumnya: `5 AAA 076 001` (batch `0000352999`) punya lot Z02 `040000009481` dengan hasil. Header EXEC PLE-18, width 950. Acuan raw: `outputs/test_data_jrnolot_20261127/MT_jrnolot_existing.txt` (27 Nov 2026, program DEV apa adanya).

| SEQ | MIC COA | Deskripsi | Lower | Upper | Lot | Nilai QAMR | **Nilai print ZQM002** | EXEC | ZQM003 | Program lama |
|:-:|:--|:--|--:|--:|:--|--:|--:|:-:|:-:|--:|
| 1 | PAAAELMD | Elongation MD | 120 | 240 | `040000009481` | 139 | **139** | = | = | 0 |
| 2 | PAAAELTD | Elongation TD | 30 | 90 | `040000009481` | 40 | **40** | = | = | 0 |
| 3 | PAAAFDNT | COF Untreated Side Dyn | 0.300 | 0.500 | `040000009481` | 0.400 | **0.400** | = | = | 0.000 |
| 4 | PAAAFDTR | COF Treated Side Dyn | 0.300 | 0.600 | `040000009481` | 0.400 | **0.400** | = | = | 0.000 |
| 5 | PAAAG400 | Gloss 45° | 90 | 100 | `040000009481` | 99 | **99** | = | = | 0 |
| 6 | PAAAHZ00 | Haze | 1.00 | 2.00 | `040000009481` | 1.00 | **1.00** | = | = | 0.00 |
| 7 | PAAASHMD | Shrinkage MD | 3.00 | 5.00 | `040000009481` | 4.00 | **4.00** | = | = | 0.00 |
| 8 | PAAASHTD | Shrinkage TD | 0.00 | 3.00 | `040000009481` | 4.00 | **4.00** | = | = | 0.00 (out limit, data) |
| 9 | PAAATSMD | Tensile Strength MD | 11.00 | 18.00 | `040000009481` | 12.00 | **12.00** | = | = | 0.00 |
| 10 | PAAATSTD | Tensile Strength TD | 22.00 | 35.00 | `040000009481` | 23.00 | **23.00** | = | = | 0.00 |
| 11 | SAAASTTR | Surface Tension Treated Side | 38 | 42 | `050000010863` (SR) | 55 | **55** | = | = | 55 (out limit, data) |

#### Data uji JR-NOLOT-1MIC: DO `0085003757` (SRAAAI, 6 roll), customer 1141000033, mapping umum

Data lama DEV (Juni 2016). Roll SR `0000352989`–`0000352994` dari JR `5 AAA 066 010` (batch `0000352995`, tanpa lot). Pencarian berhenti di `5 AAA 066 002` (batch `0000352921`), lot Z02 `040000009460`, karena lot itu punya hasil, tetapi hasilnya hanya PAAATH00 (tidak ada di mapping). Hasil: lot JR tampil `040000009460`, **semua 11 MIC = 0** (SAAASTTR 0, lot SR kosong). Program lama: semua 0, lot kosong. EXEC header PLE-18, width 1,250. ZQM002 = EXEC = ZQM003.

#### PERF-DO-BESAR: DO `0085006288` (SRA9JI, SRAABI, SRAAAI), customer `1141000416`

- **Opsi 1 (Utama / Default):** kolom **Nilai asli (Opsi 1)** = `0` / `0.00` / `0.000` (tanpa override `ZLOG_COA`).
- **Opsi 2 (Opsional):** kolom **Override ZLOG_COA (Opsi 2)** (`TRST-AISYAH` 03.12.2026 untuk 14 MIC `SRA9JI`; `TRST-BUDI` 08.12.2026 untuk 20 MIC `SRAABI`/`SRAAAI`, `PAABSHTD`/`PAAASHTD`/`SA9JMVTR`/`SA9JDING` tetap `0` dalam batas).

| Material | SEQ | MIC | Lot (INSLOT) | Nilai asli (Opsi 1 - Utama) | Override ZLOG_COA (Opsi 2) | **Nilai print ZQM002 (Opsi 2)** | **Lower** | **Upper** | ZQM003 nilai (Opsi 1) | ZQM003 limit |
|:--|:-:|:--|:-:|--:|--:|--:|--:|--:|:-:|:-:|
| SRA9JI | 001 | SA9JSTMZ | `000000000000` | 0 | 39 (TRST-AISYAH 03.12.2026) | **39** | 38 | 58 | = asli | = |
| SRA9JI | 002 | SA9JSTUZ | `000000000000` | 0 | 115 (TRST-AISYAH 03.12.2026) | **115** | 110 | 120 | = asli | = |
| SRA9JI | 003 | SA9JSR00 | `000000000000` | 0 | 1600 (TRST-AISYAH 03.12.2026) | **1600** | 1500 | 2000 | = asli | = |
| SRA9JI | 004 | SA9JMD00 | `000000000000` | 0.00 | 24 (TRST-AISYAH 03.12.2026) | **24** | 10.00 | 25.00 | = asli | = |
| SRA9JI | 005 | SA9JML00 | `000000000000` | 0.00 | 1700 (TRST-AISYAH 03.12.2026) | **1700** | 1700.00 | 2500.00 | = asli | = |
| SRA9JI | 006 | SA9JFDMZ | `000000000000` | 0.000 | 0.800 (TRST-AISYAH 03.12.2026) | **0.800** | 0.600 | 1.000 | = asli | = |
| SRA9JI | 007 | SA9JFSMZ | `000000000000` | 0.000 | 0.800 (TRST-AISYAH 03.12.2026) | **0.800** | 0.600 | 1.000 | = asli | = |
| SRA9JI | 008 | SA9JFDUZ | `000000000000` | 0.000 | 0.750 (TRST-AISYAH 03.12.2026) | **0.750** | 0.600 | 1.000 | = asli | = |
| SRA9JI | 009 | SA9JFSUZ | `000000000000` | 0.000 | 0.650 (TRST-AISYAH 03.12.2026) | **0.650** | 0.600 | 1.000 | = asli | = |
| SRA9JI | 010 | SA9JODMZ | `000000000000` | 0.00 | 2.27 (TRST-AISYAH 03.12.2026) | **2.27** | 2.25 | 3.50 | = asli | = |
| SRA9JI | 011 | SA9JBRMZ | `000000000000` | 0 | 500 (TRST-AISYAH 03.12.2026) | **500** | 400 | 900 | = asli | = |
| SRA9JI | 012 | SA9JBCMZ | `000000000000` | 0 | 600 (TRST-AISYAH 03.12.2026) | **600** | 400 | 900 | = asli | = |
| SRA9JI | 013 | SA9JBLMZ | `000000000000` | 0 | 600 (TRST-AISYAH 03.12.2026) | **600** | 400 | 900 | = asli | = |
| SRA9JI | 014 | SA9JMVTR | `000000000000` | 0.00 |  | **0.00** | 0.00 | 1.00 | = asli | = |
| SRA9JI | 015 | SA9JO2TR | `000000000000` | 0.00 | 40 (TRST-AISYAH 03.12.2026) | **40** | 30.00 | 50.00 | = asli | = |
| SRA9JI | 016 | SA9JDING | `000000000000` | 0 |  | **0** | 0 | 0 | = asli | = |
| SRAABI | 001 | PAABTH00 | `000000000000` | 0.00 | 20.00 (TRST-BUDI 08.12.2026) | **20.00** | 19.40 | 20.60 | = asli | = |
| SRAABI | 002 | PAABTSMD | `000000000000` | 0.00 | 14.50 (TRST-BUDI 08.12.2026) | **14.50** | 11.00 | 18.00 | = asli | = |
| SRAABI | 003 | PAABTSTD | `000000000000` | 0.00 | 28.50 (TRST-BUDI 08.12.2026) | **28.50** | 22.00 | 35.00 | = asli | = |
| SRAABI | 004 | PAABELMD | `000000000000` | 0 | 180 (TRST-BUDI 08.12.2026) | **180** | 120 | 240 | = asli | = |
| SRAABI | 005 | PAABELTD | `000000000000` | 0 | 60 (TRST-BUDI 08.12.2026) | **60** | 30 | 90 | = asli | = |
| SRAABI | 006 | PAABSHMD | `000000000000` | 0.00 | 4.00 (TRST-BUDI 08.12.2026) | **4.00** | 3.00 | 5.00 | = asli | = |
| SRAABI | 007 | PAABSHTD | `000000000000` | 0.00 |  | **0.00** | 0.00 | 3.00 | = asli | = |
| SRAABI | 008 | PAABHZ00 | `000000000000` | 0.00 | 1.50 (TRST-BUDI 08.12.2026) | **1.50** | 1.00 | 2.00 | = asli | = |
| SRAABI | 009 | PAABG400 | `000000000000` | 0 | 95 (TRST-BUDI 08.12.2026) | **95** | 90 | 100 | = asli | = |
| SRAABI | 010 | SAABSTTR | `000000000000` | 0 | 40 (TRST-BUDI 08.12.2026) | **40** | 38 | 42 | = asli | = |
| SRAABI | 011 | PAABFDNT | `000000000000` | 0.000 | 0.400 (TRST-BUDI 08.12.2026) | **0.400** | 0.300 | 0.500 | = asli | = |
| SRAAAI | 999 | PAAAELMD | `000000000000` | 0 | 180 (TRST-BUDI 08.12.2026) | **180** | 120 | 240 | = asli | = |
| SRAAAI | 999 | PAAAELTD | `000000000000` | 0 | 60 (TRST-BUDI 08.12.2026) | **60** | 30 | 90 | = asli | = |
| SRAAAI | 999 | PAAAFDNT | `000000000000` | 0.000 | 0.400 (TRST-BUDI 08.12.2026) | **0.400** | 0.300 | 0.500 | = asli | = |
| SRAAAI | 999 | PAAAFDTR | `000000000000` | 0.000 | 0.450 (TRST-BUDI 08.12.2026) | **0.450** | 0.300 | 0.600 | = asli | = |
| SRAAAI | 999 | PAAAG400 | `000000000000` | 0 | 95 (TRST-BUDI 08.12.2026) | **95** | 90 | 100 | = asli | = |
| SRAAAI | 999 | PAAAHZ00 | `000000000000` | 0.00 | 1.50 (TRST-BUDI 08.12.2026) | **1.50** | 1.00 | 2.00 | = asli | = |
| SRAAAI | 999 | PAAASHMD | `000000000000` | 0.00 | 4.00 (TRST-BUDI 08.12.2026) | **4.00** | 3.00 | 5.00 | = asli | = |
| SRAAAI | 999 | PAAASHTD | `000000000000` | 0.00 |  | **0.00** | 0.00 | 3.00 | = asli | = |
| SRAAAI | 999 | PAAATSMD | `000000000000` | 0.00 | 14.50 (TRST-BUDI 08.12.2026) | **14.50** | 11.00 | 18.00 | = asli | = |
| SRAAAI | 999 | PAAATSTD | `000000000000` | 0.00 | 28.50 (TRST-BUDI 08.12.2026) | **28.50** | 22.00 | 35.00 | = asli | = |
| SRAAAI | 999 | SAAASTTR | `000000000000` | 0 | 40 (TRST-BUDI 08.12.2026) | **40** | 38 | 42 | = asli | = |

#### AL-BASEFILM (MZOB-18): DO `0085461246` (SRGA1I + SREAII + SRE1AI), customer PRIMAPLAS

Replika persis DO PRD (data PRD disalin ke sandbox-new + DEV 17 Des 2026, log + rollback `outputs/test_data_mzob18_20261216/exact/README.md`). Roll SRE1AI ber-ZZALIAS `MZOB-18` → SREAII. MIC base film `PW18*` tidak ada di plan SR/JR converting SREAII, sehingga program as-is memberi `NONE` dan SRE1AI berdiri sendiri (sama dengan PRD).

| Material COA | SEQ | MIC | Lot | As-is DEV (= PRD) | Fix (simulasi pool) |
|:--|:-:|:--|:-:|--:|--:|
| SRGA1I | 001–011 | PGA1TH00 19.00 · PAH6TSMD/TSTD 0.00 · PAH6ELMD/ELTD 0 · PGA1SHMD 2.54 · PGA1SHTD 2.31 · SGA1STCD 58 · SGA1HZ00 2.89 · SGA1MVTR/O2TR 0.00 | 040001071068 / 040001070152 / 050001554982 | sama | sama |
| SREAII | 001 | PW18TH00 | 040001078680 | 18.02 | **18.00** |
| SREAII | 002 | PW18TSMD | 040001078680 | 13.50 | 13.50 |
| SREAII | 003 | PW18TSTD | 040001078680 | 25.24 | 25.24 |
| SREAII | 004 | PW18ELMD | 040001078680 | 202 | 202 |
| SREAII | 005 | PW18ELTD | 040001078680 | 84 | 84 |
| SREAII | 006 | PW18SHMD | 040001078680 | 3.41 | **3.40** |
| SREAII | 007 | PW18SHTD | 040001078680 | 0.08 | **0.09** |
| SREAII | 008 | SEAISTUZ | 050001571301 | 42 | **41** |
| SREAII | 009 | PEAIFDUZ | 040001079710 | 0.622 (PRD 0.620) | **0.626** |
| SREAII | 010 | SEAIMVTR | 050001571301 | 0.19 | 0.19 |
| SREAII | 011 | SEAIO2TR | 050001571301 | 13.26 | 13.26 |
| SREAII | 012 | SEAIODMZ | 050001571301 | 2.68 | 2.68 |
| SRE1AI | 001–012 | PW18TH00 17.95 · PW18TSMD/TSTD 0.00 · PW18ELMD/ELTD 0 · PW18SHMD 3.40 · PW18SHTD 0.15 · SE1ASTUZ 40 · PE1AFDUZ 0.643 · SE1AMVTR/O2TR 0.00 · SE1AODMZ 2.63 | 040001077114 / 050001568976 / 040001078591 | kelompok sendiri (7 MIC `PW18*` NONE) | **tergabung ke SREAII** (PW18* = MAP, 5 MIC lain = RULE) |

Raw: as-is `outputs/test_data_mzob18_20261216/fix/REG_orig.txt`, fix `REG_fix.txt`; nilai PRD `outputs/test_data_mzob18_20261216/exact/prd_expected.txt`.

#### 0.6.3 ZQM003 vs ZQM002: bug nilai unik dan perbaikannya (16 Nov 2026)

**Sebelum fix** (program DEV AIX sampai 16 Nov 2026, sudah ada paling lambat 19 Sep 2026): ZQM003 merata-rata nilai **unik** per VBELN + MATNR + MIC, ZQM002 merata-rata per lot. Contoh DO 77 SACBSIIN: lot 050000014309 = 111, …310 = 111, …311 = 101 → ZQM003 (111 + 101) / 2 = 106, ZQM002 (111 + 111 + 101) / 3 = 108. Dilaporkan juga oleh TRST-AISYAH (dulu hanya ZQM002 yang diperbaiki).

**Sesudah fix** (sandbox-new 16 Nov, `docs/FIX_ZQM003_NILAI_20261116.md`): kolom Value ZQM003 = nilai print ZQM002 sebelum override ZLOG_COA; override tetap di NEW_VALUE.

| Skenario | DO | MIC | Sebelum fix | Sesudah fix | ZQM002 print |
|---|---|---|---|---|---|
| ML-QM02 | 0085006277 | SACBSIIN | 106 | 108 | 108 |
| ML-QM02 | 0085006277 | SACBSIOT | 106 | 107 | 107 |
| ML-QM03 | 0085006278 | PGLBOD00 | 2.41 | 2.38 | 2.38 |
| ML-QM03 | 0085006278 | SGLASTCD | 41 | 42 | 42 |
| ML-QM03 | 0085006278 | SGLASTMZ | 51 | 52 | 52 |

Perubahan format saja (nilai 0 tampil sesuai desimal MIC, sama dengan ZQM002): DO 6234 PCADTSMD/TSTD `0`→`0.00`, DO 6243 PEASFDUZ `0`→`0.000`, DO 6278 PAH8TSMD/TSTD, DO 6279 SVLCSHMD/SHTD `0`→`0.00`, DO 6281 7 MIC PAAB*.

Status: fix di-deploy user ke DEV AIX 16 Nov 2026 dan diverifikasi (program DEV apa adanya, 17 DO, `outputs/MT_20261116_dev_after_zqm003fix.txt`). Acuan ZQM003 aktif = kolom **Sesudah fix**; angka "sebelum fix" hanya sejarah.

---

## 📌 BAGIAN 1: ML-QM03, Multi-Tier Converting End-to-End (7 Tahapan Produksi, DO `0085006278`)

### Ringkasan Alur Produksi Multi-Tier
Alur produksi melewati 7 tahapan berurutan dari **Basefilm BOPP** hingga **Converting Coating**, dengan mapping pengambilan nilai rata-rata (*Average*) ke COA:

| Tahap | Proses Produksi | Kode Material | Jumlah Roll / Lot | Rentang Batch / Lot | Status Mapping COA | Parameter yang Diambil ke COA (Nilai Average) |
| :---: | :--- | :--- | :---: | :--- | :---: | :--- |
| **1** | **JR Basefilm (BOPP)** | `JRAH8I` | 2 (JR 1 – JR 2) | `0000406686` – `0000406687` | **Aktif** | Tensile Strength MD (`0.00`), Tensile Strength TD (`0.00`), Elongation MD (`0`), Elongation TD (`0`) |
| **2** | **SR Basefilm (BOPP)** | `SRAH8I` | 10 (JR 1 – JR 10) | `0000406711` – `0000406720` | *Tidak Ada Mapping* | — |
| **3** | **JR Conv (Coat 1)** | `JRGKAI` | 10 (JR 1 – JR 10) | `0000406727` – `0000406745` *(Ganjil)* | *Tidak Ada Mapping* | — |
| **4** | **SR Conv (Coat 1)** | `SRGKAI` | 10 (JR 1 – JR 10) | `0000406756` – `0000406765` | *Tidak Ada Mapping* | — |
| **5** | **JR Conv (Metz)** | `JRGLAI` | 10 (JR 1 – JR 10) | `0000406781` – `0000406799` *(Ganjil)* | **Aktif** | Shrinkage MD (`2.62`), Shrinkage TD (`0.34`), Gloss 60° Coated Side (`636`) |
| **6** | **SR Conv (Metz)** | `SRGLAI` | 10 (JR 1 – JR 10) | `0000406810` – `0000406819` | **Aktif** | Surface Tension Coated Side (`42`), Surface Tension Metz Side (`52`) |
| **7** | **JR Conv (Coat 2)** | `JRGLBI` | 10 (JR 1 – JR 10) | `0000406821` – `0000406839` *(Ganjil)* | **Aktif** | Optical Density (`2.378`) |

---

### Nilai Karakteristik Riil per Tahapan Multi-Tier

#### 1. Tahap 1: JR Basefilm (`JRAH8I`)
- **Roll**: JR 1 (`0000406686`), JR 2 (`0000406687`)
- **Hasil COA**: Tensile MD = `0.00`, Tensile TD = `0.00`, Elongation MD = `0`, Elongation TD = `0`.

#### 2. Tahap 5: JR Conv Metz (`JRGLAI`)
- **Roll**: `0000406781` s/d `0000406799` (Pengujian di JR 4 s/d JR 10).
- **Hasil Rata-Rata (COA)**:
  - Shrinkage MD: `2.62`
  - Shrinkage TD: `0.34`
  - Gloss 60° (Coated Side): `636`

#### 3. Tahap 6: SR Conv Metz (`SRGLAI`)
- **Roll 10 Sibling**: `0000406810` s/d `0000406819` (Lot `050000014288` s/d `050000014297`).
- **Data Uji Laboratorium**:
  - Roll 1 (`...810`): Surface Tension Coated = `38`, Metz = `52`
  - Roll 2–8 (`...811` s/d `...817`): Surface Tension Coated = `42`, Metz = (`48`, `48`, `48`, `42`, `56`, `56`, `56`)
  - Roll 9–10 (`...818` s/d `...819`): Surface Tension Coated = `44`, Metz = `58`
- **Hasil Rata-Rata (COA)**:
  - **Surface Tension Coated Side**: `42`
  - **Surface Tension Metz Side**: `52`

#### 4. Tahap 7: JR Conv Coat 2 (`JRGLBI`)
- **Roll**: `0000406821` s/d `0000406839`.
- **Hasil Uji**: JR 1–7 = `2.33`, JR 8–10 = `2.49`.
- **Hasil Rata-Rata (COA)**: **Optical Density = `2.378`**.

### Sub-skenario ML-QM03 di Excel
- **ML-QM03.A**: traceability ZQM015, lalu produksi (ZPP041) dan inspeksi (QA32/ZQM005) per tahap BF → Coat.
- **ML-QM03.B**: JR Metz. Hanya sebagian JR yang diinspeksi. JR yang tidak diinspeksi mencari JR terdekat (seq ≥ 20 ke atas, 1 type film, 1 line, 1 bulan). Ada JR yang tidak menemukan JR terdekat, dan ada yang menemukan `0000406787`.
- **ML-QM03.C**: Print COA (ZQM002), Change Value Lower/Upper, Print + pilih header, Print Batch List.

### ML-QM01 / ML-QM02 di Excel (alur langkah)
ZQM015 Traceability → ZPP041 Produksi JR BF → QA32 Inspeksi JR BF → ZQM005 → QA32 Inspeksi SR BF → ZQM005 → ZQM002 Print COA → Change Value Lower/Upper → Print COA → Print COA + Pilih header → Print Batch List.
- ML-QM01: JR BF `0000406862`–`0000406883` tidak diinspeksi, sehingga dicari JR terdekat (seq ≥ 20): `406861` (4 ACB 106 002) dan `406863` (4 ACB 106 004).
- ML-QM02: JR BF `0000406866`, `0000406874`, `0000406884`. Dua JR mendapatkan JR terdekat `406863`. **Satu JR tidak mendapatkan JR terdekat (seq ≥ 20)**: ini kasus negatif yang wajib dicek.

---

## 📌 BAGIAN 2: Skenario Lama L-QM01 – L-QM15 (Baseline Komprehensif)
*Sumber: Copy of Scenario Test COA v3.xlsm / `SEMUA SKENARIO LAMA SEBELUM + MULTI LEVEL.xlsm`*

| Kode Skenario | Judul Skenario Testing | Contoh No DO Acuan | Karakteristik / Alur Kunci | Ketentuan Penting (Anti-Regresi) |
| :---: | :--- | :---: | :--- | :--- |
| **L-QM01** | Sc Normal BF - 1 JR sama dalam 1 DO | `85006234` | 1 JR Basefilm menghasilkan beberapa SR pada 1 DO yang sama. | Inspeksi JR & SR standar. Seluruh roll turunan mengambil data lot JR acuan yang sama. |
| **L-QM02** | Sc Normal BF - Beda JR dalam 1 DO | `85006235` | Beberapa JR Basefilm berbeda dalam 1 DO pengiriman. | Sistem harus mengagregasi rata-rata per JR atau multi-lot sesuai mapping. |
| **L-QM03** | Sc Normal Conv - 1 JR Conv Sama dalam 1 DO | `85006240` | 1 JR Converting yang sama untuk seluruh roll dalam 1 DO. | Menelusuri JR Basefilm dan JR Converting. Parameter Basefilm ditarik dari root, Conv ditarik dari stage perantara. |
| **L-QM04** | Sc Normal Conv - Beda JR Conv dalam 1 DO | `85006241` | Beberapa JR Converting berbeda dalam 1 DO. | Penelusuran independen per roll/lot converting tanpa tumpang tindih. |
| **L-QM05** | Sc SR BF yang di-Inspeksi SR dulu → Change Grade (1 DO 1 JR) | `85006242` | Inspeksi SR dilakukan sebelum Change Grade (pergerakan `311`/`309`). | Silsilah batch history harus mampu melacak lot inspeksi sebelum transfer grade. |
| **L-QM06** | Sc SR BF yang Change Grade dulu → Inspeksi SR (1 DO 1 JR) | `85006242` | Change Grade dilakukan terlebih dahulu, baru diinspeksi. | Lot inspeksi melekat pada batch baru; silsilah tetap harus terhubung ke JR asal. |
| **L-QM07** | Sc SR Conv yang di-Inspeksi SR dulu → Change Grade (1 DO 1 JR) | `85006243` | Skenario Converting: Inspeksi SR sebelum Change Grade. | Memastikan lot converting lama tetap terbaca di tingkat batch baru. |
| **L-QM08** | Sc SR Conv yang Change Grade dulu → Inspeksi SR (1 DO 1 JR) | `85006243` | Skenario Converting: Change Grade sebelum Inspeksi SR. | Lot inspeksi batch baru terhubung ke silsilah JR Conv dan JR Basefilm. |
| **L-QM09** | Sc SR BF yang di-Inspeksi di Secondary Slitting (1 DO 1 JR) | `85006244` | Basefilm mengalami proses pemotongan ulang (*Secondary Slitting*). | Silsilah penelusuran bertingkat SR $\to$ SR $\to$ JR Basefilm. |
| **L-QM10** | Sc SR Conv yang di-Inspeksi di Secondary Slitting (1 DO 1 JR) | `85006245` | Converting mengalami proses pemotongan ulang (*Secondary Slitting*). | Silsilah penelusuran bertingkat SR Conv $\to$ SR Conv $\to$ JR Conv $\to$ JR Basefilm. |
| **L-QM11** | Sc JOIN 2 Inputan Jumbo Roll (1 DO 1 JR) | `85006270` | Proses produksi menggabungkan (*join/splice*) 2 inputan Jumbo Roll menjadi 1 JR baru. | Multi-parent handling: mengambil nilai karakteristik dari kedua parent atau lot acuan yang valid. |
| **L-QM12** | Sc JOIN 2 Inputan Jumbo Roll (1 DO 2 JR) & Cari Inspeksi 20 ke atas | `85006271` | Join 2 JR dalam 1 DO berisi 2 JR berbeda, dengan pencarian inspeksi sample urutan ke-20 ke atas. | Algoritma penarikan sample order tidak boleh terpotong limit index. |
| **L-QM13** | 1 DO 3 JR Beda Line | `85006272` | Pengiriman 1 DO memuat roll dari 3 JR berbeda yang diproduksi di mesin/line berbeda. | Evaluasi per-line dan per-JR tidak boleh saling menimpa nilai parameter. |
| **L-QM14** | Sc banyak DO sekali Cetak | — | Pemanggilan massal cetak COA untuk banyak DO sekaligus di Layar ALV `ZQM002`. | Bebas memory leak, *refresh global variables* (`CLEAR`, `REFRESH`) pada setiap pergantian DO/Item. |
| **L-QM15** | Sc Ketika Ubah value di Print Certificate | — | Pengguna mengedit/mengubah nilai karakteristik secara manual di Layar ALV 0200 sebelum cetak. | Nilai editan manual tidak boleh tertimpa kembali oleh kalkulasi ulang database saat tombol Print ditekan. |

---

## 🔒 Standar Kepatuhan Teknis & Aturan Pengubahan Kode
1. **Prinsip Zero Hardcode**: Dilarang melakukan hardcode kode material (misal `SRGLBI`, `JRAH8I`), nomor order, atau nomor batch di dalam logika traversal program.
2. **Harmonisasi Variabel Warisan**: Variabel lama (`LOT_SR_CONV`, `LOT_JR_CONV`, `LOT_SR_BASE`, `LOT_JR_BASE`) wajib tetap terisi agar skenario **L-QM01 s/d L-QM15** tidak mengalami regresi.
3. **Penyelarasan Multi-Tier**: Pengambilan MIC bertingkat menggunakan struktur pohon dinamis (`GT_STAGE_LOTS`) dengan proteksi siklus silsilah (`LT_TREE_VISITED`).
4. **Wajib regresi penuh**: Setiap perubahan dijalankan terhadap semua DO di BAGIAN 0 §0.1 dan dilaporkan per skenario (lihat §0.4).
