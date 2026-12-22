# Konsultasi Panel Terpadu ZMAP_TYPE

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-22 |
| Modul | ABAP lintas modul |
| Server | sandbox-new, hanya baca. `RFC_SYSTEM_INFO` melaporkan SID `TRD`, IP `192.168.6.243`, release 731. |
| Objek | Report dan tabel `ZMAP_TYPE`, transaksi pembanding `ZQM001A` |
| Status | Layak secara teknis. Rancangan untuk konsultasi. |

## 1. Ringkasan

Pola ZQM001A bisa dipakai untuk menambah **Goto → Panel Terpadu** pada report `ZMAP_TYPE`. Panel menyatukan pemilihan T-code/program, Type, Option, dan detail mapping. [Mockup interaktif](../outputs/panel-terpadu-zmap-type.html)

## 2. Hasil pengecekan

| Objek | Fakta | Bukti |
|---|---|---|
| Report `ZMAP_TYPE` | 1.354 baris. Pilihan Create, Change, Display. Change/Display punya filter atas lima field utama. Seluruh mode membuka screen 100 dan ALV. | Source baris 47–69, 130–181, 679–724 |
| Tabel `ZMAP_TYPE` | Kunci `TCODE + PROG + TYPE + OPT + VALUE`. `TEXT1–TEXT5`, deletion flag, serta audit Created/Changed tersedia. Ada konteks dengan T-code kosong. | DDIC dan sampel read-only |
| Simpan klasik | Create validasi T-code/program dan duplikasi full key. Change menyimpan `TEXT1–TEXT5`. Delete/Undelete memperbarui flag dan audit. | `F_CREATE_DATA` 304–415, `F_CHANGE_DATA` 422–512, `F_DELETE_DATA` 519–584, `F_UNDELETE_DATA` 592–663 |
| Titik masuk saat ini | `TSTC` tidak menemukan T-code bernama `ZMAP_TYPE` atau transaksi langsung dengan `PGMNA = ZMAP_TYPE`. Pencarian nama report di `TSTCP-PARAM` juga kosong. | Baca `TSTC` dan `TSTCP` di sandbox-new |
| ZQM001A | `TSTC` menunjuk ke `ZMAP_COA_MIC`, screen 1000. Readback terakhir 7.704 baris memakai `SEL1000`, `NV_OPEN`, screen 9000 dan `CL_GUI_SPLITTER_CONTAINER`. | Source aktif dan [brief ZQM001A](../../COA/docs/BRIEF_PANEL_TERPADU_ZQM001A.md) |

## 3. Rancangan usulan

- Tambahkan menu panel di selection screen report. Gunakan selection screen khusus, splitter, dan `CL_GUI_ALV_GRID` seperti pola yang sudah jalan di ABAP 7.31. Tombol Mode Klasik kembali ke pilihan Create, Change, Display.
- Panel kiri memilih pasangan T-code/program, termasuk kombinasi ketika salah satu field kosong, lalu Type dan Option. ALV kanan memuat mapping dalam konteks itu. Detail baris memberi tempat untuk lima field teks, status flag, dan audit.
- Buka dalam mode Tampilan. Mode Ubah mengikuti otorisasi dan kondisi lock. Kunci lima field identitas untuk baris tersimpan. Tambah baris memakai full key, termasuk validasi T-code atau Program, Type, Value, dan duplikasi. Tampilkan Flag Hapus/Undelete sesuai status tiap baris.
- Tangkap perubahan ALV ke buffer, tampilkan pratinjau per field, dan minta keputusan Simpan/Buang/Batal saat keluar atau pindah konteks dengan edit terbuka. Pada simpan, validasi seluruh batch, cek data terakhir dengan snapshot full key, isi audit, dan rollback batch saat ada kegagalan. Review semua jalur penulis sebelum menetapkan strategi lock. Source klasik yang diperiksa tidak berisi panggilan enqueue, sehingga lock panel saja belum menjamin koordinasi dengan klasik.
- Muat data hanya setelah konteks dipilih. Validasi arti `TEXT1–TEXT5` per konsumen sebelum menambahkan label atau aturan khusus. Indeks dan performa query perlu cek saat build.

## 4. Keputusan dan risiko data

Satu perubahan dapat memengaruhi aturan program pemakai, misalnya judgement Barrier. Cek otorisasi pemeliharaan dan petakan konsumen sebelum fitur simpan. Pisahkan skenario konflik klasik/panel dan audit dalam uji.

Usulan minimum perubahan repository mencakup report `ZMAP_TYPE`, GUI status, dan text elements. Pertahankan jalur screen 100 untuk klasik. T-code baru bersifat opsional bila akses langsung dibutuhkan. Strategi lock bisa menambah objek transport bila perlu lock object khusus.

Mockup memakai sampel sandbox. Interaksi meliputi ganti konteks, Option, baris, edit sementara, pratinjau, dan kembali dari Mode Klasik. Rancangan Tambah, Simpan, Flag Hapus/Undelete, serta audit lengkap belum disimulasikan. Uji SAP GUI dan transport belum dijalankan. Tidak ada write SAP.
