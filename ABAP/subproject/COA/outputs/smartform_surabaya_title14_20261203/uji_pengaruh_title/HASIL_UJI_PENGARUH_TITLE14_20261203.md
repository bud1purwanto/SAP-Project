# Uji pengaruh judul 14pt terhadap elemen lain (3 Des 2026)

Tujuan: memastikan perubahan paragraf T1 (12 → 14pt) di smartstyle ZQMF_COA tidak mengubah apa pun selain judul.

## 1. Cek statis
| Cek | Hasil |
|---|---|
| Pemakaian paragraf T1 di ZQMF_COA | hanya node %TEXTH: baris "CERTIFICATE OF ANALYSIS" + 2 baris kosong |
| Pemakaian paragraf T1 di ZQMF_COA_EXPORT | sama, hanya node %TEXTH |
| Teks lain | memakai D2 / D1 (55+2 domestik, 70+1 ekspor) |
| Teks tanpa paragraf (jatuh ke default T1) | tidak ada |
| Format karakter H1/D1/B1/BH dan paragraf D2/BD/BH | tidak diubah |

## 2. Perbandingan OTF lewat RFC (DEV sebelum vs sandbox sesudah)
Form dicetak dengan 62 baris MIC (2 halaman) di DEV dan sandbox. Untuk setiap teks dibandingkan font, ukuran, posisi x/y, dan halaman.

| Form | Halaman | Jumlah teks | Font beda | Posisi y bergeser | Teks beda |
|---|---|---|---|---|---|
| Domestik | 2 / 2 | 400 / 400 | 1: judul TIMES 12 → 14 | 0 | tanggal: "Kamis, 03 Desember 2026" → "Surabaya, 10 Juli 2029" |
| Ekspor | 2 / 2 | 422 / 422 | 1: judul TIMES 12 → 14 | 0 | tidak ada; tanggal berbeda hanya karena tanggal sistem sandbox |

- Posisi x hanya berubah di judul, karena judul rata tengah dan sekarang lebih lebar.
- Halaman terpotong di baris MIC yang sama, dan tidak ada halaman tambahan.
- Gambar: `BANDING_dom_60mic_hal1/2.png`, `BANDING_export_60mic_hal1/2.png`.

## 3. COA DO 0085003828 (data screen 0200 sandbox)
Isi sama dengan yang tampil di ZQM002 screen 0200: customer, DO, produk, qty, lebar, dan 5 MIC. Hasil render ada di `BANDING_DO85003828.png`. Yang berubah hanya ukuran judul dan baris tanggal (Surabaya). Header, tabel, nilai, dan tanda tangan sama.

Catatan: COMPANYTXT di render ini diisi "TEST COMPANY". Nilai ini tidak terpengaruh perubahan.

## 4. Uji SAP GUI (sandbox TRD 130, display :120)
| Langkah | Hasil |
|---|---|
| SMARTSTYLES display ZQMF_COA | tidak bisa: "Current computer architecture is not supported" (editor tidak didukung SAP GUI Java) |
| ZQM002 DO 85003828 → screen 0100 → Print → screen 0200 | OK (`gui/01`, `gui/02`) |
| Print COA → popup NIK → dialog cetak | OK (`gui/03`, `gui/04`) |
| Print preview | GUI macet (`gui/05`): proses GPU Chromium (JxBrowser) di SAP GUI Java crash di Xvfb, `SapBrowser.createEngine` menunggu selamanya. Switch Chromium ditanam di SAP GUI, jadi tidak bisa diatur dari luar. Proses GUI di-restart; perlu login ulang |

- Tidak ada catatan di ZLOG_PRT_COA untuk DO 85003828; tidak ada yang tercetak.
- Popup NIK berjalan normal. NIK 00000017 ditolak dengan benar, lalu user mengisi NIK 943 secara langsung lewat VNC.
- Percobaan ke-2, setelah login ulang: screen 0200 → Print COA → NIK 943 diterima → dialog cetak → Print preview. Hasilnya sama, macet di `Engine.newInstance` (JxBrowser): 2 proses anak Chromium langsung defunct. Screenshot `gui/06`–`gui/08`. GUI di-restart lagi.

## Kesimpulan
Perubahan T1 14pt hanya mengubah judul CERTIFICATE OF ANALYSIS di kedua form. Font, ukuran, dan posisi vertikal elemen lain tidak berubah, dan pemotongan halaman tetap sama. Preview COA tidak bisa ditampilkan di SAP GUI Java server, jadi tampilan COA diverifikasi lewat render PDF dari smartform yang sama.
