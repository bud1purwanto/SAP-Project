# Analisa CO Substitution `ZTR01` (`TSCO`) & User Exit `ZRGGBS000` (ECC TRP → S/4HANA)

| Atribut | Isi |
|---|---|
| Tanggal | 2026-12-07 |
| Diambil oleh | Bud (ABAP) |
| Paket / Konteks | M20 CO-PA `8888` (persiapan Fase C) & Uji Billing `ZDIN` W3 |
| Sumber data | ECC Production Windows (`TRP` client `999`, read-only) |
| Objek utama | `OKC9` (`TKAZE`: `TSCO` Event `0001`), `GGB1` (`GB92`/`GB921`/`GB922`/`GB901`: `ZTR01`), `SE38` (`ZRGGBS000`, backup di [ZRGGBS000_TRP_20261207.abap](../outputs/ZRGGBS000_TRP_20261207.abap)) |
| Dokumen terkait | Laporan Yunita (Lead FI/CO): Paket M20 CO-PA 8888 Hasil Fase A (06 Des 2026) |

---

## 1. Konteks Konfigurasi di ECC TRP (`999`)

- **`OKC9` (`TKAZE`):** `KOKRS = 'TSCO'`, `EVENT = '0001'` (Line Item), `SUBSTID = 'ZTR01'`, `SUBACTIV = '1'` (Aktif). (`VALID = 'ZTR01'`, `ACTIV = '1'` juga aktif).
- **`TKA01` (`TSCO`):** `KTOPL = 'TSCA'`, `ERKRS = '8888'`, `WAERS = 'USD'`.
- **`T80D`:** `ARBGB = 'GBLS'` → `FORMPOOL = 'ZRGGBS000'`.
- **`GB92` / `GB92T`:** `ZTR01` ("TRIAS CO Substitution"), `BOOLCLASS = '001'`, `SUBSCLASS = '001'`, created `PST_ANTHONY` (`2012-07-20`), changed `PST_ERWIN` (`2013-01-31`).
- **Cost Center terkait (`CSKS`/`CSKT`, valid s.d. `99991231`, `BUKRS = '9999'`, `PRCTR = '0000093001'`):**
  - `0001101000` — Domestic Sales (`KOSAR = 'V'`)
  - `0001102000` — Export Sales (`KOSAR = 'V'`)
  - `0001201000` — Accounting & Taxation (`KOSAR = 'W'`)
- **Akun `0070005002`:** `Sample Expenses`, Primary Cost Element (`CSKB-KATYP = '01'`), `OKB9` (`TKA3A`) `BUKRS = '9999'` default `KOSTL = '0001101000'`, `BSSUBST = ''`.

---

## 2. Ringkasan Eksekutif (3 Step `ZTR01`)

| Step | Exit / Tipe | Kondisi (Prerequisite + ABAP) | Field Diubah | Masih Relevan? | Usulan di S/4HANA |
|---|---|---|---|---|---|
| `001` | `U001` (User Exit `ZRGGBS000`) | `(BWART = '903' OR BWART = '904') AND HKONT = '70005002'` → lookup `LIPS-VTWEG` (` VBElN = COBL-XBLNR`) | `COBL-VTWEG`, `COBL-KOSTL` (`01`/`03` → `0001101000`, `02` → `0001102000`) | **Ya**, selama GI sample `903`/`904` memisahkan beban Domestic vs Export | **Tetap pakai exit** (sementara) karena butuh lookup `LIPS-VTWEG`, plus rapikan bug `SY-SUBRC`/alpha/hardcode RJ-03; atau ganti `GGB1` standar jika di S/4 `COBL-VTWEG` sudah terisi otomatis saat GI via `VL02N` |
| `002` | `U002` (User Exit `ZRGGBS000`) | Prerequisite: `FKART = 'ZDIN' OR 'ZEIN'`; ABAP: `COBL-HKONT = '0070005002'` | `COBL-KOSTL` (`ZDIN` → `0001101000`, `ZEIN` → `0001102000`) | **Bersyarat** — hanya relevan jika billing `ZDIN`/`ZEIN` (khususnya `ZEIN`) masih posting ke `70005002` | **Ganti konfigurasi standar `GGB1`** (buang exit ABAP `U002`). Semua field sudah tersedia langsung di `COBL` tanpa query DB |
| `003` | Standar `GGB1` (**Bukan User Exit**) | `31` akun unik (`70041001`, `27` akun `8000xxxx`, `3` akun `9000xxxx`) | `COBL-AUFNR = ''`, `COBL-PAOBJNR = ''`, `COBL-KOSTL = '1201000'` | **Tergantung desain `FS00`** — relevan jika akun masih GL Type `P`; tidak relevan jika diubah ke GL Type `N` | **Tetap tanpa ABAP:** Opsi A (best practice S/4): ubah ke GL Type `N` lalu buang dari `ZTR01`; Opsi B (jika tetap `P`): pertahankan di `GGB1` standar dengan Set `GS01` |

---

## 3. Detail Analisa per Step

### 3.1 Step `001` — User Exit `U001` (`CONDID = 3ZTR01##002`, `C_EXIT_PARAM_NONE`)

- **Prerequisite (`GB901`):**
  ```text
  <COBL> $BWART = '903' AND <COBL> $HKONT = '70005002' OR
  <COBL> $BWART = '904' AND <COBL> $HKONT = '70005002'
  ```
  (`BWART 903` = GI Sample Customer; `904` = RE GI Sample Custm.)
- **Source Code (`ZRGGBS000` baris 273–289):**
  ```abap
  FORM U001.
    DATA : VTWEG LIKE LIPS-VTWEG.

      SELECT SINGLE LIPS~VTWEG INTO (COBL-VTWEG)
        FROM LIPS
        WHERE LIPS~VBELN = COBL-XBLNR.

      IF COBL-VTWEG     = '01'.
        COBL-KOSTL      = '0001101000'.
      ELSEIF COBL-VTWEG = '02'.
        COBL-KOSTL      = '0001102000'.
      ELSEIF COBL-VTWEG = '03'.
        COBL-KOSTL      = '0001101000'.
      ENDIF.

  ENDFORM.     "U001
  ```
- **Field yang diubah:** `COBL-VTWEG` dan `COBL-KOSTL` (`01` Domestic / `03` Intercompany → `0001101000` Domestic Sales; `02` Export → `0001102000` Export Sales). Tidak menyentuh `PAOBJNR`.
- **Temuan teknis & risiko:**
  1. Variabel lokal `VTWEG LIKE LIPS-VTWEG` tidak dipakai (*dead code*).
  2. Tidak ada pengecekan `SY-SUBRC` dan tidak ada konversi `ALPHA` dari `COBL-XBLNR` (CHAR 16) ke `LIPS-VBELN` (CHAR 10). Jika `XBLNR` tidak cocok / tidak punya leading zero, `SELECT SINGLE` gagal diam-diam dan `COBL-KOSTL` jatuh ke default `OKB9` (`0001101000`).
  3. Hardcode Cost Center `0001101000`/`0001102000` (tercatat sebagai temuan `RJ-03` pada register migrasi S/4HANA).
- **Relevansi:** **Masih relevan** selama proses GI sample (`903`/`904`) perlu memisahkan beban sample `70005002` ke Domestic Sales (`0001101000`) vs Export Sales (`0001102000`). Tanpa exit ini, seluruh sample Export akan salah masuk ke `0001101000` via default `OKB9`.
- **Usulan di S/4HANA:** **Tetap pakai exit** (sementara pertahankan `OKC9`/`GGB1` + `U001` di `ZRGGBS000` pada S/4HANA 1909 On-Premise karena saat MM GI `COBL-VTWEG` umumnya belum terisi sehingga butuh lookup `LIPS`). Perlu perbaikan kode saat remediasi: cek `SY-SUBRC`, tambahkan `CONVERSION_EXIT_ALPHA_INPUT`, hapus variabel mati `VTWEG`, dan idealnya ganti hardcode CC ke tabel mapping Z/`TVARVC`. *Catatan clean-core:* jika di S/4 proses GI sample selalu melalui `VL02N` dan terbukti di ADB bahwa `COBL-VTWEG` sudah terisi otomatis sebelum CO substitution, barulah `U001` bisa diganti menjadi 2 step standar `GGB1` tanpa ABAP.

---

### 3.2 Step `002` — User Exit `U002` (`CONDID = 3ZTR01##001`, `C_EXIT_PARAM_NONE`)

- **Prerequisite (`GB901`):**
  ```text
  <COBL> $FKART = 'ZDIN' OR <COBL> $FKART = 'ZEIN'
  ```
  (`ZDIN` = Domestic Invoice; `ZEIN` = Export Invoice)
- **Source Code (`ZRGGBS000` baris 298–310):**
  ```abap
  FORM U002.

    IF COBL-HKONT = '0070005002'.

      IF COBL-FKART     = 'ZDIN'.
        COBL-KOSTL      = '0001101000'.
      ELSEIF COBL-FKART = 'ZEIN'.
        COBL-KOSTL      = '0001102000'.
      ENDIF.

    ENDIF.

  ENDFORM.     "U002
  ```
- **Field yang diubah:** `COBL-KOSTL` (hanya jika `COBL-HKONT = '0070005002'`). Tidak menyentuh `PAOBJNR`, akun revenue, maupun COGS.
- **Temuan teknis:**
  1. Untuk `ZDIN`, nilai `0001101000` identik dengan default `OKB9` (`TKA3A`). Yang benar-benar meng-override `OKB9` hanya `ZEIN` (`0001102000`).
  2. Tidak ada query DB di dalam `U002`; semua field kondisi (`COBL-HKONT`, `COBL-FKART`) sudah ada di struktur `COBL`.
  3. Hardcode Cost Center (`RJ-03`).
- **Relevansi:** **Bersyarat** — masih relevan *hanya jika* transaksi billing `ZDIN`/`ZEIN` (khususnya `ZEIN`) ada kondisi pricing/VKOA yang memposting ke akun `0070005002`. Jika billing tidak pernah memposting `70005002`, exit ini tidak pernah ter-trigger.
- **Usulan di S/4HANA:** **Ganti konfigurasi standar `GGB1` (buang user exit ABAP `U002`).** Cukup buat step standar `GGB1` dengan prerequisite `<COBL>$HKONT = '70005002' AND <COBL>$FKART = 'ZEIN'` → constant `COBL-KOSTL = '0001102000'` (ditambah step `ZDIN` bila ingin eksplisit). Nol custom ABAP dan menghilangkan hardcode `U002`.

---

### 3.3 Step `003` — Standar `GGB1` tanpa User Exit (`CONDID = 3ZTR01##005`, `EXITSUBST = ''`)

- **Catatan penting:** Step `003` **bukan user exit ABAP** — murni konfigurasi standar `GGB1` (`GB922` mengisi konstanta/blank langsung tanpa `EXITSUBST`).
- **Field yang diubah (`GB922`):**
  1. `CONSEQNR 01`: `COBL-AUFNR = ''` (kosongkan Order)
  2. `CONSEQNR 02`: `COBL-PAOBJNR = ''` (kosongkan Profitability Segment)
  3. `CONSEQNR 03`: `COBL-KOSTL = '1201000'` (arahkan ke Cost Center `0001201000` Accounting & Taxation)
- **Prerequisite (`GB901`, 16 baris):** Mencakup **31 akun unik** (ada duplikat typo `80003003` tertulis 2x pada `SEQNR 04`), bukan hanya `8000xxxx`/`9000xxxx` melainkan termasuk 1 akun `70041001`:
  - **7004xxxx (1 akun):** `70041001` (Bank Charges)
  - **8000xxxx (27 akun):** `80001001`, `80001002`, `80002001`, `80003001`, `80003002`, `80003003` *(duplikat 2x)*, `80003004`, `80003005`, `80003006`, `80003007`, `80003101`, `80003102`, `80003103`, `80003104`, `80003105`, `80003106`, `80003107`, `80004001`, `80005002`, `80005003`, `80005004`, `80005005`, `80005006`, `80005007`, `80005009`, `80005010`, `80006001`
  - **9000xxxx (3 akun):** `90001000` (Corporate Income Tax), `90002000` (Deferred Tax Expenses), `90003000` (Provision Tax Benefit)
- **Verifikasi `CSKB` & `OKB9` (`TKA3A`) di TRP:**
  - Semua akun di atas berstatus Primary Cost Element (`KATYP = '01'`) dan sudah memiliki default `OKB9` (`BUKRS = '9999'`) ke `KOSTL = '0001201000'` (`BSSUBST = ''`).
  - Mengapa masih butuh Step `003`? Karena `OKB9` tidak menghapus `PAOBJNR`/`AUFNR` yang terbawa dari dokumen sumber (mis. selisih kurs AR/AP atau clearing). Step `003` memaksa clear `AUFNR` & `PAOBJNR` lalu mengarahkan ke `1201000` agar beban/pendapatan non-operasional (below EBIT) tidak bocor ke CO-PA/Order.
  - **Celah konfigurasi ECC:** Akun baru `80002002`, `80002003`, `80003008`, `80003108`, `80005016`, `80005019` belum tercantum di Step `003`. Sementara `80005011` (`OKB9 BSSUBST = 'X'`, kelompok Z09) memang **sengaja dikecualikan** agar tetap bisa masuk CO-PA.
- **Relevansi di S/4HANA:** Bergantung pada tipe G/L Account (`FS00`) di S/4HANA:
  - Jika tetap memakai GL Type **`P`** (Primary Costs or Revenue) → **masih relevan** agar `PAOBJNR`/`AUFNR` tidak terbawa ke Margin Analysis (`ACDOCA`).
  - Jika diubah ke GL Type **`N`** (Nonoperating Expense or Income, best practice S/4HANA untuk pajak `9000xxxx` dan pos non-operasional `8000xxxx`) → **tidak relevan (dibuang)** karena akun tipe `N` tidak membuat Cost Element dan tidak menerima CO object / CO-PA.
- **Usulan di S/4HANA:** **Tetap tanpa ABAP.**
  - **Opsi A (Best practice S/4HANA):** Ubah akun non-operasional yang tidak butuh Cost Center reporting menjadi GL Type `N` di `FS00`, lalu buang dari Step `003`.
  - **Opsi B (Jika tetap GL Type `P` demi reporting CC `1201000`):** Pertahankan sebagai **konfigurasi standar `GGB1` (`OKC9`)**, rapikan prerequisite memakai **Set (`GS01`)** (hapus duplikat `80003003`, konfirmasi ke tim FI/CO untuk akun `80002002/2003/3008/3108/5016/5019`, dan pastikan `80005011` tetap dikecualikan).

---

## 4. Dampak ke Paket M20 CO-PA (Fase C) & Uji Billing `ZDIN` (W3)

1. **Uji Billing `ZDIN` (W3):**
   - `U001` tidak berpengaruh (hanya untuk GI `903`/`904`).
   - `U002` hanya aktif bila billing `ZDIN` memposting ke akun `0070005002` (dan nilainya `0001101000` sudah sama dengan `OKB9`), sehingga tidak menghambat uji billing `ZDIN` maupun derivasi CO-PA.
   - Step `003` tidak menyentuh akun revenue/COGS/deduction maupun `80005011` (`BSSUBST = 'X'`).
2. **M20 CO-PA `8888` (Fase C — Yunita):**
   - Tidak ada user exit `ZRGGBS000` yang mengubah karakteristik atau derivasi CO-PA `8888`.
   - Satu-satunya aturan yang mengosongkan `PAOBJNR` adalah **Step `003`** (standar `GGB1`, bukan ABAP) untuk 31 akun non-operasional (`70041001`, `8000xxxx` kecuali `80005011`, `9000xxxx`). Tim FI/CO perlu memastikan keputusan tipe akun `FS00` (`P` vs `N`) di S/4 untuk daftar 31 akun tersebut + 6 akun `8000xxxx` baru sebelum Fase C/cutover.
