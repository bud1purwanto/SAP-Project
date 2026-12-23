# Tinjauan 12 acceptance criteria ZPP003P v8 (Test Lead ABAP, 23 Des 2026)

Sumber: `BUKTI_ECC_BATCH_ROLL_ZPP003P_v8_23Des2026.md` (Drive `1T_iDFHkQs5VqeqX6XYxmoeLcrw1GUl2E`), source kandidat v8 (SHA256 `df96e55c...a69df8`), data ADB 130 lewat RFC. Hanya baca, 0 write. Uji v8 belum dijalankan.

**Putusan usulan: 8 AC diterima (AC-01 s.d. AC-06, AC-11, AC-12), 4 AC perlu dikoreksi sebelum dikunci (AC-07 s.d. AC-10).**

## Koreksi

| AC | Masalah | Bukti | Usulan |
|---|---|---|---|
| AC-07 | Nomor yang sudah dipakai tidak menguji gagal COR1. Source sekarang menolaknya di preflight (baris 507), sedangkan R8 meminta order yang sudah ada dilewati. | Source v8 507-511, 600-608; R8 | Pecah dua. 07a: nomor sudah ada dengan isi berbeda, ditolak merah tanpa perubahan. 07b: COR1 benar-benar gagal, pemicunya ditentukan Lead ABAP (calon: user uji tanpa otorisasi COR1, belum diuji). |
| AC-08 | Order dibuat program lalu langsung masuk MILL_OC, jadi penguji tidak sempat membukanya di COR2. | Alur source COR1 ke MILL_OC dalam satu run | Buat dulu order asli dengan isi yang sama lewat COR1, kunci di COR2, lalu jalankan v8. R8 melewati COR1 dan gagal di MILL_OC. |
| AC-09 | ZZINSIDE bukan kolom file upload. Nilainya diturunkan sistem dari treatment. | Struktur IT_ORDERDATA; AUSP batch 0000000011 ZZINSIDE ATAUT 7. Nilai AS memang tidak ada di 35 nilai CAWN | Pakai kolom CORE = 9. Nilai izin ADB hanya 3, 6, 0, 5 dan nilai tambahan tidak diizinkan. Preflight v8 tidak memeriksa CORE. Penolakan BAPI belum diuji. |
| AC-10 | Kunci untuk mengenali roll yang batch-nya belum ada belum ditetapkan. | Pengecekan sekarang hanya per nomor order (LICHA), baris 1839 | Kunci roll = nomor order + DERIVATIVEMS + POSITIONMS + DERIVATIVESS + POSITIONSS. Kunci ganda dalam satu file ditolak. |

## Catatan untuk R1, R2, R8
1. Isi kolom QUANTITY per baris belum ditulis. Usulan: selalu 1 ROL, selain itu ditolak (AC-06).
2. Berat dan konversi tidak perlu dihitung program. Di batch 0000000011, ZZCONVERSIONROLLKG 152,01, MTRKG, KGM2, ROLLM2, TOTALM2, pembilang, dan penyebut terisi otomatis (ATAUT 7). Cukup dibaca balik.
3. ZZNOMORROLL tidak bisa diisi saat upload. Isinya memuat ZZMONTHYEAR dan ZZSEQUENCENBR, dan keduanya tidak ada di file. Batch ADB punya 33 nilai, contoh ECC 37; yang kurang: ZZMONTHYEAR, ZZSEQUENCENBR, ZZNOMORROLL, ZZEXTRALENGTHASAL. Dugaan: terisi sesudah upload, perlu dipastikan.
4. Kode yang harus ikut berubah: batas 3 baris (382), nomor order duplikat ditolak (501), ZZNUMBEROFROLL disalin dari GAMNG (1779), batch kedua per order ditolak (1839), jumlah anggota dibanding jumlah baris file (2127), read-back ZZNUMBEROFROLL dibanding GAMNG (2360-2368).

## Dampak ke skrip fungsional
- STR-C-08: 15 roll x 65,52 = 982,80 KG, skrip koreksi menulis GR 985 KG.
- STR-C-12: 14 roll x 65,52 = 917,28 KG, skrip koreksi menulis 960 KG.
- Test Lead Functional perlu menyesuaikan angka GR atau jumlah roll.

## Fakta ADB saat ditinjau
- ZPPC_UPLOAD_SLITROLL_BAPI masih v7 (VERN 000007). v8 belum aktif.
- P29999992301 (PV 0001, recipe 31) dan P29999992302 (PV 0002, recipe 32) sudah dibuat dengan user TRSTABAP, tanggal server 13.01.2021. Masing-masing 1 ROL, belum digabung. Kedua nomor tidak boleh dipakai sebagai nomor baru.
- MKAL SRAANI/2000 berisi 0001 dan 0002, tidak terkunci. PK805 memakai cost center 0003002002. Cocok dengan dokumen.
- CABN ZZNUMBEROFROLL ATSON terbaca X, sedangkan dokumen menulis kosong. Tidak berpengaruh karena nilainya 1.
- SO SRAANI masih hanya 1 sampai 5. AC-02 menunggu SO baru dari STR-C-04.
