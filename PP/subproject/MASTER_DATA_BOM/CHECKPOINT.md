# CHECKPOINT PROJECT — MASTER DATA & BOM COSTING

Tanggal: 17 September 2026  
Status: Aktif  
Lokasi: `SAP PP Consultant/subproject/MASTER_DATA_BOM/`

---

## 1. Identitas & Ruang Lingkup
- **Topik / Objek:** BOM Costing vs BOM Production, Production Version (PV), Jumbo Roll & Slit Roll Scrap Setup
- **Modul:** SAP PP (Master Data & Integration with CO-PC)
- **Target Landscape:** SAP ECC 6.0 EHP6 / Plant 2000
- **Tcode Terkait:** `CS01`/`CS02` (BOM), `C223` (Production Version), `CR01`/`CR02` (Work Center), `CA01`/`CA02` (Master Recipe), `CK11N`/`CK24` (Costing)
- **Fokus Kerja:**
  - Standarisasi struktur BOM antara kalkulasi biaya standar (costing) vs operasional pabrik.
  - Aturan penggunaan Production Version untuk lini film (BOPP, BOPET, Converting).
  - Dokumentasi best practice master data PP Trias Sentosa.

---

## 2. Struktur Sub-Project
```
MASTER_DATA_BOM/
├── CHECKPOINT.md       <- Dokumen status & pelacak ini
├── docs/
│   ├── BOM_Costing_vs_Production_dan_PV_JR_SR_Scrap.docx
│   ├── Master_Data_Kapan_Digunakan_PP_Trias.docx
│   └── Ringkasan_Master_Data_PP_Trias.docx
├── src/
├── scripts/
├── tests/
└── outputs/
```

---

## 3. Dokumen & Deliverable
- `docs/BOM_Costing_vs_Production_dan_PV_JR_SR_Scrap.docx`: Kajian perbedaan arsitektur BOM costing vs production dan penanganan scrap.
- `docs/Master_Data_Kapan_Digunakan_PP_Trias.docx`: Panduan operasional kapan master data PP digunakan.
- `docs/Ringkasan_Master_Data_PP_Trias.docx`: Ringkasan konfigurasi master data PP Trias Sentosa.

---

## 4. Pending Tasks / Next Steps
- [x] Sentralisasi dokumen arsitektur master data ke subproject `MASTER_DATA_BOM`.
- [ ] Validasi konsistensi Production Version (`MKAL`) pada lini slitting baru.


## SRCBBI Krian — 17 Desember 2026

- TRD 130 read-only: MAST plant 2000 memuat Usage 1 alternatif 01/02/92/94 dan Usage 6 alternatif 01. MKAL menunjukkan pemakaian Usage 1 untuk input JR, input SR, kupas roll, dan transfer material. MARC menunjuk Usage 6 alternatif 01 sebagai acuan costing. BOM tersebut memuat JRCBBI 1 kg dan by-product R-SRZ-E −0,050 kg per 1 kg SRCBBI berdasarkan verifikasi STAS/STPO di checkpoint ONBOARDING. KEKO di DEV tidak memuat estimate SRCBBI plant 2000 dengan KADKY sejak 2025-01-01.
- Alt 02 dibaca sebagai secondary slitting berdasarkan teks BOM, komponen SRCBBI dan PPPE02 v2 hlm. 10. Material film dapat tetap SRCBBI, sedangkan batch asal dan batch hasil membawa ukuran masing-masing. Contoh ukuran dalam penjelasan adalah ilustrasi.
- PCR :121, SAP GUI TRD 130 (eccdevlinux), CS03 read-only. Header BOM 00003786 Usage 1 Alt 02 menunjukkan Base quantity 1.000 KG. Item 0010 menunjukkan SRCBBI, Quantity 1.000, Un KG. Layar ditinggalkan di General Item Overview. Bukti header dan item tersimpan di outputs/2026-12-17_srcbbi_pcr121_header.png dan outputs/2026-12-17_srcbbi_pcr121_item.png.
- PCR :121 TRD 130 `eccdevlinux` baca-saja. CS03 `SRCBBI` Krian Usage 1 Alt 02 memuat `SRCBBI` 1 kg per base 1 kg. C203 material `SRCBBI` plant 2000 PV 0005 mengambil recipe group `SRCBBI` counter `3A`: operasi 0010 Resource PATL02, phase 0020 di bawah 0010 Resource PATL02, control key ZP02, basis phase 250 kg dan standard value pertama 60 MIN. C223 PV 0005 memasangkan recipe tersebut dengan BOM Usage 1 Alt 02. Contoh COR3 terpisah pada sesi PCR: order `100000029290`, plant 2000, `SRCBBI`, PV 0004, recipe counter 43, BOM 00003786 Usage 1 Alt 01, requirement `JRCBBI` 3 kg. Nomor order dari Development AIX yang berbeda tidak digunakan. Screenshot CS03, C203, C223, dan COR3 tersedia di outputs.
- COOISPI Documented Goods Movements pada PCR :121 untuk order `100000029290`: dua GI `261` `JRCBBI` batch `0000295336` total 3.603,900 kg dan dua penerimaan raw recycle `531` `R-SRZ-E` total 428,300 kg pada 11.02.2013. Tampilan memuat empat baris dan tanpa reversal yang terlihat. Total kuning mencampur arah movement. Bukti `outputs/2026-12-17_pcr121_cooispi_goods_movements.png`.
- Rujuk `PP-MD-UM01` hlm. 2–3 dan `PPMD01 v2` untuk menjelaskan alur CS01 dan field awal, header, serta item. Gunakan SRCBBI Krian Alt 02 sebagai contoh baca-saja dari PCR 121. Tidak ada pembuatan atau perubahan BOM.
- PCR :121 TRD 130 `eccdevlinux` baca-saja: demo step-by-step `CS03` `SRCBBI` Plant `2000` Usage `6` (Costing) Alt `01`. General Item Overview memuat `0010` `JRCBBI` `1.000 KG` (`As..` centang) dan `0020` `R-SRZ-E` `0.050- KG`. Header Overview memuat BOM `00004701`, BOM text `EM-11 dr JR EM-11`, Base quantity `1.000 KG`, BOM status `1`, Valid From `01.01.2012`. Item Detail `0010` tab `Status/Lng Text` menunjukkan `CostingRelevncy = X`, `Production relevant` kosong, `Prod. stor. location` kosong. Bukti: `outputs/2026-12-17_pcr121_cs03_u6_initial.png`, `outputs/2026-12-17_pcr121_cs03_u6_items.png`, `outputs/2026-12-17_pcr121_cs03_u6_header.png`, `outputs/2026-12-17_pcr121_cs03_u6_item_status.png`.
