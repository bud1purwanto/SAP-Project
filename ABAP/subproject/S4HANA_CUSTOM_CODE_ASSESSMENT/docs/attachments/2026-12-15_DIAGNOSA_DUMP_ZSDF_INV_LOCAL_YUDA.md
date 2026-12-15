# Diagnosa Dump CONVT_NO_NUMBER, ZSDF_INV_LOCAL (Print ZD00 Faktur 0090000002)

Tanggal: 15 Des 2026 | Sistem: ADB S/4HANA 1909 client 130 | Pembanding: TRP (read-only)
Status: akar masalah TERKONFIRMASI, workaround setting user disimpan, perlu logon ulang untuk diuji. Tidak ada objek ABAP yang diubah.

## 1. Bukti

| Item | Nilai | Sumber |
|---|---|---|
| Runtime error | CONVT_NO_NUMBER, exception CX_SY_CONVERSION_NO_NUMBER | ST22 ADB |
| Short text | "21.000.000" cannot be interpreted as a number | ST22 ADB |
| Program / FORM | ZSDF_INV_LOCAL, FORM F_COLLECT_DATA (include ZSDF_INV_LOCAL_F01) | ST22 ADB |
| Baris dump (penanda >>>>>) | `ZZNETWR = ZTZNETWR.` (baris 1722 include F01) | ST22 Find ">>>>>" |
| User dump | TRST-FUNCT11 (SNAP_BEG 05.01.2021 16:51:51, client 130) | RFC SNAP_BEG |
| Reproduksi ulang | Dump sama pada 16:58:00 dan 16:58:17 (jam sistem ADB) | VF03 Issue Output To, preview ZD00 |

Variabel:
- Sumber: `ZTZNETWR TYPE C LENGTH 18` (teks hasil `WRITE ... CURRENCY`).
- Target: `ZZNETWR TYPE P DECIMALS 2`.

Source extract (ADB, identik dengan TRP):
```abap
******satuan
    CLEAR : ZZNETWR, ZTZNETWR.
    ZTZNETWR = I_ITEM-ZNETWR.          " teks hasil WRITE TEMP1 TO I_ITEM-ZNETWR CURRENCY ...
    CONDENSE ZTZNETWR.
    REPLACE ALL OCCURRENCES OF ',' IN ZTZNETWR WITH ''.   " hanya buang koma
>>>>>    ZZNETWR = ZTZNETWR.            " "21.000.000" -> dump
    LC_NETWR1 = LC_NETWR1 + ZZNETWR.
```
Pola sama juga ada di baris 1349-1352 (ZQTY, ZKBETR) dan 1838-1841 (LC_DISC, V_JUM).

Perbandingan source ADB vs TRP (RPY_PROGRAM_READ, 3192 baris masing-masing): logika identik. Selisih hanya `FROM KONV` menjadi `FROM V_KONV_CDS` (remediasi S/4 2021) plus 1 baris lain di sekitar baris 2992. Jadi bug bukan dari perubahan kode.

Decimal notation (USR01-DCPFM):
- ADB: 35 dari 36 user DCPFM kosong = `1.234.567,89`. Hanya TRSTABAP = `X`.
- TRP: 309 dari 313 user DCPFM = `X` = `1,234,567.89`.

## 2. Akar masalah [Terverifikasi, keyakinan tinggi 95%]

Program menyusun angka lewat teks: `WRITE ... CURRENCY` menghasilkan string sesuai decimal notation user, lalu membuang koma (asumsi format `1,234,567.89`), lalu memindahkan teks ke field packed. Pada user ADB dengan format `1.234.567,89`, IDR tanpa desimal tercetak `21.000.000`. Titik dibaca sebagai pemisah desimal ganda, konversi gagal, dump. Di TRP tidak terjadi karena hampir semua user ber-format `X`. Ini bukan isu S/4 (amount field extension) dan bukan isu data. User TRSTABAP (format X) kemungkinan lolos saat unit test 2021, sehingga bug tidak terlihat.

## 3. Workaround (setting user, bukan kode)

- SU3 user TRST-FUNCT11 > Defaults > Decimal Notation diubah dari `1.234.567,89` ke `1,234,567.89`. Tersimpan (USR01-DCPFM = X, dicek via RFC).
- Uji ulang di sesi yang sama MASIH dump, karena default user baru berlaku setelah logon ulang. Langkah lanjut: Project Sponsor logoff lalu logon ulang (Claude tidak mengetik password), kemudian VF03 0090000002 > Issue Output To > ZD00 > Print Preview.
- Untuk tester lain: samakan DCPFM = X lewat SU3 masing-masing atau SU01/SU10 oleh Basis, sesuai pola TRP.

## 4. Draf fix ABAP (UNTUK Lead ABAP, JANGAN diterapkan oleh Claude)

Prinsip: jumlahkan dari field numerik, jangan dari teks hasil WRITE. TEMP1 sudah berisi nilai numerik item sebelum di-WRITE ke I_ITEM-ZNETWR.

Lama:
```abap
    CLEAR : ZZNETWR, ZTZNETWR.
    ZTZNETWR = I_ITEM-ZNETWR.
    CONDENSE ZTZNETWR.
    REPLACE ALL OCCURRENCES OF ',' IN ZTZNETWR WITH ''.
    ZZNETWR = ZTZNETWR.
    LC_NETWR1 = LC_NETWR1 + ZZNETWR.
```
Baru opsi A (disarankan): simpan nilai numerik item di variabel/field baru (misalnya `LV_NETWR_ITEM TYPE VBRP-NETWR`) setiap kali `WRITE TEMP1/VBRP-NETWR/KWERT TO I_ITEM-ZNETWR` dijalankan, lalu:
```abap
    LC_NETWR1 = LC_NETWR1 + LV_NETWR_ITEM.
```
Perhatikan skala: VBRP-NETWR IDR disimpan internal dengan faktor TCURX, cek konsistensi dengan cara LC_NETWR1 dipakai di WRITE ... DECIMALS 0 berikutnya.

Baru opsi B (minimal, tetap berbasis teks tapi aman terhadap setting user):
```abap
    DATA: lv_txt TYPE c LENGTH 30.
    lv_txt = I_ITEM-ZNETWR.
    CONDENSE lv_txt NO-GAPS.
    SELECT SINGLE dcpfm FROM usr01 INTO @DATA(lv_dcpfm) WHERE bname = @sy-uname.
    CASE lv_dcpfm.
      WHEN 'X'.  REPLACE ALL OCCURRENCES OF ',' IN lv_txt WITH ''.      " 1,234,567.89
      WHEN 'Y'.  REPLACE ALL OCCURRENCES OF ` ` IN lv_txt WITH ''.      " 1 234 567,89
                 REPLACE ',' IN lv_txt WITH '.'.
      WHEN OTHERS.                                                       " 1.234.567,89
                 REPLACE ALL OCCURRENCES OF '.' IN lv_txt WITH ''.
                 REPLACE ',' IN lv_txt WITH '.'.
    ENDCASE.
    TRY.
        ZZNETWR = lv_txt.
      CATCH cx_sy_conversion_no_number.
        CLEAR ZZNETWR.   " tambah log/message sesuai standar tim
    ENDTRY.
```
Alternatif lebih bersih untuk opsi B: FM `MOVE_CHAR_TO_NUM` atau `HRCM_STRING_TO_AMOUNT_CONVERT` (cek ketersediaan di 1909). Terapkan perbaikan yang sama pada baris 1349-1352 dan 1838-1841. Rekomendasi: opsi A, karena program tidak lagi bergantung pada setting user.

## 5. Catatan aturan
- Tidak ada objek ABAP yang diubah atau diaktifkan. Source hanya dibaca via RFC.
- TRP hanya dibaca (USR01-DCPFM, RPY_PROGRAM_READ).
- Perubahan satu-satunya: setting user TRST-FUNCT11 (SU3 Defaults), tercatat di LOG_PEMUATAN_ADB.md.
