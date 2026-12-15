import fs from 'node:fs';
import { pathToFileURL } from 'node:url';

const MCP_ROOT = '/var/www/MCP/MCP SAP/sap-leader-mcp/src';
const { serverManager } = await import(pathToFileURL(`${MCP_ROOT}/server-manager.js`).href);
const { set_active_server } = await import(pathToFileURL(`${MCP_ROOT}/tools/server-tools.js`).href);
const { call_function } = await import(pathToFileURL(`${MCP_ROOT}/tools/query-tools.js`).href);

function parseArgs(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 1) {
    if (argv[i].startsWith('--') && i + 1 < argv.length) {
      args[argv[i].slice(2)] = argv[i + 1];
      i += 1;
    }
  }
  return args;
}

function toAbapLines(filePath) {
  const raw = fs.readFileSync(filePath, 'utf8').replace(/\r\n/g, '\n');
  const lines = raw.split('\n');
  if (lines.length > 0 && lines[lines.length - 1] === '') lines.pop();
  return lines.map((line) => ({ LINE: line }));
}

async function pushOne({ prog, file, pkg, title }) {
  const itSource = toAbapLines(file);
  const itTextpool = title
    ? [{ ID: 'R', KEY: '', ENTRY: title, LENGTH: title.length }]
    : [];
  const res = await call_function({
    function_name: 'Z_RFC_PROGRAM_UPDATE',
    parameters: {
      IV_PROGRAM_NAME: prog,
      IV_PACKAGE: pkg,
      IT_SOURCE: itSource,
      IT_TEXTPOOL: itTextpool,
    },
  });
  console.log(JSON.stringify({ prog, pkg, lines: itSource.length, result: res.result || res }, null, 2));
  if (!res?.result?.EV_SUCCESS) {
    throw new Error(`Push failed for ${prog}: ${JSON.stringify(res)}`);
  }
}

async function main() {
  const args = parseArgs(process.argv.slice(2));
  const srv = await set_active_server({ server_ref: 'S4-HANA' });
  if (!srv?.success) {
    throw new Error(`Failed to connect S4-HANA: ${JSON.stringify(srv)}`);
  }

  try {
    if (args.prog && args.file) {
      await pushOne({
        prog: args.prog.toUpperCase(),
        file: args.file,
        pkg: (args.pkg || '$TMP').toUpperCase(),
        title: args.title || args.prog.toUpperCase(),
      });
    } else if (args.mode === 'zsdf') {
      const baseDir =
        '/data/Projects/SAP/ABAP/subproject/S4HANA_CUSTOM_CODE_ASSESSMENT/outputs/ZSDF_INV_LOCAL_TRD_20261215';
      await pushOne({
        prog: 'ZSDF_INV_LOCAL',
        file: `${baseDir}/ZSDF_INV_LOCAL.abap`,
        pkg: '$ZSDF_INV',
        title: 'Form Billing',
      });
      await pushOne({
        prog: 'ZSDF_INV_LOCAL_TOP',
        file: `${baseDir}/ZSDF_INV_LOCAL_TOP.abap`,
        pkg: '$ZSDF_INV',
        title: 'Include ZSDF_INV_LOCAL_TOP',
      });
      await pushOne({
        prog: 'ZSDF_INV_LOCAL_F01',
        file: `${baseDir}/ZSDF_INV_LOCAL_F01_s4.abap`,
        pkg: '$ZSDF_INV',
        title: 'Include ZSDF_INV_LOCAL_F01',
      });
    } else {
      throw new Error('Usage: --mode zsdf OR --prog NAME --file PATH --pkg PKG [--title TITLE]');
    }
  } finally {
    await serverManager.disconnect?.();
    process.exit(0);
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
