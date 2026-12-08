# Width COA: semua size muncul dan header tidak menumpuk (8 Des 2026)

Keluhan Pak Hadi (QA Delivery WR): DO **85462141** punya 11 size, tetapi di ZQM002 hanya muncul `330;380;480`.

## Penyebab (program lama, sejak versi 30 Sep 2026)
| # | Penyebab | Lokasi |
|---|---|---|
| 1 | Width hanya diambil dari batch di baris MIC yang dicentang, bukan dari semua roll di DO (jalur ALIAS saja yang membaca semua roll) | `ZQMI_COA_F02` (blok `READ TABLE TBATCH ... 'ZZWIDTH'`) |
| 2 | Teks Width dibatasi 40 karakter (`WIDTH(40)` + `CLENG LE 40`) | `ZQMI_COA_TOP`, `ZQMI_COA_F02` |
| 3 | Smart Form: header berupa *template* baris tetap 5 mm. Teks yang lebih panjang dari satu baris **terpotong**; teks tanpa spasi yang lebih panjang dari satu baris **hilang total** | `ZQMF_COA` (`%TEMPLATE1`), `ZQMF_COA_EXPORT` (`%TEMPLATE_MAIN_01..05`, `%TEMPLATE_EXTRA_01..11`) |
| 4 | Parameter Smart Form `WIDTH` domestik CHAR40, field layar 0200 panjang 40, popup export `P_VWID` 60 karakter | Smart Form, layar 0200, `ZQMI_COA_TOP` |

Data PRD DO 85462141 (dibaca saja): 11 item utama SRIA5I, ZZWIDTH per item 390, 480, 320, 420, 430, 440, 370, 330, 380, 360, 340.

## Perubahan di sandbox-new (TRS 130, $TMP, tanpa commit ABAP Git)
| Objek | Perubahan |
|---|---|
| `ZQMI_COA_TOP` | `WIDTH(255)`, `TY_EXP_HDR_LINE-VALUE` CHAR255, `P_VWID` 132 (tampil 60) |
| `ZQMI_COA_F02` | Width dari `PERFORM GET_DO_WIDTH` (semua roll DO untuk material COA yang dicentang, alias maupun as-is); gabung dengan pemisah `; ` (bisa turun baris), batas 255 |
| `ZQMI_COA_F01` | FORM baru `GET_DO_WIDTH` (ZZWIDTH unik dari `IT_LOT`, urut angka; teks ATWTB dari `VB_BATCH_GET_DETAIL` hanya 1x per lebar berbeda), `ADD_HDR_TEXT`, `BUILD_DOM_HDR_TEXT`, `BUILD_EXP_HDR_TEXT`, `BL_HDR_WRAP`. `F_PRINT` mengirim `HDR_TEXT` ke kedua Smart Form; parameter lama tetap diisi. Nilai header export CHAR80 → CHAR255. Batch List: nilai header panjang dibuat *wrap* dan tinggi baris dihitung (sel gabungan tidak bisa AutoFit) |
| Layar `ZQMI_COA` 0200 | Field `WIDTH` panjang 255, tampil 100 kolom; teks `mm` pindah ke kolom 178 |
| `ZQMF_COA`, `ZQMF_COA_EXPORT` | Parameter baru opsional `HDR_TEXT` (STRING, baris `label TAB nilai`). Header template diganti 1 node CODE (`%CODE_HDR`) + 1 TABLE (`%TBL_HDR`, 3 kolom tanpa garis: label 5 cm | `:` 0,25 cm | nilai 9,75 cm; baris lanjutan rata di bawah nilai, revisi v2) yang barisnya ikut tinggi isi. Bila `HDR_TEXT` kosong, isi header dibentuk dari parameter lama (pemanggil lama tetap jalan). Basis XML = versi sandbox-new saat ini (sudah berisi `%KOP45` 3,00 cm) |

Push program: `sbx_push_check.mjs`, syntax `ZQMI_COA` RC 0, readback TOP/F01/F02 identik. Smart Form: `GENERATE_RC 0` (`/1BCDWB/SF00000394`, `/1BCDWB/SF00000422`).

## Hasil uji (sandbox-new)
| Uji | Hasil |
|---|---|
| `GET_DO_WIDTH` DO 85003169 (306 roll) | 19 lebar: 500; 510; 520; 530; 540; 550; 560; 590; 630; 640; 650; 660; 670; 700; 710; 720; 740; 940; 990 (sama dengan hitungan AUSP) |
| `GET_DO_WIDTH` DO 85003172 / 85003131 | 18 lebar / 10 lebar, urut angka (980 sebelum 1,020) |
| DO 1 lebar (85004699, 85004839, dll.) | 1 lebar, sama dengan data |
| Rantai cetak domestik DO 85003169 (GET_DATA → GET_DO_WIDTH → BUILD_DOM_HDR_TEXT → ZQMF_COA) | Width 19 size turun 2 baris, tabel MIC bergeser ke bawah, tidak menumpuk (`chain_dom_85003169_crop.png`) |
| Rantai cetak export DO 85003169 (mapping header customer, popup diisi otomatis) | Header dinamis (Customer Name, PO, PI, Product, Quantity, LC Number, Width) urut sesuai mapping, Width 2 baris, tidak menumpuk (`chain_exp_85003169_crop.png`) |
| Pemanggilan Smart Form lama (tanpa `HDR_TEXT`) | Isi sama dengan sebelum patch (`after_old_*` vs `before_*`) |
| Jarak baris header | Template 14,15 pt → tabel 15,0 pt per baris (domestik 5 baris ≈ +1,5 mm) |

Sebelum vs sesudah: `before_dom_crop.png` (domestik terpotong 40 karakter), `before_exp2_crop.png` (export terpotong di 1 baris), `before_exp_crop.png` (export: teks tanpa spasi hilang).

## Belum diuji
- Layar 0200 di SAP GUI (butuh login sandbox).
- Batch List Excel (`BL_HDR_WRAP`): OLE Excel tidak bisa dijalankan di GUI Java server; baru lolos syntax check.
- Regresi massal 24 DO: tidak dijalankan karena `GET_DATA` / nilai MIC tidak diubah.

## Catatan rilis ke DEV/QA/PRD
- **Smart Form dan program wajib satu transport.** Program memanggil parameter `HDR_TEXT`; tanpa Smart Form baru, cetak COA dump (`CALL_FUNCTION_PARM_UNKNOWN`).
- Objek: `ZQMI_COA_TOP`, `ZQMI_COA_F01`, `ZQMI_COA_F02`, layar `ZQMI_COA 0200`, `ZQMF_COA`, `ZQMF_COA_EXPORT`.
- XML kandidat Smart Form sudah memuat `%KOP45` 3,00 cm dari sandbox-new. Kalau DEV masih 4,50 cm, putuskan dulu sebelum upload XML.
- Format Width berubah dari `330;380;480` menjadi `330; 380; 480` (spasi perlu agar bisa turun baris).

## File
- Source: `ZQMI_COA_{TOP,F01,F02}_sbx_before.abap` / `_sbx_after.abap`; lokal kerja `src/width_all_sbx/`
- Smart Form: `ZQMF_COA*_sandbox-new_width_before_20261208.xml` (backup), `*_width_candidate.xml` (dipasang), `*_width_after_20261208.xml` (readback)
- Skrip: `scripts/width_all/` (patch_program.py, build_sf_hdr_table.py, dynpro0200_width.mjs, hrn_width.mjs, hrn_print_chain.mjs, find_multiwidth_do.mjs), `scripts/_adhoc/render_coa_width.mjs`, `scripts/_adhoc/prd_do_85462141*.mjs`
- Rollback layar 0200: ubah lagi `WIDTH` 40/40 dan `MM` kolom 117 (pola sama di `dynpro0200_width.mjs`).

## Revisi v2 (8 Des, permintaan user)
- Baris lanjutan Width (setelah turun baris) dibuat rata di bawah nilai, bukan di bawah titik dua: titik dua dipindah ke kolom sendiri 0,25 cm. Posisi nilai baris pertama sama dengan template lama (x 192,75 vs 192,60 pt).
- Dipasang `*_width_candidate_v2.xml`, `GENERATE_RC 0`. Hasil: `v2_chain_dom_85003169_crop.png`, `v2_chain_exp_85003169_crop.png`.
- Gambar `after_old_exp_crop.png` (Width 2x) adalah uji buatan: skrip uji sengaja mengisi Width di slot utama dan slot tambahan sekaligus. Cetak asli dari program hanya menampilkan Width 1x (`chain_exp_*`).

## Revisi v3 (8 Des): Width header Batch List = semua roll di list

Temuan uji user di DEV (DO 85006288): DO berisi 3 produk (SRA9JI 840, SRAABI 890, SRAAAI 920, total 2.300 roll) dan Batch List memuat semua roll, tetapi header Width hanya lebar produk yang dicentang (840).

Patch sandbox-new (TOP + F01, readback 0 beda):
- TOP: `GV_BL_WIDTH TYPE CHAR255`, `GV_WID_ALLMAT TYPE C`.
- `GET_DO_WIDTH`: bila `GV_WID_ALLMAT = 'X'`, filter material dicentang dilewati.
- FORM baru `GET_BL_WIDTH`: semua lebar unik roll DO, pemisah `; `, batas 255; `IT_WIDTH` dikembalikan (Width COA tidak berubah).
- `DOWNLOAD_BATCH_LIST_XLSX`: isi `GV_BL_WIDTH` sebelum menyusun header, kosongkan sesudahnya.
- `GET_DOM_HDR_LINES` (domestik) pakai `GV_BL_WIDTH`.
- `GET_EXP_FLAG_VALUE` (export, 'WID'): pakai `GV_BL_WIDTH` hanya bila isian Width popup kosong/masih nilai bawaan; isian manual tetap dihormati.

Hasil harness `scripts/width_all/hrn_bl_width.mjs` (sandbox-new):

| DO | Produk dicentang | Width COA | Width header Batch List |
|---|---|---|---|
| 85004940 | SRAABI | 1,220 | 1,100; 1,220 |
| 85004940 | SREWEI | 1,100 | 1,100; 1,220 |
| 85004687 | SRAABI / SREWEI | 1,220 / 1,100 | 1,100; 1,220 |
| 85003169 | SRCADI | 19 lebar | 19 lebar (sama) |

Export: popup bawaan → semua lebar; popup diisi manual ("MANUAL 999") → tetap manual. Di luar Batch List (`GV_BL_WIDTH` kosong) → nilai popup biasa.
Belum diuji: file Excel nyata via GUI (OLE). DEV belum diubah; TOP dan F01 sudah ada di task TRDK924984.

### Revisi v3b (8 Des, setelah uji user di DEV)
- User uji di DEV jam 11:55: header export masih 840 / 890. Kode DEV aktif 11:47 (REPOSRC, TRSTDEV). Simulasi alur asli di DEV (`hrn_bl_width_flow.mjs`: FILL_EXP_HDR_VALUES → GET_BL_WIDTH → GET_EXP_HDR_LINES) menghasilkan `Width 840; 890; 920` untuk ketiga produk. Dugaan: transaksi ZQM002 dibuka sebelum aktivasi, jadi masih memakai versi lama.
- Celah yang ditutup (sandbox-new): aturan "nilai bawaan" popup sebelumnya `P_VWID = WIDTH`. Sisa nilai produk lain di DO yang sama (mis. 840 saat memilih SRAABI) dianggap manual. Sekarang FORM `IS_BL_WIDTH_DEFAULT`: bawaan bila kosong atau semua lebar di isian ada di lebar roll DO.
- Harness sandbox: sisa `1,100` → `1,100; 1,220`; `500` → 19 lebar; `MANUAL 999` tetap.
- DEV belum memuat v3b.
