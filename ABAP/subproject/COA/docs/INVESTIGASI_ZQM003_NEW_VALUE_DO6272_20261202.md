# Investigasi ZQM003: New Value kosong di DO 0085006272 (2 Des 2026)

## 1. Laporan

Aisyah (QA), 1–2 Des 2026: "Report yang change value itu New Value hilang padahal aku tadi change. Malah yang berubah di kolom Value." DO yang dimaksud: **0085006272**. Pertanyaan susulan: "Tapi sebelumnya bisa, karena perubahan apa?"

## 2. Data DO 0085006272 (DEV AIX, client 130)

Skenario **L-QM13: 1 DO 3 JR beda line**. Material SREASI, customer 1141000265, mapping umum, **jalur NOALIAS** (bukan alias).

| Item | Roll | Batch JR | Lot JR (MIC PAH8*) |
|---|---|---|---|
| 10 | 900001–900014 (14 roll) | JRAH8I 405391 | 040000020683 |
| 20 | 900015–900023 (9 roll) | JRAH8I 405398 | 040000020690 |

ZLOG_COA hasil Save ZQM002 oleh TRST-AISYAH, 01.12.2026 21:55:17, semua dengan **PRUEFLOS 040000020690**:

| MIC | Nilai asli (QM) | Diubah jadi |
|---|--:|--:|
| PAH8TSMD | 3.27 | 13.27 |
| PAH8TSTD | 0.36 | 27.36 |
| PAH8ELMD | 1 | 178 |
| PAH8ELTD | 92 | 72 |
| PAH8SHMD | 1.90 | 4.90 |
| PAH8SHTD | 0.37 | 1.37 |

## 3. Hasil ZQM003 (harness read-only, source DEV fetch 2 Des)

| Roll | Lot roll | Value | New Value |
|---|---|--:|--:|
| Item 10 (14 roll) | 040000020683 | 3.27 | kosong |
| Item 20 (9 roll) | 040000020690 | 3.27 | 13.27 |

(Contoh PAH8TSMD, pola sama untuk 5 MIC lain.)

## 4. Penyebab

- ZQM002 menampilkan 1 baris per MIC per DO dan memakai **lot wakil** (`IT_DATA-INSLOT` = 040000020690). Save menulis ZLOG_COA dengan lot itu saja (`ZQMI_COA_F02`, `WA_ZLOG-PRUEFLOS = LT_DATA-INSLOT`).
- ZQM003 menampilkan per roll dan mencari ZLOG_COA dengan **lot roll itu sendiri** (`ZQMI_COA_ALV` RPT_BUILD, `READ TABLE LT_ZLOG WITH KEY PRUEFLOS = IT_MIC1-INSLOT`).
- Roll item 10 punya lot 040000020683, jadi lognya tidak ketemu dan New Value kosong. Roll item 10 tampil paling atas, sehingga kesannya New Value hilang semua.
- Kolom **Value** ZQM003 = nilai asli QM (`QM_CMICMIT`, aturan sejak fix 16 Nov). Angka ini berbeda dengan layar ZQM002 setelah Save (13.27), jadi kesannya "Value yang berubah". Ini perilaku yang dimaksud, bukan bug.
- Berlaku untuk semua DO yang satu MIC-nya berasal dari lebih dari satu lot: roll dari JR berbeda, dan jalur alias (yang juga memakai lot wakil).

## 5. Riwayat versi (ABAP-Git, project COA Automation id 3)

| Objek | Versi dicek | Kunci ZLOG | Berubah? |
|---|---|---|---|
| ZQMI_COA_ALV (ZQM003 baca) | v3 (12 Agu, NEW_VALUE pertama kali) – v11 (1 Des) | `PRUEFLOS = IT_MIC1-INSLOT` + MIC + KUNNR | Tidak. v10 (16 Nov) hanya ganti `MIC = IT_MIC1-MIC` → `IT_MIC1-COA_MIC` untuk alias; untuk DO 72 nilainya sama |
| ZQMI_COA_F02 (ZQM002 simpan) | v3 (7 Jul) – v23 (26 Nov) | `WA_ZLOG-PRUEFLOS = LT_DATA-INSLOT` | Tidak |

Lot DO 72 di hasil uji lokal (`outputs/*.txt`): ZQM002 selalu lot 040000020690 (sejak 16 Okt), dan roll item 10 di ZQM003 selalu lot 040000020683 (33 file, 19 Okt – 30 Nov). Riwayat versi SAP (VRSD) kosong untuk objek ini.

**Kesimpulan:** tidak ada versi yang menyebabkan perubahan. Sejak New Value ada (ALV v3, 12 Agu), roll yang lotnya bukan lot wakil ZQM002 tidak pernah menampilkan New Value. Catatan uji L-QM13 juga hanya mengecek item 20. Kemungkinan dulu yang dilihat adalah baris item 20, atau DO lain yang hanya satu lot (contoh DO 6234 L-QM01, lot 040000020662).

Belum dicek: pemilihan lot per roll di F01 sebelum 16 Okt (F01 v32–v109). Kalau QA ingat tanggal "masih bisa" sebelum 16 Okt, versi F01 di tanggal itu perlu dijalankan di harness.

## 6. Fix (sandbox-new 2 Des 2026, DEV belum)

Di `ZQMI_COA_ALV` RPT_BUILD: untuk New Value, ambil lot wakil dari baris IT_DATA (VBELN + COA_MAT + MIC), lalu baca LT_ZLOG dengan lot itu. Lot ini juga ditambahkan ke LT_ZKEY sebelum SELECT. ZQM002 dan data ZLOG_COA tidak berubah.

- Patch: `tests/newval/ZQMI_COA_ALV.abap` (asal `ZQMI_COA_ALV.orig.abap` = DEV 2 Des, 602 → 618 baris). LT_FINAL dapat field INSLOT (dari `IT_DATA-INSLOT`), lot itu ikut ke LT_ZKEY, dan READ LT_ZLOG memakai `LV_ZLOT` (lot wakil; kalau baris ZQM002 tidak ada, lot roll seperti dulu).
- Regresi 23 DO (harness, program DEV tidak diubah), `outputs/test_newval_20261202/asis.txt` vs `new.txt`: 0 GENERR, ZQM002 dan semua kolom ZQM003 identik kecuali New Value. Yang berubah hanya New Value yang tadinya kosong:

| DO | Skenario | Baris berubah | Isi |
|---|---|--:|---|
| 0085006272 | L-QM13 | 84 | 14 roll item 10 (lot 020683) × 6 MIC PAH8*: 13.27 / 27.36 / 178 / 72 / 4.90 / 1.37 |
| 0085006270 | L-QM11 | 8 | roll lot 040000020798, PAABTH00 = 20.53 (log disimpan di lot wakil 020867) |

- 152/152 baris New Value = nilai print ZQM002 (CMICMIT), kolom Value = nilai asli (QM_CMICMIT).
- Push sandbox-new 2 Des: syntax check ZQMI_COA RC 0, readback identik 618 baris. Backup: `outputs/ZQMI_COA_ALV_sandbox-new_sbx_pre_newval.abap`.
- Catatan push: `Z_RFC_PROGRAM_UPDATE` (via `sbx_push_check.mjs`) melapor sukses tapi perubahan ZQMI_COA_ALV ter-rollback (program uji kecil tetap tersimpan). Push memakai `scripts/_adhoc/sbx_insert_commit_20261202.mjs` (INSERT REPORT + COMMIT WORK). Pemicu rollback di FM belum ditelusuri.
- Belum diuji: jalur alias dengan ZLOG_COA terisi (tidak ada data log alias di DEV), dan tampilan di SAP GUI.
- DEV AIX: belum, deploy oleh user. ABAP-Git: belum di-commit.

## 7. Akses ABAP-Git dari Linux

MCP desktop "ABAP-Git" memakai `cmd /c npx mcp-remote ...` (hanya Windows), jadi gagal di sesi Linux. Server yang sama terdaftar user-scope di `~/.claude.json` sebagai `abap-git` (HTTP, `https://git.abap.web.id/api/mcp`, header Authorization Bearer + X-Client-App). Kalau tool `mcp__abap-git__*` belum termuat di sesi, pakai:

```bash
python3 scripts/abap_git_call.py LIST
```

```bash
python3 scripts/abap_git_call.py get_version_history '{"program_name":"ZQMI_COA_ALV","limit":100}'
```

Token hanya disimpan di `~/.claude.json`, tidak ditulis di dokumen ini. Wajib ada header `User-Agent` (tanpa itu HTTP 403); script sudah mengisinya.

Script uji: `scripts/_adhoc/zlog_recent_20261202.mjs`, `do6272_probe_20261202.mjs`, `vrsd_coa_20261202.mjs`.
