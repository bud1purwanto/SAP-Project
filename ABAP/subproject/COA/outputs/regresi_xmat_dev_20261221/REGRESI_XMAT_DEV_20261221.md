# Regresi DEV AIX setelah deploy XMAT_MAP_MIC (no.26) – 21 Des 2026

- Acuan: snapshot 17 Des sesudah deploy ZQM003 (`../zqm003_regresi_dev_aix_20261217/after/`, F01 v148 8.215 baris) → folder `before/`.
- Sesudah: runner yang sama (`capture.mjs after`), program DEV live 21 Des (F01 8.289 baris = patch XMAT, ALV 1.224) → folder `after/`.
- Tabel lengkap: `COMPARE.md` (compare.py).

## Hasil

27 DO skenario: 24 DO 0 selisih di semua kolom. Berubah: 6286, 6289, 6290.

| DO | Skenario | Perubahan | Penyebab |
|---|---|---|---|
| 0085006289 | Limit mapping customer | 9 MIC PAAB* Value 0 → terisi dari lot 040000013897 (JRABDI); limit tetap | Patch XMAT (roll dari JR material lain) |
| 0085006290 | AL-BASEFILM MZOB-50 | 7 MIC PAH8* Value 0 → terisi; 1 COA SREASI 4 roll tetap | Patch XMAT |
| 0085006286 | TTA-CONVERTING | +1 MIC PSEFFDTR (0.450, lot JR TTA 040000015885), 2 baris ZQM003 | **Bukan patch**: F01 v148 (versi 17 Des) dijalankan hari ini juga memunculkan PSEFFDTR. Data mapping ZMAP_COA SREYAI PSEFFDTR (JR BASE FILM, CPUDT 21 Nov, TRSTDEV) kini terbaca; 17 Des belum muncul. Kapan baris ini berubah tidak terlacak (tanpa AEDAT) |

## Asal mapping PSEFFDTR (DO 6286)

SE16N_CD_KEY/DATA DEV: INSERT baris ZMAP_COA `SREYAI / PSEFFDTR / COF Treated Side Dyn` oleh **TRST-AISYAH** via SE16N, 21 Des 2026 08:48:25. CPUDT/CPUTM/USNAM di baris diisi manual (20261121 08:51:00, TRSTDEV); kolom MAPPING huruf besar `JR BASE FILM`, TERM1 kosong. Tabel ZMAP_COA tanpa log tabel (DD09L PROTOKOLL kosong); bukti hanya dari log SE16N.

## Uji GUI ZQM002 DEV (:121, client 130, 21 Des)

| DO | Hasil layar | Screenshot |
|---|---|---|
| 0085006318 | 9 MIC PAAB* terisi = harness; SHMD 5.49 & FDNT 0.000 ikon merah; SAABSTTR 39 | gui/ZQM002_0085006318.png |
| 0085006290 | 7 MIC PAH8* terisi; pesan "COA gabungan alias MZOB-50 SREASI 1 tipe produksi" | gui/ZQM002_0085006290.png |
| 0085006289 | 9 MIC terisi, limit customer (11–18 dst.); HZ00 1.20 & FDNT 0.450 ikon merah | gui/ZQM002_0085006289.png |
| 0085006286 | 11 MIC termasuk PSEFFDTR 0.450 (0.400–0.800) | gui/ZQM002_0085006286.png |

Semua nilai layar = hasil harness. Logout /nex setelah uji. Print COA tidak diklik.
