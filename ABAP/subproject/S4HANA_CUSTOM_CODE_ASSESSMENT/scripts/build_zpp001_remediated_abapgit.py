#!/usr/bin/env python3
"""Build offline abapGit ZIP for remediated ZPP001 + FUGR ZSPO1 on ADB 130."""

from __future__ import annotations

import difflib
import json
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

BASE = Path("/data/Projects/SAP/ABAP/subproject/S4HANA_CUSTOM_CODE_ASSESSMENT")
ZPP001_SRC_DIR = BASE / "outputs" / "W4_SLITTING_TRD_20261214" / "ZPP001"
ZSPO1_SRC_DIR = BASE / "outputs" / "W4_SLITTING_TRD_20261214" / "ZSPO1"
OUT_ZIP = BASE / "outputs" / "ZPP001_OFFICIAL_REMEDIATED_ABAPGIT_20261216.zip"


def xml_elem_to_lines(elem: ET.Element, indent: int = 0) -> list[str]:
    """Serialize an XML Element deterministically without altering leaf text."""
    pad = " " * indent
    attrs = "".join(f' {k}="{escape(str(v))}"' for k, v in elem.attrib.items())
    children = list(elem)
    if not children:
        text = elem.text or ""
        if text == "":
            return [f"{pad}<{elem.tag}{attrs}/>"]
        return [f"{pad}<{elem.tag}{attrs}>{escape(text)}</{elem.tag}>"]
    lines = [f"{pad}<{elem.tag}{attrs}>"]
    for child in children:
        lines.extend(xml_elem_to_lines(child, indent + 1))
    lines.append(f"{pad}</{elem.tag}>")
    return lines


def wrap_abapgit_xml(serializer: str, values_children: list[ET.Element]) -> str:
    root = ET.Element(
        "abapGit",
        {
            "version": "v1.0.0",
            "serializer": serializer,
            "serializer_version": "v1.0.0",
        },
    )
    asx_abap = ET.SubElement(
        root,
        "asx:abap",
        {"xmlns:asx": "http://www.sap.com/abapxml", "version": "1.0"},
    )
    asx_values = ET.SubElement(asx_abap, "asx:values")
    for ch in values_children:
        asx_values.append(ch)
    body = "\n".join(xml_elem_to_lines(root))
    return '<?xml version="1.0" encoding="utf-8"?>\n' + body + "\n"


def add_dict_fields(
    parent: ET.Element, data: dict[str, object], keep_keys: list[str] | None = None
) -> None:
    keys = keep_keys if keep_keys is not None else list(data.keys())
    for k in keys:
        val = data.get(k)
        if val is None:
            continue
        sval = str(val)
        if sval == "":
            continue
        el = ET.SubElement(parent, k)
        el.text = sval


def build_dynpro_item(
    progname: str, dynnr: str, lines_dim: str, cols_dim: str, json_path: Path
) -> ET.Element:
    data = json.loads(json_path.read_text(encoding="utf-8"))["result"]
    assert data["DYNNR"] == dynnr, f"Expected dynpro {dynnr}, got {data['DYNNR']}"
    assert data["PROGNAME"] == progname, f"Expected {progname}, got {data['PROGNAME']}"

    item = ET.Element("item")

    header = ET.SubElement(item, "HEADER")
    for k, v in [
        ("PROGRAM", progname),
        ("SCREEN", dynnr),
        ("LANGUAGE", "E"),
        ("DESCRIPT", data["HEADER_TITLE"]),
        ("TYPE", data["HEADER_TYPE"]),
        ("NEXTSCREEN", data["NEXT_SCREEN"]),
        ("LINES", lines_dim),
        ("COLUMNS", cols_dim),
    ]:
        el = ET.SubElement(header, k)
        el.text = str(v)

    c_xml = "".join(x["LINE"] for x in data["CONTAINERS_JSON"]).lstrip("\ufeff")
    c_root = ET.fromstring(c_xml)
    containers = ET.SubElement(item, "CONTAINERS")
    for row in c_root.findall(".//RPY_DYCATT"):
        containers.append(row)

    f_xml = "".join(x["LINE"] for x in data["FIELDS_JSON"]).lstrip("\ufeff")
    f_root = ET.fromstring(f_xml)
    fields = ET.SubElement(item, "FIELDS")
    for row in f_root.findall(".//RPY_DYFATC"):
        outstyle = row.find("OUTPUTSTYLE")
        if outstyle is not None and outstyle.text is not None and outstyle.text.strip() == "":
            outstyle.text = ""
        if (
            progname == "SAPLZSPO1"
            and dynnr == "0700"
            and row.findtext("NAME") == "DISPLAY_MORE"
            and row.findtext("TYPE") == "TEXT"
        ):
            for tag in ("ICON_NAME", "ICON_QSPEC", "WITH_ICON"):
                el = row.find(tag)
                if el is not None:
                    el.text = ""
            txt_el = row.find("TEXT")
            if txt_el is None:
                txt_el = ET.SubElement(row, "TEXT")
            txt_el.text = "..."
        fields.append(row)

    flow_el = ET.SubElement(item, "FLOW_LOGIC")
    for fl in data["FLOW_LOGIC"]:
        row = ET.SubElement(flow_el, "RPY_DYFLOW")
        ln = ET.SubElement(row, "LINE")
        ln.text = fl["LINE"]

    return item


def build_cua_element(cua_json_path: Path) -> ET.Element:
    cua = json.loads(cua_json_path.read_text(encoding="utf-8"))["result"]
    cua_el = ET.Element("CUA")

    adm_data = dict(cua["ADM"])
    if not adm_data.get("MOD_LANGU"):
        adm_data["MOD_LANGU"] = "E"
    adm_el = ET.SubElement(cua_el, "ADM")
    add_dict_fields(adm_el, adm_data)

    table_tags = [
        ("STA", "RSMPE_STAT"),
        ("FUN", "RSMPE_FUNT"),
        ("MEN", "RSMPE_MEN"),
        ("MTX", "RSMPE_MNLT"),
        ("ACT", "RSMPE_ACT"),
        ("BUT", "RSMPE_BUT"),
        ("PFK", "RSMPE_PFK"),
        ("SET", "RSMPE_STAF"),
        ("DOC", "RSMPE_ATRT"),
        ("TIT", "RSMPE_TITT"),
        ("BIV", "RSMPE_BUTS"),
    ]
    for tbl_name, row_tag in table_tags:
        rows = cua.get(tbl_name) or []
        if not rows:
            continue
        tbl_el = ET.SubElement(cua_el, tbl_name)
        for r in rows:
            row_el = ET.SubElement(tbl_el, row_tag)
            add_dict_fields(row_el, r)

    return cua_el


def build_tpool_element(entries: list[tuple[str, str, str, int]]) -> ET.Element:
    tpool = ET.Element("TPOOL")
    for id_val, key_val, entry_val, length_val in entries:
        item = ET.SubElement(tpool, "item")
        el_id = ET.SubElement(item, "ID")
        el_id.text = id_val
        if key_val:
            el_key = ET.SubElement(item, "KEY")
            el_key.text = key_val
        el_entry = ET.SubElement(item, "ENTRY")
        el_entry.text = entry_val
        el_len = ET.SubElement(item, "LENGTH")
        el_len.text = str(length_val)
    return tpool


def build_progdir_element(
    name: str, subc: str, rload: str = "E", fixpt: str = "", uccheck: str = "X"
) -> ET.Element:
    el = ET.Element("PROGDIR")
    add_dict_fields(
        el,
        {
            "NAME": name,
            "SUBC": subc,
            "RLOAD": rload,
            "FIXPT": fixpt,
            "UCCHECK": uccheck,
        },
    )
    return el


def build_tran_xml(tcode: str, pgmna: str, dypno: str, ttext: str) -> str:
    tstc = ET.Element("TSTC")
    add_dict_fields(
        tstc,
        {
            "TCODE": tcode,
            "PGMNA": pgmna,
            "DYPNO": dypno,
            "CINFO": "gA==",
        },
    )
    tstcc = ET.Element("TSTCC")
    add_dict_fields(
        tstcc,
        {
            "TCODE": tcode,
            "S_WEBGUI": "1",
            "S_WIN32": "X",
            "S_PLATIN": "X",
        },
    )
    tstct = ET.Element("TSTCT")
    add_dict_fields(
        tstct,
        {
            "SPRSL": "E",
            "TCODE": tcode,
            "TTEXT": ttext,
        },
    )
    return wrap_abapgit_xml("LCL_OBJECT_TRAN", [tstc, tstcc, tstct])


def patch_top_lines(top_orig: str) -> str:
    top_lines = top_orig.splitlines()
    assert len(top_lines) == 1585, f"Unexpected TOP line count: {len(top_lines)}"
    assert top_lines[242] == "DATA: V_ZZ01  LIKE  ZZ01,", f"Line 243 mismatch: {top_lines[242]!r}"
    assert top_lines[244] == "      LINE  TYPE  P,", f"Line 245 mismatch: {top_lines[244]!r}"

    patched = list(top_lines)
    patched[242] = '*DATA: V_ZZ01  LIKE  ZZ01, " W4 PoC: unused ECC table reference'
    patched[244] = "DATA: LINE  TYPE  P,"
    diff_indices = [i + 1 for i, (a, b) in enumerate(zip(top_lines, patched)) if a != b]
    assert diff_indices == [243, 245], f"Unexpected TOP diff indices: {diff_indices}"
    return "\n".join(patched)


def patch_f01_lines(f01_orig: str) -> tuple[str, list[int]]:
    lines = f01_orig.splitlines()
    assert len(lines) == 16605, f"Unexpected F01 line count: {len(lines)}"
    patched = list(lines)

    # Exact 1-based line replacements: (line_no, expected_exact, replacement)
    replacements: list[tuple[int, str, str]] = [
        # 1. 9x BAPI_OBJCL_CHANGE: OBJECTKEY -> OBJECTKEY_LONG + Note 2438131 suppression
        (10800, "          OBJECTKEY          = VOBJEC", "          OBJECTKEY_LONG     = VOBJEC"),
        (10808, "          RETURN             = IT_RETURN2.", '          RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (11668, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (11676, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (12226, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (12234, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (13021, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (13029, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (14017, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (14025, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (14206, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (14214, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (14718, "      OBJECTKEY          = VOBJEC", "      OBJECTKEY_LONG     = VOBJEC"),
        (14726, "      RETURN             = IT_RETURN2.", '      RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (15187, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (15195, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        (16475, "        OBJECTKEY          = VOBJEC", "        OBJECTKEY_LONG     = VOBJEC"),
        (16483, "        RETURN             = IT_RETURN2.", '        RETURN             = IT_RETURN2. "#EC CI_USAGE_OK[2438131]'),
        # 2. 10x BAPI2017_GM_ITEM_CREATE-MATERIAL -> MATERIAL_LONG (also fixes L10920 MATNR Type-Conflict)
        (
            10903,
            "      SELECT SINGLE MATNR DWERK LGORT INTO (ITAB-MATERIAL, ITAB-PLANT, ITAB-STGE_LOC)",
            "      SELECT SINGLE MATNR DWERK LGORT INTO (ITAB-MATERIAL_LONG, ITAB-PLANT, ITAB-STGE_LOC)",
        ),
        (
            10920,
            "          MATNR                    = ITAB-MATERIAL",
            "          MATNR                    = ITAB-MATERIAL_LONG",
        ),
        (
            10974,
            "       WHERE MATNR = ITAB-MATERIAL.",
            "       WHERE MATNR = ITAB-MATERIAL_LONG.",
        ),
        (
            10993,
            "        ITAB_SOTOSO-MATERIAL       = ITAB-MATERIAL.",
            "        ITAB_SOTOSO-MATERIAL_LONG  = ITAB-MATERIAL_LONG.",
        ),
        (
            11020,
            "        ITAB_SOTOUN-MATERIAL       = ITAB-MATERIAL.",
            "        ITAB_SOTOUN-MATERIAL_LONG  = ITAB-MATERIAL_LONG.",
        ),
        (11962, "    ITAB-MATERIAL       = V_MATNR.", "    ITAB-MATERIAL_LONG  = V_MATNR."),
        (11987, "    ITAB-MATERIAL       = V_MATRAW.", "    ITAB-MATERIAL_LONG  = V_MATRAW."),
        (12001, "    ITAB-MATERIAL       = V_MATRAW.", "    ITAB-MATERIAL_LONG  = V_MATRAW."),
        (12613, "      ITAB-MATERIAL       = V_MATRAW.", "      ITAB-MATERIAL_LONG  = V_MATRAW."),
        (
            12651,
            "      ITAB-MATERIAL       = WA_INBATCH-MATNR.",
            "      ITAB-MATERIAL_LONG  = WA_INBATCH-MATNR.",
        ),
        # 3. 7x BAPI_GOODSMVT_CREATE + 1x BAPI_PROCORDCONF_CREATE_TT Note 2438131 suppressions
        (11060, "          RETURN                = ERRMSG.", '          RETURN                = ERRMSG. "#EC CI_USAGE_OK[2438131]'),
        (11210, "      RETURN                = ERRMSG_SOTOSO.", '      RETURN                = ERRMSG_SOTOSO. "#EC CI_USAGE_OK[2438131]'),
        (11262, "      RETURN                = ERRMSG_SOTOUN.", '      RETURN                = ERRMSG_SOTOUN. "#EC CI_USAGE_OK[2438131]'),
        (12025, "            .", '            . "#EC CI_USAGE_OK[2438131]'),
        (12314, "      RETURN                = ERRMSG.", '      RETURN                = ERRMSG. "#EC CI_USAGE_OK[2438131]'),
        (12734, "        RETURN                = ERRMSG.", '        RETURN                = ERRMSG. "#EC CI_USAGE_OK[2438131]'),
        (14794, "        RETURN                = ERRMSG_TRSFR.", '        RETURN                = ERRMSG_TRSFR. "#EC CI_USAGE_OK[2438131]'),
        (14882, "      RETURN                = ERRMSG_SCRAP.", '      RETURN                = ERRMSG_SCRAP. "#EC CI_USAGE_OK[2438131]'),
        # 4. CHECKING_LOCK_MATNR: V_PESAN(150) + dynamic MCH1 enqueue GARG offset
        (15985, "        V_PESAN(100).", "        V_PESAN(150),\n        LV_GARG_OFF TYPE I."),
        (
            16000,
            "  CONCATENATE SY-MANDT V_LMAT INTO V_GARG.",
            "  CONCATENATE SY-MANDT V_LMAT INTO V_GARG RESPECTING BLANKS.\n"
            "  DESCRIBE FIELD V_LMAT LENGTH LV_GARG_OFF IN CHARACTER MODE.\n"
            "  LV_GARG_OFF = 3 + LV_GARG_OFF.",
        ),
        (16007, "  V_GARG+21(10) = IN_CHARG1.", "  V_GARG+LV_GARG_OFF(10) = IN_CHARG1."),
        (16014, "  V_GARG+21(10) = IN_CHARG2.", "  V_GARG+LV_GARG_OFF(10) = IN_CHARG2."),
        (16021, "  V_GARG+21(10) = IN_CHARG3.", "  V_GARG+LV_GARG_OFF(10) = IN_CHARG3."),
    ]

    changed_orig_lines: list[int] = []
    for ln, expected, replacement in replacements:
        actual = lines[ln - 1]
        assert actual == expected, f"F01 line {ln} mismatch: expected {expected!r}, got {actual!r}"
        patched[ln - 1] = replacement
        changed_orig_lines.append(ln)

    out_lines: list[str] = []
    for entry in patched:
        out_lines.extend(entry.split("\n"))
    return "\n".join(out_lines), changed_orig_lines


def build_zspo1_fugr_xml() -> str:
    areat_el = ET.Element("AREAT")
    areat_el.text = "Dialog Popup"

    includes_el = ET.Element("INCLUDES")
    for inc in [
        "LZSPO1F01",
        "LZSPO1F02",
        "LZSPO1F03",
        "LZSPO1I01",
        "LZSPO1O01",
        "LZSPO1TOP",
        "SAPLZSPO1",
    ]:
        s = ET.SubElement(includes_el, "SOBJ_NAME")
        s.text = inc

    fm_if = json.loads((ZSPO1_SRC_DIR / "ZPOPUP_TO_CONFIRM_interface.json").read_text(encoding="utf-8"))["interface"]

    functions_el = ET.Element("FUNCTIONS")
    fn_item = ET.SubElement(functions_el, "item")
    ET.SubElement(fn_item, "FUNCNAME").text = "ZPOPUP_TO_CONFIRM"
    ET.SubElement(fn_item, "SHORT_TEXT").text = "Standard dialog Popup"

    imp_el = ET.SubElement(fn_item, "IMPORT")
    for row in fm_if["IMPORT_PARAMETER"]:
        r_el = ET.SubElement(imp_el, "RSIMP")
        add_dict_fields(r_el, row)

    exp_el = ET.SubElement(fn_item, "EXPORT")
    for row in fm_if["EXPORT_PARAMETER"]:
        r_el = ET.SubElement(exp_el, "RSEXP")
        add_dict_fields(r_el, row)

    tbl_el = ET.SubElement(fn_item, "TABLES")
    for row in fm_if["TABLES_PARAMETER"]:
        r_el = ET.SubElement(tbl_el, "RSTBL")
        add_dict_fields(r_el, row)

    exc_el = ET.SubElement(fn_item, "EXCEPTION")
    for row in fm_if["EXCEPTION_LIST"]:
        r_el = ET.SubElement(exc_el, "RSEXC")
        add_dict_fields(r_el, row)

    doc_el = ET.SubElement(fn_item, "DOCUMENTATION")
    for row in fm_if["P_DOCU"]:
        row_clean = dict(row)
        row_clean["INDEX"] = ""
        r_el = ET.SubElement(doc_el, "RSFDO")
        add_dict_fields(r_el, row_clean)

    dynpros_el = ET.Element("DYNPROS")
    dynpros_el.append(build_dynpro_item("SAPLZSPO1", "0500", "006", "084", ZSPO1_SRC_DIR / "dynpro_0500.json"))
    dynpros_el.append(build_dynpro_item("SAPLZSPO1", "0600", "022", "084", ZSPO1_SRC_DIR / "dynpro_0600.json"))
    dynpros_el.append(build_dynpro_item("SAPLZSPO1", "0700", "023", "085", ZSPO1_SRC_DIR / "dynpro_0700.json"))

    cua_el = build_cua_element(ZSPO1_SRC_DIR / "cua.json")

    return wrap_abapgit_xml(
        "LCL_OBJECT_FUGR",
        [areat_el, includes_el, functions_el, dynpros_el, cua_el],
    )


def main() -> None:
    main_abap = (ZPP001_SRC_DIR / "ZPPI_SR_PROCESS.abap").read_text(encoding="utf-8")
    top_orig = (ZPP001_SRC_DIR / "ZPPI_SR_PROCESS_TOP.abap").read_text(encoding="utf-8")
    f01_orig = (ZPP001_SRC_DIR / "ZPPI_SR_PROCESS_F01.abap").read_text(encoding="utf-8")

    assert len(main_abap.splitlines()) == 34
    top_abap = patch_top_lines(top_orig)
    f01_abap, changed_lines = patch_f01_lines(f01_orig)

    dot_abapgit = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">\n'
        " <asx:values>\n"
        "  <DATA>\n"
        "   <NAME>ZPP001 Official PoC</NAME>\n"
        "   <MASTER_LANGUAGE>E</MASTER_LANGUAGE>\n"
        "   <STARTING_FOLDER>/src/</STARTING_FOLDER>\n"
        "   <FOLDER_LOGIC>PREFIX</FOLDER_LOGIC>\n"
        "  </DATA>\n"
        " </asx:values>\n"
        "</asx:abap>\n"
    )

    devc_el = ET.Element("DEVC")
    ctext_el = ET.SubElement(devc_el, "CTEXT")
    ctext_el.text = "ZPP001 Official PoC (W4 Slitting)"
    pkg_xml = wrap_abapgit_xml("LCL_OBJECT_DEVC", [devc_el])

    # ZPPI_SR_PROCESS XML
    dynpros_el = ET.Element("DYNPROS")
    dynpros_el.append(build_dynpro_item("ZPPI_SR_PROCESS", "2000", "027", "120", ZPP001_SRC_DIR / "dynpro_2000.json"))
    dynpros_el.append(build_dynpro_item("ZPPI_SR_PROCESS", "3000", "020", "100", ZPP001_SRC_DIR / "dynpro_3000.json"))
    cua_el = build_cua_element(ZPP001_SRC_DIR / "cua.json")
    main_tpool = build_tpool_element([("R", "", "Slitting Process - Batch Defined Enhancement", 44)])
    main_xml = wrap_abapgit_xml(
        "LCL_OBJECT_PROG",
        [
            build_progdir_element("ZPPI_SR_PROCESS", "1", rload="E", fixpt="X", uccheck="X"),
            dynpros_el,
            cua_el,
            main_tpool,
        ],
    )

    top_tpool = build_tpool_element([("R", "", "Include ZPPI_SR_PROCESS_TOP", 27)])
    top_xml = wrap_abapgit_xml(
        "LCL_OBJECT_PROG",
        [
            build_progdir_element("ZPPI_SR_PROCESS_TOP", "I", rload="E", fixpt="", uccheck="X"),
            top_tpool,
        ],
    )

    f01_tpool = build_tpool_element([("R", "", "Include ZPPI_SR_PROCESS_F01", 27)])
    f01_xml = wrap_abapgit_xml(
        "LCL_OBJECT_PROG",
        [
            build_progdir_element("ZPPI_SR_PROCESS_F01", "I", rload="E", fixpt="", uccheck="X"),
            f01_tpool,
        ],
    )

    zpp001_tran_xml = build_tran_xml("ZPP001", "ZPPI_SR_PROCESS", "1000", "Slitting Program")
    zpp001_wo_val_tran_xml = build_tran_xml("ZPP001_WO_VAL", "ZPPI_SR_PROCESS", "1000", "Slitting Process")

    load_map_abap = """\
REPORT zppr_zpp001_load_map.

PARAMETERS: p_tab  TYPE tabname OBLIGATORY,
            p_test TYPE char1 DEFAULT 'X' OBLIGATORY.

DATA: lt_files  TYPE filetable,
      ls_file   TYPE file_table,
      lv_f_rc   TYPE i,
      lv_action TYPE i,
      lt_lines  TYPE STANDARD TABLE OF string,
      lv_file   TYPE string,
      lv_line   TYPE string,
      lv_data   TYPE string,
      lv_nl     TYPE string,
      lv_rc     TYPE i,
      lv_msg    TYPE string,
      lv_saved  TYPE char1,
      lv_in     TYPE i,
      lv_ins    TYPE i,
      lv_upd    TYPE i,
      lv_unch   TYPE i,
      lv_del    TYPE i,
      lv_rej    TYPE i,
      lv_err    TYPE string.

START-OF-SELECTION.
  CALL METHOD cl_gui_frontend_services=>file_open_dialog
    EXPORTING
      window_title            = 'Select Mapping TSV File'
      file_filter             = 'TSV Files (*.tsv)|*.tsv|All Files (*.*)|*.*'
    CHANGING
      file_table              = lt_files
      rc                      = lv_f_rc
      user_action             = lv_action
    EXCEPTIONS
      file_open_dialog_failed = 1
      cntl_error              = 2
      error_no_gui            = 3
      not_supported_by_gui    = 4
      OTHERS                  = 5.
  IF sy-subrc <> 0 OR lv_action = cl_gui_frontend_services=>action_cancel.
    WRITE: / 'FILE_OPEN_DIALOG_FAILED SY-SUBRC =', sy-subrc.
    EXIT.
  ENDIF.

  READ TABLE lt_files INTO ls_file INDEX 1.
  IF sy-subrc <> 0.
    WRITE: / 'NO_FILE_SELECTED'.
    EXIT.
  ENDIF.
  lv_file = ls_file-filename.

  CALL METHOD cl_gui_frontend_services=>gui_upload
    EXPORTING
      filename                = lv_file
      filetype                = 'ASC'
      codepage                = '4110'
    CHANGING
      data_tab                = lt_lines
    EXCEPTIONS
      file_open_error         = 1
      file_read_error         = 2
      no_batch                = 3
      gui_refuse_filetransfer = 4
      invalid_type            = 5
      no_authority            = 6
      unknown_error           = 7
      bad_data_format         = 8
      header_not_allowed      = 9
      separator_not_allowed   = 10
      header_too_long         = 11
      unknown_dp_error        = 12
      access_denied           = 13
      dp_out_of_memory        = 14
      disk_full               = 15
      dp_timeout              = 16
      not_supported_by_gui    = 17
      error_no_gui            = 18
      OTHERS                  = 19.
  IF sy-subrc <> 0.
    WRITE: / 'GUI_UPLOAD_FAILED SY-SUBRC =', sy-subrc.
    EXIT.
  ENDIF.

  lv_nl = cl_abap_char_utilities=>newline.
  CLEAR lv_data.
  LOOP AT lt_lines INTO lv_line.
    IF sy-tabix = 1.
      lv_data = lv_line.
    ELSE.
      CONCATENATE lv_data lv_nl lv_line INTO lv_data.
    ENDIF.
  ENDLOOP.

  CALL FUNCTION 'Z_POC_CUST_LOAD'
    EXPORTING
      iv_tabname   = p_tab
      iv_action    = 'M'
      iv_test      = p_test
      iv_classes   = 'CGE'
      iv_data      = lv_data
    IMPORTING
      ev_rc        = lv_rc
      ev_message   = lv_msg
      ev_saved     = lv_saved
      ev_rows_in   = lv_in
      ev_inserted  = lv_ins
      ev_updated   = lv_upd
      ev_unchanged = lv_unch
      ev_deleted   = lv_del
      ev_rejected  = lv_rej
      ev_errors    = lv_err.

  WRITE: / 'TAB     :', p_tab,
         / 'TEST    :', p_test,
         / 'RC      :', lv_rc,
         / 'SAVED   :', lv_saved,
         / 'ROWS_IN :', lv_in,
         / 'INS/UPD/UNCH/REJ:', lv_ins, lv_upd, lv_unch, lv_rej,
         / 'MESSAGE :', lv_msg.
  IF lv_err IS NOT INITIAL.
    WRITE: / 'ERRORS  :', lv_err.
  ENDIF."""

    load_map_tpool = build_tpool_element(
        [("R", "", "ZPP001 PoC Mapping TSV Loader (Z_POC_CUST_LOAD)", 47)]
    )
    load_map_xml = wrap_abapgit_xml(
        "LCL_OBJECT_PROG",
        [
            build_progdir_element("ZPPR_ZPP001_LOAD_MAP", "1", rload="E", fixpt="X", uccheck="X"),
            load_map_tpool,
        ],
    )

    files: dict[str, str] = {
        ".abapgit.xml": dot_abapgit,
        "src/package.devc.xml": pkg_xml,
        "src/zppi_sr_process.prog.abap": main_abap,
        "src/zppi_sr_process.prog.xml": main_xml,
        "src/zppi_sr_process_top.prog.abap": top_abap,
        "src/zppi_sr_process_top.prog.xml": top_xml,
        "src/zppi_sr_process_f01.prog.abap": f01_abap,
        "src/zppi_sr_process_f01.prog.xml": f01_xml,
        "src/zppr_zpp001_load_map.prog.abap": load_map_abap,
        "src/zppr_zpp001_load_map.prog.xml": load_map_xml,
        "src/zpp001.tran.xml": zpp001_tran_xml,
        "src/zpp001_wo_val.tran.xml": zpp001_wo_val_tran_xml,
        "src/zspo1.fugr.xml": build_zspo1_fugr_xml(),
        "src/zspo1.fugr.zpopup_to_confirm.abap": (ZSPO1_SRC_DIR / "LZSPO1U01.abap").read_text(encoding="utf-8"),
    }

    zspo1_includes = [
        ("SAPLZSPO1", "F", "E", "X"),
        ("LZSPO1TOP", "I", "", "X"),
        ("LZSPO1F01", "I", "E", ""),
        ("LZSPO1F02", "I", "E", ""),
        ("LZSPO1F03", "I", "E", ""),
        ("LZSPO1I01", "I", "E", ""),
        ("LZSPO1O01", "I", "E", ""),
    ]
    for inc_name, subc, rload, fixpt in zspo1_includes:
        lower = inc_name.lower()
        files[f"src/zspo1.fugr.{lower}.abap"] = (ZSPO1_SRC_DIR / f"{inc_name}.abap").read_text(encoding="utf-8")
        files[f"src/zspo1.fugr.{lower}.xml"] = wrap_abapgit_xml(
            "LCL_OBJECT_PROG",
            [
                build_progdir_element(inc_name, subc, rload=rload, fixpt=fixpt, uccheck="X"),
                ET.Element("TPOOL"),
            ],
        )

    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for fname, content in files.items():
            if fname.endswith(".xml"):
                ET.fromstring(content.encode("utf-8"))
            zf.writestr(fname, content.encode("utf-8"))

    with zipfile.ZipFile(OUT_ZIP, "r") as zf:
        assert zf.testzip() is None
        names = zf.namelist()
        assert names == list(files.keys())
        for fname in names:
            raw = zf.read(fname).decode("utf-8")
            if fname.endswith(".xml"):
                ET.fromstring(raw)

    print(f"Created {OUT_ZIP} ({OUT_ZIP.stat().st_size} bytes) with {len(files)} entries.")
    print(f"F01 patched {len(changed_lines)} source positions; new line count = {len(f01_abap.splitlines())}")
    print("\n=== Unified diff on ZPPI_SR_PROCESS_F01 (context=1) ===")
    for ln in difflib.unified_diff(f01_orig.splitlines(), f01_abap.splitlines(), lineterm="", n=1):
        print(ln)


if __name__ == "__main__":
    main()
