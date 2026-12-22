# Bahan email ke Aisyah: 2 DO regresi yang berubah (JR 20 sequence per MIC)

Status 2026-12-22 14:40 WIB: hasil kedua DO dikonfirmasi ulang pada source aktif DEV AIX dan [email validasi](../outputs/EMAIL_VALIDASI_AISYAH_COA_JR_PER_MIC_20261222.html) sudah dikirim ke Aisyah di thread RE: Type film SOX-13. Temuan tersebut sesuai kandidat patch dan menunggu penilaian Functional di [GLPI #20699](https://itsm.trst.co.id/front/ticket.form.php?id=20699).

Aturan baru: bila MIC tidak ada di lot JR asal atau hasilnya kosong, nilai diambil dari JR terdekat sebelumnya yang punya hasil MIC itu, maksimal 20 sequence dari JR asal. Rata-rata DO tetap per JR asal.

## 1. DO 0085461246: hasil tensile kosong di sebagian JR

| Material | MIC | Limit | Sebelum | Sesudah | Status limit sesudah |
|---|---|---|---|---|---|
| SRGA1I | PAH6TSMD | 12.00–18.00 | 0.00 | 11.29 | Di luar |
| SRGA1I | PAH6TSTD | 25.00–32.00 | 0.00 | 28.79 | Masuk |
| SRGA1I | PAH6ELMD | 150–220 | 0 | 153 | Masuk |
| SRGA1I | PAH6ELTD | 50–80 | 0 | 34 | Di luar |
| SREAII | PW18TSMD | 12.00–18.00 | 13.50 | 14.06 | Masuk |
| SREAII | PW18TSTD | 25.00–32.00 | 25.24 | 25.69 | Masuk |
| SREAII | PW18ELMD | 150–220 | 202 | 199 | Masuk |
| SREAII | PW18ELTD | 50–80 | 84 | 77 | Masuk |

Sebab: SRGA1I, keempat JR tidak punya hasil tensile. SREAII, dulu hanya 1 dari 5 JR yang ikut rata-rata, sekarang kelimanya.

## 2. DO 0085006289 (SRAABI): MIC tidak ada di lot JR

| MIC | Limit | Sebelum | Sesudah | Status limit sesudah |
|---|---|---|---|---|
| PAABTSMD | 11–18 | 15.22 | 13.11 | Masuk |
| PAABTSTD | 22–35 | 30.44 | 26.72 | Masuk |
| PAABELMD | 120–240 | 181 | 146 | Masuk |
| PAABELTD | 30–90 | 66 | 77 | Masuk |
| PAABSHMD | 3.0–5.0 | 4.00 | 2.50 | Di luar (sebelumnya masuk) |
| PAABSHTD | 0.0–2.0 | 1.00 | 0.75 | Masuk |
| PAABHZ00 | 1.5–3.5 | 1.20 | 1.60 | Masuk (sebelumnya di luar) |
| PAABG400 | 85–95 | 95 | 110 | Di luar (sebelumnya masuk) |
| PAABFDNT | 0.20–0.35 | 0.450 | 0.395 | Di luar (sebelumnya juga di luar) |

Sebab: lot JR 4 AAB 063 016 (Juni 2013) tidak punya MIC PAAB*, jadi nilainya diambil dari JR 15–19 sequence sebelumnya (Mei–Juni 2013), lalu dirata-rata dengan JR 4 ABD 088 002. DO dibuat Desember 2026 memakai roll stok lama. Lot acuan 4 AAB 053 021 berisi Gloss 125 dan Shrinkage MD 1, itu yang membuat dua MIC keluar limit.

[Detail enhancement](2026-12-22_ENHANCEMENT_JR_PER_MIC.md)
