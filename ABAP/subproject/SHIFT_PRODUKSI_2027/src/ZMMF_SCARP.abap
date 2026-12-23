*----------------------------------------------------------------------*
* ZMMF_SCARP                                                           *
* ~~~~~~~~~~~~~~                                                       *
*                                                                      *
* Description: Scrap                                                   *
*                                                                      *
* Specification - PM                                                   *
* Abaper        - bagus aditya putra                                   *
*----------------------------------------------------------------------*
* Amendment History                                                    *
* ~~~~~~~~~~~~~~~~~                                                    *
* Ref | Date     | Abaper      | Correction | Description              *
* ~~~   ~~~~~~~~   ~~~~~~~~~~   ~~~~~~~~~~   ~~~~~~~~~~~               *
*----------------------------------------------------------------------*

REPORT  ZMMF_SCARP.

TABLES : MSEG.
DATA :V_E_DEVTYPE              TYPE RSPOPTYPE,
      FMNAME TYPE RS38L_FNAM.
*      ST_JOB_OUTPUT_INFO       TYPE SSFCRESCL,
*      ST_DOCUMENT_OUTPUT_INFO  TYPE SSFCRESPD,
*      ST_JOB_OUTPUT_OPTIONS    TYPE SSFCRESOP,
*      ST_OUTPUT_OPTIONS        TYPE SSFCOMPOP,
*      ST_CONTROL_PARAMETERS    TYPE SSFCTRLOP.

DATA : BEGIN OF TPARAM OCCURS 0,
       MBLNR TYPE MSEG-MBLNR,
       ZEILE TYPE MSEG-ZEILE,
       MJAHR TYPE MSEG-MJAHR,
       MATNR TYPE MSEG-MATNR,
       MEINS TYPE MSEG-MEINS,
       ABLAD TYPE MSEG-ABLAD,
       WERKS TYPE MSEG-WERKS,
       WEMPF TYPE MSEG-WEMPF,
       BUDAT_MKPF TYPE MSEG-BUDAT_MKPF,
       END OF TPARAM.

DATA : MATNR1 TYPE MSEG-MATNR,
       MATNR2 TYPE MSEG-MATNR,
       MENGE  TYPE MSEG-MENGE,
       DD(2),
       MM(2),
       YY(2),
       WERKS TYPE MSEG-WERKS,
       WEMPF TYPE MSEG-WEMPF,
       CPUTM TYPE MKPF-CPUTM,
       CPUDT TYPE MKPF-CPUDT,
       X(3),
       Y,
       VAR1 TYPE CHAR4.

DATA: LV_GROUP_WARNING TYPE C.

SELECTION-SCREEN BEGIN OF BLOCK BLOCK1 WITH FRAME TITLE TEXT-001.
PARAMETERS : MBLNR TYPE MSEG-MBLNR OBLIGATORY.
PARAMETERS : MJAHR TYPE MSEG-MJAHR OBLIGATORY.
SELECT-OPTIONS : ZEILE FOR MSEG-ZEILE.
SELECTION-SCREEN END OF BLOCK BLOCK1.


START-OF-SELECTION.
  CLEAR : TPARAM. REFRESH : TPARAM.

  SELECT  MBLNR ZEILE MJAHR MATNR MEINS ABLAD WERKS WEMPF BUDAT_MKPF
    FROM MSEG
    INTO TABLE TPARAM
    WHERE MBLNR = MBLNR
    AND   ZEILE IN ZEILE
    AND   MJAHR = MJAHR
    AND   BWART = '101'.

  SORT TPARAM BY MBLNR MJAHR ZEILE ASCENDING ZEILE.
  DELETE ADJACENT DUPLICATES FROM TPARAM COMPARING MBLNR MJAHR ZEILE.

  LOOP AT TPARAM.
    CLEAR : MATNR1,MATNR2,MENGE,DD,MM,YY,WERKS,WEMPF,CPUTM,CPUDT,X,Y,VAR1.

    TRANSLATE TPARAM-MATNR TO UPPER CASE.
    SPLIT TPARAM-MATNR AT '-' INTO MATNR1 MATNR2.

    SELECT SUM( MENGE ) INTO MENGE
      FROM MSEG
      WHERE MBLNR = TPARAM-MBLNR
      AND   ZEILE = TPARAM-ZEILE
      AND   MJAHR = TPARAM-MJAHR
      AND   BWART = '101'.

    DD = TPARAM-BUDAT_MKPF+6(2).
    MM = TPARAM-BUDAT_MKPF+4(2).
    YY = TPARAM-BUDAT_MKPF+2(2).

    IF TPARAM-WERKS = '1000'.
      WERKS = 'W'.
    ELSEIF TPARAM-WERKS = '2000' OR TPARAM-WERKS = 'TTA2' OR TPARAM-WERKS = 'TTE'. "ADD NEW COMPANY
      WERKS = 'K'.
    ELSE.
      WERKS = '-'.
    ENDIF.

    TRANSLATE TPARAM-WEMPF TO UPPER CASE.
    IF TPARAM-WEMPF = 'REC-WP1' OR TPARAM-WEMPF = 'REC-KP1' OR TPARAM-WEMPF = 'TTAREC01' OR TPARAM-WEMPF = 'TTEREC01'. "ADD NEW COMPANY
      WEMPF = '1'.
    ELSEIF TPARAM-WEMPF = 'REC-WP2' OR TPARAM-WEMPF = 'REC-KP2'.
      WEMPF = '2'.
    ELSEIF TPARAM-WEMPF = 'REC-WP3' OR TPARAM-WEMPF = 'REC-KP3'.
      WEMPF = '3'.
    ELSEIF TPARAM-WEMPF = 'REC-WP4' OR TPARAM-WEMPF = 'REC-KP4'.
      WEMPF = '4'.
    ELSEIF TPARAM-WEMPF = 'REC-WP5' OR TPARAM-WEMPF = 'REC-KP5'.
      WEMPF = '5'.
    ELSEIF TPARAM-WEMPF =  'REC-KX1'.
      WEMPF = '6'.
    ELSEIF TPARAM-WEMPF = 'REC-KT1'.
      WEMPF = '7'.
    ELSEIF TPARAM-WEMPF = 'REC-KT2'.
      WEMPF = '8'.
    ELSEIF TPARAM-WEMPF = 'REC-KT3'.
      WEMPF = '9'.
    ELSEIF TPARAM-WEMPF = 'REC-KT4'.
      WEMPF = '10'.
    ELSEIF TPARAM-WEMPF = 'REC-KT5'.
      WEMPF = '11'.
    ELSE.
      WEMPF  = '-'.
    ENDIF.


    SELECT SINGLE CPUTM CPUDT INTO (CPUTM,CPUDT)
      FROM MKPF
      WHERE MBLNR = TPARAM-MBLNR
      AND   MJAHR = TPARAM-MJAHR.

*   Shift + Group label: lihat FORM F_SHIFT_PRODUKSI_2027
    PERFORM F_SHIFT_PRODUKSI_2027 USING CPUDT CPUTM
                                  CHANGING X Y LV_GROUP_WARNING.

    CONCATENATE X Y INTO VAR1.



    CALL FUNCTION 'SSF_FUNCTION_MODULE_NAME'
      EXPORTING
        FORMNAME           = 'ZSF_SCARP'
      IMPORTING
        FM_NAME            = FMNAME
      EXCEPTIONS
        NO_FORM            = 1
        NO_FUNCTION_MODULE = 2
        OTHERS             = 3.



    CALL FUNCTION FMNAME
      EXPORTING
        MATNR1             = MATNR1
        MATNR2             = MATNR2
        MENGE              = MENGE
        MEINS              = TPARAM-MEINS
        DD                 = DD
        MM                 = MM
        YY                 = YY
        WERKS              = WERKS
        WEMPF              = WEMPF
        VAR1               = VAR1
        MBLNR              = TPARAM-MBLNR.


  ENDLOOP.

  IF LV_GROUP_WARNING = 'X'.
    MESSAGE 'Group label recycle kosong atau tidak valid.'
      TYPE 'S' DISPLAY LIKE 'W'.
  ENDIF.

END-OF-SELECTION.

*&---------------------------------------------------------------------*
*&  Form F_SHIFT_PRODUKSI_2027
*&---------------------------------------------------------------------*
*  Semua penentuan Shift dan Group produksi program ini ada di sini.
*  Jangan menulis aturan jam shift di tempat lain.
*
*  CUT OFF jadwal shift : dari mapping ZMAP_TYPE, 1 baris untuk semua
*  program shift: TCODE kosong, PROG ZTMAP_SHIFT, TYPE SHIFT,
*  OPT CUTOFF, VALUE 1, TEXT1 = tanggal YYYYMMDD, TEXT2 = jam HHMMSS.
*  Baris tidak ada / dihapus / format salah -> 31.12.2026 23:00:00.
*  Waktu acuan program  : tanggal/jam dokumen GR (MKPF-CPUDT / CPUTM)
*
*  A. Waktu >= cut off -> JADWAL BARU
*     Shift I   23:00 - 07:00 (melewati tengah malam)
*     Shift II  07:00 - 15:00
*     Shift III 15:00 - 23:00
*     - Nomor shift dibaca dari tabel ZTMAP_SHIFT, tidak ada jam
*       yang ditulis di program:
*       START_TIME <= jam < END_TIME, nomor shift = COUNTER.
*       Jam bulat: 07:00-15:00, 15:00-23:00, 23:00-07:00.
*       Jadwal berubah cukup ubah isi ZTMAP_SHIFT.
*     - Shift lewat tengah malam disimpan 1 baris, START_TIME lebih
*       besar dari END_TIME (mis. 23:00:00 - 07:00:00).
*     - Group dibaca dari ZGROUP format upload Aisyah:
*       ZZJAM_MASUK <= jam < ZZJAM_KELUAR, ZZJAM_KELUAR 00:00:00
*       berarti tengah malam (akhir hari), tanggal = MKPF-CPUDT.
*
*  B. Waktu <  cut off -> JADWAL LAMA (blok ELSE)
*     Shift I 00:00-07:00, Shift II 07:00-15:30, Shift III 15:30-24:00.
*     Logika lama dibiarkan apa adanya (termasuk cara baca ZGROUP
*     lama) supaya hasil laporan/label historis tidak berubah.
*&---------------------------------------------------------------------*
FORM F_SHIFT_PRODUKSI_2027 USING    PV_DATE TYPE D
                                    PV_TIME TYPE T
                           CHANGING PV_SHIFT
                                    PV_GROUP
                                    PV_GROUP_WARNING TYPE C.
  STATICS: SV_CUTOFF_READ TYPE C,
           SV_CUTOFF_DATE TYPE D,
           SV_CUTOFF_TIME TYPE T.
  DATA: LS_CUTOFF      TYPE ZMAP_TYPE,
        LV_CUTOFF_DATE TYPE D,
        LV_CUTOFF_TIME TYPE T.
  DATA: LS_MAP_SHIFT TYPE ZTMAP_SHIFT,
        LV_COUNTER   TYPE I,
        LV_ROMAN     TYPE TDLINE,
        LT_GROUP     TYPE STANDARD TABLE OF ZGROUP-ZZGROUP,
        LV_GROUP     TYPE ZGROUP-ZZGROUP.

*  Cut off dari ZMAP_TYPE, dibaca sekali per proses
  IF SV_CUTOFF_READ IS INITIAL.
    SV_CUTOFF_READ = 'X'.
*   Cadangan bila baris tidak ada / dihapus / formatnya salah
    SV_CUTOFF_DATE = '20261231'.
    SV_CUTOFF_TIME = '230000'.
    SELECT SINGLE * FROM ZMAP_TYPE INTO LS_CUTOFF
      WHERE TCODE = SPACE
      AND   PROG  = 'ZTMAP_SHIFT'
      AND   TYPE  = 'SHIFT'
      AND   OPT   = 'CUTOFF'
      AND   VALUE = '1'.
    IF SY-SUBRC = 0 AND LS_CUTOFF-DELETION IS INITIAL AND
       STRLEN( LS_CUTOFF-TEXT1 ) = 8 AND
       LS_CUTOFF-TEXT1(8) CO '0123456789' AND
       STRLEN( LS_CUTOFF-TEXT2 ) = 6 AND
       LS_CUTOFF-TEXT2(6) CO '0123456789'.
      LV_CUTOFF_DATE = LS_CUTOFF-TEXT1(8).
      LV_CUTOFF_TIME = LS_CUTOFF-TEXT2(6).
      CALL FUNCTION 'DATE_CHECK_PLAUSIBILITY'
        EXPORTING
          DATE   = LV_CUTOFF_DATE
        EXCEPTIONS
          OTHERS = 1.
      IF SY-SUBRC = 0.
        CALL FUNCTION 'TIME_CHECK_PLAUSIBILITY'
          EXPORTING
            TIME   = LV_CUTOFF_TIME
          EXCEPTIONS
            OTHERS = 1.
      ENDIF.
      IF SY-SUBRC = 0.
        SV_CUTOFF_DATE = LV_CUTOFF_DATE.
        SV_CUTOFF_TIME = LV_CUTOFF_TIME.
      ENDIF.
    ENDIF.
  ENDIF.

*  Catatan: PV_SHIFT/PV_GROUP sengaja tidak di-CLEAR (sama seperti
*  logika asli: bila Group tidak ketemu, nilai sebelumnya tetap).
  IF PV_DATE > SV_CUTOFF_DATE OR
     ( PV_DATE = SV_CUTOFF_DATE AND PV_TIME >= SV_CUTOFF_TIME ).
*   ---- A. JADWAL BARU ------------------------------------------------
*   Shift: COUNTER ZTMAP_SHIFT, dicetak angka romawi (I / II / III)
    SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
      WHERE START_TIME <= PV_TIME
      AND   END_TIME   >  PV_TIME.
    IF SY-SUBRC <> 0.
*     Shift lewat tengah malam (START_TIME > END_TIME)
      SELECT SINGLE * FROM ZTMAP_SHIFT INTO LS_MAP_SHIFT
        WHERE START_TIME > ZTMAP_SHIFT~END_TIME
        AND ( START_TIME <= PV_TIME OR
              END_TIME   >  PV_TIME ).
    ENDIF.
    IF SY-SUBRC = 0.
      LV_COUNTER = LS_MAP_SHIFT-COUNTER.
      CALL FUNCTION 'CONVERT_NUMBER'
        EXPORTING
          TDLCOUNT   = LV_COUNTER
          TDNUMBERIN = 'ROMAN'
          TDUPPER    = 'X'
          TDNUMFIXC  = ' '
          TDNUMOUTL  = 0
        IMPORTING
          STRING     = LV_ROMAN.
      PV_SHIFT = LV_ROMAN.
    ELSE.
      PV_SHIFT = '-'.
    ENDIF.

*   Group: harus tepat 1 baris ZGROUP dan berupa 1 huruf
    SELECT ZZGROUP INTO TABLE LT_GROUP UP TO 2 ROWS
      FROM ZGROUP
      WHERE ZZTANGGAL = PV_DATE
      AND   ZZJAM_MASUK <= PV_TIME
      AND ( ZZJAM_KELUAR > PV_TIME OR ZZJAM_KELUAR = '000000' ).
    IF LINES( LT_GROUP ) = 1.
      READ TABLE LT_GROUP INTO LV_GROUP INDEX 1.
    ENDIF.
    IF STRLEN( LV_GROUP ) = 1 AND
       LV_GROUP(1) CO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      PV_GROUP = LV_GROUP.
    ELSE.
      PV_GROUP_WARNING = 'X'.
    ENDIF.

  ELSE.
*   ---- B. JADWAL LAMA (logika asli, jangan diubah) --------------------
    IF PV_TIME BETWEEN '000000' AND '070000'.
      PV_SHIFT = 'I'.
    ELSEIF PV_TIME BETWEEN '070001' AND '153000'.
      PV_SHIFT = 'II'.
    ELSEIF PV_TIME BETWEEN '153001' AND '140000'.
      PV_SHIFT = 'III'.
    ELSE.
      PV_SHIFT  = '-'.
    ENDIF.

    SELECT SINGLE ZZGROUP INTO PV_GROUP
      FROM ZGROUP
      WHERE ZZTANGGAL = PV_DATE
      AND   ZZJAM_MASUK <= PV_TIME
      AND   ZZJAM_KELUAR >= PV_TIME.
  ENDIF.
ENDFORM.                    "F_SHIFT_PRODUKSI_2027
