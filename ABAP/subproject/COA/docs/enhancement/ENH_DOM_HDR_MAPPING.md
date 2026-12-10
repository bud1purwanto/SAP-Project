# ENH-DOMHDR — Header COA Domestik ikut Mapping ZQM001B

| Atribut | Isi |
|---|---|
| Status | **Draft, belum dipasang** di server mana pun (dibuat 10 Des 2026 atas permintaan user, untuk disiapkan sebelum ada permintaan user bisnis) |
| Basis source | Live **DEV AIX** 10 Des 2026: `ZQMI_COA_F01` (8.194 baris, identik dengan sandbox-new), `ZMAP_COA_BATCH` (1.732 baris) |
| Versi | **v2 (10 Des 2026)**: nilai bawaan field header dimuat **global** (`GET_HDR_DEFAULTS`) dan dipakai export + domestik. v1 memanggil `FILL_EXP_HDR_VALUES` dari domestik (efek samping ke isian popup export), sudah diganti. |
| Cek | Syntax check inline di sandbox-new (`RFC_ABAP_INSTALL_AND_RUN` + `RS_SYNTAX_CHECK`, tanpa simpan): F01 di dalam `ZQMI_COA` **RC 0**, `ZMAP_COA_BATCH` **RC 0**. Uji negatif (nama variabel salah) tertangkap RC 4, jadi cek ini benar-benar memeriksa source. Belum ada uji fungsi atau GUI. |
| Smart Form | **Tidak berubah**. `ZQMF_COA` di DEV sudah dinamis (`%CODE_HDR` + `%TBL_HDR`, baris dari `HDR_TEXT`) |
| Penanda di kode | Semua perubahan diberi komentar `ENH-DOMHDR` |
| File | `ENH_DOM_HDR_MAPPING/ZQMI_COA_F01.diff`, `ENH_DOM_HDR_MAPPING/ZMAP_COA_BATCH.diff`, `ENH_DOM_HDR_MAPPING/ZQMI_COA_F01_new_forms.abap` |

## 1. Keputusan user (10 Des 2026)

| No | Keputusan |
|---|---|
| 1 | Domestik **tanpa popup**. Nilai header diisi otomatis. |
| 2 | Default `DOM-G` = header domestik sekarang: Customer, Delivery Number, Product, Quantity, Width. Data `DOM-G` di-maintain kemudian. |
| 3 | Satuan `kg` (Quantity) dan `mm` (Width) **mengikuti domestik sekarang**. |
| 4 | Batch List domestik ikut mapping header yang sama (konsisten dengan COA). |
| 5 | Nilai default field header **global**: satu tempat, dipakai export dan domestik, sehingga field yang dipilih di mapping domestik ikut terisi default seperti di export. |

## 2. As-is DEV (10 Des 2026)

| Bagian | Domestik | Export |
|---|---|---|
| Smart Form | Dinamis (`%TBL_HDR`) | Dinamis (`%TBL_HDR`) |
| Asal baris header | `BUILD_DOM_HDR_TEXT`: 5 label **hardcode** di ABAP | `PREPARE_EXPORT_HEADER` → mapping `ZMAP_COA_HDR_CST/COL` + popup 9000 |
| Header Batch List | `GET_DOM_HDR_LINES`: 5 label hardcode | `GET_EXP_HDR_LINES`: ikut mapping |
| Satuan | `kg`/`mm` ditempel program | Tidak ditempel (nilai popup apa adanya) |
| ZQM001B mode Header (`P_MODE = 'H'`) | Group `DOM-G` **tidak tampil** | `EXP-G` + group khusus, maks 16 field aktif |

Fallback `%CODE_HDR` di `ZQMF_COA` (5 label literal) hanya jalan bila `HDR_TEXT` kosong. Program selalu mengisi `HDR_TEXT`, jadi fallback ini tidak perlu diubah.

## 3. Cara kerja setelah patch

```
F_PRINT (DO bukan ZELF)
  └─ BUILD_DOM_HDR_TEXT (format DO, Qty+kg, Width+mm seperti sekarang)
       └─ BUILD_DOM_HDR_LINES  [BARU]
            1. Customer DO: LIKP-KUNAG, fallback LIKP-KUNNR
            2. Group: ZMAP_COA_HDR_CST
            3. Field aktif group: ZMAP_COA_HDR_COL, urut SEQ_NO
            4. Kosong → DOM-G
            5. DOM-G kosong → tabel kosong → 5 baris lama (tampilan sama persis)
            └─ GET_DOM_HDR_VALUE [BARU] per field
                 CUSTOMER_NAME / DELIVERY_NUMBER / PRODUCT / QUANTITY / WIDTH
                   → nilai sama persis dengan header domestik sekarang
                 field lain (PO, PI, Delivery Date, …) → tabel nilai bawaan global
                   GET_HDR_DEFAULTS (sekali per header, tanpa menyentuh popup)
Batch List (DO domestik, opsi Tampilkan Header)
  └─ GET_DOM_HDR_LINES → BUILD_DOM_HDR_LINES (Width = semua lebar roll, + mm)
```

### 3.1 Nilai default global (`GET_HDR_DEFAULTS`)

```
GET_HDR_DEFAULTS (delivery, qty, product) → tabel (FIELD_NAME, VALUE)   [BARU, satu-satunya tempat aturan default]
   ├─ Export : FILL_EXP_HDR_VALUES → isi P_V<field> popup 9000 bila masih kosong
   └─ Domestik: BUILD_DOM_HDR_LINES → langsung pakai tabel, tanpa popup
```

- Kunci = `FIELD_NAME` (sama dengan kunci `ZMAP_COA_HDR_COL`), bukan suffix popup. Domestik tidak bergantung pada `GT_EXP_FLD` atau popup.
- Isi blok aturan = salinan persis blok default lama dari `FILL_EXP_HDR_VALUES`, hanya variabelnya lokal (`P_Vxxx` → `LV_Vxxx`). Hasil untuk export tidak berubah.
- `FILL_EXP_HDR_VALUES` tetap mengurus bagian khusus export: kosongkan isian saat ganti DO, `LOAD_EXP_HDR_MAP`, dan tidak menimpa isian popup yang sudah terisi.
- **Menambah aturan default baru** (mis. Container dari data tertentu): tambah satu blok di `GET_HDR_DEFAULTS` + satu `PERFORM ADD_HDR_DEF`. Berlaku otomatis untuk export dan domestik. Tidak perlu mengubah popup atau form lain.
- Kalau suatu field tidak punya aturan, nilainya kosong di kedua jalur.

Pemasangan aman karena tidak mengubah tampilan selama `DOM-G` header belum diisi. Program bisa dipasang lebih dulu, data menyusul.

## 4. Titik perubahan

Titik dicari berdasarkan **nama FORM dan teks kode**, bukan nomor baris, supaya tetap bisa dipakai walau program sudah berubah karena kebutuhan lain.

### 4.1 `ZQMI_COA_F01`

| No | Lokasi (anchor) | Perubahan |
|---|---|---|
| F0 | Tepat sebelum banner `Form  FILL_EXP_HDR_VALUES` | `TYPES TY_HDR_DEF` (FIELD_NAME CHAR30, VALUE CHAR255) dan `TT_HDR_DEF`. Ditaruh di F01 (bukan TOP) supaya TOP tidak ikut transport. |
| F0b | `FORM FILL_EXP_HDR_VALUES`, mulai dari `* Preserve selection variant` sampai sebelum `ENDFORM` (blok default: Customer, Product, Qty, Width, Thickness, Grammage, Shelf Life, Manufacturer, PO, PI, Delivery Date) | **Dipindah** ke FORM baru `GET_HDR_DEFAULTS` (isi sama, variabel lokal). Di tempatnya: panggil `GET_HDR_DEFAULTS`, lalu isi `P_V<suffix>` hanya bila masih kosong. `DATA:` lama (LV_SO, LV_BSTNK, dst) ikut pindah. |
| F0c | Setelah `ENDFORM. "FILL_EXP_HDR_VALUES` | FORM baru `GET_HDR_DEFAULTS` dan `ADD_HDR_DEF` |
| F1 | `FORM BUILD_DOM_HDR_TEXT`, blok `DATA:` | Tambah `LT_LINES TYPE TT_EXP_HDR_LINE`, `LS_LINE TYPE TY_EXP_HDR_LINE` |
| F2 | `FORM BUILD_DOM_HDR_TEXT`, sebelum `PERFORM ADD_HDR_TEXT USING 'Customer' NAME1` | Panggil `BUILD_DOM_HDR_LINES USING LV_DO LV_QTY LV_WID`. Bila hasil ada, loop ke `ADD_HDR_TEXT` lalu `RETURN`. Bila kosong, 5 baris lama tetap jalan. |
| F3 | `FORM GET_DOM_HDR_LINES`, blok `DATA:` | Tambah `LV_DO TYPE CHAR20` |
| F4 | `FORM GET_DOM_HDR_LINES`, setelah blok `CONCATENATE LV_WIDTH 'mm'` | `LV_DO = VBELN`, panggil `BUILD_DOM_HDR_LINES USING LV_DO LV_QTY LV_WIDTH CHANGING PT_LINES`. Bila terisi, `RETURN`. |
| F5 | Setelah `ENDFORM. "BUILD_DOM_HDR_TEXT` | FORM baru `BUILD_DOM_HDR_LINES` dan `GET_DOM_HDR_VALUE` (isi lengkap di `ZQMI_COA_F01_new_forms.abap`) |

Catatan teknis:
- Tidak ada perubahan `ZQMI_COA_TOP`. Tipe yang dipakai sudah ada: `TT_EXP_HDR_LINE`, `TY_EXP_HDR_LINE`, `TY_EXP_FLD`, `GT_EXP_FLD`, tabel DDIC `ZMAP_COA_HDR_COL/CST`.
- Format nilai dibawa dari pemanggil supaya sama persis dengan sekarang:
  - COA: `WRITE VBELN TO LV_DO`; Quantity = `QUANTITY` + ` kg`; Width = `WIDTH` + ` mm` (selalu ditempel, termasuk bila Width kosong, sama seperti sekarang).
  - Batch List: `VBELN` apa adanya; Quantity = `NTGEW` 2 desimal + ` kg`; Width = `GV_BL_WIDTH` (semua lebar roll) + ` mm` hanya bila tidak kosong.
- `VBELN` di-`ALPHA_INPUT` sebelum baca `LIKP` (pelajaran bug DO 6288: VBELN layar tanpa nol depan).
- Field di luar 5 bawaan diambil dari `P_V<suffix>` setelah `FILL_EXP_HDR_VALUES`. Efek samping: isian popup export (`P_V*`, `P_X*`, `GV_EXP_GRP`, `GV_LAST_EXP_DO`) ikut terisi untuk DO domestik itu. Tidak berbahaya karena isian dikosongkan saat ganti DO, tetapi perlu diingat saat debug.
- `GET_HDR_DEFAULTS` hanya dipanggil dari domestik bila mapping memuat field di luar 5 bawaan, jadi DOM-G default (5 field) tidak menambah query.
- **Risiko F0b (menyentuh jalur export):** logika dipindah, bukan ditulis ulang, tetapi tetap perlu uji regresi export (U5). Satu beda perilaku: `READ_TEXT` PI dan query PO sekarang selalu jalan walau isian popup sudah terisi (dulu dilewati). Hasil cetak sama, hanya beberapa query tambahan per cetak.

### 4.2 `ZMAP_COA_BATCH` (TCode ZQM001B)

| No | Lokasi (anchor) | Perubahan |
|---|---|---|
| Z1 | `FORM LOAD_DATA`, blok `IF P_MODE <> 'H'. PERFORM ENSURE_GROUP USING GC_DOM_G.` | Hapus `IF`: `DOM-G` selalu tampil, termasuk di mode Header |
| Z2 | `FORM INIT_FIELD_DICTIONARY`, cabang `IF P_MODE = 'H'`, setelah baris `'QUANTITY'` | Tambah `_ADD_F 'DELIVERY_NUMBER' 'Delivery Number' 'Domestik' 'M'.` |
| Z3 | `FORM VALIDATE_ALL`, awal `LOOP AT GT_GRP` | Mode H + `DOM-G` + 0 field aktif → `CONTINUE` (boleh kosong = pakai header bawaan program). Tanpa ini, setelah Z1 tombol Simpan di mode Header **selalu gagal** ("Group DOM-G belum punya kolom aktif") selama DOM-G belum diisi. |

Yang **tidak perlu** diubah karena sudah benar di DEV:
- `ENSURE_GROUP`: info `DOM-G` = "Default domestik (DO ZDLF)".
- `GROUP_RENAME` / `GROUP_DELETE` / `CST_ASSIGN` / `CST_MOVE`: `DOM-G` sudah dilindungi (tidak bisa rename, hapus, diisi customer, atau jadi tujuan pindah).
- Batas `GV_MAXCOL = 16` di mode H tetap. Katalog menjadi 17 field, yang aktif tetap maksimal 16 per group.

## 5. Analisa ZQM001B: field yang tidak ada di katalog

### 5.1 Katalog header (mode H) vs kebutuhan domestik

| Field domestik sekarang | Ada di katalog header? | Tindakan |
|---|---|---|
| Customer | Ya (`CUSTOMER_NAME`, label default "Customer Name") | Label DOM-G diisi "Customer" |
| **Delivery Number** | **Tidak** | Tambah `DELIVERY_NUMBER` (Z2) + nilai di `GET_DOM_HDR_VALUE` |
| Product | Ya (`PRODUCT`) | — |
| Quantity | Ya (`QUANTITY`) | Satuan `kg` ditempel program untuk domestik |
| Width | Ya (`WIDTH`, kategori Tambahan) | Satuan `mm` ditempel program untuk domestik |

### 5.2 Field katalog header yang nilainya bisa kosong untuk DO domestik

Field ini bisa dipilih di mapping domestik. Nilainya dari tabel default global `GET_HDR_DEFAULTS` (aturan yang sama dengan default popup export):

| Field | Sumber nilai default | Perkiraan untuk DO domestik |
|---|---|---|
| PO Number | `VBAK-BSTNK` | Terisi bila SO punya PO |
| PI Number | Teks SO | Biasanya kosong |
| Container Number, LC Number, Date Goods Shipped, #Part | **Tidak ada aturan default** (hanya isian manual popup) | **Kosong** di domestik, dan juga kosong di export bila popup tidak diisi |
| Delivery Date | `LIKP-LFDAT` | Terisi |
| Thickness, Grammage | Karakteristik batch (bila semua batch sama) | Terisi / kosong bila campur |
| Raw Material Code | **Tidak ada aturan default** (dicek di `FILL_EXP_HDR_VALUES` DEV 10 Des) | Kosong |
| Manufacturer | Konstanta "PT. Trias Sentosa Tbk" | Terisi |
| Shelf Life | `ZZEXPIREDLIVE` | Terisi bila ada |

Field tanpa aturan default (Container, LC, Date Shipped, #Part, Raw Material) baru terisi bila **aturan defaultnya dibuat** di `GET_HDR_DEFAULTS`. Sumber datanya belum ditentukan (perlu keputusan bisnis, mis. dari SO/DO/teks tertentu), dan belum dibuat karena belum diminta. Begitu dibuat, export dan domestik langsung ikut.

Baris dengan nilai kosong tetap tercetak (label + ":"), sama dengan perilaku export saat field dicentang. Kalau nanti diminta, field yang selalu kosong bisa dilarang untuk group domestik atau disembunyikan saat kosong. Ini belum diputuskan.

### 5.3 Field yang ada di Batch List tetapi tidak ada di katalog header

Bila suatu saat customer minta di header: DO Number (≈ Delivery Number), HU Number, No Palet, Type, Roll Number, Batch Number, Length, Weight Per Roll, Joint, Total Roll, Total Weight Per Pallet, GG Part Number (OPR), Expired Date, Expired Days, Production Date, Length Of Splice, Number of Joint, Core.

Sebagian besar bernilai **per roll/batch**, jadi tidak cocok untuk header satu nilai. Bila diminta, perlu aturan ringkas (mis. gabungan nilai unik seperti Width).

### 5.4 Hal yang perlu diperhatikan

| No | Hal | Dampak / usulan |
|---|---|---|
| A1 | `ZMAP_COA_HDR_CST` satu customer = satu group, **tidak dibedakan per jenis DO**. Bila customer punya DO export dan domestik, group yang sama dipakai keduanya. | Sama dengan perilaku Batch List sekarang (`GET_BATCH_COL_CFG`). Bila customer campuran diberi group export, header domestiknya ikut field export dan tanpa Delivery Number. **Perlu keputusan** bila ada customer seperti ini. |
| A2 | `DELIVERY_NUMBER` diabaikan diam-diam di jalur export (`LOAD_EXP_HDR_MAP` hanya membaca field yang ada di `INIT_EXP_FLD`). | Kategori "Domestik" di katalog jadi penanda. Bila export juga butuh, tambah di `INIT_EXP_FLD` + popup 9000 (perubahan terpisah). |
| A3 | Label default katalog "Customer Name", sedangkan domestik sekarang "Customer". | Label di data DOM-G diisi "Customer" (lihat §6). |
| A4 | User manual ZQM001B menulis "Mapping Header COA (khusus pengiriman Export)". | Update manual dan teks pilihan menu ZQM001/ZQM001B saat dipasang (teks menu belum dicek). |
| A5 | Pemasangan di PRD sebelum data DOM-G diisi. | Aman: tampilan tetap 5 baris lama (fallback). |

## 6. Data default `DOM-G` (untuk di-maintain lewat ZQM001B → Mapping Header COA)

| SEQ_NO | FIELD_NAME | FIELD_LABEL | ACTIVE |
|---|---|---|---|
| 1 | CUSTOMER_NAME | Customer | X |
| 2 | DELIVERY_NUMBER | Delivery Number | X |
| 3 | PRODUCT | Product | X |
| 4 | QUANTITY | Quantity | X |
| 5 | WIDTH | Width | X |

Kolom lain di `ZMAP_COA_HDR_COL` (mis. `COL_SIZE`, tidak dipakai di mode H) ikut pola baris `EXP-G`. Isi data ini harus menghasilkan cetakan **identik** dengan sebelum patch. Itu uji pertama.

## 7. Cara menerapkan ulang (bila program sudah berubah)

1. Ambil source **live DEV** terbaru `ZQMI_COA_F01` dan `ZMAP_COA_BATCH`. Jangan pakai salinan lokal lama.
2. Cek anchor di §4 masih ada (termasuk blok default di `FILL_EXP_HDR_VALUES` yang dipindah ke `GET_HDR_DEFAULTS`; bila blok itu sudah berubah karena kebutuhan lain, pindahkan versi terbaru, jangan salin dari diff):
   - `FORM BUILD_DOM_HDR_TEXT` masih memanggil `ADD_HDR_TEXT` dengan 5 label.
   - `FORM GET_DOM_HDR_LINES` masih ada dan dipanggil dari jalur Batch List domestik.
   - `FORM FILL_EXP_HDR_VALUES`, `GT_EXP_FLD`, `TT_EXP_HDR_LINE`, `ADD_EXP_HDR_LINE` masih ada.
   - Di ZQM001B: `INIT_FIELD_DICTIONARY` cabang `P_MODE = 'H'`, `LOAD_DATA`, `VALIDATE_ALL`.
3. Bila FORM di atas berganti nama atau struktur, ikuti logika di §3, bukan diff-nya.
4. Terapkan di sandbox-new dulu. Syntax check, harness 24 DO domestik dengan DOM-G kosong (harus 0 beda) lalu DOM-G terisi data §6 (harus 0 beda), uji GUI ZQM002 dan ZQM001B.
5. DEV dipasang oleh user. Objek: `ZQMI_COA_F01`, `ZMAP_COA_BATCH`. Smart Form tidak ikut.

## 8. Uji yang dibutuhkan saat dikerjakan

| No | Uji | Harapan |
|---|---|---|
| U1 | Cetak DO domestik, DOM-G kosong | Identik dengan sebelum patch |
| U2 | Cetak DO domestik, DOM-G = data §6 | Identik dengan U1 |
| U3 | Group domestik khusus (mis. urutan beda, tambah PO Number / Delivery Date) | Baris dan urutan ikut mapping, `kg`/`mm` tetap |
| U4 | Batch List domestik dengan Tampilkan Header | Ikut mapping. Width = semua lebar roll + mm |
| U5 | DO export, sebelum vs sesudah patch (nilai awal popup + cetak), termasuk popup yang sudah pernah terisi dan ganti DO | Identik (F0b memindahkan logika default) |
| U6 | ZQM001B mode Header: DOM-G tampil, bisa Simpan saat DOM-G kosong dan saat terisi, DOM-G tidak bisa di-assign customer | Sesuai |
| U7 | ZQM001B mode Batch List | Tidak berubah |
| U8 | Group domestik khusus berisi field default global (PO Number, Delivery Date, Thickness, Grammage, Shelf Life, Manufacturer) | Nilai sama dengan yang terisi otomatis di popup export untuk DO yang sama |
