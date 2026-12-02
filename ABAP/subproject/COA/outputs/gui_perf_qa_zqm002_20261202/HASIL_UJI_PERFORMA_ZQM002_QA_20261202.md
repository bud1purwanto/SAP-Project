# Uji GUI & Performa ZQM002 per Skenario - QA (2 Des 2026)

TRQ client 320, user TRST-BUDI, SAP GUI for Java di server (PCR). Waktu = F8 sampai hasil tampil, 3 run, resolusi ±0,2 dtk. Baca saja.

| No | Skenario | DO | Material | Run 1 | Run 2 | Run 3 | Rata-rata | MIC | Out Limit | Status |
|:-:|---|---|---|--:|--:|--:|--:|:-:|:-:|---|
| 1 | L-QM01 | 0085051555 | SRCADI | 0.34 | 0.18 | 0.18 | 0.23 | 11 | 0 | OK |
| 2 | L-QM02 | 0085051551 | SRAABI | 0.35 | 0.35 | 0.35 | 0.35 | 11 | 2 | OK |
| 3 | L-QM03 | 0085051556 | SRGIDI | 0.18 | 0.18 | 0.18 | 0.18 | 9 | 6 | OK |
| 4 | L-QM04 | 0085051557 | SREWEI | 0.34 | 0.34 | 0.34 | 0.34 | 14 | 7 | OK |
| 5 | L-QM05/06 | 0085051562 | SRVC2I | 0.18 | 0.18 | 0.18 | 0.18 | 12 | 10 | OK |
| 6 | L-QM07/08 | 0085051563 | SREASI | 1.0 | 1.03 | 1.0 | 1.01 | - | - | GAGAL (data) |
| 7 | L-QM09 | 0085051549 | SRAABI | 1.65 | 0.18 | 0.35 | 0.73 | 11 | 2 | OK |
| 8 | L-QM10 | 0085051570 | SRGJBI | 0.99 | 0.18 | 0.19 | 0.45 | 10 | 6 | OK |
| 9 | ML-QM01 | 0085051564 | SRIA5I | 0.35 | 0.35 | 0.35 | 0.35 | 10 | 4 | OK |
| 10 | ML-QM02 | 0085051565 | SRACBI | 0.35 | 0.34 | 0.34 | 0.34 | 14 | 7 | OK |
| 11 | ML-QM03 | 0085051571 | SRGLAI | 0.67 | 0.51 | 0.51 | 0.56 | 9 | 0 | OK |
| 12 | ML-QM04 | 0085051572 | SRVLCX | 1.0 | 1.0 | 1.0 | 1.0 | - | - | GAGAL (data) |
| 13 | AL-STRUKTUR | 0085051573 | SRAABI | 0.35 | 0.18 | 0.35 | 0.29 | 11 | 2 | OK |
| 14 | AL-MIXED | 0085051577 | SRAABI | 0.34 | 0.35 | 0.34 | 0.34 | 11 | 2 | OK |
| 15 | AL-VALUE2 | 0085051582 | SRAABI + SRAAAI | 0.34 | 0.35 | 0.35 | 0.35 | >=18 | >=10 | OK |
| 16 | TTA-Z3 | 0085051583 | SRCBUX | 1.16 | 1.16 | 1.0 | 1.11 | - | - | GAGAL (data) |
| 17 | TTA-CONV | 0085051578 | SREYAI | 0.18 | 0.18 | 0.18 | 0.18 | 9 | 8 | OK |
| 18 | SRWCNI | 0085051579 | SRWCNI | 1.0 | 1.16 | 1.16 | 1.11 | - | - | GAGAL (data) |
| 19 | EXP-CN | 0085051584 | SRACBI | 0.34 | 0.35 | 0.35 | 0.35 | 14 | 7 | OK |
| 20 | EXP-VN | 0085051585 | SRACBI | 0.34 | 1.48 | 0.18 | 0.67 | 14 | 7 | OK |
| 21 | EXP-TH | 0085051586 | SRAABI | 0.34 | 0.35 | 0.35 | 0.35 | 11 | 2 | OK |
| 22 | EXP-TR | 0085051587 | SRACBI | 0.35 | 0.34 | 0.18 | 0.29 | 14 | 7 | OK |
| 23 | AL-2TYPE | 0085051590 | SRAABI + SRAC2I | 2.14 | 2.46 | 2.14 | 2.25 | 11 | 0 | OK |

Statistik DO berhasil: min 0.18 dtk, rata-rata 0.46 dtk, maks 2.46 dtk.

## 1. L-QM01 - Single-level BOPP
- DO 0085051555, material SRCADI
- Waktu: [0.34, 0.18, 0.18] dtk (rata-rata 0.23)
- Hasil: OK; MIC 11, out limit 0
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051555_run1.png`

## 2. L-QM02 - Export ZEOR
- DO 0085051551, material SRAABI
- Waktu: [0.35, 0.35, 0.35] dtk (rata-rata 0.35)
- Hasil: OK; MIC 11, out limit 2
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051551_run1.png`

## 3. L-QM03 - Converting 1 JR
- DO 0085051556, material SRGIDI
- Waktu: [0.18, 0.18, 0.18] dtk (rata-rata 0.18)
- Hasil: OK; MIC 9, out limit 6
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051556_run1.png`

## 4. L-QM04 - Converting beda JR
- DO 0085051557, material SREWEI
- Waktu: [0.34, 0.34, 0.34] dtk (rata-rata 0.34)
- Hasil: OK; MIC 14, out limit 7
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051557_run1.png`

## 5. L-QM05/06 - BF + change grade
- DO 0085051562, material SRVC2I
- Waktu: [0.18, 0.18, 0.18] dtk (rata-rata 0.18)
- Hasil: OK; MIC 12, out limit 10
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051562_run1.png`

## 6. L-QM07/08 - Conv + change grade
- DO 0085051563, material SREASI
- Waktu: [1.0, 1.03, 1.0] dtk (rata-rata 1.01)
- Hasil: GAGAL (data); MIC -, out limit -
- Pesan: DO tidak ditemukan atau tidak ada item sesuai filter.
- Catatan: DO sudah tidak ada di QA (LIKP/LIPS kosong). Data uji perlu dibuat ulang.
- Screenshot: `screenshots/zqm002_0085051563_run1.png`

## 7. L-QM09 - BF domestik
- DO 0085051549, material SRAABI
- Waktu: [1.65, 0.18, 0.35] dtk (rata-rata 0.73)
- Hasil: OK; MIC 11, out limit 2
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051549_run1.png`

## 8. L-QM10 - Conv secondary slitting
- DO 0085051570, material SRGJBI
- Waktu: [0.99, 0.18, 0.19] dtk (rata-rata 0.45)
- Hasil: OK; MIC 10, out limit 6
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051570_run1.png`

## 9. ML-QM01 - Multi-level 4 tahap
- DO 0085051564, material SRIA5I
- Waktu: [0.35, 0.35, 0.35] dtk (rata-rata 0.35)
- Hasil: OK; MIC 10, out limit 4
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051564_run1.png`

## 10. ML-QM02 - Multi alias HSB
- DO 0085051565, material SRACBI
- Waktu: [0.35, 0.34, 0.34] dtk (rata-rata 0.34)
- Hasil: OK; MIC 14, out limit 7
- Pesan: Alias HSB-18 dicetak per tipe produksi: MIXED
- Screenshot: `screenshots/zqm002_0085051565_run1.png`

## 11. ML-QM03 - Multi-level 6 tahap
- DO 0085051571, material SRGLAI
- Waktu: [0.67, 0.51, 0.51] dtk (rata-rata 0.56)
- Hasil: OK; MIC 9, out limit 0
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051571_run1.png`

## 12. ML-QM04 - Outsource SR*X
- DO 0085051572, material SRVLCX
- Waktu: [1.0, 1.0, 1.0] dtk (rata-rata 1.0)
- Hasil: GAGAL (data); MIC -, out limit -
- Pesan: Material SRVLCX belum ada di Mapping COA (ZQM001A). Silakan hubungi Tim QA.
- Catatan: ZMAP_COA QA belum ada mapping SRVLCX (data, bukan program).
- Screenshot: `screenshots/zqm002_0085051572_run1.png`

## 13. AL-STRUKTUR - Alias identik PLE-22
- DO 0085051573, material SRAABI
- Waktu: [0.35, 0.18, 0.35] dtk (rata-rata 0.29)
- Hasil: OK; MIC 11, out limit 2
- Pesan: Alias PLE-22 dicetak per tipe produksi: MIXED
- Screenshot: `screenshots/zqm002_0085051573_run1.png`

## 14. AL-MIXED - Alias + tanpa alias
- DO 0085051577, material SRAABI
- Waktu: [0.34, 0.35, 0.34] dtk (rata-rata 0.34)
- Hasil: OK; MIC 11, out limit 2
- Pesan: Alias PLE-22 dicetak per tipe produksi: MIXED
- Screenshot: `screenshots/zqm002_0085051577_run1.png`

## 15. AL-VALUE2 - 2 material, 2 alias
- DO 0085051582, material SRAABI + SRAAAI
- Waktu: [0.34, 0.35, 0.35] dtk (rata-rata 0.35)
- Hasil: OK; MIC >=18, out limit >=10
- Pesan: COA gabungan alias PLE-18 SRAAAI 1 tipe produksi
- Catatan: 2 item; layar memuat 18 baris pertama, sisanya di bawah (scroll).
- Screenshot: `screenshots/zqm002_0085051582_run1.png`

## 16. TTA-Z3 - Outsource TTA2
- DO 0085051583, material SRCBUX
- Waktu: [1.16, 1.16, 1.0] dtk (rata-rata 1.11)
- Hasil: GAGAL (data); MIC -, out limit -
- Pesan: Material SRCBUX belum ada di Mapping COA (ZQM001A). Silakan hubungi Tim QA.
- Catatan: ZMAP_COA QA belum ada mapping SRCBUX (data, bukan program).
- Screenshot: `screenshots/zqm002_0085051583_run1.png`

## 17. TTA-CONV - Converting SREYAI
- DO 0085051578, material SREYAI
- Waktu: [0.18, 0.18, 0.18] dtk (rata-rata 0.18)
- Hasil: OK; MIC 9, out limit 8
- Pesan: Alias KEZ-5010 dicetak per tipe produksi: NOCONV
- Screenshot: `screenshots/zqm002_0085051578_run1.png`

## 18. SRWCNI - Plant 1000
- DO 0085051579, material SRWCNI
- Waktu: [1.0, 1.16, 1.16] dtk (rata-rata 1.11)
- Hasil: GAGAL (data); MIC -, out limit -
- Pesan: Material SRWCNI belum ada di Mapping COA (ZQM001A). Silakan hubungi Tim QA.
- Catatan: ZMAP_COA QA belum ada mapping SRWCNI (data, bukan program).
- Screenshot: `screenshots/zqm002_0085051579_run1.png`

## 19. EXP-CN - Export UPM Raflatac
- DO 0085051584, material SRACBI
- Waktu: [0.34, 0.35, 0.35] dtk (rata-rata 0.35)
- Hasil: OK; MIC 14, out limit 7
- Pesan: Alias HSS-18 dicetak per tipe produksi: MIXED
- Screenshot: `screenshots/zqm002_0085051584_run1.png`

## 20. EXP-VN - Export Huhtamaki
- DO 0085051585, material SRACBI
- Waktu: [0.34, 1.48, 0.18] dtk (rata-rata 0.67)
- Hasil: OK; MIC 14, out limit 7
- Pesan: Alias HSP-18 dicetak per tipe produksi: NOCONV
- Screenshot: `screenshots/zqm002_0085051585_run1.png`

## 21. EXP-TH - Export Amcor
- DO 0085051586, material SRAABI
- Waktu: [0.34, 0.35, 0.35] dtk (rata-rata 0.35)
- Hasil: OK; MIC 11, out limit 2
- Pesan: -
- Screenshot: `screenshots/zqm002_0085051586_run1.png`

## 22. EXP-TR - Export KT&G
- DO 0085051587, material SRACBI
- Waktu: [0.35, 0.34, 0.18] dtk (rata-rata 0.29)
- Hasil: OK; MIC 14, out limit 7
- Pesan: Alias HSP-18 dicetak per tipe produksi: MIXED
- Screenshot: `screenshots/zqm002_0085051587_run1.png`

## 23. AL-2TYPE - Alias PLE-18 2 type film
- DO 0085051590, material SRAABI + SRAC2I
- Waktu: [2.14, 2.46, 2.14] dtk (rata-rata 2.25)
- Hasil: OK; MIC 11, out limit 0
- Pesan: COA gabungan alias PLE-18 SRAAAI 2 tipe produksi
- Screenshot: `screenshots/zqm002_0085051590_run1.png`
