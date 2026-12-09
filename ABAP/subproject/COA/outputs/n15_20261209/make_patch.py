#!/usr/bin/env python3
# Patch no.15 (tracker COA): status lot/plan/mapping per MIC + ikon Out Limit dengan tooltip
# + cek Print untuk baris tanpa hasil lot ("lubang 0"). Input *_before.abap -> *_after.abap.
import sys, pathlib
D = pathlib.Path(__file__).parent

def load(n): return (D / f'{n}_before.abap').read_text()
def save(n, s):
    for i, l in enumerate(s.split('\n'), 1):
        if len(l) > 255: sys.exit(f'{n}:{i} > 255')
    (D / f'{n}_after.abap').write_text(s)

def rep(s, old, new, n=1):
    c = s.count(old)
    if c != n: sys.exit(f'anchor count {c} != {n}:\n{old[:200]}')
    return s.replace(old, new)

# ---------------------------------------------------------------- TOP
t = load('ZQMI_COA_TOP')
t = rep(t, '''        OUT_ICON TYPE ICON_D, "Ikon merah Out Limit (screen 0100)
''', '''        OUT_ICON TYPE C LENGTH 60, "Ikon Out Limit + tooltip (screen 0100)
''')
t = rep(t, '''        ITEM_SORT LIKE LIPS-UECHA,
      END OF IT_DATA.''', '''        ITEM_SORT LIKE LIPS-UECHA,
        " 09/12/2026 (no.15): status MIC tanpa hasil lot
        " R=belum di-record, L=tidak ada di lot, T=lot tidak ada,
        " M=tidak ada di plan (mapping salah); MANUAL=value di-Save
        LOT_ST TYPE C LENGTH 1,
        LOT_MAP LIKE ZMAP_COA-MAPPING,
        MANUAL TYPE C LENGTH 1,
      END OF IT_DATA.''')
t = rep(t, '''        COA_MIC LIKE QPMK-MKMNR,
      END OF IT_MIC1.''', '''        COA_MIC LIKE QPMK-MKMNR,
        LOT_ST TYPE C LENGTH 1,       " 09/12/2026 (no.15)
        LOT_MAP LIKE ZMAP_COA-MAPPING,
      END OF IT_MIC1.''')
t = rep(t, '''        OUT_ICON TYPE ICON_D, "Ikon merah Out Limit (screen 0200)
''', '''        OUT_ICON TYPE C LENGTH 60, "Ikon Out Limit + tooltip (screen 0200)
''')
t = rep(t, '''        MESSWERT LIKE QASE-MESSWERT,
      END OF IT_DETAIL.''', '''        MESSWERT LIKE QASE-MESSWERT,
        LOT_ST TYPE C LENGTH 1,       " 09/12/2026 (no.15)
        LOT_MAP LIKE ZMAP_COA-MAPPING,
        MANUAL TYPE C LENGTH 1,
      END OF IT_DETAIL.''')
save('ZQMI_COA_TOP', t)

# ---------------------------------------------------------------- F01
f = load('ZQMI_COA_F01')
# 1) GET_MIC: catat lot tahap per MIC mapping
f = rep(f, '''  DATA : LV_QMIC   TYPE QPMK-MKMNR,
         LV_TTABF  TYPE C LENGTH 1.
''', '''  DATA : LV_QMIC   TYPE QPMK-MKMNR,
         LV_TTABF  TYPE C LENGTH 1.
  " 09/12/2026 (no.15): lot tahap mapping per MIC, untuk status
  " baris yang MIC-nya tidak ketemu di lot (SEQ 99)
  TYPES: BEGIN OF LTY_MICINS,
           MIC  TYPE QPMK-MKMNR,
           INS  TYPE QALS-PRUEFLOS,
           QMIC TYPE QPMK-MKMNR,
         END OF LTY_MICINS.
  DATA : LT_MICINS TYPE HASHED TABLE OF LTY_MICINS
           WITH UNIQUE KEY MIC,
         LS_MICINS TYPE LTY_MICINS.
''')
f = rep(f, '''    IF INS IS NOT INITIAL.
      SELECT SINGLE VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB MERKNR STELLEN
''', '''    " 09/12/2026 (no.15): simpan lot tahap mapping (setelah TTA/multi-level)
    CLEAR LS_MICINS.
    LS_MICINS-MIC  = IT_ZMAP-MIC.
    LS_MICINS-INS  = INS.
    LS_MICINS-QMIC = LV_QMIC.
    INSERT LS_MICINS INTO TABLE LT_MICINS.

    IF INS IS NOT INITIAL.
      SELECT SINGLE VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB MERKNR STELLEN
''')
f = rep(f, '''      IT_MIC-SEQ = 99. " Penanda tidak ada di Inspection Lot
      IT_MIC-INSLOT = ''.
''', '''      IT_MIC-SEQ = 99. " Penanda tidak ada di Inspection Lot
      IT_MIC-INSLOT = ''.
      " 09/12/2026 (no.15): L/T/M sesuai lot & inspection plan tahap
      CLEAR LS_MICINS.
      READ TABLE LT_MICINS INTO LS_MICINS
        WITH TABLE KEY MIC = IT_ZMAP-MIC.
      IF LS_MICINS-QMIC IS INITIAL.
        LS_MICINS-QMIC = IT_ZMAP-MIC.
      ENDIF.
      PERFORM NOLOT_STATUS USING LS_MICINS-INS LS_MICINS-QMIC
                                 IT_ZMAP-MAPPING
                           CHANGING IT_MIC-LOT_ST.
      IT_MIC-LOT_MAP = IT_ZMAP-MAPPING.
''')
# 2) GET_DATA: status final per baris IT_DATA (sebelum penanda 0)
f = rep(f, '''    PERFORM SET_INDICATOR USING LV_IND_IDX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Applying Limits, Logs and Sorting...'.
    IF IT_DATA-CMICMIT IS INITIAL OR IT_DATA-CMICMIT EQ '-' OR IT_DATA-CMICMIT EQ ' '.
''', '''    PERFORM SET_INDICATOR USING LV_IND_IDX LV_IND_TOT LV_IND_PRC GV_IND_TOT 'Applying Limits, Logs and Sorting...'.
    " 09/12/2026 (no.15): baris tanpa hasil lot diberi status, bukan
    " dianggap nilai 0 (dulu 0 pengganti bisa lolos cetak)
    PERFORM SET_LOT_STATUS CHANGING IT_DATA.
    IF IT_DATA-CMICMIT IS INITIAL OR IT_DATA-CMICMIT EQ '-' OR IT_DATA-CMICMIT EQ ' '.
''')
# 3) value dari Save manual = MANUAL
f = rep(f, '''    IF SY-SUBRC = 0.
      " If there is data in ZLOG_COA, override CMICMIT (Preview)
''', '''    IF SY-SUBRC = 0.
      " 09/12/2026 (no.15): value sudah di-Save manual
      IT_DATA-MANUAL = 'X'.
      " If there is data in ZLOG_COA, override CMICMIT (Preview)
''')
# 4) FORM baru di akhir include
f = f.rstrip('\n') + '''

*&---------------------------------------------------------------------*
*&      Form  NOLOT_STATUS
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15 tracker COA, Pak Mugi): MIC mapping tidak ketemu di
* lot tahap "Mapping for Get Insp.". Status:
*  T = lot tahap tidak ditemukan (tidak bisa menilai mapping)
*  M = material lot punya inspection plan aktif, tapi MIC tidak ada di
*      plan -> mapping ZQM001A salah
*  L = MIC ada di plan (atau plan tidak ada / barrier) -> lot belum
*      lengkap
* Multi-level: bila lot tahap utama kosong, pakai lot silsilah tahap
* yang sama (GT_MT_LOT).
*----------------------------------------------------------------------*
FORM NOLOT_STATUS USING    P_INS  TYPE QALS-PRUEFLOS
                           P_QMIC TYPE QPMK-MKMNR
                           P_MAP  TYPE CLIKE
                  CHANGING P_ST   TYPE C.
  DATA: LT_LOT   TYPE STANDARD TABLE OF QALS-PRUEFLOS,
        LV_LOT   TYPE QALS-PRUEFLOS,
        LV_STG   TYPE C LENGTH 2,
        LV_MATNR TYPE QALS-MATNR,
        LV_WERK  TYPE QALS-WERK,
        LV_PLNNR TYPE MAPL-PLNNR,
        LV_MK    TYPE PLMK-VERWMERKM,
        LV_PLAN  TYPE C LENGTH 1.

  P_ST = 'L'.
  IF P_INS IS NOT INITIAL.
    APPEND P_INS TO LT_LOT.
  ELSE.
    IF P_MAP CS 'JR'.
      LV_STG = 'JR'.
    ELSE.
      LV_STG = 'SR'.
    ENDIF.
    LOOP AT GT_MT_LOT INTO GS_MT_LOT WHERE STAGE = LV_STG.
      APPEND GS_MT_LOT-LOT TO LT_LOT.
    ENDLOOP.
  ENDIF.
  IF LT_LOT[] IS INITIAL.
    P_ST = 'T'.
    RETURN.
  ENDIF.
  " Barrier MVTR/OTR dicocokkan longgar (WVTR/O2TR), tidak dinilai
  IF P_QMIC CS 'MVTR' OR P_QMIC CS 'OTR'.
    RETURN.
  ENDIF.

  CLEAR LV_PLAN.
  LOOP AT LT_LOT INTO LV_LOT.
    CLEAR: LV_MATNR, LV_WERK.
    SELECT SINGLE MATNR WERK INTO (LV_MATNR, LV_WERK)
      FROM QALS WHERE PRUEFLOS = LV_LOT.
    CHECK SY-SUBRC = 0.
    CLEAR LV_PLNNR.
    SELECT SINGLE PLNNR INTO LV_PLNNR FROM MAPL
      WHERE MATNR = LV_MATNR
        AND WERKS = LV_WERK
        AND PLNTY = 'Q'
        AND LOEKZ = ' '.
    CHECK SY-SUBRC = 0.
    LV_PLAN = 'X'.
    CLEAR LV_MK.
    SELECT SINGLE K~VERWMERKM INTO LV_MK
      FROM MAPL AS M INNER JOIN PLMK AS K
        ON K~PLNTY = M~PLNTY AND K~PLNNR = M~PLNNR
      WHERE M~MATNR = LV_MATNR
        AND M~WERKS = LV_WERK
        AND M~PLNTY = 'Q'
        AND M~LOEKZ = ' '
        AND K~VERWMERKM = P_QMIC
        AND K~LOEKZ = ' '.
    IF SY-SUBRC = 0.
      RETURN.                          " ada di plan -> 'L'
    ENDIF.
  ENDLOOP.
  IF LV_PLAN = 'X'.
    P_ST = 'M'.
  ENDIF.
ENDFORM.                    " NOLOT_STATUS

*&---------------------------------------------------------------------*
*&      Form  SET_LOT_STATUS
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15): status final baris IT_DATA (sesudah rata-rata).
* INSLOT kosong = tidak ada roll yang MIC-nya ketemu di lot (status
* L/T/M dari GET_MIC). INSLOT terisi tapi value kosong/0 pengganti dan
* QAMR tidak punya hasil = R (belum di-record). 0 hasil uji asli tetap
* sah (tanpa status).
*----------------------------------------------------------------------*
FORM SET_LOT_STATUS CHANGING PS_DATA LIKE IT_DATA.
  DATA: LV_ANZ   TYPE QAMR-ANZWERTG,
        LV_CODE1 TYPE QAMR-CODE1.

  IF PS_DATA-INSLOT IS INITIAL.
    IF PS_DATA-LOT_ST IS INITIAL.
      PS_DATA-LOT_ST = 'L'.
    ENDIF.
    RETURN.
  ENDIF.
  CLEAR: PS_DATA-LOT_ST, PS_DATA-LOT_MAP.
  IF NOT ( PS_DATA-CMICMIT IS INITIAL OR PS_DATA-CMICMIT = '-'
           OR PS_DATA-CMICMIT = '0' ).
    RETURN.
  ENDIF.
  CLEAR: LV_ANZ, LV_CODE1.
  SELECT SINGLE R~ANZWERTG R~CODE1 INTO (LV_ANZ, LV_CODE1)
    FROM QAMV AS V INNER JOIN QAMR AS R
      ON R~PRUEFLOS = V~PRUEFLOS AND R~VORGLFNR = V~VORGLFNR
     AND R~MERKNR = V~MERKNR
    WHERE V~PRUEFLOS  = PS_DATA-INSLOT
      AND V~VERWMERKM = PS_DATA-BATCH_MIC.
  IF SY-SUBRC <> 0 OR ( LV_ANZ = 0 AND LV_CODE1 IS INITIAL ).
    PS_DATA-LOT_ST = 'R'.
  ENDIF.
ENDFORM.                    " SET_LOT_STATUS
'''
save('ZQMI_COA_F01', f)

# ---------------------------------------------------------------- F02
g = load('ZQMI_COA_F02')
# EXEC: bawa status ke IT_DETAIL
g = rep(g, '''        IT_DETAIL-CMICMIT = IT_DATA-CMICMIT.
        IT_DETAIL-CHK = IT_DATA-CHK.
''', '''        IT_DETAIL-CMICMIT = IT_DATA-CMICMIT.
        IT_DETAIL-CHK = IT_DATA-CHK.
        IT_DETAIL-LOT_ST = IT_DATA-LOT_ST.     " 09/12/2026 (no.15)
        IT_DETAIL-LOT_MAP = IT_DATA-LOT_MAP.
        IT_DETAIL-MANUAL = IT_DATA-MANUAL.
''')
# setelah dedupe MIC: status bermasalah dari item lain (MIC sama) ikut
g = rep(g, '''          SORT IT_DETAIL BY MIC ASCENDING.
          DELETE ADJACENT DUPLICATES FROM IT_DETAIL COMPARING MIC.
''', '''          SORT IT_DETAIL BY MIC ASCENDING.
          DELETE ADJACENT DUPLICATES FROM IT_DETAIL COMPARING MIC.
          " 09/12/2026 (no.15): status tanpa hasil lot dari baris lain
          LOOP AT IT_DETAIL WHERE LOT_ST IS INITIAL OR MANUAL = 'X'.
            LOOP AT IT_DETAIL1 WHERE MIC = IT_DETAIL-MIC
                                 AND LOT_ST <> SPACE
                                 AND MANUAL = SPACE.
              IT_DETAIL-LOT_ST = IT_DETAIL1-LOT_ST.
              IT_DETAIL-LOT_MAP = IT_DETAIL1-LOT_MAP.
              CLEAR IT_DETAIL-MANUAL.
              MODIFY IT_DETAIL TRANSPORTING LOT_ST LOT_MAP MANUAL.
              EXIT.
            ENDLOOP.
          ENDLOOP.
''')
# pesan cek cetak (EXEC dan PRNT)
old_exec = '''            PERFORM CHECK_DETAIL_PRINT
              CHANGING LV_EXEC_EMPTY LV_EXEC_RANGE.
            IF LV_EXEC_EMPTY = 'X'.'''
new_exec = '''            PERFORM CHECK_DETAIL_PRINT
              CHANGING LV_EXEC_EMPTY LV_EXEC_RANGE.
            IF GV_LOT_MSG IS NOT INITIAL.
              MESSAGE GV_LOT_MSG TYPE 'I' DISPLAY LIKE 'E'.
            ELSEIF LV_EXEC_EMPTY = 'X'.'''
g = rep(g, old_exec, new_exec)
g = rep(g, '''      PERFORM CHECK_DETAIL_PRINT CHANGING LV_EMPTY_FOUND LV_RANGE_FOUND.

      IF LV_EMPTY_FOUND = 'X'.''', '''      PERFORM CHECK_DETAIL_PRINT CHANGING LV_EMPTY_FOUND LV_RANGE_FOUND.

      IF GV_LOT_MSG IS NOT INITIAL.
        MESSAGE GV_LOT_MSG TYPE 'I' DISPLAY LIKE 'E'.
      ELSEIF LV_EMPTY_FOUND = 'X'.''')
# ikon + tooltip
g = rep(g, '''MODULE TDETAIL_SET_ICON OUTPUT.
  CLEAR IT_DETAIL-OUT_ICON.
  IF IT_DETAIL-RANGE_FLAG = 'X'.
    IT_DETAIL-OUT_ICON = ICON_LED_RED.
  ENDIF.
ENDMODULE.''', '''MODULE TDETAIL_SET_ICON OUTPUT.
  " 09/12/2026 (no.15): ikon status lot/mapping + tooltip
  PERFORM BUILD_OUT_ICON USING IT_DETAIL-LOT_ST IT_DETAIL-MANUAL
                               IT_DETAIL-RANGE_FLAG IT_DETAIL-LOT_MAP
                               SPACE IT_DETAIL-MICMIN IT_DETAIL-MICMAX
                      CHANGING IT_DETAIL-OUT_ICON.
ENDMODULE.''')
g = rep(g, '''MODULE TCERTI_SET_ICON OUTPUT.
  CLEAR IT_DATA-OUT_ICON.
  IF IT_DATA-RANGE_FLAG = 'X'.
    IT_DATA-OUT_ICON = ICON_LED_RED.
  ENDIF.
ENDMODULE.''', '''MODULE TCERTI_SET_ICON OUTPUT.
  " 09/12/2026 (no.15): ikon status lot/mapping + tooltip
  PERFORM BUILD_OUT_ICON USING IT_DATA-LOT_ST IT_DATA-MANUAL
                               IT_DATA-RANGE_FLAG IT_DATA-LOT_MAP
                               IT_DATA-INSLOT IT_DATA-MICMIN
                               IT_DATA-MICMAX
                      CHANGING IT_DATA-OUT_ICON.
ENDMODULE.''')
# Save manual -> MANUAL
g = rep(g, '''        IT_DATA-ORIG_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        IT_DATA-SAVED_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        MODIFY IT_DATA TRANSPORTING ORIG_CMICMIT SAVED_CMICMIT
''', '''        IT_DATA-ORIG_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        IT_DATA-SAVED_CMICMIT = LT_IT_DATA_UPDATE-CMICMIT.
        IT_DATA-MANUAL = 'X'.                  " 09/12/2026 (no.15)
        MODIFY IT_DATA TRANSPORTING ORIG_CMICMIT SAVED_CMICMIT MANUAL
''')
# CHECK_DETAIL_PRINT: status lot dulu
g = rep(g, '''  CLEAR: P_EMPTY, P_RANGE.
  LOOP AT IT_DETAIL.''', '''  CLEAR: P_EMPTY, P_RANGE, GV_LOT_MSG.
  " 09/12/2026 (no.15): MIC tanpa hasil lot (belum di-Save manual)
  " tidak boleh tercetak, termasuk 0 pengganti yang masih dalam limit
  " Prioritas pesan: M (mapping) > T/L (lot) > R (belum di-record)
  DO 3 TIMES.
    LOOP AT IT_DETAIL WHERE CHK EQ 'X' AND LOT_ST <> SPACE
                        AND MANUAL = SPACE.
      CASE SY-INDEX.
        WHEN 1. CHECK IT_DETAIL-LOT_ST = 'M'.
        WHEN 2. CHECK IT_DETAIL-LOT_ST = 'T' OR IT_DETAIL-LOT_ST = 'L'.
      ENDCASE.
      IF IT_DETAIL-LOT_ST = 'R'.
        P_EMPTY = 'X'.
      ELSE.
        PERFORM BUILD_LOT_MSG USING IT_DETAIL-LOT_ST IT_DETAIL-MIC
                                    IT_DETAIL-LOT_MAP
                           CHANGING GV_LOT_MSG.
      ENDIF.
      RETURN.
    ENDLOOP.
  ENDDO.
  LOOP AT IT_DETAIL.''')
g = g.rstrip('\n') + '''

*&---------------------------------------------------------------------*
*&      Form  BUILD_OUT_ICON
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15 tracker COA): ikon kolom Out Limit + tooltip.
*  M (MIC tidak ada di plan)        -> segitiga peringatan
*  R/L/T (data/lot belum lengkap)   -> LED kuning
*  di luar limit                    -> LED merah
*  value sudah di-Save manual       -> ikon status hilang (hanya merah
*                                      bila value di luar limit)
*----------------------------------------------------------------------*
FORM BUILD_OUT_ICON USING    P_ST     TYPE C
                             P_MANUAL TYPE C
                             P_RANGE  TYPE C
                             P_MAP    TYPE CLIKE
                             P_LOT    TYPE ANY
                             P_MIN    TYPE CLIKE
                             P_MAX    TYPE CLIKE
                    CHANGING P_ICON   TYPE ANY.
  DATA: LV_NAME TYPE ICON-NAME,
        LV_INFO TYPE C LENGTH 50,
        LV_LOT  TYPE C LENGTH 12.

  CLEAR P_ICON.
  IF P_ST IS NOT INITIAL AND P_MANUAL IS INITIAL.
    CASE P_ST.
      WHEN 'M'.
        LV_NAME = 'ICON_WARNING'.
        CONCATENATE 'MIC tidak ada di plan' P_MAP '- cek ZQM001A'
          INTO LV_INFO SEPARATED BY SPACE.
      WHEN 'T'.
        LV_NAME = 'ICON_LED_YELLOW'.
        CONCATENATE 'Lot' P_MAP 'tidak ditemukan'
          INTO LV_INFO SEPARATED BY SPACE.
      WHEN 'R'.
        LV_NAME = 'ICON_LED_YELLOW'.
        WRITE P_LOT TO LV_LOT NO-ZERO.
        CONDENSE LV_LOT.
        IF LV_LOT IS INITIAL.
          LV_INFO = 'Hasil belum di-record'.
        ELSE.
          CONCATENATE 'Hasil belum di-record (lot' LV_LOT INTO LV_INFO
            SEPARATED BY SPACE.
          CONCATENATE LV_INFO ')' INTO LV_INFO.
        ENDIF.
      WHEN OTHERS.
        LV_NAME = 'ICON_LED_YELLOW'.
        CONCATENATE 'MIC tidak ada di lot' P_MAP
          INTO LV_INFO SEPARATED BY SPACE.
    ENDCASE.
  ELSEIF P_RANGE = 'X'.
    LV_NAME = 'ICON_LED_RED'.
    CONCATENATE 'Di luar limit' P_MIN '-' P_MAX
      INTO LV_INFO SEPARATED BY SPACE.
  ELSE.
    RETURN.
  ENDIF.

  CALL FUNCTION 'ICON_CREATE'
    EXPORTING
      NAME                  = LV_NAME
      INFO                  = LV_INFO
      ADD_STDINF            = ' '
    IMPORTING
      RESULT                = P_ICON
    EXCEPTIONS
      ICON_NOT_FOUND        = 1
      OUTPUTFIELD_TOO_SHORT = 2
      OTHERS                = 3.
  IF SY-SUBRC <> 0.
    CLEAR P_ICON.
    IF LV_NAME = 'ICON_LED_RED'.
      P_ICON = ICON_LED_RED.
    ELSEIF LV_NAME = 'ICON_WARNING'.
      P_ICON = ICON_WARNING.
    ELSE.
      P_ICON = ICON_LED_YELLOW.
    ENDIF.
  ENDIF.
ENDFORM.                    " BUILD_OUT_ICON

*&---------------------------------------------------------------------*
*&      Form  BUILD_LOT_MSG
*&---------------------------------------------------------------------*
* 09/12/2026 (no.15): pesan Print ditolak untuk MIC tanpa hasil lot.
*----------------------------------------------------------------------*
FORM BUILD_LOT_MSG USING    P_ST  TYPE C
                            P_MIC TYPE CLIKE
                            P_MAP TYPE CLIKE
                   CHANGING P_MSG TYPE STRING.
  CLEAR P_MSG.
  CASE P_ST.
    WHEN 'M'.
      CONCATENATE 'MIC' P_MIC 'tidak ada di inspection plan'
        P_MAP '. Cek Mapping COA (ZQM001A) atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
    WHEN 'T'.
      CONCATENATE 'Inspection Lot' P_MAP 'untuk MIC' P_MIC
        'tidak ditemukan. Isi value & Save, atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
    WHEN OTHERS.
      CONCATENATE 'MIC' P_MIC 'tidak ditemukan di Inspection Lot'
        P_MAP '. Isi value & Save, atau hubungi Tim QA.'
        INTO P_MSG SEPARATED BY SPACE.
  ENDCASE.
  REPLACE ALL OCCURRENCES OF ' .' IN P_MSG WITH '.'.
ENDFORM.                    " BUILD_LOT_MSG
'''
save('ZQMI_COA_F02', g)

# GV_LOT_MSG global di TOP
t = (D / 'ZQMI_COA_TOP_after.abap').read_text()
t = rep(t, 'TYPE-POOLS: OLE2, ICON.\n', 'TYPE-POOLS: OLE2, ICON.\n\n" 09/12/2026 (no.15): pesan Print ditolak MIC tanpa hasil lot\nDATA: GV_LOT_MSG TYPE STRING.\n')
(D / 'ZQMI_COA_TOP_after.abap').write_text(t)
print('ok')
