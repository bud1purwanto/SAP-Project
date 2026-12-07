import re,sys
src=open(sys.argv[1]).read()
n0=src.count('\n')

def rep(old,new,cnt=1):
    global src
    k=src.count(old)
    assert k==cnt,(k,old[:80])
    src=src.replace(old,new)

# A. global caches after GT_MT_LOT declaration
rep("""  DATA: GT_MT_LOT TYPE STANDARD TABLE OF TY_MT_LOT,
        GS_MT_LOT TYPE TY_MT_LOT.
""","""  DATA: GT_MT_LOT TYPE STANDARD TABLE OF TY_MT_LOT,
        GS_MT_LOT TYPE TY_MT_LOT.
* Perf 07/12/2026 (DO PRD 85462027/28, SS multi-level): cache hasil
* ZQM_GET_BATCH_JR_BY_SR / ZQM_GET_BATCH_SR_BY_JR per batch, CABN untuk
* T_CABN (dibaca sekali, diteruskan ke rekursi FM), dan blok rata-rata
* SR sibling GET_MIC per pasangan lot SR Conv. Di-reset tiap GET_DATA.
  TYPES: BEGIN OF TY_JRBYSR,
           CHARG_S TYPE CHARG_D,
           CHARG_J TYPE CHARG_D,
         END OF TY_JRBYSR.
  DATA: GT_JRBYSR TYPE HASHED TABLE OF TY_JRBYSR
          WITH UNIQUE KEY CHARG_S,
        GS_JRBYSR TYPE TY_JRBYSR.
  TYPES: TY_SR_TAB TYPE STANDARD TABLE OF ZQM_GET_BATCH_SR
           WITH DEFAULT KEY.
  TYPES: BEGIN OF TY_SRBYJR,
           CHARGJR TYPE CHARG_D,
           SR      TYPE TY_SR_TAB,
         END OF TY_SRBYJR.
  DATA: GT_SRBYJR TYPE HASHED TABLE OF TY_SRBYJR
          WITH UNIQUE KEY CHARGJR,
        GS_SRBYJR TYPE TY_SRBYJR.
  DATA: GT_SRJR_CABN TYPE STANDARD TABLE OF CABN.
  TYPES: BEGIN OF TY_SRAVG_DONE,
           LOT1 TYPE QALS-PRUEFLOS,
           LOT2 TYPE QALS-PRUEFLOS,
         END OF TY_SRAVG_DONE.
  DATA: GT_SRAVG_DONE TYPE HASHED TABLE OF TY_SRAVG_DONE
          WITH UNIQUE KEY LOT1 LOT2,
        GS_SRAVG_DONE TYPE TY_SRAVG_DONE.
""")

# B. reset caches at GET_DATA phase 3
rep("""  REFRESH GT_LOT_AVG.
  REFRESH GT_AVGKEY.
""","""  REFRESH GT_LOT_AVG.
  REFRESH GT_AVGKEY.
  " Perf 07/12/2026: cache trace JR/SR + rata-rata SR per run
  REFRESH: GT_JRBYSR, GT_SRBYJR, GT_SRAVG_DONE.
""")

# C. GET_MIC: skip SR-sibling average block when same lot pair done
rep("""    DATA: L_ASUM TYPE QAMR-MITTELWERT.
    DATA: L_ACNT TYPE I.
    REFRESH: LT_SRX, LT_SRLOTS, LT_QALL, LT_QU.
""","""    DATA: L_ASUM TYPE QAMR-MITTELWERT.
    DATA: L_ACNT TYPE I.
    REFRESH: LT_SRX, LT_SRLOTS, LT_QALL, LT_QU.
    " Perf 07/12/2026: hasil blok ini hanya bergantung pada
    " LOT_SR_CONV + LOT_SR_CONV2; GT_LOT_AVG dibaca per kunci (baris
    " pertama), jadi pasangan yang sama cukup dihitung sekali.
    DATA: LV_SRAVG_RUN TYPE C LENGTH 1.
    CLEAR LV_SRAVG_RUN.
    GS_SRAVG_DONE-LOT1 = LOT_SR_CONV.
    GS_SRAVG_DONE-LOT2 = LOT_SR_CONV2.
    INSERT GS_SRAVG_DONE INTO TABLE GT_SRAVG_DONE.
    IF SY-SUBRC = 0.
      LV_SRAVG_RUN = 'X'.
    ENDIF.
  ENDIF.
  IF LOT_SR_CONV IS NOT INITIAL AND LV_SRAVG_RUN = 'X'.
""")

# A2. CABN sekali di INITIALIZATION (blok ke-2, setelah deklarasi global)
rep("""INITIALIZATION.
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZNOMORROLL'""","""INITIALIZATION.
  " Perf 07/12/2026: CABN untuk T_CABN ZQM_GET_BATCH_SR_BY_JR, sekali
  " per transaksi (contoh ZQMI_BARRIER_PASS_FAIL).
  SELECT * FROM CABN INTO TABLE GT_SRJR_CABN
    WHERE ATNAM IN ('ZZDERIVATIVEMS', 'ZZPOSITIONMS',
                    'ZZDERIVATIVESS', 'ZZPOSITIONSS',
                    'ZZCRITERIA', 'ZZWIDTH').
  CALL FUNCTION 'CONVERSION_EXIT_ATINN_INPUT'
    EXPORTING
      INPUT  = 'ZZNOMORROLL'""")

# D. replace FM calls with cached wrappers
pat_j=re.compile(r"CALL FUNCTION 'ZQM_GET_BATCH_JR_BY_SR'\n\s*EXPORTING\n\s*CHARG_S = (\S+)\n\s*IMPORTING\n\s*CHARG_J = (\S+?)\.")
k=len(pat_j.findall(src)); assert k==10,k
src=pat_j.sub(lambda m:f"PERFORM CACHED_JR_BY_SR USING {m.group(1)}\n                             CHANGING {m.group(2)}.",src)
pat_s=re.compile(r"CALL FUNCTION 'ZQM_GET_BATCH_SR_BY_JR'\n\s*EXPORTING\n\s*CHARGJR = (\S+)\n\s*TABLES\n\s*T_SR    = (\S+?)\.")
k=len(pat_s.findall(src)); assert k==3,k
src=pat_s.sub(lambda m:f"PERFORM CACHED_SR_BY_JR TABLES {m.group(2)}\n                             USING {m.group(1)}.",src)
assert "CALL FUNCTION 'ZQM_GET_BATCH_" not in src

# E. wrapper forms appended at end
src=src.rstrip('\n')+"""

*&---------------------------------------------------------------------*
*& Perf 07/12/2026: pembungkus cache FM trace JR/SR (LZBARRIER).
*& Semua pemanggil mengosongkan target (CHARG_J / T_SR) sebelum panggil,
*& sehingga hasil cache = hasil panggilan FM langsung.
*&---------------------------------------------------------------------*
FORM CACHED_JR_BY_SR USING    P_CHARG_S TYPE CHARG_D
                     CHANGING P_CHARG_J TYPE CHARG_D.
  DATA: LV_J TYPE CHARG_D.
  READ TABLE GT_JRBYSR INTO GS_JRBYSR
    WITH TABLE KEY CHARG_S = P_CHARG_S.
  IF SY-SUBRC <> 0.
    CLEAR LV_J.
    CALL FUNCTION 'ZQM_GET_BATCH_JR_BY_SR'
      EXPORTING
        CHARG_S = P_CHARG_S
      IMPORTING
        CHARG_J = LV_J.
    CLEAR GS_JRBYSR.
    GS_JRBYSR-CHARG_S = P_CHARG_S.
    GS_JRBYSR-CHARG_J = LV_J.
    INSERT GS_JRBYSR INTO TABLE GT_JRBYSR.
  ENDIF.
  P_CHARG_J = GS_JRBYSR-CHARG_J.
ENDFORM.                    "CACHED_JR_BY_SR

FORM CACHED_SR_BY_JR TABLES PT_SR STRUCTURE ZQM_GET_BATCH_SR
                     USING  P_CHARGJR TYPE CHARG_D.
  DATA: LT_SR TYPE TABLE OF ZQM_GET_BATCH_SR.
  FIELD-SYMBOLS: <LS_C> TYPE TY_SRBYJR.
  READ TABLE GT_SRBYJR ASSIGNING <LS_C>
    WITH TABLE KEY CHARGJR = P_CHARGJR.
  IF SY-SUBRC <> 0.
    " T_CABN = GT_SRJR_CABN (diisi sekali di INITIALIZATION); FM
    " meneruskan T_CABN ke rekursi SS sehingga tidak SELECT CABN lagi.
    REFRESH LT_SR.
    CALL FUNCTION 'ZQM_GET_BATCH_SR_BY_JR'
      EXPORTING
        CHARGJR = P_CHARGJR
      TABLES
        T_SR    = LT_SR
        T_CABN  = GT_SRJR_CABN.
    CLEAR GS_SRBYJR.
    GS_SRBYJR-CHARGJR = P_CHARGJR.
    GS_SRBYJR-SR      = LT_SR.
    INSERT GS_SRBYJR INTO TABLE GT_SRBYJR ASSIGNING <LS_C>.
  ENDIF.
  APPEND LINES OF <LS_C>-SR TO PT_SR.
ENDFORM.                    "CACHED_SR_BY_JR
"""
open(sys.argv[2],'w').write(src)
print('lines',n0,'->',src.count('\n'))
