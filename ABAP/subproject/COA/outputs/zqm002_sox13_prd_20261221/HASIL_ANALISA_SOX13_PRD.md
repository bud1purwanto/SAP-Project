# Analisa email Pak Mugi "RE: Type film SOX-13" (21 Des 2026), PRD baca saja

## DO 0085461245 (SRG1SI, cust 1800000005): MIC PG1S* = 0
Rantai: SR 0034248787 (order A19006233211 -> 100007268887) <- JR Converting JRG1SI 0034268962
lot 040001078109 (plan SPOX.13J **PLNAL 01**, 9 Nov) <- order JR 100007254874 <- SR base SRCCCX 9034212xxx
(Z3, TTA) <- SRCCCO (PO subkon) <- SRSF3I TTA2 <- JR TTA JRSF3I 0034242810 lot 040001076933 (plan A_ES11J).

- Mapping baru Mugi (21 Des 10:17-10:24): PG1S* = "JR Converting" -> program cari MIC persis di lot 040001078109.
- QAMV lot itu cuma PAG1SH00 + SG1S* + PAG1SW00/BONDING/COATSIDE. Tidak ada PG1S* -> 0.
- Plan SPOX.13J PLNAL 02 (diubah 17 Des) punya PG1SSHMD/SHTD/G400 + SG1SMVTR/O2TR; lot lama pakai PLNAL 01 (MVTR/O2TR LOEKZ=X).
- PG1STSMD/TSTD/ELMD/ELTD/PG1STH00(SPOX) tidak ada di plan mana pun (hanya QPMK) -> tidak pernah ada hasil di lot JR Converting.
- Tensile/Elongation SPOX-13 sebenarnya data base film TTA (PSF3*). Lot TTA 040001076933: PSF3TSMD/TSTD/ELMD/ELTD/SHMD/SHTD/G400 n=0 (belum diinput); TH00 11.88, HZ00 2.39, STSL 58 ada.
- Penerjemah MIC TTA (TTA_MAP_MIC) hanya untuk mapping SR/JR Base Film, bukan Converting.

## DO 0085463559 (SRCBZX, cust 1141000869): Tensile/Elongation = 0
Rantai: SRCBZX 9034168318 (Z3 SEK, order 100007261446) <- SRCBZO 0034204546 (PO 4520006334) <- LICHA SRSEKI
0034168318 TTA2 (order E26001404019 -> 100007256724) <- JRSEKI 0034199507 lot 040001076562 (A_EP09J).
- Trace TTA jalan: MIC lain terisi (TH 9.17, SH 1.48/0.33, HZ 2.84, G400 126.6, STTR 58, FDNT 0.536).
- PSEKTSMD/TSTD/ELMD/ELTD (+F5) di lot TTA: ANZWERTG 0, MITTELWERT 0 -> hasil belum diinput di TTA. Bukan masalah program.

## DO 0085463572 (SRAOCI): Tensile/Elongation = 0 (analisa 21 Des sore, PRD baca saja, skrip d18.mjs, data d18.out)
8 roll: 7 dari JR 6 AOC 126 017 (JRAOCI 0034436413, lot 040001082109), 1 dari JR 6 AOC 116 210 (JRAOCI 0034398788, lot 040001081177).
Kedua lot: PAOCTH00 ada (n172/n171), PAOCTSMD/TSTD/ELMD/ELTD kosong (sampling).
- JR 126 017: mundur 016, 015 kosong; 014 (lot 040001082058) ada -> TSMD 13.01, TSTD 27.37, ELMD 212.54, ELTD 81.47 (jarak 3 seq).
- JR 116 210: 209 (lot 040001081164) ada -> TSMD 13.06, TSTD 26.28, ELMD 212.98, ELTD 79.24 (jarak 1 seq).
Akar sama dgn DO 85463559: GET_JR_PREV_LOT/JR_PREV_CHECK cek hasil per lot (JR_LOT_HAS_RESULT, MIC apa pun) -> lot sendiri punya TH -> berhenti.
Bila cek lot sendiri dilewati pun: JR 017 berhenti di 016 (punya TH, Tensile kosong) -> tetap 0; JR 210 berhenti di 209 (kebetulan ada Tensile).
Catatan: nilai Tensile identik di lot 014/020/022/023 (13.01/27.37/212.54/81.47) dan 205–209 (13.06/...) -> QA input nilai sampel sama ke beberapa lot.
