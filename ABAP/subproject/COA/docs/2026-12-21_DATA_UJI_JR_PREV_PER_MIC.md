# Data uji COA untuk pencarian hasil JR per MIC

## Kasus non-TTA dari DO 0085463572

| Sistem | SO | DO | Dokumen 561 untuk 0033870040 | Dokumen 561 untuk 0033870042 |
|---|---|---|---|---|
| sandbox-new | 0000005693 | 0085004999 | 4900433865/2029 | 4900433866/2029 |
| DEV AIX | 0000007247 | 0085006319 | 4900436869/2026 | 4900436870/2026 |

Batch split berhasil melalui BAPI setelah kuantitas item induk dikirim 0 dan dua item anak masing-masing 0,5 KG. Readback kedua sistem menunjukkan item induk ZP 000010 tanpa batch dan kuantitas 0, serta dua item ZB di sloc 2302. Status PGI A.

| Item ZB | Batch | Kuantitas |
|---|---|---:|
| 900001 | 0033870040 | 0,5 KG |
| 900002 | 0033870042 | 0,5 KG |

Harness memanggil GET_DATA ZQMI_COA aktif untuk kedua DO. Kelima MIC muncul, dengan Thickness 18,01 serta Tensile MD/TD dan Elongation MD/TD 0. Ini baseline sebelum perbaikan pencarian per MIC.

Di tiap sistem ada lima mapping baru khusus SRAH6I/customer 1141000514 di ZMAP_COA, tahap JR Base Film. Sebelum insert RFC, preflight memastikan tidak ada mapping SRAH6I dan tidak ada delivery lain untuk kombinasi customer/material tersebut. Readback lulus. Skenario ini memakai MIC langsung PAH6, sehingga bagian alias MF-20 belum diuji.

Lot JR 4 AH6 096 362 adalah 040001070007. Thickness 18,0088 (n=136), Tensile dan Elongation n=0. JR sebelumnya 4 AH6 096 361, lot 040001069986, memiliki TS MD/TD 11,36 / 26,8333 serta EL MD/TD 157,3444 / 33,5511. Data lot asli dibaca tanpa perubahan.

## Kasus TTA dari DO 0085463559

Sandbox-new memiliki kandidat JRSIDI 0000408480, lot 040000018066, dengan JR sebelumnya 0000408471, lot 040000018057, berjarak 9 sequence. Ada SR TTA SRSIDI 0000409793 dengan stok, tetapi belum ditemukan transfer 601 yang menghubungkannya ke batch Trias 9*.

DEV AIX memiliki kandidat JRSIBI 0000402303, lot 040000020061, dan acuan lot 040000020060 berjarak 1 sequence. Pengiriman 601 untuk SR TTA turunan ada, tetapi batch Trias 9* yang cocok belum ditemukan. Simulasi pengisian Thickness via BAPI ditolak QI 130 karena status lot, lalu rollback. Perlu lot baru yang bisa dicatat dan rangkaian transfer/subkon yang lengkap. Tidak ada DO TTA atau perubahan hasil inspeksi.

### Upaya membangun rantai TTA baru

- Open lot TTA yang punya JR acuan ≤20 sequence diperiksa. Kandidat yang masih terbuka tidak memiliki SR turunan. Stok JR yang tersisa untuk kandidat itu berada di quality inspection.
- DEV AIX: COR1 melalui RFC berhasil membuat order uji ZP02 JRCZCI **100000073825**, plant TTA2. Simulasi GR dengan tanggal sistem 21 Desember 2026 ditolak **M7 053**. Periode MM company code 9701 terbuka September dan Agustus 2026. Simulasi GR untuk 30 September 2026 tidak mengembalikan error dan di-rollback. Tidak ada GR yang diposting.
- sandbox-new: COR1 untuk tanggal aktif SAP 28 Juli 2029 ditolak **GP 626**. Versi 0 controlling area TACO tidak tersedia untuk tahun 2029. Periode MM company code 9701 yang terbuka Agustus dan Juli 2028. Belum ada order TTA baru di sandbox-new.

Bukti RFC berada di [folder kerja](../outputs/test_data_jrprev_mic_20261221/). Tidak ada PGI DO uji atau perubahan data PRD. Konfigurasi periode tidak diubah.

### GR dan hasil inspeksi setelah persetujuan periode MM terbuka

| Sistem | Tanggal posting | Peran | Order | Dokumen GR 101 | Batch JR | Lot Z02 |
|---|---|---|---|---|---|---|
| DEV AIX | 30.09.2026 | JR roll uji | 100000073825 | 5000078084/2026 | 0000407696 | 040000021169 |
| DEV AIX | 30.09.2026 | JR acuan | 100000073826 | 5000078085/2026 | 0000407697 | 040000021170 |
| sandbox-new | 31.08.2028 | JR roll uji | 100000069415 | 5000075958/2028 | 0000411103 | 040000018757 |
| sandbox-new | 31.08.2028 | JR acuan | 100000069416 | 5000075959/2028 | 0000411104 | 040000018758 |

Semua GR untuk JRCZCI di TTA2, 1 KG per batch. Readback QAMR membuktikan Thickness PCAATH00 15,00 pada lot roll uji dan acuan. Di lot roll uji hanya Thickness yang tercatat. Lot acuan memiliki Tensile MD/TD 21,00 / 23,00 dan Elongation MD/TD 120,00 / 110,00. Hasil dicatat lewat BAPI inspeksi, tanpa perubahan langsung tabel standar. DO TTA belum terbentuk.

### Sequence JR dan kendala stock posting QM

Klasifikasi batch baru berhasil via BAPI. DEV memakai Z3 CZC 096 981 (acuan) dan 982 (uji). Sandbox-new memakai Z3 CZC 088 981 (acuan) dan 982 (uji). Keduanya berjarak satu sequence dan tidak menggunakan nomor roll skenario regresi.

BAPI mencatat usage decision P1 pada lot uji 040000021169 dan 040000018757. Readback menunjukkan 1 KG per lot tetap di quality inspection dan belum ada 321. Jalur QA12 melalui RFC/BDC berhasil mencapai tab Inspection Lot Stock dan menerima tanggal periode terbuka. Saat simpan, kedua sistem menampilkan pesan **NIK is not assign in Work Center**. Stok tetap QI. Tidak ada perubahan assignment operator. Untuk melanjutkan, gunakan operator QA yang sah dan terdaftar pada Work Center TTA2 untuk stock posting 1 KG pada masing-masing lot uji. Sesudah itu, teruskan slitting dan pengiriman SR TTA sebelum membuat DO COA.
