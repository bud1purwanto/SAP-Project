"""ZTMAP_SHIFT jam bulat (07-15, 15-23, 23-07): END_TIME tidak termasuk shift itu.
Sumber = backup sandbox-new 23 Des 2026 (before_jambulat), hasil = src/."""
import pathlib
R = pathlib.Path(__file__).resolve().parents[1]
SUF = '_sandbox_new_TRS_before_jambulat_20261223.abap'
OBJ = {'ZMMF_SCARP': 'PV_TIME', 'ZTPPR_JR_DAILY_PROCESS_CV_TH': 'PS_ITAB-IEDZ',
       'ZPPR_JR_DAILY_F01': 'PS_ITAB-IEDZ', 'ZPPR_JR_DAILY_TTE_F01': 'PS_ITAB-IEDZ',
       'ZPPR_SLITTING_REKAP_PC_V2_F01': 'PS_MSEG-CPUTM', 'ZPPR_SLITTING_REKAP_PC_TTE_F01': 'PS_MSEG-CPUTM'}
for o, t in OBJ.items():
    s = (R / 'outputs' / (o + SUF)).read_text()
    def once(a, b):
        global s
        assert s.count(a) == 1, (o, a, s.count(a)); s = s.replace(a, b)
    once(f"      AND   END_TIME   >= {t}.\n", f"      AND   END_TIME   >  {t}.\n")
    once(f"              END_TIME   >= {t} ).\n", f"              END_TIME   >  {t} ).\n")
    once("*       START_TIME <= jam <= END_TIME, nomor shift = COUNTER.\n",
         "*       START_TIME <= jam < END_TIME, nomor shift = COUNTER.\n"
         "*       Jam bulat: 07:00-15:00, 15:00-23:00, 23:00-07:00.\n")
    if 'SLITTING' in o:
        once("""*       Bila disimpan 2 baris dengan COUNTER sama (23:00-23:59:59
*       dan 00:00-06:59:59), hasil hari produksinya sama.
""", "")
        once("""*       1 baris (mis. 23:00:00 - 07:00:00)
        IF PS_MSEG-CPUTM >= LS_MAP_SHIFT-START_TIME.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ELSEIF LS_MAP_SHIFT-START_TIME <> '000000'.
*       2 baris: shift yang sama juga punya baris mulai 00:00
        SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_00
          WHERE COUNTER    = LS_MAP_SHIFT-COUNTER
          AND   START_TIME = '000000'.
        IF SY-SUBRC = 0.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ENDIF.
""", """        IF PS_MSEG-CPUTM >= LS_MAP_SHIFT-START_TIME.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ENDIF.
""")
        once("""  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT,
        LS_MAP_00    TYPE ZTMAP_SHIFT.
""", "  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT.\n")
    (R / 'src' / (o + '.abap')).write_text(s); print(o, 'ok')
