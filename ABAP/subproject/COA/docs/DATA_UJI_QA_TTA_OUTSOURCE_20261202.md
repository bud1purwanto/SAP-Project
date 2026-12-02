# Data uji QA: COA outsource TTA (material X) — 2 Des 2026

Permintaan Aisyah: DO material outsource dari vendor (material X) seperti skenario TTA-OUTSOURCE di DEV (DO 6285, `DATA_UJI_TTA_DEV_20261117.md`).

## 1. Rantai TTA yang sudah ada di QA (read-only, tidak diubah)
| Level | Material | Batch | Plant | Bukti |
|:--|:--|:--|:--|:--|
| Roll DO | SRCBUX | `9003864618`–`622`, `624`–`626` | 2000 / sloc 2804 | GR 101 order E29000155972… |
| Komponen | SRCBUO | `0003864914`–`922` | 2000 | AUFM 261 di order roll; MCH1-LICHA = batch SRSEFI |
| SR TTA | SRSEFI | `0003864618`–`626` | TTA2 | MSEG 601 `4903937019` |
| JR TTA | JRSEFI | `0003864505` | TTA2 | lot **`040000137937`** (Z02/Z03, 20 hasil QAMR) |

Catatan: rancangan 26 Nov menyebut pola TTA tidak ada di QA; itu keliru. Vendor batch ada di komponen SRCBUO, bukan di roll SRCBUX (sama seperti DEV).

## 2. Data yang dibuat/diubah (2 Des)
| Objek | Isi | Rollback |
|:--|:--|:--|
| Klasifikasi batch 8 roll SRCBUX (kelas ZZSRBOPET) | ZZPRODLINE `Z3`, ZZNOMORROLL `Z3 SEF 109 001 9K 13 02`–`09`, ZZMONTHYEAR 109, ZZSEQUENCENBR 001, ZZDERIVATIVEMS 13, ZZPOSITIONMS 02–09 (meniru roll `9003864616` yang sudah Z3). Nilai awal kosong | Kosongkan nilai itu |
| ZMAP_COA SRCBUX | 10 baris salinan DEV (PCADTH00…G400 JR Base Film, PCADSTNT SR Base Film), tanpa limit | DELETE MATNR = 'SRCBUX' |
| SO `0000015880` | ZDOR, cust 1141000004, PO UAT-COA-TTA-OUTSRC, SRCBUX 1.947,44 kg, ZD00 100 IDR | Hapus setelah DO |
| DO `0085051591` | ZDLF, 8 item ZB (243,43 kg/roll, sloc 2804), tanpa PGI | VL02N hapus |

Skrip: `outputs/qa_prep_20261126/` (`chk99`, `chk102`, `chk103`, `tta_cls`, `map_A3`, `so_A4*`, `do_A4`, `sp_A4`).

## 3. Harapan ZQM002
Semua roll lewat JR TTA yang sama → 9 MIC JR Base Film = nilai lot `040000137937` (MIC `PSEF*` diterjemahkan ke `PCAD*`), PCADSTNT = 0 (SR TTA tanpa lot Z04, keputusan QA).

## 4. Hasil ZQM002 (TRST-BUDI, QA 320, 2 Des)
Screenshot `outputs/qa_tta_20261202/zqm002_do_0085051591.png`. Nilai lot = QAMR mean lot `040000137937` (MIC lot `PCBI*`).

| MIC COA | Deskripsi | Limit | ZQM002 | Lot TTA | Status |
|:--|:--|:-:|--:|--:|:--|
| PCADTH00 | Thickness | 11.64–12.36 | 12.52 | 12.5200 | sama, out limit |
| PCADTSMD | Tensile Strength MD | 18.00–26.00 | 22.00 | 22.0000 | sama |
| PCADTSTD | Tensile Strength TD | 20.00–30.00 | 25.00 | 25.0000 | sama |
| PCADELMD | Elongation MD | 90–150 | 122 | 121.6667 | sama |
| PCADELTD | Elongation TD | 75–120 | 86 | 85.6667 | sama |
| PCADSHMD | Shrinkage MD | 0.00–2.00 | 1.63 | 1.6250 | sama |
| PCADSHTD | Shrinkage TD | 0.00–0.60 | 0.35 | 0.3500 | sama |
| PCADHZ00 | Haze | 1.50–3.00 | 2.53 | 2.5333 | sama |
| PCADG400 | Gloss 45 | 120–140 | 133 | 132.6667 | sama |
| PCADSTNT | Surface Tension Untreated | 44–50 | 0 | – | sesuai aturan (SR TTA tanpa lot Z04) |

Batch List, ZQM003, Print belum diuji (layar Print COA di GUI Java server macet karena JxBrowser).
