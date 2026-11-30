FUNCTION ZBC_DOWNLOAD_TEMPLATE.
*"----------------------------------------------------------------------
*"*"Local Interface:
*"  IMPORTING
*"     REFERENCE(TCODE) TYPE  TCODE
*"     REFERENCE(FORMAT) TYPE  ATWRT
*"     REFERENCE(UPPERCASE) TYPE  AUFLTEXT OPTIONAL
*"  EXPORTING
*"     REFERENCE(ERROR) TYPE  CHAR128
*"----------------------------------------------------------------------

  DATA: EXIST TYPE ABAP_BOOL,
          SOURCE LIKE SAPB-SAPPFAD,
          TARGET LIKE SAPB-SAPPFAD,
          MESS TYPE C LENGTH 100,
          OBJFILE TYPE REF TO CL_GUI_FRONTEND_SERVICES,
          PICKEDFOLDER TYPE STRING,
          INITIALFOLDER TYPE STRING.

  IF SY-HOST = 'TRIASWIN2008' OR SY-HOST = 'SAPTRPKR' OR SY-HOST = 'SAPTRPWARU'.
    ERROR = 'Please use SAP Linux for get template!'.
    EXIT.
  ENDIF.

  SOURCE = '/spare/saplabel/templateupload/' && TCODE && '.' && FORMAT.

  CREATE OBJECT OBJFILE.
  OBJFILE->GET_TEMP_DIRECTORY( CHANGING   TEMP_DIR              = INITIALFOLDER
                               EXCEPTIONS CNTL_ERROR            = 1
                                          ERROR_NO_GUI          = 2
                                          NOT_SUPPORTED_BY_GUI  = 3 ).
  OBJFILE->DIRECTORY_BROWSE( EXPORTING    INITIAL_FOLDER        = INITIALFOLDER
                             CHANGING     SELECTED_FOLDER       = PICKEDFOLDER
                             EXCEPTIONS   CNTL_ERROR            = 1
                                          ERROR_NO_GUI          = 2
                                          NOT_SUPPORTED_BY_GUI  = 3 ).

  CALL METHOD CL_GUI_FRONTEND_SERVICES=>DIRECTORY_EXIST
    EXPORTING
      DIRECTORY            = PICKEDFOLDER
    RECEIVING
      RESULT               = EXIST
    EXCEPTIONS
      CNTL_ERROR           = 1
      ERROR_NO_GUI         = 2
      WRONG_PARAMETER      = 3
      NOT_SUPPORTED_BY_GUI = 4
      OTHERS               = 5.

  "When Directory Target is exist
  IF EXIST EQ 'X'.
    IF PICKEDFOLDER EQ 'D:\' OR PICKEDFOLDER EQ 'C:\'.
      CONCATENATE PICKEDFOLDER TCODE '.' FORMAT INTO TARGET.
    ELSE.
      CONCATENATE PICKEDFOLDER '\' TCODE '.' FORMAT INTO TARGET.
    ENDIF.

    IF UPPERCASE EQ 'X'.
      TRANSLATE SOURCE TO UPPER CASE.
      TRANSLATE TARGET TO UPPER CASE.
    ELSE.
      TRANSLATE SOURCE TO LOWER CASE.
      TRANSLATE TARGET TO LOWER CASE.
    ENDIF.

    CALL FUNCTION 'ARCHIVFILE_SERVER_TO_CLIENT'
      EXPORTING
        PATH             = SOURCE
        TARGETPATH       = TARGET
      EXCEPTIONS
        ERROR_FILE       = 1
        NO_AUTHORIZATION = 2
        OTHERS           = 3.
    IF SY-SUBRC NE 0.
      CONCATENATE 'Failed to save template! Check source file: ' SOURCE INTO MESS SEPARATED BY SPACE.
      ERROR = MESS.
    ENDIF.
  ELSE.
    ERROR = 'Please select a directory! Does not exist'.
  ENDIF.



ENDFUNCTION.