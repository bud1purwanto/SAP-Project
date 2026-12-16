*&---------------------------------------------------------------------*
*&  Include           LZSPO1I01
*&---------------------------------------------------------------------*
*---------------------------------------------------------------------*
*       MODULE OKCODE                                                 *
*---------------------------------------------------------------------*
*       ........                                                      *
*---------------------------------------------------------------------*
MODULE OKCODE.
  OK_CODE_SAVE = OK_CODE.
  CLEAR OK_CODE.
  CASE OK_CODE_SAVE.
    WHEN 'CANC'.
      ANTWORT = 'A'.
    WHEN 'YES'.
      ANTWORT = 'J'.
    WHEN 'NO'.
      ANTWORT = 'N'.
    WHEN 'OPT1'.
      ANTWORT = '1'.
    WHEN 'OPT2'.
      ANTWORT = '2'.
    WHEN 'INFO'.
      IF USERDEFINED_F1_ID NE SPACE.
        PERFORM GET_HELP.
        SET SCREEN SY-DYNNR.
        LEAVE SCREEN.
      ELSE.
        ANTWORT = 'A'.
      ENDIF.
    WHEN 'P--'.
      PERFORM PAGING USING    OK_CODE_SAVE
                              TAB_LEN2
                              DYNP_LOOPS
                     CHANGING TEXT_TAB2_INDEX.
      SET SCREEN SY-DYNNR.
      LEAVE SCREEN.
    WHEN 'P-'.
      PERFORM PAGING USING    OK_CODE_SAVE
                              TAB_LEN2
                              DYNP_LOOPS
                     CHANGING TEXT_TAB2_INDEX.
      SET SCREEN SY-DYNNR.
      LEAVE SCREEN.
    WHEN 'P+'.
      PERFORM PAGING USING    OK_CODE_SAVE
                              TAB_LEN2
                              DYNP_LOOPS
                     CHANGING TEXT_TAB2_INDEX.
      SET SCREEN SY-DYNNR.
      LEAVE SCREEN.
    WHEN 'P++'.
      PERFORM PAGING USING    OK_CODE_SAVE
                              TAB_LEN2
                              DYNP_LOOPS
                     CHANGING TEXT_TAB2_INDEX.
      SET SCREEN SY-DYNNR.
      LEAVE SCREEN.
    WHEN OTHERS.
      LEAVE SCREEN.
  ENDCASE.
  SET SCREEN 0.
  LEAVE SCREEN.
ENDMODULE.