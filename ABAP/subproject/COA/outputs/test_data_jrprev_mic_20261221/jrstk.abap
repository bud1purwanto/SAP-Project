REPORT zcoa_jr_stk.
DATA: lt TYPE STANDARD TABLE OF mchb, ls TYPE mchb, s TYPE string.
START-OF-SELECTION.
  SELECT * INTO TABLE lt FROM mchb WHERE clabs > 0
    AND ( matnr = 'JRAH6I' OR matnr = 'JRAH5I' OR matnr = 'JRAH8I'
       OR matnr LIKE 'JRS%' ).
  LOOP AT lt INTO ls.
    s = |{ ls-matnr } { ls-werks } { ls-lgort } { ls-charg } | &&
        |{ ls-clabs }|.
    WRITE / s.
  ENDLOOP.
