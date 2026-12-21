REPORT zcoa_tta_master.
DATA v TYPE mkal.
DATA o TYPE aufk.
DATA p TYPE afpo.
DATA m TYPE marc.
DATA z TYPE zmap_coa.
SELECT * FROM mkal INTO v WHERE werks = 'TTA2'
  AND matnr IN ('JRSIBI','SRSIBI','JRCZCI','SRCZCI')
  AND bdatu >= sy-datum AND adatu <= sy-datum.
  WRITE: / 'VERSION', v-matnr, v-verid, v-stlal, v-plnnr.
ENDSELECT.
SELECT * FROM marc INTO m WHERE werks IN ('TTA2','2000')
  AND matnr IN ('JRSIBI','SRSIBI','JRCZCI','SRCZCI','SRCBUX').
  WRITE: / 'MARC', m-matnr, m-werks, m-beskz, m-mmsta.
ENDSELECT.
SELECT * FROM zmap_coa INTO z WHERE matnr = 'SRCBUX'
  AND mapping = 'JR Base Film'.
  WRITE: / 'MAP', z-matnr, z-mic, z-kunnr.
ENDSELECT.
