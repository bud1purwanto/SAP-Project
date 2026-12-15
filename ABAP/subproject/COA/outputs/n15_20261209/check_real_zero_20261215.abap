REPORT ztmp_coa_zero_check.
DATA: lt_source TYPE TABLE OF string,
      lt_include TYPE TABLE OF string,
      lv_program TYPE progname,
      lv_error TYPE string,
      lv_line TYPE i.

START-OF-SELECTION.
  APPEND 'PROGRAM ztmp_coa_zero_pool.' TO lt_source.
  APPEND 'DATA: BEGIN OF it_data,' TO lt_source.
  APPEND 'inslot TYPE qals-prueflos,' TO lt_source.
  APPEND 'batch_mic TYPE qamv-verwmerkm,' TO lt_source.
  APPEND 'cmicmit TYPE c LENGTH 17,' TO lt_source.
  APPEND 'lot_st TYPE c, lot_map TYPE c LENGTH 30,' TO lt_source.
  APPEND 'micmin TYPE c LENGTH 17, micmax TYPE c LENGTH 17,'
    TO lt_source.
  APPEND 'END OF it_data.' TO lt_source.
  APPEND 'DATA: BEGIN OF it_detail OCCURS 0,' TO lt_source.
  APPEND 'chk TYPE c, mic TYPE qamv-verwmerkm, type TYPE c,'
    TO lt_source.
  APPEND 'cmicmit TYPE c LENGTH 17, micmin TYPE c LENGTH 17,'
    TO lt_source.
  APPEND 'micmax TYPE c LENGTH 17, raw_micmin TYPE f,'
    TO lt_source.
  APPEND 'raw_micmax TYPE f, lot_st TYPE c, manual TYPE c,'
    TO lt_source.
  APPEND 'lot_map TYPE c LENGTH 30, range_flag TYPE c,'
    TO lt_source.
  APPEND 'END OF it_detail.' TO lt_source.
  APPEND 'DATA gv_lot_msg TYPE string.' TO lt_source.
  APPEND 'FORM run.' TO lt_source.
  APPEND 'DATA: lv_empty TYPE c, lv_range TYPE c,'
    TO lt_source.
  APPEND 'lv_lower TYPE qamv-toleranzun,'
    TO lt_source.
  APPEND 'lv_upper TYPE qamv-toleranzob,'
    TO lt_source.
  APPEND 'lv_value TYPE qamr-mittelwert,'
    TO lt_source.
  APPEND 'lv_count TYPE qamr-anzwertg.' TO lt_source.
  APPEND 'SELECT SINGLE v~toleranzun v~toleranzob' TO lt_source.
  APPEND 'r~mittelwert r~anzwertg' TO lt_source.
  APPEND 'INTO (lv_lower,lv_upper,lv_value,lv_count)' TO lt_source.
  APPEND 'FROM qamv AS v INNER JOIN qamr AS r' TO lt_source.
  APPEND 'ON v~prueflos = r~prueflos' TO lt_source.
  APPEND 'AND v~vorglfnr = r~vorglfnr' TO lt_source.
  APPEND 'AND v~merknr = r~merknr' TO lt_source.
  APPEND 'WHERE v~prueflos = ''040000002323''' TO lt_source.
  APPEND 'AND v~vorglfnr = ''00000001''' TO lt_source.
  APPEND 'AND v~merknr = ''0090''' TO lt_source.
  APPEND 'AND v~verwmerkm = ''PCADSHTD''.' TO lt_source.
  APPEND 'IF sy-subrc <> 0 OR lv_value <> 0 OR lv_count = 0.'
    TO lt_source.
  APPEND 'WRITE / ''Recorded zero not confirmed''.' TO lt_source.
  APPEND 'RETURN.' TO lt_source.
  APPEND 'ENDIF.' TO lt_source.
  APPEND 'it_data-inslot = ''040000002323''.' TO lt_source.
  APPEND 'it_data-batch_mic = ''PCADSHTD''.' TO lt_source.
  APPEND 'it_data-cmicmit = ''0''.' TO lt_source.
  APPEND 'PERFORM set_lot_status CHANGING it_data.' TO lt_source.
  APPEND 'it_detail-chk = ''X''.' TO lt_source.
  APPEND 'it_detail-mic = it_data-batch_mic.' TO lt_source.
  APPEND 'it_detail-type = ''X''.' TO lt_source.
  APPEND 'it_detail-cmicmit = ''0.00''.' TO lt_source.
  APPEND 'WRITE lv_lower TO it_detail-micmin' TO lt_source.
  APPEND 'EXPONENT 0 DECIMALS 2.' TO lt_source.
  APPEND 'WRITE lv_upper TO it_detail-micmax' TO lt_source.
  APPEND 'EXPONENT 0 DECIMALS 2.' TO lt_source.
  APPEND 'CONDENSE: it_detail-micmin, it_detail-micmax.'
    TO lt_source.
  APPEND 'it_detail-raw_micmin = lv_lower.' TO lt_source.
  APPEND 'it_detail-raw_micmax = lv_upper.' TO lt_source.
  APPEND 'it_detail-lot_st = it_data-lot_st.' TO lt_source.
  APPEND 'APPEND it_detail.' TO lt_source.
  APPEND 'PERFORM check_detail_print' TO lt_source.
  APPEND 'CHANGING lv_empty lv_range.' TO lt_source.
  APPEND 'WRITE: / it_data-inslot, it_detail-mic, lv_count,'
    TO lt_source.
  APPEND 'it_detail-cmicmit, it_detail-micmin, it_detail-micmax.'
    TO lt_source.
  APPEND 'IF it_data-lot_st IS INITIAL AND lv_empty IS INITIAL'
    TO lt_source.
  APPEND 'AND lv_range IS INITIAL AND gv_lot_msg IS INITIAL.'
    TO lt_source.
  APPEND 'WRITE / ''ITEM15_ON: PASS''.' TO lt_source.
  APPEND 'ELSE.' TO lt_source.
  APPEND 'WRITE: / ''ITEM15_ON: BLOCKED'', it_data-lot_st,'
    TO lt_source.
  APPEND 'lv_empty, lv_range, gv_lot_msg.' TO lt_source.
  APPEND 'ENDIF.' TO lt_source.
  APPEND 'CLEAR it_detail-lot_st.' TO lt_source.
  APPEND 'MODIFY it_detail INDEX 1 TRANSPORTING lot_st.'
    TO lt_source.
  APPEND 'PERFORM check_detail_print' TO lt_source.
  APPEND 'CHANGING lv_empty lv_range.' TO lt_source.
  APPEND 'IF lv_empty IS INITIAL AND lv_range IS INITIAL'
    TO lt_source.
  APPEND 'AND gv_lot_msg IS INITIAL.' TO lt_source.
  APPEND 'WRITE / ''ITEM15_OFF: PASS''.' TO lt_source.
  APPEND 'ELSE.' TO lt_source.
  APPEND 'WRITE: / ''ITEM15_OFF: BLOCKED'','
    TO lt_source.
  APPEND 'lv_empty, lv_range, gv_lot_msg.' TO lt_source.
  APPEND 'ENDIF.' TO lt_source.
  APPEND 'ENDFORM.' TO lt_source.

  READ REPORT 'ZQMI_COA_F01' INTO lt_include.
  APPEND LINES OF lt_include FROM 7976 TO 8001 TO lt_source.
  READ REPORT 'ZQMI_COA_F02' INTO lt_include.
  APPEND LINES OF lt_include FROM 353 TO 383 TO lt_source.
  APPEND LINES OF lt_include FROM 1240 TO 1308 TO lt_source.
  APPEND LINES OF lt_include FROM 1395 TO 1405 TO lt_source.
  GENERATE SUBROUTINE POOL lt_source NAME lv_program
    MESSAGE lv_error LINE lv_line.
  IF sy-subrc <> 0.
    WRITE: / 'GENERR', lv_line, lv_error.
    RETURN.
  ENDIF.
  PERFORM run IN PROGRAM (lv_program).
