# Draft ZQMI_COA_MIC_NEW (pribadi, 7 Des 2026)

Copy dari ZMAP_COA_MIC (ZQM001A) dengan dua mode. Tabel tetap **ZMAP_COA** saja, tidak ada tabel baru.

- Source: `src/mic_new_draft/ZQMI_COA_MIC_NEW.abap` (3.236 baris)
- Bagian mode baru saja: `src/mic_new_draft/nv_part.abap`
- Basis mode lama: `src/tcode_title_sbx/ZMAP_COA_MIC.abap` (versi 7 Des, sudah termasuk OUTPUTLEN fix)
- Status: syntax check read-only di sandbox-new (id 14) **OK**. **Belum** disimpan ke sistem SAP mana pun.

## Cara pasang (manual, oleh user)

1. SE38 → Copy `ZMAP_COA_MIC` → `ZQMI_COA_MIC_NEW`. Centang semua: source, text elements, documentation, variants, **screens**, **GUI status**. Screen 100 dan status MAIN101–MAIN103 dibutuhkan oleh mode lama.
2. Buka `ZQMI_COA_MIC_NEW` dan ganti seluruh source dengan file di atas. Activate.
3. Text elements → Selection texts: isi `S_NMAT` = "Material". Teks lain (judul blok, label radio mode, tombol 9000) diisi lewat kode, jadi tidak perlu text symbol.
4. Paket bebas ($TMP kalau hanya draft). Tidak perlu tcode.

## Mode lama
Sama persis dengan ZQM001A: Upload / Create / Edit / Display, filter, urutan, dan ALV di screen 100. Satu-satunya perubahan: radio Upload/Create/Edit/Display dan semua filter disembunyikan saat mode baru dipilih.

## Mode baru (layar 9000, gaya ZQM001B)

| Panel | Isi | Tombol |
|---|---|---|
| Kiri: Material | Material, deskripsi (MAKT), jumlah MIC umum, customer khusus, ditandai hapus, keterangan "Belum disimpan" | Baru, Copy (salin MIC ke material lain), Hapus (tandai hapus semua) |
| Kanan atas: MIC umum | Baris ZMAP_COA dengan KUNNR kosong: Urut, MIC, Deskripsi, Lower, Upper, UoM, Method, Mapping (dropdown), Del, Remark | Tambah MIC, geser atas/bawah (SEQ_NO), tandai hapus, Undelete |
| Kanan bawah: Customer khusus | Baris dengan KUNNR terisi (menimpa mapping umum per MIC di ZQMI_COA_F01) | Tambah customer, tandai hapus, Undelete |
| Toolbar atas | Simpan, Muat ulang, Upload (file template ZQM001 yang sama), Download Template | |

Perilaku:
- Semua perubahan ditampung dulu. **Simpan** memvalidasi semua baris lalu menulis sekaligus. Kalau ada 1 baris error, tidak ada yang ditulis dan errornya muncul di kolom Remark (merah).
- Aturan validasi sama dengan mode lama: MARA, MIC QPMK+MARC released, KNA1, Mapping (4 nilai), Lower/Upper angka, key MATNR+MIC+KUNNR belum ada. Plus cek key kembar di layar.
- Hapus = DELETION 'X' (bukan delete fisik), sama seperti mode lama.
- Key (MIC, Customer) hanya bisa diisi pada baris baru.
- Upload di mode baru hanya menambah baris baru ke layar (key yang sudah ada dilewati, seperti mode lama). Data baru masuk DB setelah klik Simpan.
- Kunci: ENQUEUE_E_TABLE ZMAP_COA. Kalau sedang dipakai user lain di mode baru, layar terbuka read-only. Mode lama tidak mengunci (sama seperti ZQM001A).
- Audit field sama: CPUDT/CPUTM/USNAM/TERM1 saat insert, AEDAT/PSOTM/AENAM/TERM2 saat update.

## Belum dilakukan
- Uji GUI (butuh program aktif di sandbox / DEV).
- F4 khusus Method/UoM dari isi ZMAP_COA (mode baru memakai F4 standar untuk MIC dan Customer saja).
