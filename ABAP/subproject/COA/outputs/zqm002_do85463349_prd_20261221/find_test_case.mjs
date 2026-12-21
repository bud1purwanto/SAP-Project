import { HANDLERS as sap } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';

const bounds = {
  'sandbox-new': ['0085004700', '0085004999'],
  dev: ['0085006050', '0085006320'],
};
for (const [server, [low, high]] of Object.entries(bounds)) {
  const target = await sap.set_active_server({ server_ref: server });
  if (target.mode !== 'LIVE' || target.active_server !==
      (server === 'dev' ? 'Development AIX' : 'Sandbox New Company')) {
    throw new Error('Unexpected SAP target');
  }
  async function read(table, fields, where, rowcount = 2500) {
    const result = await sap.read_table({ server, table, fields, where, rowcount });
    if (!result.rows) throw new Error(JSON.stringify(result));
    return result.rows;
  }
  const items = await read('LIPS', ['VBELN', 'MATNR', 'CHARG'], [
    `VBELN BETWEEN '${low}' AND '${high}'`,
    "AND MATNR LIKE 'SR%' AND CHARG <> '' AND CHARG NOT LIKE '9%'",
  ]);
  const byMaterial = Map.groupBy(items, item => item.MATNR);
  const samples = [...byMaterial.values()].flatMap(rows => rows.slice(-12));
  const code = [
    'REPORT zcoa_find_test_case.',
    'DATA: BEGIN OF item,',
    '        vbeln TYPE lips-vbeln, matnr TYPE lips-matnr,',
    '        charg TYPE lips-charg,',
    '      END OF item,',
    '      items LIKE STANDARD TABLE OF item,',
    '      lv_lot TYPE qals-prueflos, lv_mat TYPE qals-matnr,',
    '      lv_n TYPE i, lv_mic TYPE qamv-verwmerkm,',
    '      lv_alt TYPE qamv-verwmerkm, lv_exact TYPE i,',
    '      lv_order TYPE mseg-aufnr, lv_merged TYPE mseg-aufnr,',
    '      lv_jr TYPE mseg-charg, lv_mblnr TYPE mseg-mblnr,',
    '      lv_bktxt TYPE mkpf-bktxt, lv_year TYPE mkpf-mjahr,',
    '      lv_match TYPE i, lv_total TYPE i,',
    '      lv_op TYPE qamv-vorglfnr, lv_mer TYPE qamv-merknr.',
    'FIELD-SYMBOLS: <s> TYPE any, <v> TYPE any, <f> TYPE any.',
    'DEFINE a.',
    '  item-vbeln = &1. item-matnr = &2. item-charg = &3.',
    '  APPEND item TO items.',
    'END-OF-DEFINITION.',
    'START-OF-SELECTION.',
    ...samples.map(x => `a '${x.VBELN}' '${x.MATNR}' '${x.CHARG}'.`),
    '  LOOP AT items INTO item.',
    '    CLEAR: lv_order, lv_merged, lv_mblnr, lv_year,',
    '           lv_jr, lv_lot, lv_mat, lv_bktxt, lv_mic.',
    '    SELECT SINGLE aufnr mblnr mjahr',
    '      INTO (lv_order, lv_mblnr, lv_year) FROM mseg',
    "      WHERE charg = item-charg AND bwart = '101'.",
    '    IF lv_order IS INITIAL. CONTINUE. ENDIF.',
    '    SELECT SINGLE aufnr INTO lv_merged FROM afpo',
    '      WHERE mill_oc_aufnr_u = lv_order.',
    '    IF lv_merged IS INITIAL. CONTINUE. ENDIF.',
    '    SELECT SINGLE bktxt INTO lv_bktxt FROM mkpf',
    '      WHERE mblnr = lv_mblnr AND mjahr = lv_year.',
    '    SELECT SINGLE a~charg a~matnr INTO (lv_jr, lv_mat)',
    '      FROM mseg AS a INNER JOIN mkpf AS b',
    '      ON b~mblnr = a~mblnr AND b~mjahr = a~mjahr',
    "      WHERE a~aufnr = lv_merged AND a~bwart = '261'",
    "        AND a~matnr LIKE 'JR%' AND b~bktxt = lv_bktxt.",
    '    IF lv_jr IS INITIAL OR lv_jr(1) = 9. CONTINUE. ENDIF.',
    '    SELECT SINGLE prueflos INTO lv_lot FROM qals',
    "      WHERE charg = lv_jr AND art IN ('Z02','Z03').",
    '    IF lv_lot IS INITIAL. CONTINUE. ENDIF.',
    '    CLEAR: lv_total, lv_match, lv_exact.',
    "    SELECT mic INTO lv_mic FROM zmap_coa",
    "      WHERE matnr = item-matnr AND mapping = 'JR Base Film'",
    "      AND kunnr = space AND deletion = space.",
    '      ADD 1 TO lv_total.',
    '      SELECT COUNT( * ) INTO lv_n FROM qamv',
    '        WHERE prueflos = lv_lot AND verwmerkm = lv_mic.',
    '      IF lv_n > 0. ADD 1 TO lv_exact. CONTINUE. ENDIF.',
    '      CONCATENATE lv_mic(1) lv_mat+2(3) lv_mic+4(4)',
    '        INTO lv_alt.',
    '      CLEAR: lv_op, lv_mer.',
    '      SELECT SINGLE vorglfnr merknr INTO (lv_op, lv_mer)',
    '        FROM qamv WHERE prueflos = lv_lot',
    '        AND verwmerkm = lv_alt.',
    '      IF sy-subrc <> 0. CONTINUE. ENDIF.',
    '      SELECT COUNT( * ) INTO lv_n FROM qamr',
    '        WHERE prueflos = lv_lot AND vorglfnr = lv_op',
    "          AND merknr = lv_mer AND mittelwert <> 0.",
    '      IF lv_n > 0. ADD 1 TO lv_match. ENDIF.',
    '    ENDSELECT.',
    '    IF lv_match = 0. CONTINUE. ENDIF.',
    '    WRITE: / item-vbeln, item-matnr, item-charg,',
    '             lv_lot, lv_mat, / lv_order, lv_merged, lv_jr,',
    '             / lv_total, lv_exact, lv_match.',
    '  ENDLOOP.',
  ];
  console.log(server, 'sample size', samples.length);
  const response = await sap.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: code.map(LINE => ({ LINE })), WRITES: [] } });
  console.log(JSON.stringify({error: response.result?.ERRORMESSAGE ?? response.error, rows: response.result?.WRITES?.map(row => row.ZEILE)}));
}
process.exit(0);
