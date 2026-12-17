# Daftar Cek Saksi Uji Ulang `ZPP003P` (Pasca-Triage `17 Des`)

| Atribut | Isi |
|---|---|
| Status | **DRAF** *(tenggat kirim ke PM: `18 Des 2026`; lengkapi dengan pengecekan `HASIL_VALIDASI.md` dari paket Lead ABAP sebelum finalisasi)* |
| Peran Saksi | Test Lead ABAP (menjalankan verifikasi uji ulang versi 7 & perubahan lanjutan bersama Lead ABAP sesudah triage `17 Des` selesai & freeze `DEC-S150` dicabut lewat tulisan `"triage selesai"`, sesuai `DEC-S149`) |
| Target Akhir | Bukti pemenuhan `DEC-S134`, `DEC-S133`, `DEC-S149`, `OI-17D-17`, `OI-17D-52`, `OI-17D-57`, `OI-17D-60` sebelum SteerCo 2 (**`8 Jan 2027`**) |
| Rujukan | [TINDAK_LANJUT_TEST_LEAD_1522_YUDA.md](attachments/2026-12-16_TINDAK_LANJUT_TEST_LEAD_1522_YUDA.md) · [TINDAK_LANJUT_LEAD_ABAP_1522_YUDA.md](attachments/2026-12-16_TINDAK_LANJUT_LEAD_ABAP_1522_YUDA.md) · [KEPUTUSAN_DELEGASI_1430_YUDA.md](attachments/2026-12-16_KEPUTUSAN_DELEGASI_1430_YUDA.md) · [KEPUTUSAN_DELEGASI_1540_YUDA.md](attachments/2026-12-16_KEPUTUSAN_DELEGASI_1540_YUDA.md) |

---

## 1. Gerbang Pra-Eksekusi (Wajib Terpenuhi Sebelum Uji Ulang Dimulai)

| No | Syarat | Bukti yang Diperiksa | Status |
|---|---|---|---|
| G1 | Triage uji resmi `17 Des` selesai & Test Lead Functional sudah menulis `"triage selesai"` di grup (freeze `DEC-S150` dicabut); aturan komunikasi `K1` (`"AKAN AKTIF"` / `"SUDAH AKTIF"`) dipatuhi bila ada aktivasi baru | Catatan `"triage selesai"` & log `K1` di grup WA / Defect Log | [ ] |
| G2 | Backup `PRE-01` sukses (atau izin tertulis sesuai tata kelola), serta baseline beku v7 (`ZPPC_UPLOAD_SLITROLL_BAPI` `VERN 000007`, `STIME 14:48:36` sesuai `DEC-S149`) & source pra-koreksi sudah ada di Drive proyek | ID backup / 2 file source di Drive cocok dengan `ADB` (`SHA256`) | [ ] |
| G3 | Data uji ulang pilot **terpisah penuh** dari data uji resmi `17 Des` (tidak menyentuh `E20000900013` atau stok `POCD4S0001`/`POCD4J0001` milik skrip resmi) | Nomor order & material/batch uji pilot tercatat di skenario | [ ] |

---

## 2. Daftar Cek Skenario & Verifikasi Objek (`1 Halaman`)

| No | Skenario Uji | Titik Verifikasi Wajib (`ADB 130` & Read-Back `ECC TRP`) | Bukti Wajib | Lulus |
|---|---|---|---|---|
| **U1** | **Alur standar `SRAANI` (`1 ROL`, tipe `ZPP2`/`ZCP2` atau sesuai `DEC-S144`)** | 1. Order asli (`AFPO`): `UEBTK = 'X'` (jika mengikuti `ZPP2` ECC), `SOBKZ = 'E'`, terhubung ke combined order (`MILL_OC_AUFNR_U`).<br>2. Batch baru (`MCH1` & `INOB` class `023`): `CUOBJ_BM` terisi dan identik `INOB-CUOBJ`.<br>3. `AUSP`: `18` nilai karakteristik & faktor konversi (`KG/M2`, `KG/ROL`) cocok dengan acuan `ECC`.<br>4. `MCH1-LICHA` terisi sesuai aturan.<br>5. Read-back `ZPP003P` terhadap `BAPI_PROCORD_CREATE`/`COR1` (field custom `ZFILM`) terverifikasi. | Screenshot layar, nomor order/batch, read-back tabel `AFPO`, `MCH1`, `INOB`, `AUSP` | [ ] |
| **U2** | **Material dengan batch class selain `ZZSRBOPP` (*class lain*)** | Mapping karakteristik dinamis (`CABN`/`AUSP`) mengisi seluruh karakteristik class non-`ZZSRBOPP` tanpa *type conflict* atau nilai terlewat; `MCH1-CUOBJ_BM = INOB-CUOBJ`. | Nomor batch, hasil `AUSP`, perbandingan nilai vs `ECC` | [ ] |
| **U3** | **Material dengan unit **`PAK`** (bukan `ROL`)** | Konversi unit input (`PAK` vs `KG`) pada pembuatan order dan/atau karakteristik batch terbaca akurat dan konsisten dengan `MARM`/ECC. | Nomor order & batch, `AFPO-AMEIN`/`PSMNG`, `MARM`/`AUSP` | [ ] |
| **U4** | **Kuantitas `> 1` roll (`n ROL`)** | Perhitungan berat, panjang, `M2`, dan jumlah roll pada order dan klasifikasi batch proporsional terhadap kuantitas `> 1` roll (tanpa efek pembulatan salah). | Nomor order, `AFPO-PSMNG`, nilai `AUSP` batch | [ ] |
| **U5** | **File gagal *end-to-end* (uji LUW & rollback)** | Saat simulasi error klasifikasi atau kegagalan di tengah proses upload file: `BAPI_TRANSACTION_ROLLBACK` dijalankan penuh; **0 batch yatim** (`CUOBJ_BM = 0`) di `MCH1` & **0 link** di `INOB`, dan pesan error terbaca jelas di output `ZPP003P`. | File input gagal uji, output pesan error, hasil cek `MCH1` = 0 & `INOB` = 0 untuk batch yang gagal | [ ] |

---

## 3. Penutupan Teknis & Tata Kelola (`DoD` menuju `8 Jan 2027`)

| No | Item Tata Kelola | Kriteria Selesai | Bukti | Lulus |
|---|---|---|---|---|
| **T1** | Paket transportable (`DEC-S133`) | `ZPPC_UPLOAD_SLITROLL_BAPI` (dan objek terkait) dipindahkan dari `$TMP` ke paket **`ZADB`** beserta nomor Transport Request | `TADIR`, nomor TR | [ ] |
| **T2** | ATC `S4HANA_READINESS` | Run ATC lokal pada `ZPPC_UPLOAD_SLITROLL_BAPI` bersih dari temuan kompilasi / P1 terbuka yang belum dijustifikasi | Ekspor hasil ATC (`xlsx`/screenshot) | [ ] |
| **T3** | Pembersihan objek uji pilot (`OI-17D-57`, `OI-17D-60`) | Keputusan & eksekusi bersih untuk program sementara `ZW4_BATCH_LUW_TEST`, `4` batch tanpa link `0000000004`–`0000000007`, serta order/batch pilot `0000000009`–`0000000012` & `E29999999xxx` / `100000000021`–`026` | Hasil read-back `TRDIR`/`MCH1`/`AUFK` | [ ] |

---

**Catatan saksi (*Lapis 3*):** Saksi ABAP mencatat hasil nyata di layar dan read-back tabel SAP; keputusan *Lulus/Gagal* uji fungsional dan penutupan baris Defect Log tetap berada di **Test Lead Functional** (`DEC-S143`).
