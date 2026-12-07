# Analisa SAT ZQM002 PRD — DO 85462027 / 85462028 (7 Des 2026)

Sumber: export SAT user (`outputs/perf_tuning_zqm002/sat/SAT1_before_DO85462027.xls`, `SAT2_before_DO85462028.xls`). Program PRD = source sebelum patch (DEV = QA = PRD).

## 1. Ringkasan

| | SAT1 | SAT2 |
|---|--:|--:|
| DO (dari jumlah `Perform GET_MIC` = jumlah roll) | **0085462027** (514 roll) | **0085462028** (240 roll) |
| Total runtime | **504,5 dtk** | **302,7 dtk** |
| `GET_MIC` (gross) | 497,2 dtk (98,6%) | 296,5 dtk (98,0%) |
| `ZQM_GET_BATCH_SR_BY_JR` dipanggil dari `GET_MIC` | 508× → gross 430,3 dtk (85,3%) | 236× → gross 260,3 dtk (86,0%) |
| Panggilan rekursif FM di dalamnya | 311.558× (±613 per panggilan dari GET_MIC) | 185.048× (±784 per panggilan) |
| SELECT CABN di dalam FM (6 per panggilan) | 1.872.432 hits, **281,5 dtk (55,8%)** | 1.111.728 hits, **177,2 dtk (58,5%)** |
| Loop sibling di GET_MIC (`GET_NEWEST_BATCH` + `QALS`) | 160.242× / 163.313×, ±32 + 30 dtk | 83.321× / 85.235×, ±17 + 17 dtk |
| `GET_TRACED_LOTS` | 6,6 dtk (cache mother roll sudah bekerja) | 5,8 dtk |
| `GET_MT_LOTS` | 0,0 dtk | 0,0 dtk |

## 2. Akar masalah (terbukti dari trace)

1. **GET_MIC blok rata-rata SR sibling dijalankan per roll** (514× / 240×), padahal hasilnya sama untuk roll dengan lot SR yang sama. Setiap kali, blok memanggil `ZQM_GET_BATCH_SR_BY_JR` untuk JR yang sama.
2. **`ZQM_GET_BATCH_SR_BY_JR` rekursif ke setiap SR anak** (rantai JR → MS → SS). Satu panggilan dari GET_MIC jadi ±600–800 panggilan FM.
3. **Setiap panggilan FM menjalankan 6× SELECT CABN** karena `T_CABN` tidak dikirim. Ini lebih dari separuh total waktu.
4. Sisanya: AUFM, MCH1, AFPO di dalam FM, ditambah ZBATCHISTORY/QALS di loop sibling GET_MIC. Semuanya turunan dari poin 1–2.

Bukan penyebab: index tabel (semua sesuai), `GET_TRACED_LOTS`, `GET_MT_LOTS`, hint `"MESG"` di FM.

## 3. Solusi (sudah di sandbox-new, `src/perf_srjr_sbx/ZQMI_COA_F01.abap`)

| No | Perubahan | Menghilangkan |
|---|---|---|
| 1 | Blok rata-rata SR sibling di GET_MIC dihitung **sekali per pasangan lot SR** (`GT_SRAVG_DONE`) | 508 → beberapa panggilan FM dari GET_MIC; loop `GET_NEWEST_BATCH` + `QALS` ±160 ribu |
| 2 | `CACHED_SR_BY_JR` / `CACHED_JR_BY_SR`: hasil FM di-cache per batch | Panggilan ulang JR yang sama dari GET_MIC dan GET_TRACED_LOTS |
| 3 | `T_CABN` diisi sekali di INITIALIZATION, diteruskan FM ke rekursi | 6 SELECT CABN per panggilan FM (±56–58% waktu) |

Regresi harness DEV 24 DO skenario: hasil identik dengan program asli. FM `LZBARRIER` tidak diubah.

**Perkiraan after** (belum terukur, harus dibuktikan SAT ulang): biaya 1 panggilan FM dari GET_MIC tanpa CABN ±0,37 dtk (430,3 dtk × 44% / 508). Dengan panggilan tersisa ±1 per JR unik, GET_DATA diperkirakan turun ke kisaran **±5–10 dtk** untuk kedua DO.

## 4. Kalau setelah patch masih lambat

Opsi lanjutan, hanya bila SAT after masih menunjukkan FM dominan: ubah `ZQM_GET_BATCH_SR_BY_JR` agar tidak merekursi SR daun (cek dulu apakah batch punya 261 sebelum memanggil diri sendiri). FM ini dipakai program lain (mis. ZQMI_BARRIER_PASS_FAIL), jadi butuh regresi terpisah.
