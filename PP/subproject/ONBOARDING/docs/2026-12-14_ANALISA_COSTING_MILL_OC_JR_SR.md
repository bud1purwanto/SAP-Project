# Analisis costing MILL_OC untuk Jumbo Roll dan Slit Roll

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-14 |
| Modul | PP-PI dan CO Product Cost Controlling |
| Pemeriksaan | ECC DEV AIX, TRD client 130, read-only |
| Objek | MILL_OC, order type ZCP2 dan ZPP2, AFPO, COBRB, MSEG dan COEP |

## Ringkasan

Karakteristik batch menjelaskan atribut hasil fisik. Trias memakai order combination untuk menjalankan satu pekerjaan slitting, membebankan input dan aktivitas bersama, serta mempertahankan Original Order sebagai tujuan GR dan penerima biaya. Untuk Jumbo Roll BOPP reguler, eksekusi dan output Jumbo Roll utuh dapat dicatat dalam satu Process Order. Perhitungan kombinasi kebutuhan di planning JR menentukan berapa Jumbo Roll yang dibutuhkan.

## Kenapa costing memerlukan order

1. **JR.** Bahan baku dan aktivitas produksi menjadi biaya order JR. GR memasukkan material JR ke stok menurut valuasi yang berlaku. Saat dipakai di slitting, nilai persediaan JR yang dikeluarkan menjadi biaya input tahap SR.
2. **Combine Order SR.** Operator mengeksekusi satu proses potong. GI 261 batch input dan biaya aktivitas bersama, bila dikonfirmasi dan dinilai, dibebankan ke Combine. Mengulang seluruh input dan aktivitas yang sama di setiap order hasil berpotensi menghitung biaya lebih dari sekali.
3. **Original Order SR.** Masing-masing order mempertahankan hasil dan referensi kebutuhan, termasuk item Sales Order bila relevan. GR 101 memberi kredit kepada order hasil menurut nilai masuk persediaan yang berlaku. SAP ERP mengalihkan biaya bersama dari Combine ke ORI melalui settlement. Selisih biaya aktual dan kredit GR kemudian tetap dapat dianalisis pada order sesuai konfigurasi.
4. **Batch.** Lebar, panjang, dan grade dapat dicatat sebagai karakteristik, termasuk pada batch hasil dari satu order. SAP juga mendukung valuasi individual batch dalam skenario tertentu. Mekanisme tersebut mengatur atribut atau nilai persediaan batch. Order combination menyediakan relasi antara eksekusi bersama, penerima GR, dan penerima settlement.

## Simulasi angka

Satu GI membawa nilai input USD 850 dan aktivitas slitting menambah USD 150. Total biaya bersama USD 1.000. Misalkan aturan settlement membagi 60% ke ORI A dan 40% ke ORI B.

| Penerima | Biaya dari settlement | Kredit GR contoh | Selisih sederhana |
|---|---:|---:|---:|
| ORI A | USD 600 | USD 570 | USD 30 |
| ORI B | USD 400 | USD 420 | USD −20 |
| Jumlah | USD 1.000 | USD 990 | USD 10 |

Perhitungan hanya memakai biaya settlement dan kredit GR. Angka tidak berasal dari posting Trias. Untuk analisis variance resmi, perhitungkan posting lain serta konfigurasi WIP, variance, dan settlement.

## Bukti dari Trias

Pada Combine `100000073431` (ZCP2, Krian), baris `AFPO` menunjukkan tiga ORI. Ketiganya juga menjadi penerima settlement tipe GES pada `COBRB`. Masing-masing memiliki angka ekuivalensi 2.000 pada setiap source assignment yang dibaca (010–090 dan 091). `PROZS` tersimpan 0,00 karena baris tersebut memakai angka ekuivalensi, sehingga angka ini tidak dibaca sebagai nol alokasi. Untuk setiap source assignment di sampel ini, bobot relatifnya 1:1:1. Pembacaan 2026 pada order tersebut belum memperlihatkan dokumen material dan aktual CO yang diperlukan untuk membuktikan settlement telah dijalankan.

| ORI | Material | Kuantitas rencana | Angka ekuivalensi per source assignment |
|---|---|---:|---:|
| `P29000003299` | SRAH8I | 2 kg | 2.000 |
| `P29000003300` | SRAH8I | 2 kg | 2.000 |
| `P29000003301` | SRAH8I | 2 kg | 2.000 |

### Bukti dokumen material dan settlement

Contoh ini memakai Combine `100000071077` dengan satu ORI `P29000002110`. Tipe order JR sumber pada contoh ini adalah ZP02. Dokumen material diposting pada 19 September 2025. Settlement diposting pada 31 Januari 2026. Pencarian pasangan reversal MSEG dan penanda reversal pada COBK/AUAK tidak menemukan pembatalan untuk dokumen yang ditampilkan. Contoh sebelumnya dengan tiga ORI menunjukkan aturan pembagian ke beberapa penerima. Keduanya dibaca dari ECC DEV, tanpa posting.

| Catatan | Order dan dokumen | Bukti |
|---|---|---|
| GR Jumbo Roll 101 | JR `100000071076`, `5000074164/2025` | JRAABI batch `0000401165`, 182,000 kg |
| GI Jumbo Roll 261 | Combine `100000071077`, `4900425584/2025` | Batch yang sama, 73,530 kg dikonsumsi |
| GR Slit Roll 101 | ORI `P29000002110`, `5000074165/2025` | SRAABI batch `0000401166`, 72,800 kg |
| Debit konsumsi | Combine, COEP `4000324041` (COIN, periode 009/2025) | USD 550,74 |
| Kredit GR output | ORI, COEP `4000324040` (COIN, periode 009/2025) | USD 544,54 |
| Settlement | COEP `4000324548` (KOAO, periode 001/2026), AUAK `0000076108` | Combine dikredit USD 550,74. ORI didebit USD 550,74. Kedua baris COEP memuat order lawan sebagai partner. |

Jumlah ditampilkan dari `COEP-WKGBTR` dengan mata uang controlling area `TKA01-WAERS` untuk `TSCO` (USD). Selisih dua baris ORI ini USD 6,20. Angka itu hanya menunjukkan selisih debit settlement dengan kredit GR yang ditelusuri. Analisis variance resmi perlu mencakup posting lain dan hasil closing. Dokumen ini membuktikan arah settlement dan penerimanya pada DEV, tanpa menetapkan aturan yang berlaku untuk semua order Trias.

Pembanding JR BOPP di DEV memakai order ZP01 `100000073330`. Field `AFPO-MILL_OC_AUFNR_U` kosong. GR `5000077514/2026` menerima batch JRAH8I `0000406929` sebanyak 5.869,500 kg. Combine ZCP2 `100000073435` mencatat dua GI untuk batch yang sama, 5.208,200 kg dan 661,300 kg. Sampel BOPP ini membuktikan alur material sampai slitting. Sampel ZP02 pada tabel di atas menjadi bukti posting settlement.

[Visual alur costing](../outputs/alur-costing-jr-sr.html)

## Referensi

- [SAP ERP Order Combination and Controlling](https://help.sap.com/docs/SAP_ERP/39d6d7a325d04826b95328b25fad91ab/70cec353b677b44ce10000000a174cb4.html)
- [SAP ERP Settlement in Product Cost by Order or Period](https://help.sap.com/docs/SAP_ERP/6fe2dad9dab7486fb4469d13552824f2/5c35d85275c8d142e10000000a4450e5.html)
- [Blueprint Trias Planning Jumbo Roll](rag://documents/9ebfa7df-7213-4fbc-8bab-698ff90711a2)
- [Blueprint Trias Slit Roll BOPP](rag://documents/a7b282f5-999f-4007-b01b-caaee8f2945d)
