# v2: dari source live sandbox-new (v1)
f=open('ZQMI_COA_F01_sandbox-new_live.abap').read(); s=open('ZQMI_COA_ALV_sandbox-new_live.abap').read()
def r(x,a,b):
    assert x.count(a)==1,(x.count(a),a[:90]); return x.replace(a,b)
f=r(f,"""  DATA: GT_BARAVG TYPE TABLE OF TY_BARAVG,
""","""* 23/12/2026: MIC mapping yang tidak ada di lot tahapnya + lot tahap itu
* (kosong = lot tidak ditemukan). Hanya keterangan popup Insp. Lot ZQM003
  TYPES: BEGIN OF TY_NOMIC,
           VBELN TYPE LIPS-VBELN,
           MATNR TYPE LIPS-MATNR,
           MIC   TYPE QAMV-VERWMERKM,
           LOT   TYPE QALS-PRUEFLOS,
         END OF TY_NOMIC.
  DATA: GT_NOMIC TYPE SORTED TABLE OF TY_NOMIC
          WITH UNIQUE KEY VBELN MATNR MIC LOT,
        GS_NOMIC TYPE TY_NOMIC.
  DATA: GT_BARAVG TYPE TABLE OF TY_BARAVG,
""")
f=r(f,"  REFRESH GT_AVGLOT.\n","  REFRESH: GT_AVGLOT, GT_NOMIC.\n")
f=r(f,"*NO15_OFF      PERFORM NOLOT_STATUS USING","""      CLEAR GS_NOMIC.
      GS_NOMIC-VBELN = IT_DATA-VBELN.
      GS_NOMIC-MATNR = IT_DATA-MATNR.
      GS_NOMIC-MIC   = IT_ZMAP-MIC.
      GS_NOMIC-LOT   = LS_MICINS-INS.
      INSERT GS_NOMIC INTO TABLE GT_NOMIC.
*NO15_OFF      PERFORM NOLOT_STATUS USING""")
open('ZQMI_COA_F01_v2.abap','w').write(f)

s=r(s,"""      LS_OUT-USED   = 'Tidak'.
      LS_OUT-REMARK = 'MIC tidak ada di lot tahap mapping'.
""","""      CLEAR LS_OUT-CMICMIT.
      LS_OUT-USED = 'Tidak'.
      PERFORM RPT_LOT_NOMIC USING LS_LOT CHANGING LS_OUT-REMARK.
""")
s=r(s,"""      IF LS_LOT-CMICMIT = '0'.
        LS_OUT-REMARK = 'Belum ada hasil'.
""","""      IF LS_LOT-CMICMIT = '0'.
        CLEAR LS_OUT-CMICMIT.
        LS_OUT-REMARK = 'Belum ada hasil'.
""")
# mapping: MIC lot (lintas material/TTA) tidak ada di mapping -> MIC COA
a=s.index("    CLEAR LV_MAP.\n    IF LV_KUNNR"); b=s.index("    APPEND LS_OUT TO PT_OUT.\n\n    \" Sibling satu JR")
s=s[:a]+"""    " Roll alias: mapping yang dipakai = material COA + MIC COA
    IF LS_LOT-MATNR <> LS_LOT-COA_MAT.
      PERFORM RPT_LOT_MAP USING LS_LOT-COA_MAT LS_LOT-MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
    IF LS_OUT-MAPPING IS INITIAL.
      PERFORM RPT_LOT_MAP USING LS_LOT-MATNR LS_LOT-BATCH_MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
    " MIC lot tidak ada di mapping (TTA/lintas material) -> MIC COA
    IF LS_OUT-MAPPING IS INITIAL AND LS_LOT-MIC <> LS_LOT-BATCH_MIC.
      PERFORM RPT_LOT_MAP USING LS_LOT-MATNR LS_LOT-MIC LV_KUNNR
                                LV_CUSON
                          CHANGING LS_OUT-MAPPING LS_OUT-MAPSRC.
    ENDIF.
"""+s[b:]
s=r(s,"        LV_CUSON TYPE C,\n        LV_MAP   TYPE ZMAP_COA-MAPPING.\n  FIELD-SYMBOLS <LS_OUT> TYPE TY_LOTP.","        LV_CUSON TYPE C,\n        LV_IX    TYPE SY-TABIX,\n        LV_NSIB  TYPE I.\n  FIELD-SYMBOLS <LS_OUT> TYPE TY_LOTP.")
s=r(s,"""    APPEND LS_OUT TO PT_OUT.

    " Sibling satu JR di luar DO yang ikut membentuk rata-rata grup
""","""    APPEND LS_OUT TO PT_OUT.
    LV_IX = LINES( PT_OUT ).

    " Sibling satu JR di luar DO yang ikut membentuk rata-rata grup
""")
s=r(s,"        LOOP AT LT_SIB.\n","        CLEAR LV_NSIB.\n        LOOP AT LT_SIB.\n")
s=r(s,"""          CHECK LV_OWN IS NOT INITIAL.
          READ TABLE LT_LOT INTO LS_GRP
""","""          CHECK LV_OWN IS NOT INITIAL.
          LV_NSIB = LV_NSIB + 1.
          READ TABLE LT_LOT INTO LS_GRP
""")
s=r(s,"""            CONTINUE.
          ENDIF.
          CLEAR LS_SIB.
""","""            CONTINUE.
          ENDIF.
          " Sudah tampil sebagai sibling grup lain: tambah keterangan
          READ TABLE PT_OUT TRANSPORTING NO FIELDS
            WITH KEY INSLOT = LT_SIB-LOT.
          IF SY-SUBRC = 0.
            LS_ALSO-LOT = LT_SIB-LOT.
            LS_ALSO-KEY = LV_KEY.
            APPEND LS_ALSO TO LT_ALSO.
            CONTINUE.
          ENDIF.
          CLEAR LS_SIB.
""")
s=r(s,"""            INTO LS_SIB-REMARK SEPARATED BY SPACE.
          APPEND LS_SIB TO PT_OUT.
        ENDLOOP.
""","""            INTO LS_SIB-REMARK SEPARATED BY SPACE.
          LS_SIB-MAPPING = LS_OUT-MAPPING.
          LS_SIB-MAPSRC  = LS_OUT-MAPSRC.
          APPEND LS_SIB TO PT_OUT.
        ENDLOOP.
        " Lot wakil = lot terkecil grup: tetap jelaskan nilai grup
        READ TABLE PT_OUT ASSIGNING <LS_OUT> INDEX LV_IX.
        IF LV_NSIB > 1 OR
           ( LV_NSIB = 1 AND <LS_OUT>-OWNVAL IS INITIAL ).
          <LS_OUT>-REMARK = 'Nilai = rata-rata SR sibling satu JR'.
        ENDIF.
""")
k='ENDFORM.                    "RPT_LOT_BUILD\n'
s=r(s,k,k+"""
*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_NOMIC
*&---------------------------------------------------------------------*
*       Baris tanpa Insp. Lot: lot tahap mapping tidak ditemukan, atau
*       lotnya ada tetapi MIC-nya tidak ada (sebut lotnya)
*----------------------------------------------------------------------*
FORM RPT_LOT_NOMIC USING    PS_LOT   TYPE TY_AVGLOT
                   CHANGING P_REMARK TYPE C.
  DATA: LS_NM    TYPE TY_NOMIC,
        LV_N     TYPE I,
        LV_BLANK TYPE C LENGTH 1,
        LV_LOT   TYPE C LENGTH 12,
        LV_CNT   TYPE C LENGTH 5.
  LOOP AT GT_NOMIC INTO LS_NM WHERE VBELN = PS_LOT-VBELN
                                AND MATNR = PS_LOT-MATNR
                                AND MIC   = PS_LOT-BATCH_MIC.
    IF LS_NM-LOT IS INITIAL.
      LV_BLANK = 'X'.
    ELSE.
      LV_N = LV_N + 1.
      IF LV_N = 1.
        LV_LOT = LS_NM-LOT.
        SHIFT LV_LOT LEFT DELETING LEADING '0'.
      ENDIF.
    ENDIF.
  ENDLOOP.
  IF LV_N = 0.
    IF LV_BLANK = 'X'.
      P_REMARK = 'Lot tahap mapping tidak ditemukan'.
    ELSE.
      P_REMARK = 'MIC tidak ada di lot tahap mapping'.
    ENDIF.
    RETURN.
  ENDIF.
  CONCATENATE 'MIC tidak ada di lot' LV_LOT INTO P_REMARK
    SEPARATED BY SPACE.
  IF LV_N > 1.
    LV_N = LV_N - 1.
    WRITE LV_N TO LV_CNT LEFT-JUSTIFIED NO-GROUPING.
    CONCATENATE P_REMARK 'dan' LV_CNT 'lot lain' INTO P_REMARK
      SEPARATED BY SPACE.
  ENDIF.
  IF LV_BLANK = 'X'.
    CONCATENATE P_REMARK ', sebagian roll tanpa lot' INTO P_REMARK.
  ENDIF.
ENDFORM.                    "RPT_LOT_NOMIC

*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_MAP
*&---------------------------------------------------------------------*
*       Mapping tahap 1 MIC: customer dulu, tanpa itu umum
*----------------------------------------------------------------------*
FORM RPT_LOT_MAP USING    P_MATNR TYPE LIPS-MATNR
                          P_MIC   TYPE QAMV-VERWMERKM
                          P_KUNNR TYPE LIKP-KUNAG
                          P_CUSON TYPE C
                 CHANGING P_MAP   TYPE ZMAP_COA-MAPPING
                          P_SRC   TYPE C.
  CLEAR: P_MAP, P_SRC.
  IF P_KUNNR IS NOT INITIAL.
    SELECT SINGLE MAPPING INTO P_MAP FROM ZMAP_COA
      WHERE MATNR    = P_MATNR
        AND MIC      = P_MIC
        AND KUNNR    = P_KUNNR
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      P_SRC = 'Customer'.
      RETURN.
    ENDIF.
  ENDIF.
  IF P_CUSON IS INITIAL.
    SELECT SINGLE MAPPING INTO P_MAP FROM ZMAP_COA
      WHERE MATNR    = P_MATNR
        AND MIC      = P_MIC
        AND KUNNR    = ' '
        AND DELETION NE 'X'.
    IF SY-SUBRC = 0.
      P_SRC = 'Umum'.
    ENDIF.
  ENDIF.
ENDFORM.                    "RPT_LOT_MAP
""")
s=r(s,"  LOOP AT LT_ALSO INTO LS_ALSO.\n","  SORT LT_ALSO BY LOT KEY.\n  DELETE ADJACENT DUPLICATES FROM LT_ALSO.\n  LOOP AT LT_ALSO INTO LS_ALSO.\n")
s=r(s,"         REMARK  TYPE C LENGTH 90,","         REMARK  TYPE C LENGTH 120,")
open('ZQMI_COA_ALV_v2.abap','w').write(s)
