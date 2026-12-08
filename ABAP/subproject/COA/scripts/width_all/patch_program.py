"""Patch Width semua size (keluhan DO 85462141, 8 Des 2026).
Input: folder source sandbox-new (TOP/F01/F02). Output: ditulis di tempat (folder kerja).
Usage: python3 patch_program.py <folder>
"""
import sys, re
D = sys.argv[1]
def rd(n): return open(f'{D}/{n}.abap', encoding='utf-8').read()
def wr(n, s):
    for i, l in enumerate(s.split('\n')):
        if len(l) > 72 and not l.lstrip().startswith('*') and '"' not in l:
            pass
    open(f'{D}/{n}.abap', 'w', encoding='utf-8').write(s)
def rep(s, old, new, cnt=1):
    n = s.count(old)
    if n != cnt: raise SystemExit(f'pola muncul {n}x (harap {cnt}x):\n{old[:300]}')
    return s.replace(old, new)

# ---------------- TOP ----------------
t = rd('ZQMI_COA_TOP')
t = rep(t, "      WIDTH(40),\n      CLENG TYPE I.",
           "      WIDTH(255),\n      CLENG TYPE I.")
t = rep(t, "         VALUE TYPE CHAR80,\n       END OF TY_EXP_HDR_LINE.",
           "         VALUE TYPE CHAR255,\n       END OF TY_EXP_HDR_LINE.")
t = rep(t, "PARAMETERS P_VWID TYPE C LENGTH 60.",
           "PARAMETERS P_VWID TYPE C LENGTH 132 VISIBLE LENGTH 60.")
wr('ZQMI_COA_TOP', t)

# ---------------- F02 ----------------
f = rd('ZQMI_COA_F02')
# 1) Lebar tidak lagi diambil dari batch baris MIC saja
f = rep(f, """        READ TABLE TBATCH WITH KEY ATNAM = 'ZZWIDTH'.
        IF SY-SUBRC EQ 0.
*          IT_WIDTH-WIDTHP = TBATCH-ATWTB.
          WRITE TBATCH-ATWTB TO IT_WIDTH-WIDTH DECIMALS 2.
          IT_WIDTH-CLENG = STRLEN( IT_WIDTH-WIDTH ) + 1.
          APPEND IT_WIDTH.
        ENDIF.
""", """        " 08/12/2026: Width dari semua roll DO (lihat GET_DO_WIDTH),
        " bukan hanya batch baris MIC.
""")
# 2) Blok alias diganti: semua jalur (alias / as-is) ambil semua roll
m = re.search(r"      \" Alias COA: lebar \(ZZWIDTH\) dari semua roll kelompok alias\n      IF LV_PRODUCT_PATH = 'ALIAS'\.\n.*?\n        ENDLOOP\.\n      ENDIF\.\n", f, re.S)
if not m: raise SystemExit('blok alias width tidak ketemu')
blk = m.group(0)
assert blk.count('ENDLOOP.') == 1 and 'VB_BATCH_GET_DETAIL' in blk, blk
f = f.replace(blk, """      " 08/12/2026: Width = semua ZZWIDTH roll di DO untuk material COA
      " yang dicetak (alias maupun as-is), urut angka, tanpa batas 40.
      PERFORM GET_DO_WIDTH USING VBELN.
""")
# 3) Gabung: tanpa batas 40 karakter, pemisah '; ' agar bisa turun baris
f = rep(f, """      SORT IT_WIDTH BY WIDTH ASCENDING.
      DELETE ADJACENT DUPLICATES FROM IT_WIDTH COMPARING WIDTH.
      LOOP AT IT_WIDTH.
        CLENG = CLENG + IT_WIDTH-CLENG.
        IF CLENG LE 40.
          CONCATENATE WIDTH IT_WIDTH-WIDTH INTO WIDTH SEPARATED BY ';'.
          SHIFT WIDTH LEFT DELETING LEADING ';'.
        ELSE.
          EXIT.
        ENDIF.
      ENDLOOP.
""", """      " IT_WIDTH sudah unik dan urut angka (GET_DO_WIDTH).
      LOOP AT IT_WIDTH.
        CLENG = CLENG + IT_WIDTH-CLENG + 1.
        IF CLENG > 255.
          EXIT.
        ENDIF.
        IF WIDTH IS INITIAL.
          WIDTH = IT_WIDTH-WIDTH.
        ELSE.
          CONCATENATE WIDTH ';' INTO WIDTH.
          CONCATENATE WIDTH IT_WIDTH-WIDTH INTO WIDTH
            SEPARATED BY SPACE.
        ENDIF.
      ENDLOOP.
""")
wr('ZQMI_COA_F02', f)

# ---------------- F01 ----------------
g = rd('ZQMI_COA_F01')
# a) Header export: nilai sampai 255 (Width panjang)
g = rep(g, """  DATA: LV_EXP_KUNNR TYPE LIKP-KUNAG,
        LS_FLD       TYPE TY_EXP_FLD,
        LV_FLAG      TYPE CHAR1,
        LV_VALUE     TYPE CHAR80.""", """  DATA: LV_EXP_KUNNR TYPE LIKP-KUNAG,
        LS_FLD       TYPE TY_EXP_FLD,
        LV_FLAG      TYPE CHAR1,
        LV_VALUE     TYPE CHAR255.""")
g = rep(g, """FORM GET_EXP_FLAG_VALUE USING PV_SUFFIX TYPE CHAR4
                        CHANGING PV_FLAG TYPE CHAR1
                                 PV_VALUE TYPE CHAR80.""", """FORM GET_EXP_FLAG_VALUE USING PV_SUFFIX TYPE CHAR4
                        CHANGING PV_FLAG TYPE CHAR1
                                 PV_VALUE TYPE CHAR255.""")
g = rep(g, """  DATA: LS_F    TYPE TY_EXP_FLD,
        LV_FLAG TYPE CHAR1,
        LV_VAL  TYPE CHAR80.""", """  DATA: LS_F    TYPE TY_EXP_FLD,
        LV_FLAG TYPE CHAR1,
        LV_VAL  TYPE CHAR255.""")
g = rep(g, """  DATA: LS_FLD   TYPE TY_EXP_FLD,
        LV_FLAG  TYPE CHAR1,
        LV_VALUE TYPE CHAR80.
  CLEAR PT_LINES.""", """  DATA: LS_FLD   TYPE TY_EXP_FLD,
        LV_FLAG  TYPE CHAR1,
        LV_VALUE TYPE CHAR255.
  CLEAR PT_LINES.""")
g = rep(g, """  DATA: LV_QTY   TYPE CHAR30,
        LV_WIDTH TYPE CHAR80.""", """  DATA: LV_QTY   TYPE CHAR30,
        LV_WIDTH TYPE CHAR255.""")
# b) F_PRINT: kirim seluruh header sebagai HDR_TEXT (baris tabel bisa tumbuh)
g = rep(g, """        LV_HEADER_PRODUCT TYPE CHAR80,
        LV_BATCH_PRODUCT TYPE CHAR80,
        LV_PRT_PERNR  TYPE PERSNO.""", """        LV_HEADER_PRODUCT TYPE CHAR80,
        LV_BATCH_PRODUCT TYPE CHAR80,
        LV_PRT_PERNR  TYPE PERSNO,
        LV_HDR_TEXT   TYPE STRING,
        LV_WIDTH40    TYPE CHAR40.""")
g = rep(g, """  CONDENSE NAME1.
  CONDENSE VBELN.
  CONDENSE PRODUCT.
  CONDENSE QUANTITY.
  CONDENSE WIDTH.
""", """  CONDENSE NAME1.
  CONDENSE VBELN.
  CONDENSE PRODUCT.
  CONDENSE QUANTITY.
  CONDENSE WIDTH.
  " 08/12/2026: header lengkap (label TAB nilai, per baris) untuk tabel
  " header Smart Form; parameter lama tetap diisi (CHAR40/CHAR80).
  LV_WIDTH40 = WIDTH.
  IF LV_LFART = 'ZELF'.
    PERFORM BUILD_EXP_HDR_TEXT
      USING LV_H1 LV_EXP_CUST LV_H2 LV_EXP_PO LV_H3 LV_EXP_PI
            LV_H4 LV_EXP_PROD LV_H5 LV_EXP_QTY LV_EXP_EXTRA
      CHANGING LV_HDR_TEXT.
  ELSE.
    PERFORM BUILD_DOM_HDR_TEXT USING QUANTITY CHANGING LV_HDR_TEXT.
  ENDIF.
""")
g = rep(g, """        WIDTH               = LV_EXP_QTY
        COMPANYTXT          = COMPANYTXT
        H_LABEL1            = LV_H1""", """        WIDTH               = LV_EXP_QTY
        COMPANYTXT          = COMPANYTXT
        HDR_TEXT            = LV_HDR_TEXT
        H_LABEL1            = LV_H1""")
g = rep(g, """        QUANTITY            = QUANTITY
        WIDTH               = WIDTH
        COMPANYTXT          = COMPANYTXT
      TABLES""", """        QUANTITY            = QUANTITY
        WIDTH               = LV_WIDTH40
        COMPANYTXT          = COMPANYTXT
        HDR_TEXT            = LV_HDR_TEXT
      TABLES""")
# c) Batch List: nilai header panjang turun baris, tinggi baris ikut
g = rep(g, """        SET PROPERTY OF LO_HDR_RANGE 'Value' = LV_VALUE.
        SET PROPERTY OF LO_HDR_RANGE 'HorizontalAlignment' = -4131.
      ELSE.
        CALL METHOD OF LO_SHEET 'Cells' = LO_CELL
          EXPORTING #1 = LV_HROW #2 = 1.
        SET PROPERTY OF LO_CELL 'NumberFormat' = '@'.
        CONCATENATE LS_HDR-LABEL ':' LS_HDR-VALUE INTO LV_VALUE
          SEPARATED BY SPACE.
        SET PROPERTY OF LO_CELL 'Value' = LV_VALUE.
      ENDIF.""", """        SET PROPERTY OF LO_HDR_RANGE 'Value' = LV_VALUE.
        SET PROPERTY OF LO_HDR_RANGE 'HorizontalAlignment' = -4131.
* 08/12/2026: nilai panjang (mis. Width) turun baris di sel gabungan;
* Excel tidak AutoFit sel gabungan, tinggi baris dihitung sendiri.
        PERFORM BL_HDR_WRAP USING LO_SHEET LV_HROW LV_K1 LV_COL_COUNT
                                  LV_VALUE LO_HDR_RANGE LO_RNG.
      ELSE.
        CALL METHOD OF LO_SHEET 'Cells' = LO_CELL
          EXPORTING #1 = LV_HROW #2 = 1.
        SET PROPERTY OF LO_CELL 'NumberFormat' = '@'.
        CONCATENATE LS_HDR-LABEL ':' LS_HDR-VALUE INTO LV_VALUE
          SEPARATED BY SPACE.
        SET PROPERTY OF LO_CELL 'Value' = LV_VALUE.
        PERFORM BL_HDR_WRAP USING LO_SHEET LV_HROW 1 1
                                  LV_VALUE LO_CELL LO_CELL.
      ENDIF.""")
# d) FORM baru di akhir F01
g = g.rstrip('\n') + '\n' + r'''
*&---------------------------------------------------------------------*
*&      Form  GET_DO_WIDTH
*&---------------------------------------------------------------------*
*       08/12/2026 (DO 85462141): Width header = semua ZZWIDTH unik
*       dari roll DO untuk material COA yang dicetak (baris dicentang),
*       urut angka. Teks ikut format karakteristik batch (ATWTB),
*       VB_BATCH_GET_DETAIL hanya 1x per nilai lebar yang berbeda.
*----------------------------------------------------------------------*
*      -->PV_VBELN  Nomor DO
*----------------------------------------------------------------------*
FORM GET_DO_WIDTH USING PV_VBELN.
  TYPES: BEGIN OF LTY_WID,
           ATFLV TYPE AUSP-ATFLV,
           MATNR TYPE MARA-MATNR,
           CHARG TYPE MCH1-CHARG,
           WERKS TYPE LIPS-WERKS,
         END OF LTY_WID.
  DATA: LT_WID   TYPE STANDARD TABLE OF LTY_WID,
        LS_WID   TYPE LTY_WID,
        LT_ROLL  LIKE TABLE OF IT_DATA,
        LS_ROLL  LIKE IT_DATA,
        LT_CMAT  TYPE STANDARD TABLE OF MARA-MATNR,
        LV_CMAT  TYPE MARA-MATNR,
        LV_VBELN TYPE LIPS-VBELN,
        LV_TOT   TYPE I,
        LV_IDX   TYPE I,
        LT_CHAR  TYPE STANDARD TABLE OF CLBATCH,
        LS_CHAR  TYPE CLBATCH.

  REFRESH IT_WIDTH.
  CLEAR IT_WIDTH.
  LV_VBELN = PV_VBELN.
* Material COA dari baris yang dicentang (as-is: COA_MAT = MATNR)
  LOOP AT IT_DATA WHERE CHK = 'X'.
    LV_CMAT = IT_DATA-COA_MAT.
    IF LV_CMAT IS INITIAL.
      LV_CMAT = IT_DATA-MATNR.
    ENDIF.
    COLLECT LV_CMAT INTO LT_CMAT.
  ENDLOOP.
  IF IT_LOT[] IS NOT INITIAL.
    LT_ROLL[] = IT_LOT[].
  ELSE.
    LT_ROLL[] = IT_DATA[].
  ENDIF.
  LOOP AT LT_ROLL INTO LS_ROLL.
    IF LS_ROLL-VBELN <> LV_VBELN OR LS_ROLL-ZZWIDTH <= 0.
      CONTINUE.
    ENDIF.
    LV_CMAT = LS_ROLL-COA_MAT.
    IF LV_CMAT IS INITIAL.
      LV_CMAT = LS_ROLL-MATNR.
    ENDIF.
    READ TABLE LT_CMAT WITH KEY TABLE_LINE = LV_CMAT
      TRANSPORTING NO FIELDS.
    IF SY-SUBRC <> 0.
      CONTINUE.
    ENDIF.
    LS_WID-ATFLV = LS_ROLL-ZZWIDTH.
    LS_WID-MATNR = LS_ROLL-MATNR.
    LS_WID-CHARG = LS_ROLL-CHARG.
    LS_WID-WERKS = LS_ROLL-WERKS.
    APPEND LS_WID TO LT_WID.
  ENDLOOP.
  SORT LT_WID BY ATFLV MATNR CHARG.
  DELETE ADJACENT DUPLICATES FROM LT_WID COMPARING ATFLV.

  DESCRIBE TABLE LT_WID LINES LV_TOT.
  LOOP AT LT_WID INTO LS_WID.
    LV_IDX = SY-TABIX.
    PERFORM SET_INDICATOR USING LV_IDX LV_TOT 2 3
      'Reading Batch Width...'.
    CLEAR IT_WIDTH.
    REFRESH LT_CHAR.
    CALL FUNCTION 'VB_INIT'
      EXPORTING
        INIT_RESET = 'X'.
    CALL FUNCTION 'VB_BATCH_GET_DETAIL'
      EXPORTING
        MATNR              = LS_WID-MATNR
        CHARG              = LS_WID-CHARG
        WERKS              = LS_WID-WERKS
        GET_CLASSIFICATION = 'X'
      TABLES
        CHAR_OF_BATCH      = LT_CHAR
      EXCEPTIONS
        OTHERS             = 9.
    IF SY-SUBRC = 0.
      READ TABLE LT_CHAR INTO LS_CHAR WITH KEY ATNAM = 'ZZWIDTH'.
      IF SY-SUBRC = 0.
        IT_WIDTH-WIDTH = LS_CHAR-ATWTB.
      ENDIF.
    ENDIF.
    IF IT_WIDTH-WIDTH IS INITIAL.
      WRITE LS_WID-ATFLV TO IT_WIDTH-WIDTH NO-GROUPING DECIMALS 0.
    ENDIF.
    CONDENSE IT_WIDTH-WIDTH.
    IT_WIDTH-CLENG = STRLEN( IT_WIDTH-WIDTH ) + 1.
    APPEND IT_WIDTH.
  ENDLOOP.
ENDFORM.                    "GET_DO_WIDTH

*&---------------------------------------------------------------------*
*&      Form  ADD_HDR_TEXT
*&---------------------------------------------------------------------*
*       Tambah 1 baris "label TAB nilai" ke teks header Smart Form
*----------------------------------------------------------------------*
FORM ADD_HDR_TEXT USING PV_LABEL PV_VALUE
                  CHANGING PV_TEXT TYPE STRING.
  DATA: LV_LBL  TYPE STRING,
        LV_VAL  TYPE STRING,
        LV_LINE TYPE STRING.
  LV_LBL = PV_LABEL.
  LV_VAL = PV_VALUE.
  CONDENSE: LV_LBL, LV_VAL.
  CONCATENATE LV_LBL LV_VAL INTO LV_LINE
    SEPARATED BY CL_ABAP_CHAR_UTILITIES=>HORIZONTAL_TAB.
  IF PV_TEXT IS INITIAL.
    PV_TEXT = LV_LINE.
  ELSE.
    CONCATENATE PV_TEXT CL_ABAP_CHAR_UTILITIES=>NEWLINE LV_LINE
      INTO PV_TEXT.
  ENDIF.
ENDFORM.                    "ADD_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BUILD_DOM_HDR_TEXT
*&---------------------------------------------------------------------*
*       Header ZQMF_COA (domestik): isi sama dengan template lama
*----------------------------------------------------------------------*
FORM BUILD_DOM_HDR_TEXT USING PV_QTY TYPE CHAR12
                        CHANGING PV_TEXT TYPE STRING.
  DATA: LV_DO  TYPE CHAR20,
        LV_QTY TYPE CHAR30,
        LV_WID TYPE CHAR255.
  CLEAR PV_TEXT.
  WRITE VBELN TO LV_DO.
  CONCATENATE PV_QTY 'kg' INTO LV_QTY SEPARATED BY SPACE.
  CONCATENATE WIDTH 'mm' INTO LV_WID SEPARATED BY SPACE.
  PERFORM ADD_HDR_TEXT USING 'Customer' NAME1 CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Delivery Number' LV_DO
    CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Product' PRODUCT CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Quantity' LV_QTY CHANGING PV_TEXT.
  PERFORM ADD_HDR_TEXT USING 'Width' LV_WID CHANGING PV_TEXT.
ENDFORM.                    "BUILD_DOM_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BUILD_EXP_HDR_TEXT
*&---------------------------------------------------------------------*
*       Header ZQMF_COA_EXPORT: 5 slot utama (label terisi) lalu field
*       tambahan (PREPARE_EXPORT_HEADER, label TAB nilai per baris)
*----------------------------------------------------------------------*
FORM BUILD_EXP_HDR_TEXT USING PV_L1 PV_V1 PV_L2 PV_V2 PV_L3 PV_V3
                              PV_L4 PV_V4 PV_L5 PV_V5
                              PV_EXTRA TYPE STRING
                        CHANGING PV_TEXT TYPE STRING.
  CLEAR PV_TEXT.
  IF PV_L1 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L1 PV_V1 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L2 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L2 PV_V2 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L3 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L3 PV_V3 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L4 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L4 PV_V4 CHANGING PV_TEXT.
  ENDIF.
  IF PV_L5 IS NOT INITIAL.
    PERFORM ADD_HDR_TEXT USING PV_L5 PV_V5 CHANGING PV_TEXT.
  ENDIF.
  IF PV_EXTRA IS NOT INITIAL.
    IF PV_TEXT IS INITIAL.
      PV_TEXT = PV_EXTRA.
    ELSE.
      CONCATENATE PV_TEXT CL_ABAP_CHAR_UTILITIES=>NEWLINE PV_EXTRA
        INTO PV_TEXT.
    ENDIF.
  ENDIF.
ENDFORM.                    "BUILD_EXP_HDR_TEXT

*&---------------------------------------------------------------------*
*&      Form  BL_HDR_WRAP
*&---------------------------------------------------------------------*
*       Header Batch List: bila nilai lebih panjang dari lebar kolom
*       gabungan, teks turun baris dan tinggi baris dinaikkan
*       (sel gabungan tidak ikut AutoFit), agar tidak terpotong.
*----------------------------------------------------------------------*
*      -->PO_SHEET  Sheet
*      -->PV_ROW    Baris header
*      -->PV_C1     Kolom awal nilai
*      -->PV_C2     Kolom akhir nilai
*      -->PV_VALUE  Teks nilai
*      -->PO_VAL    Range nilai
*      -->PO_LBL    Range label
*----------------------------------------------------------------------*
FORM BL_HDR_WRAP USING PO_SHEET TYPE OLE2_OBJECT
                       PV_ROW TYPE I
                       PV_C1 TYPE I
                       PV_C2 TYPE I
                       PV_VALUE TYPE STRING
                       PO_VAL TYPE OLE2_OBJECT
                       PO_LBL TYPE OLE2_OBJECT.
  DATA: LO_COL  TYPE OLE2_OBJECT,
        LO_ROW  TYPE OLE2_OBJECT,
        LV_C    TYPE I,
        LV_W    TYPE F,
        LV_SUMW TYPE F,
        LV_LEN  TYPE I,
        LV_LINES TYPE I,
        LV_H    TYPE F.

  LV_LEN = STRLEN( PV_VALUE ).
  LV_C = PV_C1.
  WHILE LV_C <= PV_C2.
    CALL METHOD OF PO_SHEET 'Columns' = LO_COL
      EXPORTING #1 = LV_C.
    GET PROPERTY OF LO_COL 'ColumnWidth' = LV_W.
    LV_SUMW = LV_SUMW + LV_W.
    LV_C = LV_C + 1.
  ENDWHILE.
* Satuan ColumnWidth = lebar 1 angka; sisakan 10% untuk spasi/margin.
  LV_SUMW = LV_SUMW * '0.9'.
  IF LV_SUMW < 1 OR LV_LEN <= LV_SUMW.
    RETURN.
  ENDIF.
  LV_LINES = CEIL( LV_LEN / LV_SUMW ).
  SET PROPERTY OF PO_VAL 'WrapText' = -1.
  SET PROPERTY OF PO_VAL 'VerticalAlignment' = -4160.
  SET PROPERTY OF PO_LBL 'VerticalAlignment' = -4160.
  CALL METHOD OF PO_SHEET 'Rows' = LO_ROW
    EXPORTING #1 = PV_ROW.
  GET PROPERTY OF LO_ROW 'RowHeight' = LV_H.
  IF LV_H < 15.
    LV_H = 15.
  ENDIF.
  LV_H = LV_H * LV_LINES.
  IF LV_H > 409.
    LV_H = 409.
  ENDIF.
  SET PROPERTY OF LO_ROW 'RowHeight' = LV_H.
ENDFORM.                    "BL_HDR_WRAP
'''
wr('ZQMI_COA_F01', g)
print('OK')
