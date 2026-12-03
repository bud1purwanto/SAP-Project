# Smartform COA: tanggal "Surabaya" + judul 14pt (3 Des 2026)

Permintaan Tim QA: di atas tanda tangan, nama hari diganti "Surabaya" (domestik saja). Judul "CERTIFICATE OF ANALYSIS" dibuat lebih besar dari subjudul (domestik + ekspor).

## Ukuran font (smartstyle ZQMF_COA, dipakai kedua form)
| Elemen | Format | Sebelum | Sesudah |
|---|---|---|---|
| Judul CERTIFICATE OF ANALYSIS | paragraf T1 (Times bold, center) | 12pt | **14pt** |
| Label header, header tabel, tanggal/ttd | karakter H1 (Times bold) | 12pt | 12pt |
| Isi tabel MIC | karakter D1 (Helvetica) | 10pt | 10pt |

## Perubahan
| Objek | Perubahan |
|---|---|
| Smartform **ZQMF_COA** (domestik), node %CODE2 | `DATE_COMPUTE_DAY` dan CASE nama hari dihapus. V_DATE = `Surabaya, dd Bulan yyyy` (nama bulan bahasa Indonesia tetap) |
| Smartstyle **ZQMF_COA**, paragraf T1 | TDHEIGHT 120 → 140 |
| Smartform **ZQMF_COA_EXPORT** | tidak diubah. Hanya regenerate supaya ikut style baru; tanggal tetap `Thursday, December 03, 2026` |

## Verifikasi (sandbox-new, render PDF dibandingkan dengan DEV)
| Form | Judul | Baris tanggal |
|---|---|---|
| Domestik | membesar | `Kamis, 03 Desember 2026` → `Surabaya, 10 Juli 2029` (tanggal sistem sandbox 2029) |
| Ekspor | membesar | format tidak berubah (`Thursday, December 03, 2026` → `Tuesday, July 10, 2029`, hanya beda tanggal sistem) |

Gambar: `BANDING_domestik.png`, `BANDING_export.png` (kiri DEV sebelum, kanan sandbox sesudah). PDF: `*_dev_sebelum.pdf`, `*_sbx_sesudah.pdf`.

## Status
- Sandbox-new: smartform ZQMF_COA diunggah (generate RC 0, ekspor ulang = kandidat). Style T1 = 14pt; kedua form sudah di-generate ulang, RC 0.
- Di sandbox, style diubah langsung di STXSPARA karena SSF_SAVE_STYLE perlu dialog transport. Backup style: `../SMARTSTYLE_ZQMF_COA_sandbox-new_before_title14_20261203.txt`.
- DEV: belum, dikerjakan user dengan transport.
  - SMARTFORMS: ZQMF_COA, node %CODE2 (atau unggah `../ZQMF_COA_surabaya_candidate.xml`).
  - SMARTSTYLES: ZQMF_COA → Paragraph Formats → T1 → Font size 14 pt → Activate.
