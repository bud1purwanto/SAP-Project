"""Pindahkan logika Shift/Group cutover 2027 ke satu FORM F_SHIFT_PRODUKSI_2027 per program.
Input/Output: src/*.abap (baseline = live sandbox-new 16 Des, backup src_pre_form_shift_20261216)."""
from pathlib import Path
import re, sys
SRC = Path(__file__).resolve().parent.parent / 'src'

def rep(text, old, new, name):
    n = text.count(old)
    if n != 1:
        sys.exit(f'{name}: pola ditemukan {n}x:\n{old[:200]}')
    return text.replace(old, new)

def block(text, start, end_marker, name):
    """Ambil blok dari baris start (persis) sampai baris end_marker pertama sesudahnya (inklusif)."""
    i = text.index(start)
    j = text.index(end_marker, i) + len(end_marker)
    if text.count(start) != 1:
        sys.exit(f'{name}: start tidak unik')
    return text[i:j]

HDR_TOP = """*&---------------------------------------------------------------------*
*&  Form F_SHIFT_PRODUKSI_2027
*&---------------------------------------------------------------------*
*  Semua penentuan Shift dan Group produksi program ini ada di sini.
*  Jangan menulis aturan jam shift di tempat lain.
*
*  CUTOVER jadwal shift : 31.12.2026 jam 23:00:00
*  (konstanta LC_CUTOVER_DATE / LC_CUTOVER_TIME di bawah)
*  Waktu acuan program  : {ref}
*
*  A. Waktu >= 31.12.2026 23:00:00 -> JADWAL BARU
*     Shift I   23:00 - 07:00 (melewati tengah malam)
*     Shift II  07:00 - 15:00
*     Shift III 15:00 - 23:00
"""
TXT_MAP = """*     - Nomor shift dibaca dari tabel ZTMAP_SHIFT, tidak ada jam
*       yang ditulis di program:
*       START_TIME <= jam <= END_TIME, nomor shift = COUNTER.
*       Jadwal berubah cukup ubah isi ZTMAP_SHIFT.
"""
TXT_NEXTDAY = """*     - Shift yang melewati tengah malam disimpan 2 baris dengan
*       COUNTER sama (mis. 23:00-23:59:59 dan 00:00-06:59:59).
*       Baris malam (bukan yang mulai 00:00) = hari produksi besok.
"""
TXT_GROUP = """*     - Group dibaca dari ZGROUP format upload Aisyah:
*       ZZJAM_MASUK <= jam < ZZJAM_KELUAR, ZZJAM_KELUAR 00:00:00
*       berarti tengah malam (akhir hari), tanggal = {gdate}.
"""
HDR_OLD = """*
*  B. Waktu <  31.12.2026 23:00:00 -> JADWAL LAMA (blok ELSE)
*     Shift I 00:00-07:00, Shift II 07:00-15:30, Shift III 15:30-24:00.
*     Logika lama dibiarkan apa adanya (termasuk cara baca ZGROUP
*     lama) supaya hasil laporan/label historis tidak berubah.
*&---------------------------------------------------------------------*
"""
def header(ref, shift=True, nextday=False, group=True, gdate='tanggal acuan'):
    h = HDR_TOP.format(ref=ref)
    if shift: h += TXT_MAP
    if nextday: h += TXT_NEXTDAY
    if group: h += TXT_GROUP.format(gdate=gdate)
    return h + HDR_OLD

CUT = """  CONSTANTS: LC_CUTOVER_DATE TYPE D VALUE '20261231',
             LC_CUTOVER_TIME TYPE T VALUE '230000'.
"""
def is_new(d, t, ind='  '):
    return (f"{ind}IF {d} > LC_CUTOVER_DATE OR\n"
            f"{ind}   ( {d} = LC_CUTOVER_DATE AND {t} >= LC_CUTOVER_TIME ).\n")

def group_new(date, time, target, ind):
    return (f"{ind}SELECT SINGLE ZZGROUP INTO {target}\n"
            f"{ind}  FROM ZGROUP\n"
            f"{ind}  WHERE ZZTANGGAL = {date}\n"
            f"{ind}  AND   ZZJAM_MASUK <= {time}\n"
            f"{ind}  AND ( ZZJAM_KELUAR > {time} OR ZZJAM_KELUAR = '000000' ).\n")

def map_read(time, ind):
    return (f"{ind}SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT\n"
            f"{ind}  WHERE START_TIME <= {time}\n"
            f"{ind}  AND   END_TIME   >= {time}.\n")

changed = {}
def load(n): return (SRC / f'{n}.abap').read_text()
def save(n, t): changed[n] = t

# ---------------------------------------------------------------- ZMMF_SCARP
n = 'ZMMF_SCARP'; t = load(n)
t = rep(t, """CONSTANTS: LC_SHIFT_DATE TYPE D VALUE '20261231',
           LC_SHIFT_TIME TYPE T VALUE '230000'.
DATA: LT_GROUP TYPE STANDARD TABLE OF ZGROUP-ZZGROUP,
      LV_GROUP TYPE ZGROUP-ZZGROUP,
      LV_GROUP_WARNING TYPE C.
""", """DATA: LV_GROUP_WARNING TYPE C.
""", n)
old = block(t, "    IF CPUDT > LC_SHIFT_DATE OR\n", "        AND   ZZJAM_KELUAR >= CPUTM.\n    ENDIF.\n", n)
old_else = old[old.index("    ELSE.\n      IF CPUTM BETWEEN"):]
t = t.replace(old, """*   Shift + Group label: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 USING CPUDT CPUTM
                                  CHANGING X Y LV_GROUP_WARNING.
""")
old_body = old_else[len("    ELSE.\n"):-len("    ENDIF.\n")]
old_body = old_body.replace('CPUDT', 'PV_DATE').replace('CPUTM', 'PV_TIME') \
                   .replace(' X ', ' PV_SHIFT ').replace('INTO Y', 'INTO PV_GROUP')
old_body = re.sub(r'\bX  = ', 'PV_SHIFT = ', old_body)
old_body = re.sub(r'\bX = ', 'PV_SHIFT = ', old_body)
old_body = '\n'.join(l[2:] if l.startswith('  ') else l for l in old_body.split('\n'))
form = header('tanggal/jam dokumen GR (MKPF-CPUDT / CPUTM)', gdate='MKPF-CPUDT') + \
"""FORM F_SHIFT_PRODUKSI_2027 USING    PV_DATE TYPE D
                                    PV_TIME TYPE T
                           CHANGING PV_SHIFT
                                    PV_GROUP
                                    PV_GROUP_WARNING TYPE C.
""" + CUT + """  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT,
        LV_COUNTER   TYPE I,
        LV_ROMAN     TYPE TDLINE,
        LT_GROUP     TYPE STANDARD TABLE OF ZGROUP-ZZGROUP,
        LV_GROUP     TYPE ZGROUP-ZZGROUP.

*  Catatan: PV_SHIFT/PV_GROUP sengaja tidak di-CLEAR (sama seperti
*  logika asli: bila Group tidak ketemu, nilai sebelumnya tetap).
""" + is_new('PV_DATE', 'PV_TIME') + """*   ---- A. JADWAL BARU ------------------------------------------------
*   Shift: COUNTER ZTMAP_SHIFT, dicetak angka romawi (I / II / III)
""" + map_read('PV_TIME', '    ') + """    IF SY-SUBRC = 0.
      LV_COUNTER = LS_MAP_SHIFT-COUNTER.
      CALL FUNCTION 'CONVERT_NUMBER'
        EXPORTING
          TDLCOUNT   = LV_COUNTER
          TDNUMBERIN = 'ROMAN'
          TDUPPER    = 'X'
          TDNUMFIXC  = ' '
          TDNUMOUTL  = 0
        IMPORTING
          STRING     = LV_ROMAN.
      PV_SHIFT = LV_ROMAN.
    ELSE.
      PV_SHIFT = '-'.
    ENDIF.

*   Group: harus tepat 1 baris ZGROUP dan berupa 1 huruf
    SELECT ZZGROUP INTO TABLE LT_GROUP UP TO 2 ROWS
      FROM ZGROUP
      WHERE ZZTANGGAL = PV_DATE
      AND   ZZJAM_MASUK <= PV_TIME
      AND ( ZZJAM_KELUAR > PV_TIME OR ZZJAM_KELUAR = '000000' ).
    IF LINES( LT_GROUP ) = 1.
      READ TABLE LT_GROUP INTO LV_GROUP INDEX 1.
    ENDIF.
    IF STRLEN( LV_GROUP ) = 1 AND
       LV_GROUP(1) CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      PV_GROUP = LV_GROUP.
    ELSE.
      PV_GROUP_WARNING = 'X'.
    ENDIF.

  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
""" + old_body + """  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
"""
t = t.rstrip('\n') + '\n\n' + form
save(n, t)

# ---------------------------------------------------------------- JR family (3)
JR = {
 'ZPPR_JR_DAILY_F01': dict(arbpl=True),
 'ZPPR_JR_DAILY_TTE_F01': dict(arbpl=False),
 'ZTPPR_JR_DAILY_PROCESS_CV_TH': dict(arbpl=False),
}
for n, cfg in JR.items():
    t = load(n)
    # deklarasi lokal di GET_DATA -> pindah ke form
    t = rep(t, """  CONSTANTS: LC_SHIFT_DATE TYPE D VALUE '20261231',
             LC_SHIFT_TIME TYPE T VALUE '230000'.
""", "", n)
    i = t.index("  TYPES: BEGIN OF TY_SHIFT_CONFIRMATION,")
    j = t.index("        LV_GROUP_WARNING TYPE C.\n", i) + len("        LV_GROUP_WARNING TYPE C.\n")
    decl = t[i:j]
    t = t[:i] + """  DATA: LV_CONFIRMATION_WARNING TYPE C,
        LV_GROUP_WARNING TYPE C.
""" + t[j:]
    types = decl[:decl.index("  DATA: LT_CONFIRMATION")]
    # blok konfirmasi
    s1 = "    CLEAR: LS_CONFIRMATION, LV_NEW_SHIFT.\n"
    e1 = "         WHERE AFRU~LTXA1 = <FS_ITAB>-MBLNR AND AFRU~STOKZ = ''.\n    ENDIF.\n" if cfg['arbpl'] else \
         "        WHERE AFRU~LTXA1 = <FS_ITAB>-MBLNR.\n    ENDIF.\n"
    i = t.index(s1)
    # cari akhir blok IF cutover konfirmasi (ELSE ... ENDIF. pertama setelah 'LV_NEW_SHIFT = '-'.')
    k = t.index("      LV_NEW_SHIFT = '-'.\n", i)
    j = t.index(e1, k) + len(e1)
    conf = t[i:j]
    # blok shift/group
    s2 = "    IF LV_NEW_SHIFT = 'X'.\n"
    e2 = "          AND ZZJAM_KELUAR >= <FS_ITAB>-IEDZ.\n    ENDIF.\n"
    i2 = t.index(s2, j); j2 = t.index(e2, i2) + len(e2)
    shiftblk = t[i2:j2]
    t = t[:i2] + t[j2:]
    t = t[:i] + """*   Konfirmasi + Shift + Group: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 CHANGING <FS_ITAB> V_NIK
                                           LV_CONFIRMATION_WARNING
                                           LV_GROUP_WARNING.
""" + t[j:]
    # bagian lama (ELSE) dari blok konfirmasi dan shift
    conf_old = conf[conf.index("    ELSE.\n      \"- Start Time"):]
    conf_old = conf_old[len("    ELSE.\n"):-len("    ENDIF.\n")]
    conf_new = conf[:conf.index("    ELSE.\n      \"- Start Time")]
    sh_old = shiftblk[shiftblk.index("    ELSEIF LV_NEW_SHIFT IS INITIAL.\n") + len("    ELSEIF LV_NEW_SHIFT IS INITIAL.\n"):-len("    ENDIF.\n")]
    def fix(s):
        s = s.replace('<FS_ITAB>', 'PS_ITAB').replace('V_NIK', 'PV_NIK')
        s = s.replace('LC_SHIFT_DATE', 'LC_CUTOVER_DATE').replace('LC_SHIFT_TIME', 'LC_CUTOVER_TIME')
        s = s.replace('LV_CONFIRMATION_WARNING', 'PV_CONF_WARNING')
        return s
    conf_new = fix(conf_new).replace("    CLEAR: LS_CONFIRMATION, LV_NEW_SHIFT.\n", "  CLEAR LS_CONFIRMATION.\n")
    # buang IF-cutover lama di conf_new: ganti dengan struktur baru
    pre = conf_new[:conf_new.index("    IF LS_CONFIRMATION-IEDD > LC_CUTOVER_DATE OR")]
    mid = conf_new[conf_new.index("*     Konfirmasi valid terakhir"):conf_new.index("    ELSEIF LT_CONFIRMATION IS INITIAL AND")]
    mid = mid.replace("      LV_NEW_SHIFT = 'X'.\n", "")
    warn = conf_new[conf_new.index("    ELSEIF LT_CONFIRMATION IS INITIAL AND"):]
    warn = warn.replace("      LV_NEW_SHIFT = '-'.\n", "")
    pre = '\n'.join(l[2:] if l.startswith('  ') else l for l in pre.split('\n'))
    mid = '\n'.join(l[2:] if l.startswith('  ') else l for l in mid.split('\n'))
    warn = '\n'.join(l[2:] if l.startswith('  ') else l for l in warn.split('\n'))
    old_part = fix(conf_old) + '\n' + fix(sh_old)
    old_part = '\n'.join(l[2:] if l.startswith('  ') else l for l in old_part.split('\n'))
    form = header('tanggal/jam selesai konfirmasi (AFRU-IEDD / IEDZ);\n*                         tanpa konfirmasi: tanggal/jam GR (BUDAT/CPUTM)',
                  gdate='AFRU-IEDD') + \
"""FORM F_SHIFT_PRODUKSI_2027 CHANGING PS_ITAB LIKE LINE OF ITAB
                                    PV_NIK LIKE V_NIK
                                    PV_CONF_WARNING TYPE C
                                    PV_GROUP_WARNING TYPE C.
""" + CUT + types + """  DATA: LT_CONFIRMATION TYPE STANDARD TABLE OF TY_SHIFT_CONFIRMATION,
        LS_CONFIRMATION TYPE TY_SHIFT_CONFIRMATION,
        LS_MAP_SHIFT    TYPE ZTMAP_SHIFT,
        LV_SHIFT_NO(3)  TYPE C,
        LT_GROUP TYPE STANDARD TABLE OF ZGROUP-ZZGROUP,
        LV_GROUP TYPE ZGROUP-ZZGROUP.

*  Konfirmasi valid terakhir (dipakai untuk tahu jadwal baru/lama)
""" + pre.rstrip(' ') + is_new('LS_CONFIRMATION-IEDD', 'LS_CONFIRMATION-IEDZ').replace(
        "IF LS_CONFIRMATION-IEDD > LC_CUTOVER_DATE OR\n     ( LS_CONFIRMATION-IEDD = LC_CUTOVER_DATE AND LS_CONFIRMATION-IEDZ >= LC_CUTOVER_TIME ).",
        "IF LS_CONFIRMATION-IEDD > LC_CUTOVER_DATE OR\n     ( LS_CONFIRMATION-IEDD = LC_CUTOVER_DATE AND\n       LS_CONFIRMATION-IEDZ >= LC_CUTOVER_TIME ).") + \
"""*   ---- A. JADWAL BARU ------------------------------------------------
""" + mid + """
*   Shift: COUNTER ZTMAP_SHIFT -> 'Shift1' / 'Shift2' / 'Shift3'
""" + map_read('PS_ITAB-IEDZ', '    ') + """    IF SY-SUBRC = 0.
      LV_SHIFT_NO = LS_MAP_SHIFT-COUNTER.
      CONDENSE LV_SHIFT_NO.
      CONCATENATE 'Shift' LV_SHIFT_NO INTO PS_ITAB-ZSHIFT.
    ENDIF.

*   Group: tanggal kalender konfirmasi, harus tepat 1 baris
    SELECT ZZGROUP INTO TABLE LT_GROUP UP TO 2 ROWS
      FROM ZGROUP
      WHERE ZZTANGGAL = LS_CONFIRMATION-IEDD
      AND   ZZJAM_MASUK <= PS_ITAB-IEDZ
      AND ( ZZJAM_KELUAR > PS_ITAB-IEDZ OR ZZJAM_KELUAR = '000000' ).
    IF LINES( LT_GROUP ) = 1.
      READ TABLE LT_GROUP INTO LV_GROUP INDEX 1.
    ENDIF.
    IF STRLEN( LV_GROUP ) = 1 AND
       LV_GROUP(1) CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      PS_ITAB-ZGROUP = LV_GROUP.
    ELSE.
      PV_GROUP_WARNING = 'X'.
    ENDIF.

""" + warn.replace("  ELSEIF LT_CONFIRMATION IS INITIAL AND", "*   GR sesudah cutover tapi konfirmasi tidak ada: kosongkan, beri peringatan\n  ELSEIF LT_CONFIRMATION IS INITIAL AND") + \
"""  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
""" + old_part + """  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
"""
    form = form.replace('\nCLEAR LS_CONFIRMATION.', '\n  CLEAR LS_CONFIRMATION.')
    t = t.rstrip('\n') + '\n\n' + form
    save(n, t)

# ---------------------------------------------------------------- slitting (2)
for n in ['ZPPR_SLITTING_REKAP_PC_V2_F01', 'ZPPR_SLITTING_REKAP_PC_TTE_F01']:
    t = load(n)
    t = rep(t, "    PERFORM F_SET_PRODUCTION_SHIFT CHANGING <FS_MSEG>.\n",
               "*   Shift + tanggal produksi: lihat FORM F_SHIFT_PRODUKSI_2027\n    PERFORM F_SHIFT_PRODUKSI_2027 CHANGING <FS_MSEG>.\n", n)
    old = block(t, "FORM F_SET_PRODUCTION_SHIFT CHANGING PS_MSEG TYPE TY_MSEG.\n", "ENDFORM.\n", n)
    old_else = old[old.index("  ELSEIF PS_MSEG-CPUTM >= '000000' AND PS_MSEG-CPUTM <= '065959'.\n    PS_MSEG-SHIFT_NO = '1'.\n  ELSEIF PS_MSEG-CPUTM >= '070000' AND PS_MSEG-CPUTM <= '152959'"):]
    old_else = old_else[:old_else.index("  ENDIF.\nENDFORM.")]
    old_else = "  " + old_else[len("  ELSE"):]  # 'IF ...'
    old_else = '\n'.join(('  ' + l) if l.strip() else l for l in old_else.split('\n'))
    old_else = old_else.replace("    IF PS_MSEG-CPUTM", "    IF PS_MSEG-CPUTM", 1)
    form = header('tanggal/jam dokumen GR (MKPF-CPUDT / CPUTM)', nextday=True, group=False) + \
"""*  Hasil: PS_MSEG-SHIFT_NO dan PS_MSEG-PROD_DATE (tanggal produksi).
*&---------------------------------------------------------------------*
FORM F_SHIFT_PRODUKSI_2027 CHANGING PS_MSEG TYPE TY_MSEG.
""" + CUT + """  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT,
        LS_MAP_00    TYPE ZTMAP_SHIFT.

  CLEAR PS_MSEG-SHIFT_NO.
  PS_MSEG-PROD_DATE = PS_MSEG-BUDAT.

""" + is_new('PS_MSEG-CPUDT', 'PS_MSEG-CPUTM').replace(
        "IF PS_MSEG-CPUDT > LC_CUTOVER_DATE OR\n     ( PS_MSEG-CPUDT = LC_CUTOVER_DATE AND PS_MSEG-CPUTM >= LC_CUTOVER_TIME ).",
        "IF PS_MSEG-CPUDT > LC_CUTOVER_DATE OR\n     ( PS_MSEG-CPUDT = LC_CUTOVER_DATE AND\n       PS_MSEG-CPUTM >= LC_CUTOVER_TIME ).") + \
"""*   ---- A. JADWAL BARU ------------------------------------------------
    PS_MSEG-PROD_DATE = PS_MSEG-CPUDT.
""" + map_read('PS_MSEG-CPUTM', '    ') + """    IF SY-SUBRC = 0.
      PS_MSEG-SHIFT_NO = LS_MAP_SHIFT-COUNTER.
*     Bagian malam shift yang melewati tengah malam: shift yang sama
*     juga punya baris mulai 00:00 -> masuk hari produksi besok
      IF LS_MAP_SHIFT-START_TIME <> '000000'.
        SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_00
          WHERE COUNTER    = LS_MAP_SHIFT-COUNTER
          AND   START_TIME = '000000'.
        IF SY-SUBRC = 0.
          PS_MSEG-PROD_DATE = PS_MSEG-PROD_DATE + 1.
        ENDIF.
      ENDIF.
    ENDIF.
  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
""" + old_else.rstrip() + "\n" + """    ENDIF.
  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
"""
    t = t.replace(old, form)
    save(n, t)

# ---------------------------------------------------------------- group-only programs
def group_form(ref, gdate, old_sel):
    return header(ref, shift=False, gdate=gdate) + \
"""*  Program ini hanya membaca Group (tanpa nomor shift).
*&---------------------------------------------------------------------*
FORM F_SHIFT_PRODUKSI_2027 USING    PV_DATE TYPE D
                                    PV_TIME TYPE T
                           CHANGING PV_GROUP.
""" + CUT + """
*  Catatan: PV_GROUP sengaja tidak di-CLEAR (sama seperti logika asli:
*  bila baris ZGROUP tidak ketemu, isi field sebelumnya tetap dipakai).
""" + is_new('PV_DATE', 'PV_TIME') + """*   ---- A. JADWAL BARU ------------------------------------------------
""" + group_new('PV_DATE', 'PV_TIME', 'PV_GROUP', '    ') + """  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
""" + old_sel + """  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
"""

# ZTPPR_REC_EXEC_REPORT
n = 'ZTPPR_REC_EXEC_REPORT'; t = load(n)
old = block(t, "    IF IT_DISPLAY2-CPUDT > '20261231' OR\n", "        AND   ZZJAM_KELUAR >= IT_DISPLAY2-CPUTM.\n    ENDIF.\n", n)
t = t.replace(old, """*   Group: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 USING IT_DISPLAY2-CPUDT IT_DISPLAY2-CPUTM
                                  CHANGING IT_DISPLAY2-VGROUP.
""")
t = t.rstrip('\n') + '\n\n' + group_form('tanggal/jam dokumen material (CPUDT / CPUTM)', 'CPUDT', """    SELECT SINGLE ZZGROUP INTO PV_GROUP
      FROM ZGROUP
      WHERE ZZTANGGAL = PV_DATE
      AND   ZZJAM_MASUK <= PV_TIME
      AND   ZZJAM_KELUAR >= PV_TIME.
""")
save(n, t)

# ZPP060 family + AGS
OLD060 = """    SELECT SINGLE ZZGROUP INTO PV_GROUP
      FROM ZGROUP
      WHERE ZZTANGGAL =  PV_DATE
      AND  ( ZZJAM_MASUK < PV_TIME AND  ZZJAM_KELUAR > PV_TIME ).
"""
for n in ['ZPPI_CHANGE_BOM_PO_F01', 'ZPPI_CHANGE_BOM_PO_BC_F01', 'ZTPPI_CHANGE_BOM_PO', 'ZTPPI_RM_CONS_AGS']:
    t = load(n)
    pat = re.compile(r"( *)IF IEDD > '20261231' OR\n *\( IEDD = '20261231' AND IEDZ >= '230000' \)\.\n.*?\n\1ENDIF\.\n", re.S)
    hits = pat.findall(t)
    if not hits: sys.exit(f'{n}: blok tidak ketemu')
    t, cnt = pat.subn(lambda m: f"{m.group(1)}\" Group: lihat FORM F_SHIFT_PRODUKSI_2027\n{m.group(1)}PERFORM F_SHIFT_PRODUKSI_2027 USING IEDD IEDZ\n{m.group(1)}                              CHANGING WA_ITEM_JR-ZLINE.\n", t)
    print(n, 'site', cnt)
    t = t.rstrip('\n') + '\n\n' + group_form('tanggal/jam selesai konfirmasi (AFRU-IEDD / IEDZ)', 'AFRU-IEDD', OLD060)
    save(n, t)

for n, t in changed.items():
    (SRC / f'{n}.abap').write_text(t)
    print('tulis', n)
