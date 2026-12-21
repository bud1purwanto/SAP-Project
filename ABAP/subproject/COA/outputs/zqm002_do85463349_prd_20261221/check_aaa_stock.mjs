import { HANDLERS as sap } from '/var/www/MCP/MCP SAP/sap-leader-mcp/src/tool-registry.js';
for (const server of ['sandbox-new', 'dev']) {
  await sap.set_active_server({ server_ref: server });
  async function read(table, fields, where, rowcount = 30) {
    console.log("reading", server, table);
    const result = await sap.read_table({ server, table, fields: fields.split(' '), where, rowcount });
    if (!result.rows) throw new Error(JSON.stringify(result));
    return result.rows;
  }
  const t = {
    versions: await read('MKAL', 'VERID STLAL PLNNR ALNAL BDATU', ["MATNR = 'SRAABI' AND WERKS = '2000'"], 80),
    bom: await read('MAST', 'STLAN STLNR STLAL', ["MATNR = 'SRAABI' AND WERKS = '2000'"], 80),
    sales: await read('MVKE', 'MATNR VKORG VTWEG DWERK', ["MATNR = 'SRAABI' AND VKORG = '1000'"]),
    customer: await read('KNVV', 'KUNNR VKORG VTWEG SPART', ["KUNNR IN ('1141000514','1141000004') AND VKORG = '1000'"]),
    srTrace: await read('MSEG', 'AUFNR MBLNR CHARG LGORT MENGE', [
      server === 'dev' ? "CHARG = '0000405751'" : "CHARG = '0000410838'",
      "AND BWART = '101' AND MATNR = 'SRAABI'",
    ]),
  };
  console.log(server, JSON.stringify(t));
  const lines = [
    'REPORT zcoa_test_stock.',
    'DATA: BEGIN OF s, matnr TYPE mchb-matnr,',
    '  charg TYPE mchb-charg, lgort TYPE mchb-lgort,',
    '  clabs TYPE mchb-clabs, prueflos TYPE qals-prueflos,',
    '  END OF s, stocks LIKE STANDARD TABLE OF s,',
    '  actual TYPE qamv-verwmerkm,',
    '  registered TYPE qamv-verwmerkm,',
    '  n TYPE i, total TYPE i,',
    '  mean TYPE qamr-mittelwert,',
    '  mapped TYPE STANDARD TABLE OF qamv-verwmerkm.',
    "SELECT mic INTO TABLE mapped FROM zmap_coa",
    "  WHERE matnr = 'SRAABI' AND mapping = 'JR Base Film'",
    "  AND kunnr = space AND deletion = space.",
    'SELECT a~matnr a~charg a~lgort a~clabs b~prueflos',
    '  INTO TABLE stocks FROM mchb AS a INNER JOIN qals AS b',
    '  ON b~matnr = a~matnr AND b~charg = a~charg',
    "  UP TO 500 ROWS WHERE a~matnr LIKE 'JRA%'",
    "  AND a~matnr <> 'JRAABI' AND a~werks = '2000'",
    "  AND a~clabs > 1 AND b~art IN ('Z02','Z03')",
    '  ORDER BY a~charg DESCENDING.',
    'LOOP AT stocks INTO s.',
    '  CLEAR n.',
    '  LOOP AT mapped INTO registered.',
    '    CONCATENATE registered(1) s-matnr+2(3) registered+4(4)',
    '      INTO actual.',
    '    SELECT SINGLE a~mittelwert INTO mean',
    '      FROM qamr AS a INNER JOIN qamv AS b',
    '      ON a~prueflos = b~prueflos AND',
    '      a~vorglfnr = b~vorglfnr AND a~merknr = b~merknr',
    '      WHERE b~prueflos = s-prueflos AND b~verwmerkm = actual',
    '        AND a~mittelwert <> 0.',
    '    IF sy-subrc = 0. ADD 1 TO n. ENDIF.',
    '  ENDLOOP.',
    '  IF n < 7. CONTINUE. ENDIF.',
    '  WRITE: / s-matnr, s-charg, s-lgort,',
    '         s-clabs, s-prueflos, n.',
    '  ADD 1 TO total. IF total >= 8. EXIT. ENDIF.',
    'ENDLOOP.',
  ];
  const r = await sap.call_function({ function_name: 'RFC_ABAP_INSTALL_AND_RUN',
    parameters: { PROGRAM: lines.map(LINE => ({ LINE })), WRITES: [] } });
  console.log(server, JSON.stringify({ error: r.result?.ERRORMESSAGE, stock: r.result?.WRITES }));
}
process.exit(0);
