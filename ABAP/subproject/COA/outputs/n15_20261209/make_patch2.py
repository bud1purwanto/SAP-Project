#!/usr/bin/env python3
# v2 no.15 (Aisyah 9 Des): L/T/M = satu kondisi -> ikon ICON_MESSAGE_CRITICAL (@1D@),
# satu pesan Print. Tooltip tetap membedakan penyebab. Input F02_v1 -> F02_after.
import sys, pathlib
D = pathlib.Path(__file__).parent
s = (D / 'ZQMI_COA_F02_v1.abap').read_text()
def rep(old, new, n=1):
    global s
    c = s.count(old)
    if c != n: sys.exit(f'anchor {c}!={n}: {old[:120]}')
    s = s.replace(old, new)
rep("""        LV_NAME = 'ICON_WARNING'.
        CONCATENATE 'MIC tidak ada di plan'""", """        LV_NAME = 'ICON_MESSAGE_CRITICAL'.
        CONCATENATE 'MIC tidak ada di plan'""")
rep("""      WHEN 'T'.
        LV_NAME = 'ICON_LED_YELLOW'.""", """      WHEN 'T'.
        LV_NAME = 'ICON_MESSAGE_CRITICAL'.""")
rep("""      WHEN OTHERS.
        LV_NAME = 'ICON_LED_YELLOW'.
        CONCATENATE 'MIC tidak ada di lot' P_MAP""", """      WHEN OTHERS.
        LV_NAME = 'ICON_MESSAGE_CRITICAL'.
        CONCATENATE 'MIC tidak ada di lot' P_MAP""")
rep("""    ELSEIF LV_NAME = 'ICON_WARNING'.
      P_ICON = ICON_WARNING.""", """    ELSEIF LV_NAME = 'ICON_MESSAGE_CRITICAL'.
      P_ICON = ICON_MESSAGE_CRITICAL.""")
# pesan Print: satu teks untuk M/T/L
i = s.index("  CASE P_ST.\n    WHEN 'M'.\n      CONCATENATE 'MIC' P_MIC 'tidak ada di inspection plan'")
j = s.index("  REPLACE ALL OCCURRENCES OF ' .' IN P_MSG WITH '.'.")
s = s[:i] + """  " 09/12/2026 (Aisyah): M/T/L = satu kondisi, satu pesan
  CONCATENATE 'MIC' P_MIC 'tidak ada di inspection plan & Inspection Lot'
    P_MAP '. Cek Mapping COA (ZQM001A) atau hubungi Tim QA.'
    INTO P_MSG SEPARATED BY SPACE.
""" + s[j:]
s = s.replace("*  M (MIC tidak ada di plan)        -> segitiga peringatan", "*  M/T/L (MIC tidak ada di lot/plan)-> ikon merah ICON_MESSAGE_CRITICAL")
s = s.replace("*  R/L/T (data/lot belum lengkap)   -> LED kuning", "*  R (hasil belum di-record)        -> LED kuning")
(D / 'ZQMI_COA_F02_after.abap').write_text(s)
for n, l in enumerate(s.split('\n'), 1):
    if len(l) > 255: sys.exit(f'line {n} too long')
print('ok')
