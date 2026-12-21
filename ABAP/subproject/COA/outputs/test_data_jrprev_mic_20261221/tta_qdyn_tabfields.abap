REPORT zcoa_qdyn_read.
DATA fields TYPE dyfatc_tab.
DATA flow TYPE TABLE OF rpy_dyflow.
DATA r TYPE rpy_dyflow.
DATA x TYPE dd03l.
DATA n TYPE d020s-dnum.
FIELD-SYMBOLS <s> TYPE any.
FIELD-SYMBOLS <f> TYPE any.
n = '0200'.
CALL FUNCTION 'RPY_DYNPRO_READ'
  EXPORTING progname = 'SAPMQEVA' dynnr = n
  TABLES flow_logic = flow fields_to_containers = fields
  EXCEPTIONS OTHERS = 1.
WRITE: / sy-subrc.
LOOP AT flow INTO r. WRITE: / r. ENDLOOP.
LOOP AT fields ASSIGNING <s>.
  ASSIGN COMPONENT 'NAME' OF STRUCTURE <s> TO <f>.
  IF sy-subrc <> 0 OR <f> <> 'TAB_UD_DATA_STOCK'. CONTINUE. ENDIF.
  DO.
    ASSIGN COMPONENT sy-index OF STRUCTURE <s> TO <f>.
    IF sy-subrc <> 0. EXIT. ENDIF.
    WRITE: / sy-index, <f>.
  ENDDO.
ENDLOOP.
