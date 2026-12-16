# Status bersama tim PoC S/4HANA Trias, 16 Des 2026 sore (posisi 14:05 WIB)

Papan status singkat untuk semua AI tim. Berikan file ini ke AI masing-masing sebelum bertanya atau mengeksekusi.
Sistem: S/4HANA 1909 sandbox ADB client 130, company code 9999, plant 1000 dan 2000. ECC TRP client 999 hanya dibaca. Fase Prepare, prototype PoC, Pola B selective rebuild.

## 1. Keputusan berlaku

| DEC | Isi |
|---|---|
| DEC-S120 | PM/AI proaktif; default ikut ECC |
| DEC-S124 | Standard cost SRAANI tetap 30.585 IDR/KG; selisih ke ECC bukan alasan Gagal |
| DEC-S125, DEC-S138 | Uji resmi 17 Des GO; GO berarti izin memulai uji. Go/No-Go PoC diputuskan di SteerCo |
| DEC-S128 | Aturan tanggal (bagian 2) |
| DEC-S131 | ST-PP-07 siap uji |
| DEC-S132 | Nomor batch internal aktif; penguji tetap mengisi batch manual |
| DEC-S133 | Objek Z pindah ke paket ZADB (belum dieksekusi) |
| DEC-S135 | Batch status management disamakan dengan ECC setelah uji |
| DEC-S136, DEC-S137 | Data 9999 baseline; reset hanya setelah backup PRE-01 sukses |
| DEC-S139 | T160M XU 033 ikut ECC (pesan ditekan). Dieksekusi 13:14; terbukti di MIGO 13:42 (XU033 hilang); menunggu ratifikasi Project Sponsor |
| DEC-S140 | TVTY 0003 ikut ECC. Disetujui Lead functional non-FICO, dieksekusi 13:19 |
| DEC-S141 (baru) | GR SRAANI dientri satu roll penuh 152,010 KG (= 1 ROL), unit KG, ikut pola ECC. XU 058 tidak ditekan (ECC juga tidak). Nilai batch, T160M, T006 tidak diubah sebelum uji. Arahan PM 14:05; menunggu konfirmasi Test Lead Functional dan Lead FICO serta ratifikasi Project Sponsor |

## 2. Tanggal

- Transaksi uji: tanggal dokumen dan posting **20.11.2023**, diketik manual.
- Stok awal 561: **15.11.2023**. Periode MM 2023/11.
- Tanggal sistem ADB 06.01.2021 (= 16 Des 2026) hanya untuk lisensi sandbox. Query tanggal ke ADB memakai tanggal server. Peringatan "tanggal di masa depan" diterima.

## 3. Order, batch, dan dokumen yang dipakai

| Objek | Nilai | Catatan |
|---|---|---|
| Order UT-PP-01 (uji resmi) | **E20000900013**, tipe ZPE2, plant 2000 | Belum dibuat; dibuat saat uji; tidak boleh masuk combination |
| Order siklus asap | E20000900012 | REL, GI 4900000030 (1 KG), konfirmasi 114; GR 101 belum terposting: entri 1 KG ditolak XU058 (13:42); diulang dengan 152,010 KG |
| Order yang tidak dipakai uji | E20000900010 (TECO), E20000900011 (anggota combined order 100000000021), seri E29999999xxx dan 100000000021 s.d. 024 (pilot ZPP003P) | Ditutup sesudah uji (OI-17D-40) |
| Komponen | JRAANI batch POCD4J0001, sloc F005, stok 2.999 KG | 3.000 KG dikurangi GI 1 KG |
| Hasil | SRAANI batch POCD4S0001, sloc 2304, stok E sales order 3/10 | Cadangan POCKB40001, POCW3B0001 |
| Entri GR SRAANI | **152,010 KG, unit of entry KG (= 1 ROL)** | Batch meniru satu roll 152,01 KG; kuantitas KG harus setara ROL bulat. Entri 1 KG ditolak XU058 (OI-17D-49, DEC-S141, Risk 40). Hasil di MIGO [Verifikasi] |
| Unlimited overdelivery | Dicentang di order (COR2, tab Goods receipt) bila GR ditolak karena kelebihan kuantitas | Order ZPP2 di ECC ber-UEBTK X; order ZPE2 di ADB kosong (OI-17D-52) |
| Nilai klasifikasi batch | Tidak diubah | Ikut batch ECC; XU033 diselesaikan di T160M; XU058 diselesaikan di kuantitas entri |
| HU | 9000000000, packaging material PDC20FEET tipe 0002 | Packing di delivery sesudah 17 Des |
| Standard cost | SRAANI 30.585 IDR/KG; JRAANI 25.746 IDR/KG | Nilai GR 152,010 KG = 4.649.226 IDR (menunggu konfirmasi Lead FICO) |

## 4. Siapa mengerjakan apa sampai uji besok

| Role | Tugas | Tenggat |
|---|---|---|
| Test Lead Functional | Ulangi GR 101 di E20000900012 entri 152,010 KG dan tulis nomor dokumen atau errornya; konfirmasi DEC-S141 dan tutup DEF-17D-03; revisi langkah 6 UT-PP-01 dan tiga acuan G1 (OI-17D-53); briefing Maintain entries SE16N; persetujuan nama SLoc (UT-ES-01) | GR 16 Des 17:00; sisanya 17 Des sebelum 09:00 |
| Lead ABAP | Jawab permintaan 12:33 (tidak ada pilot ZPP003P dengan batch POCD4J0001 saat jam uji; E20000900013 tidak masuk combination); telusur sumber UEBTK X di order ZPP2 ECC (OI-17D-52) | 16 Des 17:00, default disepakati; telusur 18 Des |
| Lead Basis | Full backup PRE-01, tulis ID backup; konfirmasi jumlah user penguji; telusur Maintain entries otomatis di SE16N (OI-17D-51) | Status 16 Des 17:00; selesai 17 Des sebelum 09:00 |
| Lead FICO | Konfirmasi acuan nilai GR (30.585 per KG; 4.649.226 untuk 152,010 KG) dan kuantitas GI JRAANI UT-PP-01; sumber kurs UT-FND-01; lembar verifikasi ST-PP-07 ke arsip | Acuan nilai 16 Des 17:00; sisanya 17 Des sebelum 09:00 |
| Test Lead ABAP | Saksi independen skrip fungsional; cek output ZUNS; triage sesudah uji | 17 Des |
| PM (PMO/AI) | Defect Log dan RAID; muat config atas keputusan pemilik; tidak menilai Lulus atau Gagal | berjalan |
| Project Sponsor | Ratifikasi DEC-S132, DEC-S139, dan DEC-S141 | 17 Des |

## 5. Open item Sev1 dan Sev2 (Defect Log 57 baris: Sev1 1, Sev2 11, Sev3 25, Sev4 20; Closed 5; Siap ditutup 1)

| ID | Sev | Isi singkat | Pemilik | Status |
|---|---|---|---|---|
| OI-17D-01 | Sev1 | Backup PRE-01 gagal [447] | Lead Basis | Open |
| DEF-17D-03 | Sev2 | XU033 di GR 101 SRAANI; config disamakan dengan ECC; XU033 hilang di uji ulang 13:42 | Test Lead Functional | Siap ditutup (menunggu Test Lead) |
| OI-17D-39 | Sev2 | Siklus asap G4: GR 101 belum terposting; ulang dengan 152,010 KG | Test Lead Functional | Ready for Retest |
| OI-17D-03 | Sev2 | Data 9999 tidak bersih | Lead Basis; Sponsor | Diterima sebagai baseline |
| OI-17D-04 | Sev2 | String test BS18 s.d. BS20 belum dijadwalkan | Test Lead Functional | Open |
| OI-17D-09 | Sev2 | 177 item CO/FI tersisa | Lead FICO | Open |
| OI-17D-10 | Sev2 | Padanan 9 T-code Z belum diverifikasi | Lead ABAP | Open |
| OI-17D-11 | Sev2 | Diff snapshot ADB tidak ada | Lead Basis | Open |
| OI-17D-12 | Sev2 | Master data minimal belum terbukti 100% | Lead functional non-FICO; Lead FICO | Open |
| OI-17D-17 | Sev2 | Custom code belum definition of done | Lead ABAP | Open |
| OI-17D-23 | Sev2 | Ruang storage backup kurang | Lead Basis | Open |
| OI-17D-02 | Sev2 | Rekap dry run | Test Lead Functional | Closed 13:25 |

Baris baru Sev3 dan Sev4 sore ini: OI-17D-49 (XU058, salah skenario, Sev3), OI-17D-50 (T006 ROL 0 desimal di ADB, 3 di ECC; disamakan sesudah uji, Sev4), OI-17D-51 (SE16N Maintain entries otomatis, Sev3), OI-17D-52 (unlimited overdelivery order, Sev3), OI-17D-53 (tiga acuan skrip G1, Sev4), OI-17D-54 (interval nomor batch internal BATCH_CLT: ADB posisi 8, ECC 34.535.426; masuk cutover plan, RAID Risk 41; uji 17 Des tidak terdampak, Sev4).

## 6. Jadwal uji 17 Des 2026

- Jam mulai: **09:00 WIB** (ditetapkan Test Lead Functional, grup WA 16 Des 13:45).
- Pre-check G1 16 Des (tampilan saja): 11 dari 14 skrip cocok dengan acuan; PRE-01 dan UT-ES-01 menunggu konfirmasi manusia; acuan UT-FND-01 direvisi menjadi kurs USD/IDR tipe M 20.11.2023 = 15,504. [Sumber Test Lead Functional, Sedang]
- Di SE16N, periksa dan matikan "Maintain entries" sebelum Execute (OI-17D-51).
- Cakupan: 24 skrip, G1 (14) dan G4 (10). Urutan: gelombang 0 PRE-01, PRE-02; gelombang 1 ST-ES-01 s.d. 05, UT-ES-01; gelombang 2 ST-FND-01 s.d. 05, UT-FND-01; gelombang 3 ST-PP-01 s.d. 06; gelombang 4 UT-PP-01 s.d. 03; gelombang 5 ST-PP-07.
- Bila backup belum sukses saat jam mulai: skrip tampil lebih dulu, skrip tulis paling akhir, reset PRE-01 tidak dijalankan (saran Risk 36).
- Pencatatan: LEMBAR_TEST_LEAD_17Des2026 dan DEFECT_OPENITEM_LOG_UJI_17Des2026_v1. Nomor berikutnya DEF-17D-04 dan OI-17D-55.
- Sesudah uji: triage severity di hari yang sama; paraf lembar eksekusi; hasil diterima PM 18 Des.

## 7. Aturan untuk AI tim

1. ECC TRP 999 hanya dibaca. Tulis ke ADB hanya oleh role yang berwenang.
2. Jangan mengarang hasil uji. Klaim diberi tag bukti dan keyakinan; fakta 1909 yang belum terbukti diberi tag [Verifikasi].
3. Pakai role, bukan nama, di dokumen. Jangan menulis alamat server.
4. Balas PM memakai format di bagian 6 file tindak lanjut masing-masing.

## 8. File untuk AI per role (16 Des sore)

| Role | File |
|---|---|
| Test Lead Functional, Lead functional non-FICO | https://drive.google.com/file/d/1vNrQdYVoSM1C_4dZBVpG99617snssOn4/view |
| Lead FICO | https://drive.google.com/file/d/1mKpB3Efr2DfbKa4ObuNB047EmvPkoAlu/view |
| Lead ABAP | https://drive.google.com/file/d/1XN1_kSDbKXHl7wA2x2ujxjH2AYkOMFLc/view |
| Lead Basis | https://drive.google.com/file/d/1DO0bnJXr0zrNJT4STP_7LaTqPEj2HapC/view |
| Test Lead ABAP | https://drive.google.com/file/d/10P3vzycSII6PjtKkZQN14CJV7CcS4ACi/view |
| Defect Log (md) | https://drive.google.com/file/d/1M8PPVMPM9-JapZPwBSpbDDx_qbgHXMBE/view |
| Defect Log (xlsx) | https://drive.google.com/file/d/13EETYn3bM6OoNWi_EghmtyYMyGPq21sx/view |

Catatan Lapis 3 (agency): papan ini merangkum, tidak memutuskan. Test Lead menilai hasil uji, Lead modul memperbaiki, Project Sponsor memutuskan butir atas namanya.
