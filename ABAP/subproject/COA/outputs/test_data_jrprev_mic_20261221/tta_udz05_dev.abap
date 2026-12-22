REPORT zcoa_udz05.
DATA: u TYPE bapi2045ud, r TYPE bapireturn1, k TYPE bapi2045d_il2,
      ur TYPE bapi2045ud_return, q TYPE qals, a TYPE qave,
      s1 TYPE TABLE OF bapi2045ss, s2 TYPE TABLE OF bapi2045us.
SELECT * FROM qals INTO q WHERE ls_vbeln = '0085006321' AND art = 'Z05'.
  CLEAR a.
  SELECT SINGLE * FROM qave INTO a WHERE prueflos = q-prueflos.
  IF a-vcode <> space. WRITE: / 'UD ADA', q-prueflos. CONTINUE. ENDIF.
  CLEAR u. u-insplot = q-prueflos. u-ud_selected_set = '0-UD-DEL'.
  u-ud_plant = 'TTA2'. u-ud_code_group = '0-UD-DEL'. u-ud_code = 'P'.
  u-ud_force_completion = 'X'.
  CALL FUNCTION 'BAPI_INSPLOT_SETUSAGEDECISION'
    EXPORTING number = q-prueflos ud_data = u
    IMPORTING return = r stock_data = k ud_return_data = ur
    TABLES system_status = s1 user_status = s2.
  WRITE: / q-prueflos, r-type, r-id, r-number, r-message(60).
  IF r-type NA 'EA'.
    CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = 'X'.
    WRITE: 'COMMIT'.
  ELSE. CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
  ENDIF.
ENDSELECT.
