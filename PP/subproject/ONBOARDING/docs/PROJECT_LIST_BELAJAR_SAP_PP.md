# Project List Belajar SAP PP Trias

| Atribut | Isi |
|---|---|
| Modul | SAP PP / PP-PI, ECC 6.0 EHP6 |
| Skenario awal | BOPP dari kebutuhan pelanggan sampai Slit Roll |
| Target | Bisa menjelaskan alur dan menelusuri order, batch, serta pergerakan stok |
| Tahap aktif | Simulasi Tahap 1–6 selesai. Lanjut latihan data aktual read-only di TRD: Tahap 2 (4 master data), Tahap 3 (Process Order), Tahap 5–6 (dokumen aktual & TECO). |
| Catatan proyek | [CHECKPOINT.md](../CHECKPOINT.md) |

## Checklist Belajar

- [x] **1. Pahami alur bisnis BOPP.** PPIC membaca *Pending Order Report*, menyusun rencana, lalu membuat *Process Order*. Order Jumbo Roll (JR) menghasilkan batch roll. Batch itu dapat menjadi input untuk order Slit Roll (SR). Targetnya bisa menjelaskan siapa yang merencanakan, apa yang dihasilkan tiap order, dan bagaimana kedua order terhubung. [PPP01, hlm. 4–5](rag://documents/9ebfa7df-7213-4fbc-8bab-698ff90711a2) · [PPP02, hlm. 1–3](rag://documents/b137b8a3-1178-454d-a115-f882ffc834d6)
- [ ] **2. Kenali empat master data.** BOM menjawab bahan dan kuantitas yang direncanakan. Resource menunjukkan mesin atau line dan kapasitasnya. Master Recipe menjelaskan operasi dan resource yang digunakan. Production Version menghubungkan alternatif BOM dan Master Recipe untuk material di plant. Targetnya bisa membaca keempatnya pada satu contoh material. [PPMD01 BOM](rag://documents/74f1297b-8dda-4e52-8300-9f5719897618) · [PPMD02 Resource](rag://documents/a75f487a-1ea1-4076-8946-658fb14df7d6) · [PPMD03 Master Recipe](rag://documents/01d7ea53-d0f3-4fd6-a49b-159f1f392430) · [PPMD04 Production Version](rag://documents/4a82c856-99a6-46e8-b9e4-fdf0bb75ea0a)
- [ ] **3. Baca satu Process Order.** Temukan nomor order, material output, plant, kuantitas rencana, komponen, operasi, dan status. Pahami urutan create, release, eksekusi, dan TECO. [PPP01](rag://documents/9ebfa7df-7213-4fbc-8bab-698ff90711a2) · [PPPE01](rag://documents/96b6a97c-7961-4a25-96d8-9dad684da2c1)
- [x] **4. Bedakan Confirmation, Goods Receipt (GR), dan Goods Issue (GI).** Confirmation mencatat pelaksanaan produksi, GR mencatat hasil masuk stok, dan GI mencatat konsumsi material. Pada JR BOPP, operator mencatat confirmation dan GR, lalu supervisor Feeding mencatat GI bahan baku keesokan harinya. Pada SR BOPP, batch input dicatat sebagai GI `261` saat slitting. Pada skenario Combine Order, snapshot ECC ZPP001 mengisi order tujuan GI dari `COM_ORDER`. [PPGI01, hlm. 4](rag://documents/9c77b5af-da04-40b8-9580-bb063de5c337) · [PPPE02 v2, hlm. 10](rag://documents/a7b282f5-999f-4007-b01b-caaee8f2945d)
- [ ] **5. Telusuri satu batch dari JR ke SR.** Cocokkan batch hasil GR order JR dengan batch input pada GI `261` order SR. Catat nomor kedua order, batch, kuantitas beserta satuannya, dan tanggal posting. Untuk latihan awal, gunakan tampilan baca saja.
- [ ] **6. Pelajari koreksi dan penutupan order.** Mulai dari satu kasus GI, lihat dokumen asal dan reversal, lalu pelajari kapan order siap TECO. [PP Issue and Solution v2](rag://documents/bcb6b7f5-f56d-4f21-b30e-b5810069acf9) · [PP-PE-UM14 Goods Issue & Change GI](rag://documents/520d5d75-2163-430a-93a3-8fe94931a763)

## Latihan Tahap 1

Bayangkan order JR `A` menghasilkan batch `JR-001`. Batch itu kemudian dipakai pada order slitting `B`.

1. Di order mana `JR-001` muncul sebagai hasil produksi?
2. Di order mana `JR-001` muncul sebagai bahan input?
3. Siapa yang mencatat konsumsi bahan baku pembentuk Jumbo Roll dan kapan?

Kunci cek. `A` menghasilkan `JR-001` melalui GR. `B` mengonsumsi `JR-001` melalui GI `261` saat slitting. Supervisor Feeding mencatat konsumsi bahan baku ke order `A` keesokan harinya. [PPGI01, hlm. 4](rag://documents/9c77b5af-da04-40b8-9580-bb063de5c337) · [PPPE02 v2, hlm. 10](rag://documents/a7b282f5-999f-4007-b01b-caaee8f2945d)

## Original dan Combine Order pada Slitting

Original Order menyimpan detail hasil SR per posisi, termasuk ukuran dan referensi item SO bila ada. Combine Order mengelompokkan Original Order yang bisa dikerjakan bersama. Dalam snapshot ECC ZPP001, GI input 261 memakai Combine Order dan GR hasil 101 memakai order masing-masing hasil SR. Planning JR juga menghitung kombinasi kebutuhan SR dengan jenis film yang sama untuk menentukan jumlah JR sebelum membuat Process Order JR. [PPP01, hlm. 4–5](rag://documents/9ebfa7df-7213-4fbc-8bab-698ff90711a2) · [PPP02, hlm. 1–3](rag://documents/b137b8a3-1178-454d-a115-f882ffc834d6) · [PPPE02 v2, hlm. 9–13](rag://documents/a7b282f5-999f-4007-b01b-caaee8f2945d)

Karakteristik batch menyimpan atribut roll seperti lebar dan panjang. MILL_OC menggabungkan operasi order dan mempertahankan ORI sebagai tujuan posting hasil. Pada PPPE02, operator juga dapat memilih alokasi hasil ke SO atau free stock sesuai skenario. SAP ERP mendukung settlement biaya eksekusi bersama dari Combine Order ke ORI. Verifikasi ECC DEV membuktikan settlement dari Combine ke ORI pada sampel yang ditelusuri. Aturannya dapat berbeda antar order. [PPPE02 v2, hlm. 11](rag://documents/a7b282f5-999f-4007-b01b-caaee8f2945d/pages/11) · [SAP ERP Order Combination and Controlling](https://help.sap.com/docs/SAP_ERP/39d6d7a325d04826b95328b25fad91ab/70cec353b677b44ce10000000a174cb4.html)

[Laporan analisis costing dan bukti dokumen ECC DEV](2026-12-14_ANALISA_COSTING_MILL_OC_JR_SR.md)
