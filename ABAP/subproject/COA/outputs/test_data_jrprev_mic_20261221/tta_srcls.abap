REPORT zcoa_srcls.
DATA: lt_n TYPE TABLE OF bapi1003_alloc_values_num WITH HEADER LINE,
      lt_c TYPE TABLE OF bapi1003_alloc_values_char WITH HEADER LINE,
      lt_u TYPE TABLE OF bapi1003_alloc_values_curr WITH HEADER LINE,
      lt_r TYPE TABLE OF bapiret2 WITH HEADER LINE,
      lv_k TYPE bapi1003_key-object, lv_e TYPE c,
      b TYPE mch1, bs TYPE TABLE OF mch1, m TYPE ausp-atwrt,
      p TYPE ausp-atwrt, r TYPE ausp-atwrt, i TYPE i.
DEFINE ch.
  clear lt_c. lt_c-charact = &1.
  lt_c-value_char = &2. lt_c-value_neutral = &2. append lt_c.
END-OF-DEFINITION.
IF sy-host = 'trsteccdev'. m = '096'. ELSE. m = '088'. ENDIF.
SELECT * FROM mch1 INTO TABLE bs WHERE matnr = 'SRCZCI'
  AND licha IN ('E26000981401','E29000981401').
SORT bs BY charg.
LOOP AT bs INTO b.
  i = sy-tabix. IF i = 1. p = '01'. ELSE. p = '02'. ENDIF.
  CONCATENATE 'Z3 CZC' m '982 9K 03' p INTO r SEPARATED BY space.
  REFRESH: lt_c, lt_n, lt_r. CLEAR lv_e.
  lv_k = 'SRCZCI'. lv_k+18(10) = b-charg.
  ch 'ZZCODE' 'CZC'.
  ch 'ZZTYPE' 'ZEM'.
  ch 'ZZINSIDE' 'CO'.
  ch 'ZZOUTSIDE' 'NO'.
  ch 'ZZTREATMENT' 'CONO'.
  ch 'ZZGRADE' '9K'.
  ch 'ZZCRITERIA' '1'.
  ch 'ZZCORE' '3'.
  ch 'ZZDERIVATIVEMS' '03'.
  ch 'ZZPOSITIONMS' p.
  ch 'ZZLABEL' 'TA01'.
  ch 'ZZPACKING' 'SP'.
  ch 'ZZPRODLINE' 'Z3'.
  ch 'ZZPACKINGCODE' 'S6I10000'.
  ch 'ZZMONTHYEAR' m.
  ch 'ZZSEQUENCENBR' '982'.
  ch 'ZZNOMORROLL' r.
  CLEAR lt_n. lt_n-charact = 'ZZLENGTH'.
  lt_n-value_from = 10000. APPEND lt_n.
  CLEAR lt_n. lt_n-charact = 'ZZWIDTH'.
  lt_n-value_from = 2400. APPEND lt_n.
  CALL FUNCTION 'BAPI_OBJCL_CHANGE'
    EXPORTING objectkey = lv_k objecttable = 'MCH1'
              classnum = 'ZZSRBOPET' classtype = '023'
    TABLES allocvaluesnumnew = lt_n allocvaluescharnew = lt_c
           allocvaluescurrnew = lt_u return = lt_r.
  LOOP AT lt_r.
    WRITE: / b-charg, lt_r-type, lt_r-number, lt_r-message(50).
    IF lt_r-type CA 'EA'. lv_e = 'X'. ENDIF.
  ENDLOOP.
  IF lv_e IS INITIAL.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    WRITE: / b-charg, r, 'COMMIT'.
  ELSE.
    CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ENDIF.
ENDLOOP.
