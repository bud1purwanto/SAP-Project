# Log Cetak COA (ZQM002) — `ZLOG_PRT_COA`

Tanggal: 1 Des 2026 · Status: **sandbox-new + DEV (deploy user 1 Des), masuk CR TRDK924626; belum uji GUI**

## Kebutuhan (dari user)
- Setiap cetak ZQM002 tercatat di log, membentuk sequence baru per DO.
- Saat cetak muncul popup NIK, validasi seperti ZEQM039 (`ZQMI_BARRIER_INSP_LIST`), resource **QA-Z02**.
- ZQM003 punya 1 kolom baru: siapa yang cetak terakhir; klik kolom → popup semua log.

## Keputusan
| # | Keputusan |
|---|---|
| 1 | Kolom ZQM003 berisi `NIK - Nama (dd.mm.yyyy hh:mm)` |
| 2 | NIK cukup terdaftar di QA-Z02 pada salah satu plant item DO (`LIPS-WERKS`) |
| 3 | Print Preview juga dicatat (dari preview bisa cetak) |
| 4 | Field tambahan usulan (WERKS, SPOOLID/PDEST, jenis form, KUNNR) **tidak** dimasukkan |
| 5 | Nama NIK **tidak disimpan** (field ENAME dihapus); report baca PA0001-ENAME yang berlaku pada tanggal cetak (CPUDT). Tidak ada periode = nama kosong |

## Tabel `ZLOG_PRT_COA` (transparan, delivery class A)
| Field | Key | Data element / tipe | Isi |
|---|---|---|---|
| MANDT | X | MANDT | Client |
| VBELN | X | VBELN_VL | Nomor DO |
| PRT_SEQ | X | NUMC 4 | Print Sequence per DO |
| PERNR | | PERSNO | NIK |
| USNAM | | USNAM | User SAP |
| TERMINAL | | XUTERMINAL | `TERMINAL_ID_GET` |
| CPUDT | | CPUDT | Tanggal |
| CPUTM | | CPUTM | Jam |

Script pembuatan: `scripts/create_coa_prtlog_table.mjs` (sandbox saja, $TMP).

## Perubahan program
**`ZQMI_COA_F01`**
- `F_PRINT`: setelah LFART dibaca (sebelum popup header Export dan dialog cetak) panggil `ASK_PRT_NIK`. Cancel → cetak batal.
- `F_PRINT`: setelah `SSF_CLOSE` sukses → `SAVE_PRT_LOG`. Dialog cetak di-cancel / gagal = tidak ada log.
- FORM baru `ASK_PRT_NIK`: plant dari LIPS, `CR_PERSONS_OF_WORKCENTER` ARBPL `QA-Z02` per plant, popup `POPUP_GET_VALUES` (PA0001-PERNR). NIK kosong / tidak terdaftar → pesan lalu popup muncul lagi.
- FORM baru `SAVE_PRT_LOG`: `ENQUEUE_E_TABLE` per DO, `MAX(PRT_SEQ)+1`, INSERT (ulang s.d. 5x bila bentrok), COMMIT, pesan "Log cetak COA tersimpan, sequence n".

**`ZQMI_COA_ALV`** (ZQM003)
- `TY_ALVR` + `PRT_LAST`; FORM baru `RPT_PRT_LAST` (log terakhir per DO) dipanggil di akhir `RPT_BUILD`. Nama via `RPT_PRT_READ_PA` (PA0001 sekali baca, FOR ALL ENTRIES) + `RPT_PRT_ENAME` (periode BEGDA..ENDDA yang memuat tanggal cetak).
- Kolom `Last Printed By` (hotspot) di akhir; `REUSE_ALV_GRID_DISPLAY` + callback `RPT_USER_COMMAND`.
- Klik → `RPT_SHOW_PRT_LOG`: popup ALV semua log DO (Seq, NIK, Nama, User, Terminal, Tanggal, Jam), terbaru di atas.

TOP, F02, program utama tidak berubah. Source: `src/prtlog_sbx/` (sebelum: `before/`, readback: `readback/`).

## Bukti sandbox-new
- Tabel: DDIF PUT/TADIR/ACT RC 0.
- Push F01 7017 baris, ALV 533 baris; `RS_SYNTAX_CHECK` RC 0; readback identik.
- Uji RFC (`scripts/_adhoc/test_prtlog_sbx.mjs`, DO 0085004567 plant 2000): QA-Z02 8 orang; 2x `SAVE_PRT_LOG` → seq 0001, 0002; `RPT_PRT_LAST` → `00000943 - Mr Mugi Slamet Priyanto (08.07.2029 11:55)`, DO tanpa log kosong. Data uji dihapus. Output: `outputs/prtlog_20261201/uji_rfc_sandbox.txt`.
- Belum diuji: popup NIK & popup log di SAP GUI.

## Rilis (DEV → QA → PRD)
1. Tabel `ZLOG_PRT_COA` (paket ZTRD) + maintenance/otorisasi tabel bila perlu.
2. `ZQMI_COA_F01`, `ZQMI_COA_ALV`.
3. Pastikan NIK user QA terdaftar di work center QA-Z02 plant terkait di tiap sistem.

## DEV (1 Des 2026)
- Deploy oleh user. Program `ZQMI_COA`, TOP, F01, F02, ALV di DEV identik dengan sandbox, syntax RC 0.
- Tabel `ZLOG_PRT_COA` aktif (TRANSP, delivery class A, APPL0, tanpa buffer), 9 field sama dengan sandbox, belum ada data.
- Sebelumnya tabel belum punya TADIR/paket dan belum masuk CR. Diikat atas permintaan user lewat `RS_CORR_INSERT`: TADIR `R3TR TABL` paket **ZTRD**, E071 task **TRDK924627** pos 45, di bawah CR **TRDK924626** (keduanya masih modifiable). F01/ALV sudah ada di task yang sama (pos 3/20).
- Script: `scripts/_adhoc/dev_check_prtlog.mjs` (cek), `scripts/_adhoc/dev_bind_prtlog_cr.mjs` (ikat).
- Project abap git COA Automation (id 3): objek TABLE `ZLOG_PRT_COA` ditambahkan.

## Revisi v2 — nama tidak disimpan (1 Des 2026, sandbox-new)
- Permintaan user: simpan key (NIK) saja, nama diambil saat report.
- Tabel sandbox: ENAME dihapus (DDIF PUT/ACT RC 0, 8 field, tabel kosong).
- F01: `ASK_PRT_NIK` hanya mengembalikan NIK; `SAVE_PRT_LOG USING VBELN PERNR`.
- ALV: nama kolom Last Printed By & popup log dari PA0001 per tanggal cetak; popup pakai tipe lokal (ENAME ref PA0001).
- Push F01 7007 / ALV 602, syntax RC 0, readback identik. Uji RFC: seq 0001/0002 tanpa nama, kolom `00000943 - Mr Mugi Slamet Priyanto (...)`. Output `outputs/prtlog_20261201/uji_rfc_sandbox_v2_tanpa_ename.txt`. Versi sebelumnya: `src/prtlog_sbx/v1_with_ename/`.
- **DEV belum**: deploy user = hapus ENAME di tabel DEV (ada 3 baris uji → perlu penyesuaian DB / SE14 saat aktivasi; tabel sudah di CR TRDK924626 sehingga perubahan ikut CR) + push F01/ALV v2.

## Revisi v3 — popup NIK di tengah (1 Des 2026, sandbox-new)
- `ASK_PRT_NIK`: `START_COLUMN`/`START_ROW` dihitung dari `SY-SCOLS`/`SY-SROWS` (perkiraan lebar 36, tinggi 6), pola sama dengan popup Batch List 9001. Sebelumnya tetap di kolom 5 baris 5.
- Push F01 7019, syntax RC 0, readback identik. Posisi belum dicek di SAP GUI Windows (GUI Java server membuka popup maksimal).
