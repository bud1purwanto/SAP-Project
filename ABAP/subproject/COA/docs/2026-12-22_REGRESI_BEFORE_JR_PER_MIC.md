# Baseline before ZQM002 untuk fallback JR per MIC

| Atribut | Isi |
|---|---|
| Tanggal | 22 Desember 2026 |
| Modul | QM |
| Server | DEV AIX (TRD 130) dan sandbox-new (client 130, endpoint 192.168.6.243) |
| Objek | ZQM002 / ZQMI_COA |
| Sub-project | COA |

## 1. Ringkasan

Baseline menyimpan 30 baris MIC dari empat DO sebelum perbaikan fallback JR per MIC. Thickness terisi di semua DO. Tensile dan Elongation tampil nol walaupun JR satu sequence sebelumnya punya hasil.

## 2. Skenario dan hasil before

| Kasus | Server | DO | Material | Thickness | Tensile MD / TD | Elongation MD / TD | Lot JR uji / acuan | SAP GUI PCR :121 |
|---|---|---|---|---:|---:|---:|---|---|
| TTA | DEV AIX | 0085006322 | SRCBUX | 15,00 | 0,00 / 0,00 | 0 / 0 | 040000021169 / 040000021170 | [Cocok](../outputs/regresi_before_jr_per_mic_20261222/DEV-AIX_TTA_0085006322.png) |
| TTA | sandbox-new | 0085005002 | SRCBUX | 15,00 | 0,00 / 0,00 | 0 / 0 | 040000018757 / 040000018758 | [Cocok](../outputs/regresi_before_jr_per_mic_20261222/sandbox-new_TTA_0085005002.png) |
| Non-TTA | DEV AIX | 0085006319 | SRAH6I | 18,01 | 0,00 / 0,00 | 0 / 0 | 040001070007 / 040001069986 | [Cocok](../outputs/regresi_before_jr_per_mic_20261222/DEV-AIX_non-TTA_0085006319.png) |
| Non-TTA | sandbox-new | 0085004999 | SRAH6I | 18,01 | 0,00 / 0,00 | 0 / 0 | 040001070007 / 040001069986 | [Cocok](../outputs/regresi_before_jr_per_mic_20261222/sandbox-new_non-TTA_0085004999.png) |

[CSV pembanding per DO dan MIC](../outputs/regresi_before_jr_per_mic_20261222/ZQM002_before.csv) dibentuk dari dump GET_DATA aktif yang tersimpan pada 21 Des (non-TTA) dan 22 Des (TTA). CSV menyimpan nilai, sequence, metode, batas dan inspection lot. Kolom identitas DO dan lot perlu diimpor sebagai teks untuk mempertahankan nol awal.

- DEV AIX [TTA](../outputs/test_data_jrprev_mic_20261221/tta_baseline_dev.txt) dan [non-TTA](../outputs/test_data_jrprev_mic_20261221/baseline_b_dev.txt).
- Sandbox-new [TTA](../outputs/test_data_jrprev_mic_20261221/tta_baseline_sandbox-new.txt) dan [non-TTA](../outputs/test_data_jrprev_mic_20261221/baseline_b_sandbox-new.txt).

## 3. Langkah ulang untuk pembanding after

1. Di SAP GUI PCR :121, pastikan server dan client sesuai matriks. Buka ZQM002.
2. Masukkan satu DO pada Nomor ODO. Jalankan F8. Ambil screenshot daftar hasil dengan nomor DO dan kolom Value terlihat.
3. Cocokkan hasil per DO, material, dan MIC terhadap CSV. Periksa perubahan nilai dan lot sumber terhadap [kebutuhan fallback per MIC](2026-12-21_DATA_UJI_JR_PREV_PER_MIC.md#kebutuhan-fallback-jr-per-mic-22-desember-2026). Gunakan 27 DO regresi lama sebagai set terpisah bila menguji patch lengkap.

Pengujian ini menggunakan layar hasil ZQM002. Save, Print dan PGI di luar cakupan. Skenario berjarak satu sequence dan non-TTA memakai mapping langsung PAH6*. Cakupan alias MF-20, MIC yang tidak ada di lot, serta agregasi beberapa JR memerlukan data uji tersendiri. [Detail data uji](2026-12-21_DATA_UJI_JR_PREV_PER_MIC.md)

SAP GUI pada koneksi sandbox menampilkan TRD 130 dan eccdevlinux. Koneksi Java ke endpoint 192.168.6.243:3200 serta hasil dua DO sandbox mengonfirmasi sistem yang diuji.
