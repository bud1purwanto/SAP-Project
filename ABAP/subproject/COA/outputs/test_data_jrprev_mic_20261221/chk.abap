REPORT zcoa_chk_prdcopy.
DATA: lt TYPE STANDARD TABLE OF qals-prueflos, l TYPE qals-prueflos,
      c TYPE i, m TYPE qals-matnr, b TYPE qals-charg, n TYPE i,
      s TYPE string.
DEFINE a. APPEND &1 TO lt. END-OF-DEFINITION.
START-OF-SELECTION.
  a '040001076554'. a '040001076561'. a '040001076562'.
  a '040001076573'. a '040001076575'. a '040001070888'.
  a '040001082058'. a '040001082109'. a '040001081164'.
  a '040001081177'. a '050001575866'.
  LOOP AT lt INTO l.
    CLEAR: m, b, n, c.
    SELECT SINGLE matnr charg INTO (m, b) FROM qals
      WHERE prueflos = l.
    SELECT COUNT( * ) INTO n FROM qamr
      WHERE prueflos = l AND anzwertg > 0.
    SELECT COUNT( * ) INTO c FROM mseg WHERE charg = b.
    s = |{ l } { m } { b } hasil={ n } mseg={ c }|.
    WRITE / s.
  ENDLOOP.
  DATA: v TYPE string.
  DEFINE bt.
    SELECT COUNT( * ) INTO c FROM lips WHERE charg = &1.
    SELECT COUNT( * ) INTO n FROM mseg WHERE charg = &1.
    v = |{ &1 } lips={ c } mseg={ n }|. WRITE / v.
  END-OF-DEFINITION.
  bt '9034168318'. bt '9034168339'. bt '0034437083'.
  bt '0034437109'. bt '0034204546'. bt '0034168318'.
