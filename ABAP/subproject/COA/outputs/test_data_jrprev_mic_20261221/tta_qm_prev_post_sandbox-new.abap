REPORT zcoa_tta_qm_th.
DATA l TYPE qals-prueflos.
DATA q TYPE qals.
DATA c TYPE bapi2045d2.
DATA t TYPE TABLE OF bapi2045d2.
DATA r TYPE bapiret2.
DATA msgs TYPE TABLE OF bapiret2.
DATA err TYPE c.
SELECT SINGLE * FROM qals INTO q WHERE matnr = 'JRCZCI'
  AND charg = '0000411104' AND werk = 'TTA2' AND art = 'Z02'.
IF q-prueflos <> '040000018758'. RETURN. ENDIF.
l = q-prueflos.
c-insplot = l. c-inspoper = '0010'. c-inspchar = '0010'.
c-valid_vals = 1. c-mean_value = '15.00'.
c-minimum = c-mean_value. c-maximum = c-mean_value.
c-original_input = c-mean_value.
c-evaluated = 'X'. c-evaluation = 'A'. c-closed = 'X'.
APPEND c TO t.
c-inspchar = '0020'. c-mean_value = '21.00'.
c-minimum = c-mean_value. c-maximum = c-mean_value.
c-original_input = c-mean_value. APPEND c TO t.
c-inspchar = '0030'. c-mean_value = '23.00'.
c-minimum = c-mean_value. c-maximum = c-mean_value.
c-original_input = c-mean_value. APPEND c TO t.
c-inspchar = '0040'. c-mean_value = '120.00'.
c-minimum = c-mean_value. c-maximum = c-mean_value.
c-original_input = c-mean_value. APPEND c TO t.
c-inspchar = '0050'. c-mean_value = '110.00'.
c-minimum = c-mean_value. c-maximum = c-mean_value.
c-original_input = c-mean_value. APPEND c TO t.
CALL FUNCTION 'BAPI_INSPOPER_RECORDRESULTS'
  EXPORTING insplot = l inspoper = '0010'
  IMPORTING return = r
  TABLES char_results = t returntable = msgs.
WRITE: / r-type, r-id, r-number, r-message.
IF r-type CA 'AEX'. err = 'X'. ENDIF.
LOOP AT msgs INTO r.
  WRITE: / r-type, r-id, r-number, r-message.
  IF r-type CA 'AEX'. err = 'X'. ENDIF.
ENDLOOP.
IF err IS INITIAL.
  CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
  WRITE: / 'COMMIT', l.
ELSE.
  CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
ENDIF.
