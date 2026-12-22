# Patch 22/12/2026: fallback JR 20 sequence per MIC
import sys
src=sys.argv[1]; dst=sys.argv[2]
s=open(src).read()
def rep(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80])
    s=s.replace(a,b)

# 1. GET_MIC: MIC tidak ada di lot JR -> cari 20 sequence sebelumnya
rep("""         LV_TTABF  TYPE C LENGTH 1.
  " 09/12/2026 (no.15): lot tahap""","""         LV_TTABF  TYPE C LENGTH 1.
  " 22/12/2026: fallback JR 20 sequence per MIC
  DATA : LV_PVMOD TYPE C LENGTH 1,
         LV_PVLOT TYPE QALS-PRUEFLOS,
         LV_PVMIC TYPE QPMK-MKMNR,
         LV_PVVAL TYPE QAMR-MITTELWERT,
         LV_PVCNT TYPE I.
  " 09/12/2026 (no.15): lot tahap""")
rep("""              ENDIF.
            ENDIF.
          ENDSELECT.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.
""","""              ENDIF.
            ENDIF.
          ENDSELECT.
        ENDIF.
        " 22/12/2026: MIC mapping JR tidak ada di lot JR -> 20 sequence
        " sebelumnya. INSLOT tetap lot JR sendiri; nilai diisi
        " GET_JR_AVG. Tidak ketemu = as-is (SEQ 99 di bawah).
        READ TABLE IT_MIC2 TRANSPORTING NO FIELDS
          WITH KEY MIC = IT_ZMAP-MIC.
        IF SY-SUBRC <> 0 AND
           ( IT_ZMAP-MAPPING CS 'JR Base Film' OR
             IT_ZMAP-MAPPING CS 'JR Converting' ).
          CLEAR LV_PVMOD.
          IF LV_TTABF = 'X'.
            LV_PVMOD = 'T'.
          ELSEIF GV_TTA <> 'X'.
            LV_PVMOD = 'N'.
          ENDIF.
          PERFORM JR_PREV_MIC USING INS IT_ZMAP-MIC LV_PVMOD
                              CHANGING LV_PVLOT LV_PVMIC
                                       LV_PVVAL LV_PVCNT.
          IF LV_PVCNT > 0.
            CLEAR IT_MIC.
            SELECT SINGLE VERWMERKM KURZTEXT TOLERANZUN TOLERANZOB
                          STELLEN
              INTO (IT_MIC-MIC, IT_MIC-MICDES, IT_MIC-MICMIN,
                    IT_MIC-MICMAX, IT_MIC-STELLEN)
              FROM QAMV
              WHERE PRUEFLOS  = LV_PVLOT
                AND VERWMERKM = LV_PVMIC.
            PERFORM COPY.
            IF LV_PVMIC <> IT_ZMAP-MIC.
              CLEAR GS_TTAMIC.
              GS_TTAMIC-VBELN = IT_DATA-VBELN.
              GS_TTAMIC-CHARG = IT_DATA-CHARG.
              GS_TTAMIC-LMIC  = LV_PVMIC.
              GS_TTAMIC-MMIC  = IT_ZMAP-MIC.
              APPEND GS_TTAMIC TO GT_TTAMIC.
            ENDIF.
            IF IT_ZMAP-MIC_DESC IS NOT INITIAL.
              IT_MIC-MICDES = IT_ZMAP-MIC_DESC.
            ENDIF.
            IT_MIC-UOM = IT_ZMAP-UOM.
            IT_MIC-SEQ = 1.
            IT_MIC-INSLOT = INS.
            APPEND IT_MIC TO IT_MIC2.
          ENDIF.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDLOOP.
""")

# 2. globals + GET_JR_PREV_LOT mode kumpul
rep("""        LOT   TYPE QALS-PRUEFLOS,
      END OF GT_JRPREV.
""","""        LOT   TYPE QALS-PRUEFLOS,
      END OF GT_JRPREV.
* 22/12/2026: fallback per MIC (lihat JR_PREV_MIC). GV_JRCOL = 'X':
* GET_JR_PREV_LOT hanya mengumpulkan lot 20 sequence sebelumnya.
DATA: GV_JRCOL TYPE C LENGTH 1,
      GV_JRCOL_CH TYPE CHARG_D.
DATA: BEGIN OF GT_JRCOLD OCCURS 0,
        CHARG TYPE CHARG_D,
      END OF GT_JRCOLD.
DATA: BEGIN OF GT_JRCAND OCCURS 0,
        CHARG TYPE CHARG_D,
        LOT   TYPE QALS-PRUEFLOS,
        MATNR TYPE QALS-MATNR,
      END OF GT_JRCAND.
DATA: BEGIN OF GT_JRRES OCCURS 0,
        LOT TYPE QALS-PRUEFLOS,
        MIC TYPE QAMV-VERWMERKM,
        VAL TYPE QAMR-MITTELWERT,
      END OF GT_JRRES.
""")
rep("""  READ TABLE GT_JRPREV WITH KEY CHARG = P_BATCH.
  IF SY-SUBRC = 0.
""","""  READ TABLE GT_JRPREV WITH KEY CHARG = P_BATCH.
  IF SY-SUBRC = 0 AND GV_JRCOL IS INITIAL.
""")
rep("""  CLEAR GT_JRPREV.
  GT_JRPREV-CHARG = P_BATCH.
""","""  IF GV_JRCOL = 'X'.
    RETURN.
  ENDIF.

  CLEAR GT_JRPREV.
  GT_JRPREV-CHARG = P_BATCH.
""")
rep("""    LOOP AT LT_QL.
      PERFORM JR_LOT_HAS_RESULT USING LT_QL-PRUEFLOS
""","""    LOOP AT LT_QL.
      IF GV_JRCOL = 'X'.
        CLEAR GT_JRCAND.
        GT_JRCAND-CHARG = GV_JRCOL_CH.
        GT_JRCAND-LOT = LT_QL-PRUEFLOS.
        APPEND GT_JRCAND.
        CONTINUE.
      ENDIF.
      PERFORM JR_LOT_HAS_RESULT USING LT_QL-PRUEFLOS
""")
# 3. form baru
rep("""  IF LV_CNT > 0.
    P_HAS = 'X'.
  ENDIF.
ENDFORM.                    "JR_LOT_HAS_RESULT
""","""  IF LV_CNT > 0.
    P_HAS = 'X'.
  ENDIF.
ENDFORM.                    "JR_LOT_HAS_RESULT

*&---------------------------------------------------------------------*
*&      Form  JR_PREV_COLLECT
*&---------------------------------------------------------------------*
* 22/12/2026: kumpulkan lot JR 20 sequence sebelum P_BATCH (terdekat
* duluan, aturan sequence/bulan = GET_JR_PREV_LOT) + hasil per MIC.
* Dibaca sekali per batch JR.
*----------------------------------------------------------------------*
FORM JR_PREV_COLLECT USING P_BATCH TYPE CHARG_D.
  DATA: LV_LOT TYPE QALS-PRUEFLOS.
  READ TABLE GT_JRCOLD WITH KEY CHARG = P_BATCH.
  CHECK SY-SUBRC <> 0.
  GT_JRCOLD-CHARG = P_BATCH.
  APPEND GT_JRCOLD.

  GV_JRCOL = 'X'.
  GV_JRCOL_CH = P_BATCH.
  CLEAR LV_LOT.
  PERFORM GET_JR_PREV_LOT USING P_BATCH CHANGING LV_LOT.
  CLEAR: GV_JRCOL, GV_JRCOL_CH.

  LOOP AT GT_JRCAND WHERE CHARG = P_BATCH.
    SELECT SINGLE MATNR INTO GT_JRCAND-MATNR FROM QALS
      WHERE PRUEFLOS = GT_JRCAND-LOT.
    MODIFY GT_JRCAND.
    READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT.
    IF SY-SUBRC <> 0.
      SELECT V~PRUEFLOS V~VERWMERKM R~MITTELWERT
        APPENDING TABLE GT_JRRES
        FROM QAMV AS V INNER JOIN QAMR AS R
          ON  R~PRUEFLOS = V~PRUEFLOS
          AND R~VORGLFNR = V~VORGLFNR
          AND R~MERKNR   = V~MERKNR
        WHERE V~PRUEFLOS = GT_JRCAND-LOT
          AND R~ANZWERTG > 0.
    ENDIF.
  ENDLOOP.
ENDFORM.                    "JR_PREV_COLLECT

*&---------------------------------------------------------------------*
*&      Form  JR_PREV_MIC
*&---------------------------------------------------------------------*
* 22/12/2026 (QA): fallback JR per MIC. Dipakai bila MIC tidak ada di
* lot JR (P_LOT) atau hasilnya kosong. Cari di 20 sequence sebelumnya,
* berhenti di JR terdekat yang punya hasil untuk MIC ini. Tidak ada
* sampai 20 sequence: P_CNT = 0 (as-is).
* - Titik awal = batch JR asal roll DO (GT_TRACE_DATA), juga bila P_LOT
*   sendiri lot pengganti, supaya batas tetap 20 dari JR asal.
* - P_MODE: '' = MIC persis; 'T' (TTA) / 'N' (non-TTA) = MIC mapping,
*   boleh padanan MIC lot bila material lot = material P_LOT.
*----------------------------------------------------------------------*
FORM JR_PREV_MIC USING P_LOT TYPE QALS-PRUEFLOS
                       P_MIC
                       P_MODE
                 CHANGING P_REF  TYPE QALS-PRUEFLOS
                          P_QMIC TYPE QPMK-MKMNR
                          P_VAL  TYPE QAMR-MITTELWERT
                          P_CNT  TYPE I.
  DATA: LS_TRC TYPE TY_TRACE_DATA,
        LV_CH  TYPE CHARG_D,
        LV_MAT TYPE QALS-MATNR,
        LV_MIC TYPE QPMK-MKMNR,
        LV_QM  TYPE QPMK-MKMNR.
  DATA: LT_ORG TYPE STANDARD TABLE OF CHARG_D.

  CLEAR: P_REF, P_QMIC, P_VAL, P_CNT.
  CHECK P_LOT IS NOT INITIAL AND P_MIC IS NOT INITIAL.
  LV_MIC = P_MIC.
  SELECT SINGLE CHARG MATNR INTO (LV_CH, LV_MAT) FROM QALS
    WHERE PRUEFLOS = P_LOT.
  CHECK SY-SUBRC = 0.

  LOOP AT GT_TRACE_DATA INTO LS_TRC.
    IF LS_TRC-LOT_JR_CONV = P_LOT AND
       LS_TRC-L_JR_CONV_BATCH IS NOT INITIAL.
      APPEND LS_TRC-L_JR_CONV_BATCH TO LT_ORG.
    ENDIF.
    IF LS_TRC-LOT_JR_BASE = P_LOT AND
       LS_TRC-L_JR_BASE_BATCH IS NOT INITIAL.
      APPEND LS_TRC-L_JR_BASE_BATCH TO LT_ORG.
    ENDIF.
  ENDLOOP.
  IF LT_ORG IS INITIAL AND LV_CH IS NOT INITIAL.
    APPEND LV_CH TO LT_ORG.
  ENDIF.
  SORT LT_ORG.
  DELETE ADJACENT DUPLICATES FROM LT_ORG.

  LOOP AT LT_ORG INTO LV_CH.
    PERFORM JR_PREV_COLLECT USING LV_CH.
    LOOP AT GT_JRCAND WHERE CHARG = LV_CH AND LOT <> P_LOT.
      LV_QM = LV_MIC.
      READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT MIC = LV_QM.
      IF SY-SUBRC <> 0 AND P_MODE IS NOT INITIAL AND
         GT_JRCAND-MATNR = LV_MAT.
        IF P_MODE = 'T'.
          PERFORM TTA_MAP_MIC USING LV_MIC GV_TTA_JRMAT GT_JRCAND-LOT
                              CHANGING LV_QM.
        ELSE.
          PERFORM XMAT_MAP_MIC USING LV_MIC GT_JRCAND-LOT
                               CHANGING LV_QM.
        ENDIF.
        READ TABLE GT_JRRES WITH KEY LOT = GT_JRCAND-LOT MIC = LV_QM.
      ENDIF.
      IF SY-SUBRC = 0.
        P_REF  = GT_JRCAND-LOT.
        P_QMIC = LV_QM.
        P_VAL  = GT_JRRES-VAL.
        P_CNT  = 1.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDLOOP.
ENDFORM.                    "JR_PREV_MIC
""")
# 4. GET_JR_AVG langkah 2
a=s.index("      \" 2) Lot JR sendiri tanpa hasil (26/11/26, QA/Alfa): nilai\n")
b=s.index("  CLEAR GS_JRAVG.\n  GS_JRAVG-INSLOT = P_INSLOT.")
s=s[:a]+"""      " 2) MIC ini tanpa hasil di lot JR sendiri (22/12/26, QA): nilai
      "    dari JR terdekat yang punya hasil MIC ini, maks. 20
      "    sequence sebelumnya (JR_PREV_MIC). Lot tampil, kunci
      "    rata-rata dan ZLOG_COA tetap lot sendiri.
      IF P_CNT = 0.
        DATA: LV_PLOT TYPE QALS-PRUEFLOS,
              LV_PQM  TYPE QPMK-MKMNR.
        PERFORM JR_PREV_MIC USING P_INSLOT P_MIC SPACE
                            CHANGING LV_PLOT LV_PQM P_VAL P_CNT.
      ENDIF.
    ENDIF.
  ENDIF.

"""+s[b:]
open(dst,'w').write(s)
