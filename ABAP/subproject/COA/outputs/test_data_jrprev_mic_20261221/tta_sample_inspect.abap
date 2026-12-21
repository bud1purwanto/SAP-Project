REPORT zcoa_tta_sam.
DATA l TYPE qals-prueflos.
DATA v TYPE qamv.
DATA p TYPE qasv.
DATA x TYPE dd03l.
SELECT SINGLE prueflos INTO l FROM qals WHERE matnr = 'JRCZCI'
  AND charg IN ('0000407696','0000411103') AND werk = 'TTA2'.
SELECT * FROM qamv INTO v WHERE prueflos = l AND merknr = '0010'.
  WRITE: / l, v-vorglfnr, v-merknr, v-steuerkz.
ENDSELECT.
SELECT * FROM dd03l INTO x WHERE as4local = 'A'
  AND tabname IN ('QASV','BAPI2045D2','BAPI2045D4').
  WRITE: / x-tabname, x-fieldname.
ENDSELECT.
SELECT * FROM qasv INTO p WHERE prueflos = l AND merknr = '0010'.
  WRITE: / 'SAMPLE', p-probenr.
ENDSELECT.
