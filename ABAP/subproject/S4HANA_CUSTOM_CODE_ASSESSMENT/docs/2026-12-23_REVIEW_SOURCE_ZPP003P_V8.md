# Review source ZPP003P v8 (kandidat William, 23 Des 2026)

Status: review statis dan pencocokan data ADB 130 (baca saja, 0 write). Belum syntax check, ATC, atau uji jalan.
Source: `02_ZPPC_UPLOAD_SLITROLL_BAPI_V8_CANDIDATE.abap`, SHA256 `df96e55c...a69df8`, 2.371 baris. Paket Drive `1SRVtlir2W0dJDrg23aMD_SZo0eAQUyBp`.

**Putusan: perlu revisi R1 dan R2 sebelum syntax check/ATC. Logika dua defect dan kombinasi 1 sampai 3 order disetujui di tingkat source.**

## Wajib direvisi

| No | Baris | Temuan | Bukti | Usulan |
|---|---|---|---|---|
| R1 | 552-564 | Preflight berhenti bila production version efektif bukan tepat satu. SRAANI/2000 punya dua, jadi semua input valid ditolak sebelum COR1. | MKAL ADB: 0001 dan 0002, berlaku 20000101-99991231, lot 0-99.999.999, tidak terkunci | Cek PV input ada dan efektif. Karena BDC selalu memilih baris (01), pilih baris sesuai PV input, atau batasi ke PV baris pertama dan buktikan di SHDB. Read-back VERID (2081) dipertahankan. |
| R2 | 752-754, 775-777 | Indeks field BDC dibentuk dari NUMC (C2), sehingga menjadi `(1)`, bukan `(01)` seperti v7. Perilaku `(1)` di ADB belum dibuktikan. | v7 578-593 memakai `(01)`/`(02)`; kode lama ECC 535-539 juga menambah nol | Bentuk dua digit, misalnya `\|{ num WIDTH = 2 ALIGN = RIGHT PAD = '0' }\|` |

## Defect

| Defect | Hasil baca source |
|---|---|
| DEF-17D-04 (COR1) | Tertutup di source. RC, pesan A/E/X, dan read-back AUFK/AFKO/AFPO dicek; gagal = merah dan berhenti sebelum MILL_OC. |
| DEF-17D-05 (MILL_OC) | Tertutup di source. Semua anggota, tipe ZCP2, flag H, jumlah ROL dicek; gagal = merah tanpa batch. Batch parsial = kuning. |

Pola read-back cocok dengan data v7 nyata: combined 100000000026 (flag H, 2 ROL), AUFK ZWIDTH/ZLENGTH, batch 0000000011 (INOB, KSSK, ZZNUMBEROFROLL = 1).

## Satu original order
Logika disetujui. MILLOCCUST ZPP2 ke ZCP2 ada. Layar MILL_OC dengan satu order belum terbukti di ADB, jadi SHDB satu order wajib.

## Tambahan acceptance criteria
1. Pemicu gagal COR1 dan MILL_OC harus ditulis. Preflight v8 menolak hampir semua input salah, termasuk EXTRALENGTH "ABC" yang dipakai skrip v7, jadi kasus itu tidak lagi menguji gagal batch.
2. Sesudah gagal, upload ulang ditolak karena nomor order sudah ada. Recovery lewat transaksi standar harus tertulis.
3. MTO butuh SO baru SRAANI plant 2000 dari STR-C-04. SO 1 sampai 5 (satu-satunya SO SRAANI di ADB) diblokir v8.
4. Jumlah ROL harus dari PP. Data uji v7 1160 x 8000 bernilai 152,01 KG per roll, sehingga 985 atau 960 KG tidak pas dengan jumlah roll bulat pada dimensi itu.
5. Satu original menghasilkan satu batch, dengan ZZNUMBEROFROLL = jumlah ROL order. Lead PP perlu menyetujui bila order lebih dari satu roll.

## Catatan
- 39/39 dan 40/40 terulang saat skrip dijalankan ulang, tetapi hanya mencari teks source dan menguji model Python. Pemeriksaan static justru mensyaratkan aturan PV di R1.
- v7 di paket sama dengan V7_BEKU selain huruf besar/kecil dan spasi/baris akhir.
- Action Plan v5 (berkas berjudul USANG): T459K 047 selesai 22 Des 15:24, T006 15:32.

## Hasil aktual yang sudah dijalankan (23 Des, tanpa write data)
- R2 terbukti: potongan kode indeks dijalankan di sandbox TRD (7.31), hasil v8 `MARK(1)`, `MARK(2)`, `MARK(3)`; bentuk usulan `MARK(01)` s.d. `MARK(03)`. Penerimaan `(1)` oleh BDC MILL_OC di ADB belum diuji.
- R1: kondisi SELECT v8 (20.11.2023, 1 ROL) dibaca lewat RFC di ADB, lihat tabel MKAL di atas.
- Syntax check v8 tidak bisa di TRD karena 7.31 belum mengenal `VALUE`, `CONV`, `DATA( )`. Harus di ADB (754).
- Uji penuh belum dijalankan: v8 belum ada di ADB, dan pemanggilannya membuat order serta batch.
