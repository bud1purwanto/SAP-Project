*&---------------------------------------------------------------------*
*&  Include           LZSPO1O01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Module  INIT_500  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE INIT_500 OUTPUT.
  SET TITLEBAR '000' WITH TITLE.
  SET PF-STATUS 'POPU' EXCLUDING EXCLUDE.
  TEXT_TAB1_INDEX = 1.
  PERFORM SET_CURSOR USING OPTION.
ENDMODULE.                 " INIT_500  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MODIFY_SCREEN_BUTTON  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE MODIFY_SCREEN_BUTTON OUTPUT.
  LOOP AT SCREEN.
    IF SCREEN-NAME = 'BUTTON_3'.
      IF CANCEL_OPTION = SPACE AND USERDEFINED_F1_ID = SPACE.
        SCREEN-ACTIVE = 0.
      ENDIF.
    ENDIF.
    IF SCREEN-NAME = 'BUTTON_4'.
      IF CANCEL_OPTION = SPACE OR USERDEFINED_F1_ID = SPACE.
        SCREEN-ACTIVE = 0.
      ENDIF.
    ENDIF.
    MODIFY SCREEN.
  ENDLOOP.

ENDMODULE.                 " MODIFY_SCREEN_BUTTON  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  READ_TEXT_TAB1  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE READ_TEXT_TAB1 OUTPUT.
  TEXT_TAB1_INDEX = SY-STEPL.
  READ TABLE TEXT_TAB1 INDEX TEXT_TAB1_INDEX.
ENDMODULE.                 " READ_TEXT_TAB1  OUTPUT

*&---------------------------------------------------------------------*
*&      Module  MODIFY_SCREEN_TEXT_TAB1  OUTPUT
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
MODULE MODIFY_SCREEN_TEXT_TAB1 OUTPUT.
   LOOP AT SCREEN.
     IF SCREEN-NAME = 'TEXT_TAB1-TEXTZEILE'.
       SCREEN-LENGTH = TEXTLENGTH.
       MODIFY SCREEN.
     ENDIF.
   ENDLOOP.
ENDMODULE.                 " MODIFY_SCREEN_TEXT_TAB1  OUTPUT