# Uji penerimaan popup Insp. Lot ZQM003

| Atribut | Isi |
|---|---|
| Tanggal | 23 Desember 2026 |
| Modul dan proyek | QM · COA |
| Sistem | sandbox-new · TRS 130 · plant 2000 |
| Objek | ZQM003, ZQMI_COA_ALV, ZQMI_COA_F01 |
| Status | Sudah dijalankan 23 Des 2026. [Hasil](2026-12-23_HASIL_UJI_POPUP_ZQM003_SANDBOX.md) |
| Bukti | [Checklist Excel](../outputs/zqm003_popup_lot_fix_20261223/UAT_ZQM003_TRS.xlsx) · [Review sebelumnya](../outputs/zqm003_popup_lot_fix_20261223/SKENARIO_UJI.md) |

## 1. Tujuan dan prosedur

Setiap klik Insp. Lot harus menjelaskan Value baris yang dipilih. Nilai akhir yang cocok saja belum cukup. Salah lot, salah asal, hasil kosong menjadi angka pengukuran, atau tanda Ya/Tidak yang tertukar adalah FAIL.

1. Buka ZQM003 di TRS 130. Gunakan layout standar, plant 2000, kosongkan tanggal dan filter lain. Masukkan Nomor ODO di lembar Prioritas, F8. Jika data berubah, catat perubahan dan periksa sumber sebelum mengganti angka pembanding.
2. Cari material COA dan MIC. Catat DO, material, batch, roll, Value dan New Value. Klik sekali sel **Insp. Lot**, bukan judul kolom. Periksa judul “Lot Value DO … - MIC = …” terhadap baris yang diklik. Cocokkan juga material melalui detail karena judul tidak memuat material.
3. Pada lembar Klik, filter ID. Pada lembar Lot, gunakan ID yang sama. Periksa semua 12 kolom, termasuk batch lot vs batch DO, jumlah roll, mapping dan sumbernya. Bandingkan berdasarkan identitas lot dan batch, bukan urutan tampilan. Nol awal nomor dan pemisah desimal mengikuti format SAP. Tanda — di Excel berarti kosong.
4. Tutup popup. Klik roll pertama, tengah dan terakhir bila tersedia untuk kombinasi yang sama. Isi penyusun harus konsisten per DO + material COA + MIC. Ulangi setelah sort dan filter ALV. Bila kolom kosong tak bisa diklik, catat sebagai kendala akses, jangan beri PASS tanpa melihat rincian.
5. Simpan bukti ALV dan popup dengan ID uji di folder outputs subproyek pada server. Catat hasil aktual, status, penguji, waktu dan lokasi bukti. Jalankan Prioritas dahulu, semua ID Klik, lalu kasus tambahan. Jangan simpan override, cetak fisik atau ubah data inspeksi.

## 2. Cara menentukan benar atau salah

- Excel merekam keluaran harness sandbox tanggal 23 Desember sebagai pembanding regresi. Harness membuat satu popup per kunci, melewati klik GUI. Verifikasi terpisah dengan VL03N untuk batch DO, QA03/QE03 untuk lot dan hasil, serta mapping aktif. Bandingkan ulang bila sumber berubah. Jangan mengesahkan bug hanya karena sesuai Excel.
- Barrier dengan hasil dalam DO memakai satu cycle valid terakhir per lot unik (QAMV, QASE, ATTRIBUT kosong, DETAILERG terbesar). Bandingkan Hasil Lot dan Value 3 desimal, Ya hanya untuk lot sumber. Hitung rata-rata dari angka asli, bulatkan di akhir sesuai MIC. Roll berulang tidak menambah bobot. Pisahkan hasil sah 0.000 dari kosong.
- SR memakai hasil individu dan rata-rata grup JR. Ya mewakili satu grup. Tidak dapat tetap memiliki hasil sendiri. Sibling di luar DO harus menerangkan grupnya dan tidak menambah jumlah roll DO. Rekonstruksi anggota tiap grup, termasuk lot yang juga masuk grup lain. Jangan hitung rata-rata semua baris sekaligus.
- JR dengan nilai pengganti harus menampilkan nomor sumber yang benar. Hasil Lot asli tetap kosong jika memang kosong. Periksa lot sumber pada MIC yang sesuai. Bedakan lot tidak ditemukan, MIC tidak ada, dan hasil belum direkam.
- Untuk alias dan customer, telusuri material lot, MIC sumber dan mapping yang benar. Jangan menyamakan material lot dengan material COA secara otomatis. Untuk hasil kode, cocokkan teks, jangan dipaksa menjadi angka.
- Khusus 85461246, pembanding lama memakai QAMR sibling di luar DO. Konfirmasi aturan ini dengan pemilik proses sebelum penerimaan bisnis. Bila hanya cycle dalam DO yang diperbolehkan, catat FAIL bisnis meskipun regresi cocok.

## 3. Batas kelulusan

Semua skenario wajib harus punya bukti. BLOCKED berarti data atau keputusan bisnis belum tersedia. NOT RUN berarti belum dieksekusi. Keduanya belum lulus. Periksa kesamaan Value sebelum dan sesudah klik serta preview ZQM002 untuk sampel tiap jalur. Jika berbeda, catat New Value dan riwayat override secara terpisah. Hentikan rekomendasi release bila ada salah sumber, salah nilai, baris hilang, data tertukar atau kasus wajib belum terbukti.

Acuan cakupan tambahan mengikuti [standar COA](STANDAR_SKENARIO_TESTING_COA.md). Nomor DO DEV tidak dianggap otomatis tersedia di TRS. Gunakan data sandbox setara yang sudah diverifikasi sebelum membuka kasus BLOCKED.
