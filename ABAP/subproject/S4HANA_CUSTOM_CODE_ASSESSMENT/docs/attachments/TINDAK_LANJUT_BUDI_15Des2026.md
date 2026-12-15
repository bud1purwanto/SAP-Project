# Tindak Lanjut Pesan Test Lead ABAP, 15 Des 2026

Sumber: pesan grup WA "SAP ECC6 to SAP S/4 HANA PoC", 15:25 WIB. Tanpa lampiran.
Sistem: ADB client 130 (sandbox), TRP client 999 (hanya baca).

## Ringkasan pesan
1. Program ZSDF_INV_LOCAL dan SmartForm ZSDF_INV_LOCL dinyatakan aktif di ADB 130 (faktur lokal CoCode 9999).
2. Minta tim SD mengarahkan output ZD00 medium 1 ke program dan form Z tersebut, dan menyiapkan output untuk billing uji 0090000002. Sesudahnya Test Lead ABAP cek preview di VF03.
3. Varian _UNS (CoCode 9800) belum ada di ADB. Minta arahan prioritas untuk uji resmi 17 Des.
4. Minta hasil atau kendala dry run terkait objek Z.

## Bukti dan tindakan

### Butir 1. Status objek di ADB
- TADIR ADB: ZSDF_INV_LOCAL, _F01, _TOP (PROG) dan ZSDF_INV_LOCL (SSFO) ada di paket lokal $ZSDF_INV, CREATED_ON 2021-01-05. [Bukti: RFC TADIR ADB; keyakinan tinggi]
- Catatan: paket $ (lokal) tidak bisa ditransport. Untuk PoC cukup; untuk jalur resmi nanti perlu paket Z dan transport request. Status aktif tidak diverifikasi lewat RFC; pegang klaim Test Lead ABAP dan bukti VF03.

### Butir 2. Output ZD00 medium 1 (SELESAI)
- Sebelum: TNAPR ADB V3/ZD00/1 = RLB_INVOICE / ENTRY / LB_BIL_INVOICE (standar).
- ECC (TRP 999): V3/ZD00/1 = ZSDF_INV_LOCAL / ENTRY / ZSDF_INV_LOCL.
- Tindakan: TNAPR ADB diubah ikut ECC lewat loader (simulasi OK, 1 baris diubah, disimpan 15:28). Paket muat: MUAT\M42_ZD00_FORM_Z_15Des\01_TNAPR.csv. Rollback: mcp-sap-s4\logs\tulis\20261215-152804_TNAPR_MODIFY.
- Medium 2 (fax) tetap standar, sama dengan ECC.
- Condition record sudah ada: B008 V3/ZD00/FKART ZDIN, KNUMH 0000000545.
- Billing 0090000002: FKART ZDIN, CoCode 9999, tanggal 30.11.2023. Belum ada record NAST untuk billing ini.
- Langkah Test Lead ABAP: VF02 billing 0090000002, Goto > Header > Output, tambah ZD00 medium 1 (printer LOCL), simpan, lalu VF03 Print Preview. Kalau ZD00 tidak muncul otomatis, tambah manual. Alternatif: VF31.

### Butir 3. Varian _UNS (CoCode 9800)
- ECC: output ZUNS medium 1 = ZSDF_INV_LOCAL_UNS / ZSDF_INV_LOCL_UNS (paket ZTRD). Juga ada ZE00 memakai ZSDF_INV_LOCAL.
- Di ADB belum ada.
- Rekomendasi default: tidak wajib untuk uji resmi 17 Des. Bukti faktur Z cukup dengan ZD00 CoCode 9999 (jalur G1-G4). _UNS masuk kelompok Should, dibuat setelah 17 Des dengan pola ikut ECC (salin dari ZSDF_INV_LOCAL, setel ZUNS seperti ECC).
- Keputusan Sponsor: setuju default di atas. Tenggat 16 Des. Tanpa jawaban, default berlaku.

### Butir 4. Hasil dry run
- Belum ada laporan dry run terkait objek Z yang tercatat sampai 15:30. Test Lead Functional dan PM mohon mengirim temuan objek Z ke Test Lead ABAP.

## Tindakan berikut
| No | Aksi | PIC | Tenggat |
|---|---|---|---|
| 1 | Issue output ZD00 di VF02 0090000002, preview VF03, simpan bukti | Test Lead ABAP | 16 Des |
| 2 | Kirim temuan dry run objek Z | Test Lead Functional | 16 Des |
| 3 | Putuskan prioritas _UNS (default: setelah 17 Des) | Project Sponsor | 16 Des |
