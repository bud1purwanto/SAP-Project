"""ZTMAP_SHIFT 3 baris (23:00:00-07:00:00 satu baris): cari shift lewat tengah malam.
Sumber = backup sandbox-new 23 Des 2026, hasil = src/."""
import pathlib, re
R = pathlib.Path(__file__).resolve().parents[1]
SUF = '_sandbox_new_TRS_before_map3baris_20261223.abap'
OBJ = {'ZMMF_SCARP': 'PV_TIME', 'ZTPPR_JR_DAILY_PROCESS_CV_TH': 'PS_ITAB-IEDZ',
       'ZPPR_JR_DAILY_F01': 'PS_ITAB-IEDZ', 'ZPPR_JR_DAILY_TTE_F01': 'PS_ITAB-IEDZ',
       'ZPPR_SLITTING_REKAP_PC_V2_F01': 'PS_MSEG-CPUTM',
       'ZPPR_SLITTING_REKAP_PC_TTE_F01': 'PS_MSEG-CPUTM'}

def once(s, a, b, tag):
    assert s.count(a) == 1, (tag, s.count(a))
    return s.replace(a, b)

for o, t in OBJ.items():
    s = (R / 'outputs' / (o + SUF)).read_text()
    a = f"""      WHERE START_TIME <= {t}
      AND   END_TIME   >= {t}.
"""
    s = once(s, a, a + f"""    IF SY-SUBRC <> 0.
*     Shift lewat tengah malam (START_TIME > END_TIME)
      SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
        WHERE START_TIME > ZTMAP_SHIFT~END_TIME
        AND ( START_TIME <= {t} OR
              END_TIME   >= {t} ).
    ENDIF.
""", o + ' select')
    c = "*       Jadwal berubah cukup ubah isi ZTMAP_SHIFT.\n"
    note = """*     - Shift lewat tengah malam disimpan 1 baris, START_TIME lebih
*       besar dari END_TIME (mis. 23:00:00 - 07:00:00).
"""
    if 'SLITTING' in o:
        s = once(s, """*     - Shift yang melewati tengah malam disimpan 2 baris dengan
*       COUNTER sama (mis. 23:00-23:59:59 dan 00:00-06:59:59).
*       Baris malam (bukan yang mulai 00:00) = hari produksi besok.
""", note + """*       Jam mulai START_TIME s/d 23:59:59 = hari produksi besok.
*       Bila disimpan 2 baris dengan COUNTER sama (23:00-23:59:59
*       dan 00:00-06:59:59), hasil hari produksinya sama.
""", o + ' komentar')
        s = once(s, """*     Bagian malam shift yang melewati tengah malam: shift yang sama
*     juga punya baris mulai 00:00 -> masuk hari produksi besok
      IF LS_MAP_SHIFT-START_TIME <> '000000'.
""", f"""*     Bagian malam shift lewat tengah malam -> hari produksi besok
      IF LS_MAP_SHIFT-START_TIME > LS_MAP_SHIFT-END_TIME.
*       1 baris (mis. 23:00:00 - 07:00:00)
        IF {t} >= LS_MAP_SHIFT-START_TIME.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ELSEIF LS_MAP_SHIFT-START_TIME <> '000000'.
*       2 baris: shift yang sama juga punya baris mulai 00:00
""", o + ' tanggal')
    else:
        s = once(s, c, c + note, o + ' komentar')
    (R / 'src' / (o + '.abap')).write_text(s)
    print(o, 'ok')
