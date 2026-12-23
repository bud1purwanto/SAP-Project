"""Cut off jadwal shift dibaca dari 1 baris ZMAP_TYPE, bukan konstanta.
Sumber = backup sandbox-new 23 Des 2026 (before_cutoffmap), hasil = src/."""
import pathlib
R = pathlib.Path(__file__).resolve().parents[1]
SUF = '_sandbox_new_TRS_before_cutoffmap_20261223.abap'
OBJ = '''ZMMF_SCARP ZPPR_JR_DAILY_F01 ZPPR_JR_DAILY_TTE_F01 ZTPPR_JR_DAILY_PROCESS_CV_TH
ZPPR_SLITTING_REKAP_PC_V2_F01 ZPPR_SLITTING_REKAP_PC_TTE_F01 ZPPI_CHANGE_BOM_PO_F01
ZPPI_CHANGE_BOM_PO_BC_F01 ZTPPI_CHANGE_BOM_PO ZTPPI_RM_CONS_AGS ZTPPR_REC_EXEC_REPORT'''.split()
DECL = """  STATICS: SV_CUTOFF_READ TYPE C,
           SV_CUTOFF_DATE TYPE D,
           SV_CUTOFF_TIME TYPE T.
  DATA: LS_CUTOFF      TYPE ZMAP_TYPE,
        LV_CUTOFF_DATE TYPE D,
        LV_CUTOFF_TIME TYPE T.
"""
READ = """*  Cut off dari ZMAP_TYPE, dibaca sekali per proses
  IF SV_CUTOFF_READ IS INITIAL.
    SV_CUTOFF_READ = 'X'.
*   Cadangan bila baris tidak ada / dihapus / formatnya salah
    SV_CUTOFF_DATE = '20261231'.
    SV_CUTOFF_TIME = '230000'.
    SELECT SINGLE * FROM ZMAP_TYPE INTO LS_CUTOFF
      WHERE TCODE = SPACE
      AND   PROG  = 'ZTMAP_SHIFT'
      AND   TYPE  = 'SHIFT'
      AND   OPT   = 'CUTOFF'
      AND   VALUE = '1'.
    IF SY-SUBRC = 0 AND LS_CUTOFF-DELETION IS INITIAL AND
       STRLEN( LS_CUTOFF-TEXT1 ) = 8 AND
       LS_CUTOFF-TEXT1(8) CO '0123456789' AND
       STRLEN( LS_CUTOFF-TEXT2 ) = 6 AND
       LS_CUTOFF-TEXT2(6) CO '0123456789'.
      LV_CUTOFF_DATE = LS_CUTOFF-TEXT1(8).
      LV_CUTOFF_TIME = LS_CUTOFF-TEXT2(6).
      CALL FUNCTION 'DATE_CHECK_PLAUSIBILITY'
        EXPORTING
          DATE   = LV_CUTOFF_DATE
        EXCEPTIONS
          OTHERS = 1.
      IF SY-SUBRC = 0.
        CALL FUNCTION 'TIME_CHECK_PLAUSIBILITY'
          EXPORTING
            TIME   = LV_CUTOFF_TIME
          EXCEPTIONS
            OTHERS = 1.
      ENDIF.
      IF SY-SUBRC = 0.
        SV_CUTOFF_DATE = LV_CUTOFF_DATE.
        SV_CUTOFF_TIME = LV_CUTOFF_TIME.
      ENDIF.
    ENDIF.
  ENDIF.

"""
CONST = """  CONSTANTS: LC_CUTOVER_DATE TYPE D VALUE '20261231',
             LC_CUTOVER_TIME TYPE T VALUE '230000'.
"""
for o in OBJ:
    s = (R / 'outputs' / (o + SUF)).read_text().rstrip('\n') + '\n'
    def once(a, b):
        global s
        assert s.count(a) == 1, (o, a, s.count(a)); s = s.replace(a, b)
    once("""*  CUTOVER jadwal shift : 31.12.2026 jam 23:00:00
*  (konstanta LC_CUTOVER_DATE / LC_CUTOVER_TIME di bawah)
""", """*  CUT OFF jadwal shift : dari mapping ZMAP_TYPE, 1 baris untuk semua
*  program shift: TCODE kosong, PROG ZTMAP_SHIFT, TYPE SHIFT,
*  OPT CUTOFF, VALUE 1, TEXT1 = tanggal YYYYMMDD, TEXT2 = jam HHMMSS.
*  Baris tidak ada / dihapus / format salah -> 31.12.2026 23:00:00.
""")
    once("*  A. Waktu >= 31.12.2026 23:00:00 -> JADWAL BARU\n", "*  A. Waktu >= cut off -> JADWAL BARU\n")
    once("*  B. Waktu <  31.12.2026 23:00:00 -> JADWAL LAMA (blok ELSE)\n", "*  B. Waktu <  cut off -> JADWAL LAMA (blok ELSE)\n")
    once(CONST, DECL)
    # sisipkan pembacaan tepat sebelum baris eksekusi pertama FORM
    if o == 'ZMMF_SCARP': m = "*  Catatan: PV_SHIFT/PV_GROUP sengaja tidak di-CLEAR"
    elif 'JR_DAILY' in o: m = "*  Konfirmasi valid terakhir (dipakai untuk tahu"
    elif 'SLITTING' in o: m = "  CLEAR PS_MSEG-SHIFT_NO.\n  PS_MSEG-PROD_DATE = PS_MSEG-BUDAT."
    else: m = "*  Catatan: PV_GROUP sengaja tidak di-CLEAR"
    once(m, READ + m)
    s = s.replace('LC_CUTOVER_DATE', 'SV_CUTOFF_DATE').replace('LC_CUTOVER_TIME', 'SV_CUTOFF_TIME')
    (R / 'src' / (o + '.abap')).write_text(s); print(o, 'ok', s.count('SV_CUTOFF_'))
