f=open('ZQMI_COA_F01_sandbox-new_orig.abap').read()
def r(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:80]); return s.replace(a,b)
f=r(f,"""           VAL    TYPE QAMR-MITTELWERT,
           CNT    TYPE I,
         END OF TY_JRAVG.""","""           VAL    TYPE QAMR-MITTELWERT,
           CNT    TYPE I,
           REFLOT TYPE QALS-PRUEFLOS,  " lot JR sebelumnya (popup)
         END OF TY_JRAVG.""")
f=r(f,"""         END OF TY_BARAVG.
""","""         END OF TY_BARAVG.
* 23/12/2026: lot sumber nilai barrier per DO (popup Insp. Lot ZQM003)
  TYPES: BEGIN OF TY_BARLOT,
           VBELN TYPE LIPS-VBELN,
           MIC   TYPE QAMV-VERWMERKM,
           LOT   TYPE QALS-PRUEFLOS,
           VAL   TYPE QAMR-MITTELWERT,
         END OF TY_BARLOT.
  DATA: GT_BARLOT TYPE STANDARD TABLE OF TY_BARLOT,
        GS_BARLOT TYPE TY_BARLOT.
""")
f=r(f,"""  GS_JRAVG-CNT = P_CNT.
  APPEND GS_JRAVG""","""  GS_JRAVG-CNT = P_CNT.
  GS_JRAVG-REFLOT = LV_PLOT.
  APPEND GS_JRAVG""")
f=r(f,"""        L_SUM = L_SUM + L_MW.
        P_CNT = P_CNT + 1.
      ENDIF.
    ENDIF.
  ENDLOOP.
""","""        L_SUM = L_SUM + L_MW.
        P_CNT = P_CNT + 1.
        CLEAR GS_BARLOT.
        GS_BARLOT-VBELN = P_VBELN.
        GS_BARLOT-MIC   = P_MIC.
        GS_BARLOT-LOT   = LT_LOT-LOT.
        GS_BARLOT-VAL   = L_MW.
        APPEND GS_BARLOT TO GT_BARLOT.
      ENDIF.
    ENDIF.
  ENDLOOP.
""")
# sibling SR -> form bersama
a=f.index("    CLEAR LV_C0.\n    SELECT SINGLE CHARG INTO LV_C0"); b=f.index("    LOOP AT LT_SRLOTS.\n      SELECT * APPENDING")
blk=f[a:b]
f=f[:a]+"""    PERFORM SR_SIBLING_LOTS TABLES LT_SRLOTS
                            USING LOT_SR_CONV LOT_SR_CONV2.
"""+f[b:]
f=r(f,"""    DATA: LV_C0 TYPE CHARG_D.
    DATA: LV_SR0 TYPE CHARG_D.
    DATA: LV_JRC TYPE CHARG_D.
    DATA: LV_NEWB TYPE CHARG_D.
    DATA: LV_TLOT TYPE QALS-PRUEFLOS.
    DATA: LT_SRX TYPE TABLE OF ZQM_GET_BATCH_SR
            WITH HEADER LINE.
""","")
f=r(f,"    REFRESH: LT_SRX, LT_SRLOTS, LT_QALL, LT_QU.","    REFRESH: LT_SRLOTS, LT_QALL, LT_QU.")
body='\n'.join(l[2:] if l.startswith('    ') else l for l in blk.split('\n')).replace('LOT_SR_CONV2','P_LOT2').replace('LOT_SR_CONV','P_LOT1').replace('LT_SRLOTS','PT_LOTS')
form="""*&---------------------------------------------------------------------*
*&      Form  SR_SIBLING_LOTS
*&---------------------------------------------------------------------*
* Semua lot SR (Z04) satu JR dengan P_LOT1, termasuk P_LOT1/P_LOT2.
* 23/12/2026: dipindah dari GET_MIC supaya popup Insp. Lot ZQM003 memakai
* daftar sibling yang sama dengan perhitungan rata-rata.
*----------------------------------------------------------------------*
FORM SR_SIBLING_LOTS TABLES PT_LOTS STRUCTURE GS_SIBLOT
                     USING  P_LOT1 TYPE QALS-PRUEFLOS
                            P_LOT2 TYPE QALS-PRUEFLOS.
  DATA: LV_C0   TYPE CHARG_D,
        LV_SR0  TYPE CHARG_D,
        LV_JRC  TYPE CHARG_D,
        LV_NEWB TYPE CHARG_D,
        LV_TLOT TYPE QALS-PRUEFLOS,
        LT_SRX  TYPE TABLE OF ZQM_GET_BATCH_SR WITH HEADER LINE.

  REFRESH PT_LOTS.
"""+body.rstrip()+"""
ENDFORM.                    "SR_SIBLING_LOTS
"""
f=r(f,"  DATA: LOT_SR_CONV2 TYPE QALS-PRUEFLOS.\n","""  DATA: LOT_SR_CONV2 TYPE QALS-PRUEFLOS.
  DATA: BEGIN OF GS_SIBLOT,
          LOT TYPE QALS-PRUEFLOS,
        END OF GS_SIBLOT.
""")
k='ENDFORM.                    "GET_AVG_KEY\n'; f=r(f,k,k+form)
open('ZQMI_COA_F01_sandbox-new_patch.abap','w').write(f)

s=open('ZQMI_COA_ALV_sandbox-new_orig.abap').read()
i=s.index("*&---------------------------------------------------------------------*\n*&      Form  RPT_SHOW_LOT\n"); e='ENDFORM.                    "RPT_SHOW_LOT\n'; j=s.index(e)+len(e)
o=s[i:j]
def cut(x,a,b): p=x.index(a); return x[p:x.index(b,p)]
mapblk=cut(o,"    CLEAR LV_MAP.\n","    APPEND LS_OUT TO LT_OUT.")
tail=o[o.index("  DEFINE ADD_LFCAT."):]
tail=r(tail,"  ADD_LFCAT 'CMICMIT' 'Value'.\n","  ADD_LFCAT 'OWNVAL'  'Hasil Lot'.\n  ADD_LFCAT 'CMICMIT' 'Value'.\n")
new="""*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_BUILD
*&---------------------------------------------------------------------*
*       Isi popup Insp. Lot: semua lot penyusun Value MIC (DO + material
*       COA + MIC) + mapping tahap ZMAP_COA.
*       23/12/2026: isi mengikuti sumber nilai sebenarnya
*       - Hasil Lot = hasil asli lot itu sendiri
*       - Barrier (MVTR/OTR): Value per lot = cycle terakhir, Ya hanya
*         utk lot yang punya hasil
*       - SR Converting: sibling di luar DO ikut ditampilkan
*       - JR tanpa hasil: sebut lot JR sebelumnya sumber nilainya
*----------------------------------------------------------------------*
TYPES: BEGIN OF TY_LOTP,
         INSLOT  TYPE QALS-PRUEFLOS,
         ART     TYPE QALS-ART,
         LMATNR  TYPE QALS-MATNR,
         LCHARG  TYPE QALS-CHARG,
         CHARG   TYPE LIPS-CHARG,
         NROLL   TYPE I,
         OWNVAL  TYPE C LENGTH 20,
         CMICMIT TYPE C LENGTH 20,
         USED    TYPE C LENGTH 10,
         REMARK  TYPE C LENGTH 90,
         MAPPING TYPE ZMAP_COA-MAPPING,
         MAPSRC  TYPE C LENGTH 20,
       END OF TY_LOTP,
       TT_LOTP TYPE STANDARD TABLE OF TY_LOTP WITH DEFAULT KEY.

FORM RPT_LOT_BUILD USING    PS_ALVR TYPE TY_ALVR
                   CHANGING PT_OUT  TYPE TT_LOTP.
  TYPES: BEGIN OF TY_QL,
           PRUEFLOS TYPE QALS-PRUEFLOS,
           ART      TYPE QALS-ART,
           MATNR    TYPE QALS-MATNR,
           CHARG    TYPE QALS-CHARG,
         END OF TY_QL.
  TYPES: BEGIN OF TY_ALSO,
           LOT TYPE QALS-PRUEFLOS,
           KEY TYPE C LENGTH 12,
         END OF TY_ALSO.
  DATA: LS_OUT   TYPE TY_LOTP,
        LS_SIB   TYPE TY_LOTP,
        LT_LOT   TYPE STANDARD TABLE OF TY_AVGLOT,
        LS_LOT   TYPE TY_AVGLOT,
        LS_GRP   TYPE TY_AVGLOT,
        LT_BMIC  TYPE STANDARD TABLE OF QAMV-VERWMERKM,
        LV_BMIC  TYPE QAMV-VERWMERKM,
        LS_JR    TYPE TY_JRAVG,
        LS_BAR   TYPE TY_BARLOT,
        LT_ALSO  TYPE STANDARD TABLE OF TY_ALSO,
        LS_ALSO  TYPE TY_ALSO,
        LS_DONE  TYPE TY_SRAVG_DONE,
        LT_SIB   LIKE STANDARD TABLE OF GS_SIBLOT WITH HEADER LINE,
        LT_QL    TYPE HASHED TABLE OF TY_QL WITH UNIQUE KEY PRUEFLOS,
        LS_QL    TYPE TY_QL,
        LV_KIND  TYPE C LENGTH 1,          " J / B / S
        LV_MK    TYPE QAMV-MERKNR,
        LV_OWN   TYPE C LENGTH 20,
        LV_CODE  TYPE C LENGTH 1,
        LV_KEY   TYPE C LENGTH 12,
        LV_KUNNR TYPE LIKP-KUNAG,
        LV_CUSON TYPE C,
        LV_MAP   TYPE ZMAP_COA-MAPPING.
  FIELD-SYMBOLS <LS_OUT> TYPE TY_LOTP.

  REFRESH PT_OUT.
  LOOP AT GT_AVGLOT INTO LS_LOT WHERE VBELN   = PS_ALVR-VBELN
                                  AND COA_MAT = PS_ALVR-COA_MAT
                                  AND MIC     = PS_ALVR-MIC.
    APPEND LS_LOT TO LT_LOT.
  ENDLOOP.
  CHECK LT_LOT IS NOT INITIAL.

  SELECT SINGLE KUNAG INTO LV_KUNNR FROM LIKP
    WHERE VBELN = PS_ALVR-VBELN.
  READ TABLE LT_LOT INTO LS_LOT INDEX 1.
  PERFORM CUS_MAP_ON USING LS_LOT-MATNR LV_KUNNR CHANGING LV_CUSON.

  LOOP AT LT_LOT INTO LS_LOT.
    CLEAR LS_OUT.
    LS_OUT-INSLOT  = LS_LOT-INSLOT.
    LS_OUT-CHARG   = LS_LOT-CHARG.
    LS_OUT-NROLL   = LS_LOT-NROLL.
    LS_OUT-CMICMIT = LS_LOT-CMICMIT.

    " Sumber nilai: J = lot JR, B = barrier per DO, S = lot SR/lain
    LV_KIND = 'S'.
    CLEAR LS_JR.
    READ TABLE GT_JRAVG INTO LS_JR WITH KEY INSLOT = LS_LOT-INSLOT
                                            MIC    = LS_LOT-BATCH_MIC.
    IF SY-SUBRC = 0 AND LS_JR-ISJR = 'X'.
      LV_KIND = 'J'.
    ELSE.
      READ TABLE GT_BARLOT TRANSPORTING NO FIELDS
        WITH KEY VBELN = LS_LOT-VBELN MIC = LS_LOT-BATCH_MIC.
      IF SY-SUBRC = 0.
        LV_KIND = 'B'.
      ENDIF.
    ENDIF.

    CLEAR: LV_MK, LV_OWN, LV_CODE.
    IF LS_LOT-INSLOT IS NOT INITIAL AND LV_KIND <> 'B'.
      SELECT SINGLE MERKNR INTO LV_MK FROM QAMV
        WHERE PRUEFLOS  = LS_LOT-INSLOT
          AND VERWMERKM = LS_LOT-BATCH_MIC.
      PERFORM RPT_LOT_OWN USING LS_LOT-INSLOT LV_MK
                          CHANGING LV_OWN LV_CODE.
      LS_OUT-OWNVAL = LV_OWN.
    ENDIF.

    IF LS_LOT-INSLOT IS INITIAL.
      LS_OUT-USED   = 'Tidak'.
      LS_OUT-REMARK = 'MIC tidak ada di lot tahap mapping'.
    ELSEIF LV_KIND = 'B'.
      READ TABLE GT_BARLOT INTO LS_BAR
        WITH KEY VBELN = LS_LOT-VBELN MIC = LS_LOT-BATCH_MIC
                 LOT   = LS_LOT-INSLOT.
      IF SY-SUBRC = 0.
        PERFORM RPT_FMT_OWN USING LS_BAR-VAL SPACE
                            CHANGING LS_OUT-OWNVAL.
        LS_OUT-CMICMIT = LS_OUT-OWNVAL.
        LS_OUT-USED    = 'Ya'.
        LS_OUT-REMARK  = 'Hasil cycle terakhir'.
      ELSE.
        CLEAR LS_OUT-CMICMIT.
        LS_OUT-USED   = 'Tidak'.
        LS_OUT-REMARK = 'Belum ada hasil barrier'.
      ENDIF.
    ELSEIF LS_LOT-USED = 'X'.
      LS_OUT-USED = 'Ya'.
      IF LS_JR-REFLOT IS NOT INITIAL.
        LV_KEY = LS_JR-REFLOT.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CONCATENATE 'Nilai dari lot JR sebelumnya' LV_KEY
          INTO LS_OUT-REMARK SEPARATED BY SPACE.
      ELSEIF LS_LOT-KEYLOT IS NOT INITIAL AND
             LS_LOT-KEYLOT <> LS_LOT-INSLOT.
        LS_OUT-REMARK = 'Nilai = rata-rata SR sibling satu JR'.
      ENDIF.
    ELSE.
      LS_OUT-USED = 'Tidak'.
      IF LS_LOT-CMICMIT = '0'.
        LS_OUT-REMARK = 'Belum ada hasil'.
      ELSE.
        " lot yang benar-benar dihitung untuk grup JR yang sama
        LV_KEY = LS_LOT-KEYLOT.
        LOOP AT LT_LOT INTO LS_GRP WHERE KEYLOT = LS_LOT-KEYLOT
                                     AND USED   = 'X'.
          LV_KEY = LS_GRP-INSLOT.
          EXIT.
        ENDLOOP.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        CONCATENATE 'Satu grup JR, sudah dihitung lewat lot' LV_KEY
          INTO LS_OUT-REMARK SEPARATED BY SPACE.
      ENDIF.
    ENDIF.

"""+mapblk+"""    APPEND LS_OUT TO PT_OUT.

    " Sibling satu JR di luar DO yang ikut membentuk rata-rata grup
    IF LV_KIND = 'S' AND LS_LOT-USED = 'X' AND LV_CODE IS INITIAL
       AND LV_MK IS NOT INITIAL.
      READ TABLE GT_LOT_AVG TRANSPORTING NO FIELDS
        WITH KEY INSLOT = LS_LOT-INSLOT MERKNR = LV_MK.
      IF SY-SUBRC = 0.
        CLEAR LS_DONE.
        LOOP AT GT_SRAVG_DONE INTO LS_DONE
          WHERE LOT1 = LS_LOT-INSLOT.
          EXIT.
        ENDLOOP.
        PERFORM SR_SIBLING_LOTS TABLES LT_SIB
                                USING LS_LOT-INSLOT LS_DONE-LOT2.
        LV_KEY = LS_LOT-INSLOT.
        SHIFT LV_KEY LEFT DELETING LEADING '0'.
        LOOP AT LT_SIB.
          PERFORM RPT_LOT_OWN USING LT_SIB-LOT LV_MK
                              CHANGING LV_OWN LV_CODE.
          CHECK LV_OWN IS NOT INITIAL.
          READ TABLE LT_LOT INTO LS_GRP
            WITH KEY INSLOT = LT_SIB-LOT.
          IF SY-SUBRC = 0.
            " Roll DO ini, dihitung juga di grup JR lain
            IF LS_GRP-KEYLOT <> LS_LOT-KEYLOT.
              LS_ALSO-LOT = LT_SIB-LOT.
              LS_ALSO-KEY = LV_KEY.
              APPEND LS_ALSO TO LT_ALSO.
            ENDIF.
            CONTINUE.
          ENDIF.
          CLEAR LS_SIB.
          LS_SIB-INSLOT  = LT_SIB-LOT.
          LS_SIB-OWNVAL  = LV_OWN.
          LS_SIB-CMICMIT = LS_OUT-CMICMIT.
          LS_SIB-USED    = 'Sibling'.
          CONCATENATE 'Di luar DO, masuk rata-rata grup JR lot' LV_KEY
            INTO LS_SIB-REMARK SEPARATED BY SPACE.
          APPEND LS_SIB TO PT_OUT.
        ENDLOOP.
      ENDIF.
    ENDIF.
    " MIC barrier yang dipakai baris ini
    IF LV_KIND = 'B'.
      LV_BMIC = LS_LOT-BATCH_MIC.
      COLLECT LV_BMIC INTO LT_BMIC.
    ENDIF.
  ENDLOOP.

  LOOP AT LT_ALSO INTO LS_ALSO.
    READ TABLE PT_OUT ASSIGNING <LS_OUT>
      WITH KEY INSLOT = LS_ALSO-LOT.
    CHECK SY-SUBRC = 0.
    IF <LS_OUT>-REMARK IS NOT INITIAL.
      CONCATENATE <LS_OUT>-REMARK ',' INTO <LS_OUT>-REMARK.
    ENDIF.
    CONCATENATE <LS_OUT>-REMARK 'juga grup lot' LS_ALSO-KEY
      INTO <LS_OUT>-REMARK SEPARATED BY SPACE.
    SHIFT <LS_OUT>-REMARK LEFT DELETING LEADING SPACE.
  ENDLOOP.

  " Barrier dirata-rata per DO: lot sumber di luar baris material ini
  LOOP AT LT_BMIC INTO LV_BMIC.
    LOOP AT GT_BARLOT INTO LS_BAR WHERE VBELN = PS_ALVR-VBELN
                                    AND MIC   = LV_BMIC.
      READ TABLE PT_OUT TRANSPORTING NO FIELDS
        WITH KEY INSLOT = LS_BAR-LOT.
      CHECK SY-SUBRC <> 0.
      CLEAR LS_OUT.
      LS_OUT-INSLOT = LS_BAR-LOT.
      PERFORM RPT_FMT_OWN USING LS_BAR-VAL SPACE
                          CHANGING LS_OUT-OWNVAL.
      LS_OUT-CMICMIT = LS_OUT-OWNVAL.
      LS_OUT-USED    = 'Ya'.
      LS_OUT-REMARK  = 'Hasil cycle terakhir, roll lain di DO ini'.
      APPEND LS_OUT TO PT_OUT.
    ENDLOOP.
  ENDLOOP.

  " Data lot (tipe, material, batch)
  LOOP AT PT_OUT ASSIGNING <LS_OUT> WHERE INSLOT IS NOT INITIAL.
    READ TABLE LT_QL INTO LS_QL
      WITH TABLE KEY PRUEFLOS = <LS_OUT>-INSLOT.
    IF SY-SUBRC <> 0.
      CLEAR LS_QL.
      SELECT SINGLE PRUEFLOS ART MATNR CHARG INTO LS_QL FROM QALS
        WHERE PRUEFLOS = <LS_OUT>-INSLOT.
      LS_QL-PRUEFLOS = <LS_OUT>-INSLOT.
      INSERT LS_QL INTO TABLE LT_QL.
    ENDIF.
    <LS_OUT>-ART    = LS_QL-ART.
    <LS_OUT>-LMATNR = LS_QL-MATNR.
    <LS_OUT>-LCHARG = LS_QL-CHARG.
  ENDLOOP.
  SORT PT_OUT BY USED DESCENDING INSLOT ASCENDING.
ENDFORM.                    "RPT_LOT_BUILD

*&---------------------------------------------------------------------*
*&      Form  RPT_LOT_OWN
*&---------------------------------------------------------------------*
*       Hasil asli 1 lot + MIC dari QAMR; kosong bila belum ada hasil
*----------------------------------------------------------------------*
FORM RPT_LOT_OWN USING    P_LOT  TYPE QALS-PRUEFLOS
                          P_MK   TYPE QAMV-MERKNR
                 CHANGING P_OWN  TYPE C
                          P_CODE TYPE C.
  DATA: LV_CODE1 TYPE QAMR-CODE1,
        LV_MW    TYPE QAMR-MITTELWERT,
        LV_AZ    TYPE QAMR-ANZWERTG.
  CLEAR: P_OWN, P_CODE.
  CHECK P_LOT IS NOT INITIAL AND P_MK IS NOT INITIAL.
  SELECT SINGLE CODE1 MITTELWERT ANZWERTG
    INTO (LV_CODE1, LV_MW, LV_AZ) FROM QAMR
    WHERE PRUEFLOS = P_LOT AND MERKNR = P_MK.
  CHECK SY-SUBRC = 0.
  IF LV_CODE1 IS NOT INITIAL.
    P_OWN  = LV_CODE1.
    P_CODE = 'X'.
  ELSEIF LV_AZ > 0.
    PERFORM RPT_FMT_OWN USING LV_MW 'X' CHANGING P_OWN.
  ENDIF.
ENDFORM.                    "RPT_LOT_OWN

*&---------------------------------------------------------------------*
*&      Form  RPT_FMT_OWN
*&---------------------------------------------------------------------*
*       Tulis hasil 3 desimal; P_TRIM = 'X': nol di belakang dibuang
*----------------------------------------------------------------------*
FORM RPT_FMT_OWN USING    P_VAL  TYPE QAMR-MITTELWERT
                          P_TRIM TYPE C
                 CHANGING P_OUT  TYPE C.
  WRITE P_VAL TO P_OUT EXPONENT 0 DECIMALS 3 LEFT-JUSTIFIED.
  IF P_TRIM = 'X'.
    SHIFT P_OUT RIGHT DELETING TRAILING ' 0'.
    SHIFT P_OUT RIGHT DELETING TRAILING ' .,'.
    SHIFT P_OUT LEFT DELETING LEADING ' '.
  ENDIF.
ENDFORM.                    "RPT_FMT_OWN

*&---------------------------------------------------------------------*
*&      Form  RPT_SHOW_LOT
*&---------------------------------------------------------------------*
*       09/12/2026: popup semua inspection lot penyusun Value MIC
*       (isi dari RPT_LOT_BUILD)
*----------------------------------------------------------------------*
FORM RPT_SHOW_LOT USING PS_ALVR TYPE TY_ALVR.
  DATA: LT_OUT   TYPE TT_LOTP,
        LT_FCAT  TYPE SLIS_T_FIELDCAT_ALV,
        LS_FCAT  TYPE SLIS_FIELDCAT_ALV,
        LS_LAY   TYPE SLIS_LAYOUT_ALV,
        LV_TITLE TYPE LVC_TITLE,
        LV_DO    TYPE C LENGTH 10.

  PERFORM RPT_LOT_BUILD USING PS_ALVR CHANGING LT_OUT.
  IF LT_OUT IS INITIAL.
    MESSAGE 'Tidak ada data lot penyusun untuk baris ini.' TYPE 'S'.
    RETURN.
  ENDIF.

"""+tail
s=s[:i]+new+s[j:]
open('ZQMI_COA_ALV_sandbox-new_patch.abap','w').write(s)
for n in('F01','ALV'):
    for x,l in enumerate(open(f'ZQMI_COA_{n}_sandbox-new_patch.abap'),1): assert len(l.rstrip('\n'))<=255,(n,x)
