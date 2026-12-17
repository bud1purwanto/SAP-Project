# Simulasi fix alias MZOB-18 – DO 0085461246 (DEV AIX, data replika PRD) – 17 Des 2026
Harness subroutine pool (program DEV tidak diubah): `h_orig.abap` (F01 DEV sekarang) vs `h_fix.abap` (F01 + patch.diff).
- orig: 3 kelompok (SRGA1I 11, SREAII 12, SRE1AI 12) + 7 log NONE PW18* = sama dengan PRD.
- fix: 2 kelompok: VOB-18 SRGA1I 11 MIC, MZOB-18 SREAII 12 MIC (20 roll SREAII + 2 roll alias SRE1AI). PW18* = MAP, SEAI* → SE1A* = RULE.
Output: out_orig.txt, out_fix.txt.
