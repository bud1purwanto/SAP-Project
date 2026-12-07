# M20 / W3: Substitution CO ZTR01 (TSCO): ECC vs S/4 ADB

Tanggal: 07 Des 2026 · Sumber: ECC Production AIX (SID PRT, client 999) dan S/4 ADB (client 130), dibaca read-only lewat gateway MCP SAP. Tidak ada perubahan di kedua sistem.

## 1. Posisi saat ini

| Objek | ECC (PRT 999) | S/4 ADB (130) |
|---|---|---|
| Aktivasi OKC9 (TKAZE) | TSCO, event 0001, ZTR01 aktif (SUBACTIV 1) | Tidak ada entri |
| Substitution ZTR01 (GB92/GB921/GB922) | Ada, 3 step. Dibuat PST_ANTHONY 20.07.2012, terakhir diubah PST_ERWIN 31.01.2013 | Tidak ada |
| Formpool exit (T80D GBLS) | ZRGGBS000 | RGGBS000 standar |
| Program ZRGGBS000 | Ada (U001, U002, plus U200/U800/U888/U900/U999 untuk FI) | Tidak ada |
| Controlling area TSCO | Ada | Ada (TKA01) |
| Billing type ZDIN / ZEIN | Ada. ZDIN masih dipakai 2026 (mis. 0090384022, 26.02.2026, VKORG 1000) | Ada |
| Movement type 903 / 904 | Ada | Ada |
| Cost center 1101000 / 1102000 / 1201000 (TSCO) | Ada, valid s.d. 9999 | Ada, valid s.d. 9999 |
| Akun 70005002, 70041001, 80001001, 90001000 | Ada (BUKRS 6500, 9701, 9702, 9800, 9999) | Ada (BUKRS 9999) |
| Distribution channel 01/02/03 | Ada | Ada |

Catatan: ADB client 100 ("Testing") tidak terbaca karena gateway login ke client 130. Pemakaian movement 903/904 di ECC belum dicek karena query MSEG di PRD timeout.

## 2. Isi per step (ECC)

Urutan eksekusi: step 001, lalu 002, lalu 003.

### Step 001 → user exit U001 (movement 903/904)

- Kondisi (3ZTR01##002): `BWART = 903 AND HKONT = 70005002` OR `BWART = 904 AND HKONT = 70005002`.
- Logika U001 (judul exit "Substitution for sample expenses"):
  - `SELECT SINGLE LIPS~VTWEG INTO COBL-VTWEG FROM LIPS WHERE VBELN = COBL-XBLNR` (delivery dari reference).
  - VTWEG 01 → KOSTL 0001101000; VTWEG 02 → 0001102000; VTWEG 03 → 0001101000.
- Field yang diubah: COBL-KOSTL (dan COBL-VTWEG ikut tertimpa hasil SELECT).
- Kelemahan kode:
  - Variabel lokal `VTWEG` dideklarasikan tetapi tidak dipakai.
  - Bila delivery tidak ditemukan (XBLNR kosong atau bukan nomor delivery), SELECT gagal tanpa pengecekan sy-subrc. KOSTL tidak diisi dan VTWEG tetap nilai lama.
  - VTWEG 00 atau nilai lain tidak ditangani.

### Step 002 → user exit U002 (billing ZDIN/ZEIN)

- Kondisi (3ZTR01##001): `FKART = ZDIN OR FKART = ZEIN`.
- Logika U002: hanya bila `COBL-HKONT = 0070005002`. ZDIN → KOSTL 0001101000; ZEIN → KOSTL 0001102000.
- Field yang diubah: COBL-KOSTL.
- Exit ini hanya berisi konstanta, tanpa baca tabel. Seluruh logikanya bisa ditulis sebagai rule substitution biasa.

### Step 003 (tanpa exit), akun 7004/8000/9000

- Kondisi (3ZTR01##005): HKONT = 70041001, 80001001, 80001002, 80002001, 80003001–80003007, 80003101–80003107, 80004001, 80005002–80005007, 80005009, 80005010, 80006001, 90001000, 90002000, 90003000.
- Field yang diubah:
  - COBL-AUFNR dikosongkan
  - COBL-PAOBJNR (profitability segment) dikosongkan
  - COBL-KOSTL = 1201000
- Catatan:
  - Akun 70041001 ikut di daftar, tidak hanya 8000xxxx/9000xxxx seperti di laporan Fase A.
  - 80003003 tercantum dua kali (tidak berdampak, hanya duplikat).
  - Daftar berupa akun satu per satu, bukan range atau set. Akun baru 8000xxxx tidak otomatis ikut.
  - Tujuannya: akun non-operasional tidak masuk CO-PA/order, melainkan dikumpulkan di satu cost center.

## 3. Relevansi dan usulan di S/4 ADB

| Step | Masih relevan? | Usulan S/4 | Alasan |
|---|---|---|---|
| 001 / U001 | Relevan bila movement 903/904 (sample) masih dipakai di proses W3. Perlu konfirmasi Yunita. | **Tetap pakai exit.** Buat ZRGGBS000 di ADB (copy RGGBS000), set T80D GBLS → ZRGGBS000, perbaiki kode (cek sy-subrc, jangan timpa COBL-VTWEG, default bila VTWEG tidak dikenal). | Cost center ditentukan dari distribution channel delivery. Data ini tidak ada di COBL tanpa baca LIPS, dan OKB9 tidak bisa menentukan per VTWEG. |
| 002 / U002 | Relevan. ZDIN masih aktif di 2026 dan dipakai uji billing W3. | **Ganti dengan rule substitution tanpa exit.** Dua step: (FKART = ZDIN AND HKONT = 70005002) → KOSTL 1101000; (FKART = ZEIN AND HKONT = 70005002) → KOSTL 1102000. | Logikanya hanya konstanta. Tanpa ABAP berarti tidak perlu transport program dan lebih mudah dirawat FI/CO. |
| 003 | Relevan bila akun 8000/9000 tetap dikeluarkan dari CO-PA. Di S/4 CO-PA account-based, PAOBJNR pada akun ini membuat nilainya masuk laporan profitabilitas. | **Tetap sebagai rule substitution (tanpa ABAP), dengan perbaikan:** kondisi memakai set akun (GS01) atau range, buang duplikat 80003003, konfirmasi apakah 70041001 memang ikut. | OKB9 hanya mengisi default bila objek real kosong. OKB9 tidak bisa mengosongkan PAOBJNR/AUFNR yang sudah terisi dari billing atau order, jadi substitution tetap perlu. |

Langkah di ADB (oleh FI/CO, perlu izin Basis):
1. Buat substitution CO untuk TSCO di GGB1 (callup point 0001) dan aktifkan di OKC9.
2. Hanya step 001 butuh ABAP: ZRGGBS000 dan T80D. Bila 903/904 tidak dipakai lagi, ZRGGBS000 tidak perlu dibuat sama sekali.
3. Uji di W3: billing ZDIN/ZEIN ke akun 70005002 harus masuk cost center 1101000/1102000; posting ke akun 8000/9000 harus masuk cost center 1201000 tanpa profitability segment.

## 4. Hal yang perlu dikonfirmasi

- Apakah movement 903/904 (sample) masih dipakai, dan apakah XBLNR selalu berisi nomor delivery.
- Apakah 70041001 sengaja ikut ke cost center 1201000.
- Isi ADB client 100. Belum terbaca dari gateway.
- Exit FI lain di ZRGGBS000 (U200, U800, U888, U900, U999) di luar lingkup permintaan ini. Exit itu milik substitution FI, bukan ZTR01.
