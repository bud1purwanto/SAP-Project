# SHIFT_PRODUKSI_2027 — Rencana Perubahan Shift Produksi JAN 2027

| Atribut | Isi |
|---|---|
| Program utama | `ZGROUP`, `ZMMF_SCARP`, keluarga ZPP011, ZPP016N dan ZPP060 |
| TCODE | `ZPP_RE`, `ZPP_SCRAP`, `ZTPP_RE`, `ZPP011`, `ZPP016N`, `ZPP060` dan varian |
| Modul | PP / ABAP |
| Server analisa | DEV TRD 130, PRD PRT 999 (baca saja) |
| Server write | `sandbox-new` (TRS) |
| Project ABAP Git | [Shift Produksi Januari 2027](https://git.abap.web.id/) · ID 47 · ACTIVE · Sandbox New Company (TRS 130) |
| Dokumen status | [CHECKPOINT.md](CHECKPOINT.md) |
| Terakhir diperbarui | 2026-12-15 |

## Tujuan

Sesuaikan label recycle, laporan produksi, rekap slitting, dan Group produksi dengan jadwal Januari 2027. Shift I berjalan 23:00–07:00, Shift II 07:00–15:00, dan Shift III 15:00–23:00.

## Dokumen kunci

| Dokumen | Isi |
|---|---|
| [Ringkasan untuk user](outputs/Ringkasan_Dampak_Shift_Jan2027_untuk_User.docx) | Versi ringkas POV user: proses, T-code user, contoh label/laporan, keputusan yang dibutuhkan (tanpa T-code ZT*) |
| [Matriks dampak IT v2](outputs/Dampak_Shift_Produksi_Jan2027_IT_v2.xlsx) | Versi IT: titik kode, klasifikasi T-code User/IT/OLAP dari PRD, temuan PRD 15 Des |
| [Matriks dampak shift Januari 2027 (versi kirim 14 Des)](outputs/Dampak_Shift_Produksi_Jan2027.xlsx) | Alur saat ini, titik kode, dampak per T-code dan pertanyaan yang perlu dijawab |
| [Laporan testing GUI per T-code](outputs/Laporan_Testing_GUI_Shift_Produksi_Jan2027_per_Tcode.xlsx) | Bukti layar sandbox untuk 60 T-code, varian, dan alat pemeriksaan. |
| [Screenshot DEV 14 Desember](outputs/screenshot_dev_20261214/) | Bukti layar, laporan dan label dari DEV |

## Objek SAP terkait

| Objek | Dampak |
|---|---|
| Program dan tabel `ZGROUP` | Jadwal Group Januari perlu disiapkan. Tabel saat ini menyimpan tanggal, jam dan Group. |
| `ZMMF_SCARP` / `ZSF_SCARP` | Kode shift label recycle memakai batas jam di source. |
| Keluarga ZPP011 dan ZPP016N | Laporan jumbo roll dan rekap slitting memakai batas jam di source. |
| `ZTPP_RE` dan keluarga ZPP060 | Group mengikuti ZGROUP. Perlu uji sesudah jadwal diisi, termasuk tepat pada batas pergantian shift. |
