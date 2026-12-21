REPORT zcoa_qm_tta_back.
DATA lot TYPE qals-prueflos.
DATA lv TYPE qamv-verwmerkm.
DATA n TYPE qamr-anzwertg.
DATA val TYPE qamr-mittelwert.
DATA u TYPE qave.
SELECT v~prueflos v~verwmerkm r~anzwertg r~mittelwert
  INTO (lot, lv, n, val) FROM qamv AS v INNER JOIN qamr AS r
  ON r~prueflos = v~prueflos AND r~vorglfnr = v~vorglfnr
    AND r~merknr = v~merknr
  WHERE v~prueflos IN ('040000021169','040000021170',
                       '040000018757','040000018758')
    AND v~verwmerkm IN ('PCAATH00','PCAATSMD','PCAATSTD',
                        'PCAAELMD','PCAAELTD').
  WRITE: / lot, lv, n, val.
ENDSELECT.
SELECT * FROM qave INTO u WHERE prueflos IN
  ('040000013879','040000018057','040000020060').
  WRITE: / 'UD', u-prueflos, u-vwerks, u-vauswahlmg,
          u-vcodegrp, u-vcode.
ENDSELECT.
