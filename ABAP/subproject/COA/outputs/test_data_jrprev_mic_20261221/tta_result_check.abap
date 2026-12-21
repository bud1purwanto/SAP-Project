REPORT zcoa_tta_result_check.
DATA: t TYPE TABLE OF bapi2045d4,
      r TYPE bapiret2, m TYPE TABLE OF bapiret2,
      d TYPE bapi2045d4, x TYPE bapiret2, l TYPE qals-prueflos,
      j TYPE qamv-verwmerkm.
IF sy-sysid = 'TRS'.
  l = '040000018066'. j = 'PSIDTH00'.
ELSEIF sy-sysid = 'TRD'.
  l = '040000020061'. j = 'PSIBTH00'.
ELSE.
  RETURN.
ENDIF.
SELECT SINGLE merknr INTO d-inspchar FROM qamv
  WHERE prueflos = l AND verwmerkm = j.
IF d-inspchar IS INITIAL. RETURN. ENDIF.
d-insplot = l. d-inspoper = '0010'. d-inspsample = '000001'.
d-res_no = '0001'. d-res_value = '18.0'.
APPEND d TO t.
CALL FUNCTION 'BAPI_INSPOPER_RECORDRESULTS'
  EXPORTING insplot = l inspoper = '0010'
  IMPORTING return = r
  TABLES single_results = t returntable = m.
WRITE: / r-type, r-id, r-number, r-message.
LOOP AT m INTO x.
  WRITE: / x-type, x-id, x-number, x-message.
ENDLOOP.
CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
WRITE: / 'ROLLBACK', l.
