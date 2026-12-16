*&---------------------------------------------------------------------*
*&  Include           LZSPO1F02
*&---------------------------------------------------------------------*
*015i+
*&---------------------------------------------------------------------*
*&      Form  replace_parameters
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_L_PARAMETER  text
*      <--P_FRAGETEXT  text
*----------------------------------------------------------------------*
FORM REPLACE_PARAMETERS  TABLES   IT_PARAMETER STRUCTURE SPAR
                         CHANGING CHV_TEXT.

  DATA: LV_PATTERN(14) TYPE C,
        LV_PATTERN_REPLACE(12) TYPE C.

  LOOP AT IT_PARAMETER.

    CONCATENATE '&' IT_PARAMETER-PARAM '&' INTO LV_PATTERN_REPLACE.
    CONCATENATE '*' LV_PATTERN_REPLACE '*' INTO LV_PATTERN.
    WHILE CHV_TEXT CP LV_PATTERN.
      REPLACE LV_PATTERN_REPLACE IN CHV_TEXT WITH IT_PARAMETER-VALUE.
    ENDWHILE.

  ENDLOOP. " at it_parameter

ENDFORM.                    " replace_parameters
*015i-