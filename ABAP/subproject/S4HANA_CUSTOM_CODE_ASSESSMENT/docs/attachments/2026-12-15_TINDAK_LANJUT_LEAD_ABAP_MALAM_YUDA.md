# Tindak Lanjut Lead ABAP, 15 Des 2026 malam
Konteks: PoC S/4HANA 1909 Trias, sandbox ADB client 130. Pesan grup 18:23 dari Lead ABAP.

## Butir dan tindakan
1. Hasil uji ulang VF03 print preview faktur 0090000002 (ZD00, ZSDF_INV_LOCL, printer LOCL): PASS setelah Decimal Notation user = X dan logon ulang. Diterima. Status dump ZSDF_INV_LOCAL: TERTUTUP untuk uji 17 Des via workaround.
2. Permintaan setel Decimal Notation X untuk 34 user penguji ADB:
   - Dicoba lewat RFC BAPI_USER_CHANGE (simulasi): DITOLAK guardrail, FM diblokir permanen di ADB. Tidak dipaksa.
   - Runbook untuk Basis (SAP GUI ADB 130): SU10 > pilih user penguji (TRST-*) > Change > tab Defaults > Decimal Notation = "1,234,567.89" (X) > Save. Penguji wajib logon ulang. Read-back: SE16N USR01, cek DCPFM = X.
   - Rollback: SU10 yang sama, DCPFM kembali kosong.
   - Tenggat: 16 Des sore (sebelum uji resmi 17 Des). Penanggung jawab: Basis.
3. Draf fix ABAP (Opsi A: jumlahkan dari nilai numerik NETWR; Opsi B: normalisasi teks per USR01-DCPFM + TRY/CATCH): masuk backlog remediasi kode, tidak wajib sebelum 17 Des. Default: workaround user setting dulu. Objek ABAP tetap milik tim ABAP.
4. Catatan minor: rekening bank T012K 9999 kosong dan bitmap TTD ZTTD_BU_LUSSY_1 belum ada: wajar di PoC. Kolom Nama Barang SRAANI terpotong "18" (logika split teks karakteristik batch): masuk backlog ABAP.
5. ZUNS untuk CoCode 9800: tidak wajib 17 Des, dikerjakan setelahnya ikut ECC. Disepakati.

## Keputusan Sponsor
Tidak ada yang baru. Default ikut ECC.
