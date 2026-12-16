*&---------------------------------------------------------------------*
*&  Include           LZSPO1F03
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*&      Form  append_quickinfo_to_button
*&---------------------------------------------------------------------*
*       text
*----------------------------------------------------------------------*
*      -->P_IV_QUICKINFO_BUTTON_1  text
*      <--P_BUTTON_1  text
*----------------------------------------------------------------------*
FORM APPEND_QUICKINFO_TO_BUTTON                             "*048i+
     USING    IV_QUICKINFO TYPE TEXT132
     CHANGING CV_BUTTON.

* Dieser Teil wurde aus dem Funktionsbaustein ICON_CREATE
* kopiert, weil es noch keinen Reuse-Baustein für das
* Einfügen von Quickinfos in eine Drucktaste ohne Ikone gibt.

  CONCATENATE '@\Q' IV_QUICKINFO '@|' CV_BUTTON INTO CV_BUTTON.
  TRANSLATE CV_BUTTON USING '| '.

ENDFORM.                    " append_quickinfo_to_button    "*048i-