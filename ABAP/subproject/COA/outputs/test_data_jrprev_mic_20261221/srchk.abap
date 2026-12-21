REPORT zcoa_sr_chk.
DATA: lt_r TYPE STANDARD TABLE OF ausp-atwrt, r TYPE ausp-atwrt,
      atn TYPE cabn-atinn, atal TYPE cabn-atinn, pat TYPE ausp-atwrt,
      lt_o TYPE STANDARD TABLE OF ausp, o TYPE ausp,
      cu TYPE mch1-cuobj_bm, m TYPE mch1-matnr, b TYPE mch1-charg,
      stk TYPE mchb-clabs, al TYPE ausp-atwrt, nmap TYPE i,
      ndo TYPE i, s TYPE string, n TYPE i, nst TYPE i.
DEFINE a. APPEND &1 TO lt_r. END-OF-DEFINITION.
START-OF-SELECTION.
  SELECT SINGLE atinn INTO atn FROM cabn WHERE atnam = 'ZZNOMORROLL'.
  SELECT SINGLE atinn INTO atal FROM cabn WHERE atnam = 'ZZALIAS'.
  a '4 AH6 096 362'. a '4 AH6 096 363'. a '4 AH6 096 364'.
  a '4 AH6 096 366'. a '4 AH6 096 370'. a '4 AH6 096 372'.
  a '7 AH5 116 035'. a '7 AH5 116 037'. a '7 AH5 116 040'.
  a '7 AH5 116 165'. a '7 AH5 116 166'. a '7 AH5 116 167'.
  a '4 AH6 096 152'. a '4 AH6 096 160'. a '4 AH6 086 027'.
  a '7 AH8 076 013'.
  LOOP AT lt_r INTO r.
    CONCATENATE r ' %' INTO pat.
    REFRESH lt_o.
    SELECT * INTO TABLE lt_o FROM ausp WHERE atinn = atn
      AND klart = '023' AND atwrt LIKE pat.
    CLEAR: n, nst.
    LOOP AT lt_o INTO o.
      cu = o-objek. CLEAR: m, b, stk, al, ndo, nmap.
      SELECT SINGLE matnr charg INTO (m, b) FROM mch1
        WHERE cuobj_bm = cu.
      IF m(2) <> 'SR'. CONTINUE. ENDIF.
      ADD 1 TO n.
      SELECT SUM( clabs ) INTO stk FROM mchb
        WHERE matnr = m AND charg = b.
      SELECT SINGLE atwrt INTO al FROM ausp WHERE objek = o-objek
        AND atinn = atal AND klart = '023'.
      SELECT COUNT( * ) INTO ndo FROM lips WHERE charg = b.
      SELECT COUNT( * ) INTO nmap FROM zmap_coa WHERE matnr = m
        AND mapping LIKE 'JR Base%' AND mic LIKE '____TSMD'.
      IF stk > 0. ADD 1 TO nst.
        s = |  { o-atwrt } { m } { b } stk={ stk } alias={ al }| &&
            | do={ ndo } mapTS={ nmap }|.
        WRITE / s.
      ENDIF.
    ENDLOOP.
    s = |{ r }: SR={ n } stok={ nst }|. WRITE / s.
  ENDLOOP.
