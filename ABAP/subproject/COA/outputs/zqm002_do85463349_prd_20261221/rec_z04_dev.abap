REPORT zcoa_rec_fixture.
DATA: src2 TYPE aufnr, b TYPE charg_d, lot TYPE qals-prueflos,
      op TYPE vornr, plnty TYPE qals-plnty,
      lt_sg TYPE TABLE OF bapi2045d4 WITH HEADER LINE,
      lt_cr TYPE TABLE OF bapi2045d2 WITH HEADER LINE,
      lt_rt TYPE TABLE OF bapiret2 WITH HEADER LINE,
      ls_rt TYPE bapiret2, mk TYPE qamv-merknr, e TYPE c,
      ps TYPE qamv-sollstpumf.
DEFINE addv.
  CLEAR: mk, ps.
  SELECT SINGLE merknr sollstpumf INTO (mk, ps) FROM qamv
    WHERE prueflos = lot AND verwmerkm = &1.
  IF mk IS NOT INITIAL.
    IF ps IS INITIAL. ps = 1. ENDIF.
    CLEAR: lt_cr, lt_sg.
    IF sy-host = 'trsteccdev'.
      lt_sg-insplot = lot. lt_sg-inspoper = op. lt_sg-inspchar = mk.
      lt_sg-res_no = '0001'. lt_sg-res_value = &2.
      lt_sg-insp_date = sy-datum. lt_sg-insp_time = sy-uzeit.
      APPEND lt_sg.
    ENDIF.
    lt_cr-insplot = lot. lt_cr-inspoper = op. lt_cr-inspchar = mk.
    IF sy-host <> 'trsteccdev'.
      lt_cr-mean_value = &2. lt_cr-valid_vals = ps.
    ENDIF.
    lt_cr-closed = 'X'. lt_cr-evaluated = 'X'.
    lt_cr-evaluation = 'A'. APPEND lt_cr.
  ELSE.
    WRITE: / 'MIC tidak ada', &1.
  ENDIF.
END-OF-DEFINITION.
CASE sy-host.
  WHEN 'eccdevlinux'. src2 = 'P29000981403'.
  WHEN 'trsteccdev'. src2 = 'P26000981403'.
  WHEN OTHERS. RETURN.
ENDCASE.
SELECT SINGLE charg INTO b FROM mch1
  WHERE matnr = 'SRAABI' AND licha = src2.
SELECT SINGLE prueflos INTO lot FROM qals
  WHERE charg = b AND art = 'Z04'.
IF lot IS INITIAL. WRITE / 'No lot'. RETURN. ENDIF.
SELECT SINGLE c~vornr INTO op FROM qamv AS a
  INNER JOIN qals AS b ON b~prueflos = a~prueflos
  INNER JOIN afvc AS c ON c~aufpl = b~aufpl
  AND c~aplzl = a~vorglfnr
  WHERE a~prueflos = lot AND a~verwmerkm = 'SAABSTTR'.
IF op IS INITIAL. op = '0010'. ENDIF.
addv 'SAABDTTR' '23'. addv 'SAABSTTR' '39'.
CALL FUNCTION 'BAPI_INSPOPER_RECORDRESULTS'
  EXPORTING insplot = lot inspoper = op
  IMPORTING return = ls_rt
  TABLES char_results = lt_cr single_results = lt_sg
         returntable = lt_rt.
WRITE: / lot, op, 'RET', ls_rt-type, ls_rt-message(80).
IF ls_rt-type CA 'EA'. e = 'X'. ENDIF.
LOOP AT lt_rt.
  WRITE: / lt_rt-type, lt_rt-message(80).
  IF lt_rt-type CA 'EA'. e = 'X'. ENDIF.
ENDLOOP.
IF e IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE / 'COMMIT'.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'. WRITE / 'ROLLBACK'.
ENDIF.
