# Laporan Analisa — Review testing shift DEV 130

23 Desember 2026 · PP · WARN · Regresi awal berguna. UAT transaksi baru masih terbuka.

## Bukti dan cakupan

[Excel GUI](../outputs/Perbandingan_Before_After_Cut_Off_DEV.xlsx) memuat 16 contoh, 7 T-code, 3 cut off pukul 23.00. Hasil berlaku pada mapping saat uji. ZPP060N1 hanya diuji tampil. OLAP dan AGS belum dikirim.

[Uji DEV](../outputs/review_batas_dev_20261223.txt) memakai pola scripts/cek_simulasi_dev.mjs dengan 15 waktu per hari pada 22–25 Desember. Kolom tanggal, jam, Shift label, Group label, Group fungsi ZPP060. Kolom akhir hilang berarti kosong. Input waktu simulasi, tanpa posting. ZMAP_TYPE aktif 24.12.2026 07.00. ZTMAP_SHIFT dan ZGROUP 23–25 Desember dicek.

## Temuan

- 24 Des 06:59:59 ID, 07:00:00 IIB, 15:00:00 IIIC, 23:00:00 ID, 25 Des 00:00:00 ID. Group kedua fungsi cocok.
- Sembilan Group kosong di fungsi ZPP060 sebelum cut off. Tanggal 22 dan 23 tepat 00:00, 07:00, 15:30, 23:59:59 serta 24 tepat 00:00. ZPPI_CHANGE_BOM_PO_F01 memakai batas lama ketat di kedua sisi. Periksa apakah layar mengganti Group dengan kode line.
- ZMMF_SCARP lama memakai kedua batas inklusif sehingga dua baris cocok tepat 07:00 dan 15:30. SELECT SINGLE tidak menjamin pilihan. Rentang 15:30:01 sampai 14:00:00 tidak mungkin terpenuhi sehingga label lama menjadi tanda minus setelah 15:30. Konfirmasi penerimaan perilaku lama dengan PP.

## Uji Functional

Catat nomor GR/PO, waktu aktual SAP, label, Group, laporan dan tanggal produksi. Bandingkan 23 dan 24 pukul 15:00–15:29:59 (IIA dan IIIC), sebelum dan mulai 07:00 tanggal 24, serta pergantian 23:00 dan tengah malam. Cek total roll dan kg tanpa duplikasi. Uji interface terpisah ke tujuan uji. Verifikasi mapping QA/PRD 01.01.2027 07:00 sebelum go-live.

## UAT Rossa — ZPP_RE, GR 5000078093

| Atribut | Hasil DEV TRD 130 |
|---|---|
| Process order | 100000073832 |
| GR | 5000078093/2026, movement 101, SRP-I, 200 kg |
| Waktu acuan label dari MKPF | 23.12.2026 15:42:44. Jam 15:42:43 di screenshot adalah Scheduled pada process order. |
| Cut off DEV | 24.12.2026 07:00:00 |
| ZGROUP saat GR | C, 15:30:00–23:59:59 |
| Ekspektasi Functional | IIIC |
| Aktual | -C. Simulasi FORM di DEV dengan waktu GR persis menghasilkan -C. |

**FAIL untuk tampilan angka Shift III pada label jadwal lama.** Source aktif ZMMF_SCARP di DEV dan sandbox-new memuat rentang `BETWEEN '153001' AND '140000'` di cabang lama. Batas atas lebih kecil dari batas bawah, sehingga Shift jatuh ke tanda minus. Group C tetap terisi. Kondisi yang sama ada di snapshot DEV 15 Desember. Penyebabnya terpisah dari perubahan cut off dan dari temuan batas Group ZPP060.

Usulan scope perubahan adalah koreksi batas akhir Shift III lama menjadi 23:59:59 pada ZMMF_SCARP. Validasi 15:30:00, 15:30:01, waktu GR 15:42:44, 23:59:59, serta regresi jadwal baru. Verifikasi cetak ulang dokumen yang sama jika fitur tersedia. GR terkait sudah tercatat. Pemeriksaan dilakukan tanpa posting dan tanpa perubahan objek atau mapping SAP.
