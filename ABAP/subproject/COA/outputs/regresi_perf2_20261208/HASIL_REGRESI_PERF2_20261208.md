# Regresi & evaluasi performa fase 2 ZQMI_COA_F01 (8 Des 2026)

**Objek:** perubahan fase 2 di sandbox-new, yaitu `ZQMI_COA_F01` 7.422 baris dengan cache QAMV, ZBATCHISTORY (GET_NEWEST/ORIGINAL_BATCH), QALS Z04, LIKP, dan GT_TRACE_DATA hashed. TOP, F02, ALV, dan main sudah sama antara sandbox dan DEV.

**Cara uji:** harness subroutine pool di DEV client 130 (read-only).
- **Before** = source DEV sekarang (`now20261208`, sudah berisi fase 1).
- **After** = DEV + F01 sandbox (`ZQMI_COA_F01_sandbox-new_perf2_20261208.abap`).
- 24 DO (23 skenario + 6288), 2 putaran bergantian.

## Regresi data
| Uji | Baris | Before vs after | Run 1 vs 2 |
|---|--:|---|---|
| ZQM002 nilai tercetak (MT) | 285 | **0 beda** | 0 beda |
| ZQM002 nilai asli + limit (#Q) | 285 | **0 beda** | 0 beda |
| ZQM003 per roll (ALV) | 33.303 | **0 beda** | 0 beda |

## Performa GET_DATA (GET RUN TIME, rata-rata 2 run)
| DO | GET_DATA DEV sekarang (dtk) | GET_DATA + fase 2 (dtk) | Selisih | % |
|---|--:|--:|--:|--:|
| 0085006234 | 0.068 | 0.048 | -0.020 | -30% |
| 0085006235 | 0.148 | 0.105 | -0.042 | -29% |
| 0085006240 | 0.246 | 0.142 | -0.104 | -42% |
| 0085006241 | 0.184 | 0.127 | -0.057 | -31% |
| 0085006242 | 0.053 | 0.043 | -0.010 | -19% |
| 0085006243 | 0.169 | 0.123 | -0.046 | -27% |
| 0085006244 | 0.088 | 0.067 | -0.021 | -24% |
| 0085006245 | 0.110 | 0.080 | -0.030 | -27% |
| 0085006270 | 0.147 | 0.115 | -0.033 | -22% |
| 0085006271 | 0.132 | 0.101 | -0.031 | -23% |
| 0085006272 | 0.156 | 0.109 | -0.046 | -30% |
| 0085006276 | 0.116 | 0.089 | -0.027 | -23% |
| 0085006277 | 0.154 | 0.114 | -0.039 | -26% |
| 0085006278 | 0.440 | 0.458 | +0.018 | +4% |
| 0085006279 | 0.126 | 0.102 | -0.024 | -19% |
| 0085006280 | 0.271 | 0.217 | -0.054 | -20% |
| 0085006281 | 0.033 | 0.028 | -0.005 | -16% |
| 0085006282 | 0.208 | 0.174 | -0.034 | -16% |
| 0085006284 | 0.247 | 0.187 | -0.060 | -24% |
| 0085006285 | 0.064 | 0.048 | -0.016 | -25% |
| 0085006286 | 0.050 | 0.046 | -0.004 | -9% |
| 0085003757 | 0.056 | 0.043 | -0.013 | -23% |
| 0085003759 | 0.070 | 0.055 | -0.015 | -21% |
| 0085006288 | 16.986 | 14.531 | -2.456 | -14% |
| **23 DO skenario** | **3.33** | **2.62** | **-0.71** | **-21%** |
| **Total 24 DO** | **20.32** | **17.15** | **-3.17** | **-16%** |

## Penilaian
- Data aman: 0 beda di semua uji.
- Manfaat kecil kalau dibandingkan dengan fase 1. Di 23 DO skenario, total hemat hanya ±0,7 dtk (rata-rata ±30 ms per DO). DO besar 6288 turun ±2,5 dtk (−14%). Fase 1 sebelumnya memotong GET_DATA 23 DO dari 14,5 ke 3,3 dtk, dan DO 6240 dari 4,7 ke 0,24 dtk.
- Kaitannya dengan SAT PRD (DO 85462027/28): fase 2 hanya menyentuh sisa ±8–12 dtk setelah fase 1, dengan perkiraan hemat beberapa detik.
- Risiko yang belum tertangkap data uji:
  - `CACHED_QAMV_READ` (SELECT semua MIC per lot tanpa ORDER BY, dengan baris pertama per MIC yang disimpan).
  - `PRELOAD_SR_BATCHES` (QALS Z04 `FOR ALL ENTRIES`, urutannya tidak dijamin).
  - Keduanya bisa memilih baris yang berbeda kalau satu lot punya MIC ganda, atau satu batch punya lebih dari satu lot Z04.
- **Rekomendasi:**
  - Jangan dimasukkan ke CR TRDK924983.
  - Naikkan fase 1 dulu, lalu jalankan SAT ulang di PRD.
  - Fase 2 dinaikkan hanya kalau SAT after masih lambat dan QAMV/ZBATCHISTORY/QALS terlihat dominan. Sebelum naik, tambahkan `ORDER BY` di dua SELECT tersebut.

## File
`h{q,mt,alv}_{before,after}.abap`, `Q_*`, `MT_*`, `ALV_*`, `*.time`, `tabel.md`.
