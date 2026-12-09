# Uji GUI patch v2 (mapping customer berdiri sendiri + Item per material), sandbox-new

Sesi: TRST-BUDI, display :121, TRD client 130 (eccdevlinux = sandbox-new), 9 Des 2026. Program belum diubah di DEV.

| DO | Langkah | Hasil |
|---|---|---|
| 85003766 (SRAABI, mapping customer) | ZQM002 F8 | 7 MIC, Item 10; nilai, limit, UoM, dan tanda Out Limit sama dengan harness v2 (7 baris) |
| 85003766 | Hilangkan centang 1 baris | ketujuh baris material SRAABI ikut tidak tercentang |
| 85003766 | Centang 1 baris lagi | ketujuh baris tercentang lagi |
| 85003766 | Print | validasi out limit menahan: "Ada value MIC di luar Lower/Upper Limit" |
| 85003169 (SRCADI) | ZQM002 F8 | 10 MIC, Item 10; sama dengan harness |
| 85003169 | Hilangkan centang 1 baris | ke-10 baris tidak tercentang |
| 85003169 | Centang ulang, Print, layar 0200 | 10 properties tampil lengkap |
| 85003169 | Print COA, NIK 943, Print (spool) | status bar "Log cetak COA tersimpan, sequence 1" |

## Belum terverifikasi
- Isi PDF hasil cetak 3169: spool tidak ditemukan di TSP01 sandbox (spool terbaru milik TRSTDEV bertanggal lama), jadi PDF tidak bisa dirender. Isi COA tetap dicek lewat harness regresi.
- Hasil klik "Print immediately" tidak terverifikasi: klik itu terpotong saat interupsi.

## Efek samping di sandbox
- 1 baris baru di ZLOG_PRT_COA (DO 0085003169, seq 1, NIK 943, TRSTDEV).

Screenshot: `screenshot/`.

## Uji ulang di sesi :120 (TRST-BUDI, sandbox TRD 130) — kasus Item campur + MIC customer

DO 85003766 (SRAABI, customer punya mapping) adalah kasus yang sama dengan email Pak Yopi.

| Sebelum patch (harness as-is, 17 MIC) | Sesudah patch v2 (GUI :120, 7 MIC) |
|---|---|
| Item 10: 6 MIC (DATBERAT, HARDNESS, SAABDTTR, SRFCUNTR, STATICRW, STATICUW) | Item 10: 7 MIC |
| Item 20: 11 MIC (PAAB* Thickness dkk + SAABSTTR 39) | tidak ada |
| Mapping customer digabung dengan mapping umum | Hanya mapping customer |

- Satu label Item per material (10) dan nilai SAABSTTR = 40 (wakil lot terbaru); centang satu baris mengubah ketujuh baris sekaligus, centang ulang mengembalikannya.
- Screenshot: `screenshot/120_3766_*.png`.
- Catatan: perbandingan "sebelum" berasal dari harness, bukan GUI, karena program sandbox sudah ter-patch.
