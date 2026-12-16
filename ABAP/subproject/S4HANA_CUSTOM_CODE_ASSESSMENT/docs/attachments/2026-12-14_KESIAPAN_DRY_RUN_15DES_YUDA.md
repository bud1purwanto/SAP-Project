# Kesiapan Dry Run G1 sampai G4, 15 Des 2026 (ADB client 130)

Disusun 14 Des 2026 malam. Sumber: UJI_PoC/DRYRUN_G1_G4_15Des2026.md, PMO/KRITERIA_GO_NOGO_PoC_v1.1_APPROVED.md (kriteria 5, smoke per paket G1 sampai G6), pembacaan RFC ADB 130 dan TRP 999 (read-only). Status: Draf AI, menunggu verifikasi Test Lead.

Catatan cakupan: dokumen skenario hanya merinci G1 dan G4 (24 skrip). G2 dan G3 (SD/MM) diperiksa lewat prasyarat yang dipakai bersama: output billing, number range, periode, stok. [Fakta, Tinggi]

## 1. NACE V3 ZD00 dan ZUNS (penyebab warning VV31 "medium 1 / partner BP not defined")

| Tabel | TRP 999 | ADB 130 sebelum | Tindakan | ADB 130 sesudah |
|---|---|---|---|---|
| T685B | ZD00, ZUNS: PARVW RE, NACHA 1, VSZTP 1, KNZUG X, ARCOBJART SDOINVOICE | Sama | Tidak ada | Sama [Fakta, Tinggi] |
| TNAPN (partner function per medium) | 8 baris: ZD00/ZUNS x medium 1, 2, 6, A, PARVW RE | 0 baris | Dimuat via sap_load_config: simulasi 8 baru 0 ditolak, simpan 8 baru, read-back 8 baris = TRP | Sama TRP [Fakta, Tinggi] |
| TNAPR medium 1 | ZD00: ZSDF_INV_LOCAL / smartform ZSDF_INV_LOCL; ZUNS: ZSDF_INV_LOCAL_UNS / ZSDF_INV_LOCL_UNS | RLB_INVOICE / LB_BIL_INVOICE (standar, placeholder) | TIDAK dimuat: program Z belum ada di ADB (TADIR ZSDF_INV_LOC* = 0) | Gap ABAP, tetap standar |
| TNAPR medium 2, 6, A | RLB_INVOICE, RSNASTED EDI/ALE | Sama | Tidak ada | Sama |

Kesimpulan: warning VV31 berasal dari TNAPN kosong; kini tertutup. Uji ulang VF03/VV32 untuk ZDIN oleh Lead SD memastikan pesan hilang. [Inferensi, Tinggi]
Gap ABAP: ZSDF_INV_LOCAL, ZSDF_INV_LOCAL_UNS, smartform ZSDF_INV_LOCL dan ZSDF_INV_LOCL_UNS. Pemilik: Lead ABAP (Custom Code). Sampai migrasi, faktur tercetak dengan layout standar LB_BIL_INVOICE.

## 2. Checklist kesiapan (HIJAU 10, KUNING 4, MERAH 1)

| No | Butir | Skenario | Bukti ADB 130 | Status | Pemilik role |
|---|---|---|---|---|---|
| 1 | Plant 1000/2000, FABKL ZT, VKORG 1000 | G1 | T001W 4 baris, 1000/2000 benar [Fakta, Tinggi] | HIJAU | - |
| 2 | Periode MM 9999 | G1-G4 | MARV LFGJA 2023 LFMON 11 XRUEM X, sesuai DEC-S71 [Fakta, Tinggi] | HIJAU | - |
| 3 | Periode FI 9999 | G2-G3 | T001B semua akun 2023/001 sampai 2024/012 terbuka [Fakta, Tinggi] | HIJAU | - |
| 4 | Number range AUFTRAG (E2 interval 26) | G4 | NRIV E20000000000 sampai E29999999999 [Fakta, Tinggi] | HIJAU | - |
| 5 | Number range EINKBELEG, MATBELEG, RF_BELEG 9999 2023/2024 | G2-G3 | NRIV terisi [Fakta, Tinggi] | HIJAU | - |
| 6 | Material SRAANI ZFGS, batch managed | G4 | MARA XCHPF X [Fakta, Tinggi] | HIJAU | - |
| 7 | Recipe SRAANI plant 2000 | G4 | MAPL PLNTY 2 alternatif 31, 32, 34 [Fakta, Tinggi] | HIJAU | - |
| 8 | Order uji E20000900011/12 | G4 | AFKO ada (plus 010) [Fakta, Tinggi] | HIJAU | - |
| 9 | Kurs USD/IDR 15,504 | G1 | TCURR tipe M ada [Fakta, Tinggi] | HIJAU | - |
| 10 | Output ZD00/ZUNS (T685B, TNAPN, device LOCL) | G2-G3 | TNAPN dimuat malam ini; TSP03D LOCL ada [Fakta, Tinggi] | HIJAU | - |
| 11 | Data uji batch UT-PP-01 | G4 | Skrip menyebut "SRAANI batch POCD4J0001", padahal POCD4J0001 milik JRAANI; batch SRAANI = POCD4S0001, POCKB40001, POCW3B0001 [Fakta, Tinggi] | KUNING | Test Lead (koreksi skrip) |
| 12 | Stok awal | G2-G4 | MCHB plant 2000 hanya 1 baris, JRAANI POCD4J0001 F005 stok 0 [Fakta, Tinggi] | KUNING | Lead MM / Key user Gudang (posting 561 bila skenario butuh GI) |
| 13 | Form faktur Z | G2-G3 | TNAPR medium 1 pakai standar, program Z belum ada [Fakta, Tinggi] | KUNING | Lead ABAP |
| 14 | PRE-01 backup dan snapshot | G0 | Tidak bisa dicek via RFC [Fakta, Tinggi] | KUNING | Lead Basis |
| 15 | ST-PP-07 CK11N SRAANI dan KEKO | G4 | KEKO SRAANI = 0 baris [Fakta, Tinggi] | MERAH | Lead FICO (area CO, tidak disentuh AI) |

## 3. Perubahan oleh AI malam ini
- TNAPN 8 baris baru (lihat LOG_PEMUATAN_ADB.md). Rollback: sap_rollback_config folder mcp-sap-s4\logs\tulis\20261214-204336_TNAPN_MODIFY.
- Tidak ada perubahan lain. Area CO tidak disentuh.

Catatan Lapis 3 (agency). Test Lead memutus jalannya dry run dan menandai Lulus/Gagal; Lead FICO memutus ST-PP-07; Lead ABAP memutus jadwal migrasi form Z. AI hanya membaca, memuat satu tabel config yang aman, dan mencatat.
