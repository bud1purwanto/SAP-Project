# Compare ZQM003 DEV AIX sebelum vs sesudah deploy (17 Des 2026)

## Kesimpulan regresi

**Dari 27 DO, yang berubah hanya Lower/Upper Limit di 2 DO, yaitu `0085006286` dan `0085006289`. Keduanya memang target perbaikan.** Di 25 DO lainnya tidak ada kolom yang berubah. Di 27 DO, Value, New Value, Method, Insp. Lot, Last Printed By, dan riwayat override tidak berubah. Setelah deploy, Lower/Upper Limit dan Method ZQM003 sama dengan ZQM002 di 33.597/33.597 baris.

Rincian MIC yang nilainya berubah:

| DO | MIC | Baris ZQM003 | Lower / Upper sebelum | Lower / Upper sesudah | ZQM002 |
|---|---|--:|---|---|---|
| `0085006286` | `PEYAHZ00` | 2 | 2 / 3 | 1.50 / 2.50 | 1.50 / 2.50 |
| `0085006286` | `PEYASHTD` | 2 | 0 / 1 | 0.00 / 0.50 | 0.00 / 0.50 |
| `0085006286` | `PEYATH00` | 2 | 12 / 12 | 11.64 / 12.35 | 11.64 / 12.35 |
| `0085006289` | `PAABELMD` | 4 | 0 / 0 | 120 / 240 | 120 / 240 |
| `0085006289` | `PAABELTD` | 4 | 0 / 0 | 30 / 90 | 30 / 90 |
| `0085006289` | `PAABFDNT` | 4 | 0.000 / 0.000 | 0.20 / 0.35 | 0.20 / 0.35 |
| `0085006289` | `PAABG400` | 4 | 0 / 0 | 85 / 95 | 85 / 95 |
| `0085006289` | `PAABHZ00` | 4 | 0.00 / 0.00 | 1.5 / 3.5 | 1.5 / 3.5 |
| `0085006289` | `PAABSHMD` | 4 | 0.00 / 0.00 | 3.0 / 5.0 | 3.0 / 5.0 |
| `0085006289` | `PAABSHTD` | 4 | 0.00 / 0.00 | 0.0 / 2.0 | 0.0 / 2.0 |
| `0085006289` | `PAABTSMD` | 4 | 0.00 / 0.00 | 11 / 18 | 11 / 18 |
| `0085006289` | `PAABTSTD` | 4 | 0.00 / 0.00 | 22 / 35 | 22 / 35 |

Catatan hitungan kolom Limit di tabel compare:
- `0085006289` = 36 baris (9 MIC × 4 baris). Sebelumnya limit tidak ada di inspection lot sehingga tampil 0, sekarang ikut mapping customer `1141000506`.
- `0085006286` = 12 baris. Sebanyak 6 baris (`PEYAHZ00`, `PEYASHTD`, `PEYATH00`) berubah nilai. Sebelumnya ZQM003 membulatkan limit ke 0 desimal atau memakai lot roll, sekarang ikut ZQM002. Sebanyak 6 baris lain (`PEYASHMD` 1 / 3, `PEYATSMD` 16 / 26, `PEYATSTD` 18 / 30) nilainya sama dan hanya berubah format desimal menjadi 1.00 / 3.00, 16.00 / 26.00, 18.00 / 30.00, sama dengan ZQM002.

## Tabel compare per DO

| DO | Baris sebelum → sesudah | Kunci ALV | Limit | Method | Value/New Value | Lot/Detail lainnya | ZQM002 | Log override | Style tidak cocok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `0085006234` | 120 → 120 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006235` | 220 → 220 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006240` | 441 → 441 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006241` | 260 → 260 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006242` | 60 → 60 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006243` | 170 → 170 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006244` | 110 → 110 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006245` | 140 → 140 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006270` | 168 → 168 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006271` | 154 → 154 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006272` | 230 → 230 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006276` | 168 → 168 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006277` | 252 → 252 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006278` | 100 → 100 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006279` | 100 → 100 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006280` | 6 → 6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006281` | 22 → 22 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006282` | 3 → 3 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006284` | 4 → 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006285` | 30 → 30 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006286` | 20 → 20 | 0 | 12 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085003759` | 55 → 55 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085003757` | 66 → 66 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085461246` | 330 → 330 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006288` | 30300 → 30300 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006290` | 28 → 28 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `0085006289` | 40 → 40 | 0 | 36 | 0 | 0 | 0 | 0 | 0 | 0 |
