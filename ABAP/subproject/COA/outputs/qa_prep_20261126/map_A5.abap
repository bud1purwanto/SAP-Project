REPORT ZQA_MAP5.
DATA: LS TYPE ZMAP_COA, LV_N TYPE I.
DEFINE M.
 CLEAR LS. LS-MATNR = 'SREZKI'. LS-MIC = &1. LS-MIC_DESC = &2.
 LS-LOWER_LIMIT = &3. LS-UPPER_LIMIT = &4. LS-UOM = &5.
 LS-METHOD = &6. LS-MAPPING = &7. LS-SEQ_NO = &8.
 LS-CPUDT = SY-DATUM. LS-CPUTM = SY-UZEIT. LS-USNAM = SY-UNAME.
 INSERT ZMAP_COA FROM LS. IF SY-SUBRC = 0. LV_N = LV_N + 1. ENDIF.
END-OF-DEFINITION.
M 'SVLCTSMD' 'Tensile Strength MD'
  '' ''
  'kg/mm2' 'ASTM D 882'
  'SR Base Film' '001'.
M 'SVLCTSTD' 'Tensile Strength TD'
  '' ''
  'kg/mm2' 'ASTM D 882'
  'SR Base Film' '002'.
M 'SVLCELMD' 'Elongation MD'
  '' ''
  '%' 'ASTM D 882'
  'SR Base Film' '003'.
M 'SVLCELTD' 'Elongation TD'
  '' ''
  '%' 'ASTM D 882'
  'SR Base Film' '004'.
M 'SVLCSHMD' 'Shrinkage MD'
  '' ''
  '%' 'ASTM D 1204'
  'SR Base Film' '005'.
M 'SVLCSHTD' 'Shrinkage TD'
  '' ''
  '%' 'ASTM D 1204'
  'SR Base Film' '006'.
COMMIT WORK.
WRITE: / 'INSERTED', LV_N.
