# Analisa ZQM029 untuk upload Optical Density setelah slitting

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-23 |
| Modul | QM |
| Server | DEV AIX (TRD), QA (TRQ), baca saja |
| Objek | `ZQM029`, `ZQMI_COPY_INS_RESULT`, `ZQM004` |
| Sub-project | `subproject/ZQM029/` |

## 1. Ringkasan

ZQM029 menyediakan upload result recording dan Usage Decision (UD), termasuk mode Change. Tiga contoh lot Slit Roll DEV memiliki karakteristik OD pada operasi 0010, sesuai operasi yang dipakai uploader. Kecocokan proses simpan OD belum teruji.

## 2. Pertanyaan

Apakah fasilitas upload yang ada bisa dipakai untuk sekitar 60–80 roll per shift sesuai email “Input OD di SAP”?

## 3. Fakta dari RAG dan SAP

| Sumber | Temuan |
|---|---|
| RAG *QM-PE-UM15 – Copy Inspection Result Jumbo Roll*, hlm. 3, 8, 12 | Menu Report Inspection Result, Upload Result Recording & Usage Decision, dan Upload Change Result Recording & Usage Decision. Alur Excel ke file teks, lalu Execute. Dokumen `fc5bed1d-6b58-41ee-a42d-7cd1d18bb7d9`. |
| RAG *QMPE09 – QM Copy Inspection Result Jumbo Roll*, hlm. 6, 13 | Alur report, download, penyusunan data Excel, dan upload. Dokumen `cb55a858-455d-4232-840f-5a3c0c9962ed`. |
| TSTC DEV dan QA | ZQM029 → `ZQMI_COPY_INS_RESULT` layar 7000. ZQM004 → `ZQMI_PENDING_BARRIER` layar 1000. |
| QALS dan QAMV DEV, BAPI baca `BAPI_INSPOPER_GETDETAIL` | Tiga lot contoh Slit Roll plant 2000, inspection type Z04, semuanya sudah UD. OD terbaca pada operasi 0010. |

| Material | Batch | Inspection Lot | No. karakteristik OD | MIC |
|---|---|---|---|---|
| SREASI | 0000405621 | 050000014211 | 0080 | SEASODMZ |
| SREWEI | 0000405806 | 050000014215 | 0030 | SEWEODMZ |
| SREASI | 0000406154 | 050000014269 | 0080 | SEASODMZ |

Lot 050000014215 juga punya `0040 / SEWEODMB` (Optical Density ( Sample Barrier )). Pemilihan karakteristik berdasarkan nomor dan identitas MIC berpengaruh langsung pada hasil yang dicatat.

## 4. Analisa source SAP

- `ZQMI_COPY_INS_RESULT_TOP` baris 15–26 mendefinisikan kolom lot, deskripsi MIC, nomor karakteristik, nilai, valuation, kode UD, dan inspector. File teks berseparator diimpor lewat `GUI_UPLOAD` di F01 baris 18–26.
- `ZQMI_COPY_INS_RESULT_I01` baris 47–62 memproses Create/Change saat Execute. Tampilan hasil menyusul setelah pemrosesan. ZQM004 memungkinkan preview dan pemilihan baris sebelum Submit.
- `ZQMI_COPY_INS_RESULT_F01` baris 136–224 dan 734–839 membaca dan mencatat hasil pada operasi 0010. Jalur numerik mendukung nilai hasil, dan tidak terlihat filter material khusus JR di routine upload.
- Kedua mode mencoba membatalkan UD lama jika `QALS-STAT35 = X` (F01 baris 98–107 dan 687–695). Result recording di-commit sebelum langkah valuation melalui QE01 (baris 255–269 dan 864–878). Set UD baru bersyarat pada kode UD terisi (baris 404–406). Kode UD kosong tetap menyisakan risiko pembatalan UD lama.

## 5. Kesimpulan dan verifikasi lanjutan

ZQM029 layak dievaluasi untuk upload OD. Evaluasi berikutnya perlu contoh file QA dan lot Slit Roll uji tanpa UD untuk membuktikan lot dan MIC yang dipilih, aturan valuation, dampak pada karakteristik lain, dan perilaku UD. Jika yang dibutuhkan adalah input dari Batch SR plus nilai OD dengan preview, uploader saat ini belum menyediakan alur itu.

Tahap analisa awal mencakup RAG, metadata, source SAP, dan data inspeksi. Hasil uji GUI berikutnya dicatat pada bagian 6.

## 6. Uji GUI sandbox-new

- Endpoint Sandbox New Company, 192.168.6.243, client 130, SID teknis TRD. Mode Upload Result Recording & Usage Decision.
- Lot Slit Roll 050000012824, batch 0000404891, material SREWEI, inspection type Z04, operasi 0010, karakteristik 0030 (SEWEODMZ). Sebelum uji, nilai OD kosong dan lot belum punya UD.
- Nilai tes 3,21 / 3,22 / 3,23 / 3,24, valuation A, kode UD kosong. File tab-delimited, empat baris satu lot.
- GUI PASS. Pesan “Upload Result Recording Sukses” dan “Valuation MIC Sukses”. BAPI readback mengembalikan keempat nilai dan rata-rata 3,225. Status lot bertambah INSP/RREC. UD tetap kosong. Hasil karakteristik lain yang diperiksa tetap sama, termasuk OD Sample Barrier 0040.
- SAP GUI Java mengubah path Linux yang diketik menjadi huruf besar. Upload berhasil memakai nama file relatif huruf besar dan file di folder Transfer frontend.
- Cakupan uji satu lot baru tanpa UD. Upload 60–80 roll dan lot dengan UD lama belum diuji. Nilai tes tersimpan di sandbox-new.
- [File uji](../outputs/ZQM029_OD_TRS_050000012824.txt) dan [hasil GUI](../outputs/ZQM029_OD_GUI_PASS_050000012824.png).

## 7. Penelusuran lintas dokumen RAG QM

Pencarian dilakukan dengan dan tanpa filter modul QM, menggunakan istilah upload result recording, OD/Optical Density, Slit Roll, Batch SR, preview, dan nomor transaksi. Delapan dokumen relevan dibaca penuh.

| Dokumen RAG | Halaman | Temuan |
|---|---|---|
| QMPE02 – QM In-Process Slit Roll Production | 8–9 | Alur in-process Z04 membedakan scan/pemilihan lot, result recording, Usage Decision, dan packing status. |
| QM-PE-UM20 – Slit Roll Inspection | 1–2 | ZQM004P untuk alur inspeksi Slit Roll dengan gun scanner. |
| QM-PE-UM21 – Slit Roll Inspection Result Recording | 2–8 | ZQA32A membuka result recording dari lot pilihan. Input hasil pengukuran pada karakteristik. |
| QM-PE-UM22 – Slit Roll Inspection Usage Decision | 2–4 | UD didokumentasikan sebagai langkah tersendiri dalam proses inspeksi Slit Roll. |
| QMPE10 – QM Copy Inspection Result Slit Roll | 5–8 | ZQM030/ZQM030A bekerja dengan hasil inspeksi referensi untuk roll dengan input produksi sama. |
| QM-PE-UM24 – Copy Inspection Result Slit Roll | 2–5, 7–10 | Pemilihan lot referensi, Change Reference, dan daftar hasil copy. Bukan alur memasukkan nilai OD pengukuran baru per batch. |
| QMPE09 – QM Copy Inspection Result Jumbo Roll | 6, 9–13 | ZQM029 melalui report, unduh hasil, siapkan template, lalu upload. |
| QM-PE-UM15 – Copy Inspection Result Jumbo Roll | 2–3, 8, 11–13 | File teks hasil olahan Excel dengan nomor lot dan nomor karakteristik. Terdapat jalur hasil baru dan perubahan hasil. |

Belum ditemukan dalam RAG QM alur khusus unggah nilai OD baru per Batch SR dengan pemetaan otomatis lot/MIC, preview, dan kontrol UD. Bukti uji ZQM029 tetap PASS untuk satu lot SR. Kecukupan untuk pengguna ditentukan format file asli QA, volume lintas lot, dan aturan UD. Penelusuran ini tidak menjalankan perubahan SAP.
