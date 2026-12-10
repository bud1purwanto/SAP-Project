import sys
src, dst = sys.argv[1], sys.argv[2]
t = open(src, encoding='utf-8').read().replace('\r\n', '\n')
reps = [
("""    " dianggap nilai 0 (dulu 0 pengganti bisa lolos cetak)
    PERFORM SET_LOT_STATUS CHANGING IT_DATA.
""",
"""    " dianggap nilai 0 (dulu 0 pengganti bisa lolos cetak)
    " 10/12/2026 NO15_OFF: no.15 dimatikan sampai konfirmasi Pak Mugi;
    " aktifkan lagi = uncomment semua baris NO15_OFF
*NO15_OFF    PERFORM SET_LOT_STATUS CHANGING IT_DATA.
"""),
("""      PERFORM NOLOT_STATUS USING LS_MICINS-INS LS_MICINS-QMIC
                                 IT_ZMAP-MAPPING
                           CHANGING IT_MIC-LOT_ST.
      IT_MIC-LOT_MAP = IT_ZMAP-MAPPING.
""",
"""*NO15_OFF      PERFORM NOLOT_STATUS USING LS_MICINS-INS LS_MICINS-QMIC
*NO15_OFF                                 IT_ZMAP-MAPPING
*NO15_OFF                           CHANGING IT_MIC-LOT_ST.
*NO15_OFF      IT_MIC-LOT_MAP = IT_ZMAP-MAPPING.
"""),
]
for a, b in reps:
    assert t.count(a) == 1, a[:60]
    t = t.replace(a, b)
open(dst, 'w', encoding='utf-8').write(t)
print('ok', t.count('*NO15_OFF'))
