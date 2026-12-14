#!/usr/bin/env python3
"""Build offline abapGit ZIP for official ZPP001 PoC on S/4HANA ADB 130."""

from __future__ import annotations

import difflib
import json
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

BASE = Path("/data/Projects/SAP/ABAP/subproject/S4HANA_CUSTOM_CODE_ASSESSMENT")
SRC_DIR = BASE / "outputs" / "W4_SLITTING_TRD_20261214" / "ZPP001"
OUT_ZIP = BASE / "outputs" / "ZPP001_OFFICIAL_POC_ABAPGIT_20261214.zip"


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


def add_dict_fields(parent: ET.Element, data: dict[str, object], keep_keys: list[str] | None = None) -> None:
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


def build_dynpro_item(dynnr: str, lines_dim: str, cols_dim: str, json_path: Path) -> ET.Element:
    data = json.loads(json_path.read_text(encoding="utf-8"))["result"]
    assert data["DYNNR"] == dynnr
    assert data["PROGNAME"] == "ZPPI_SR_PROCESS"

    item = ET.Element("item")

    header = ET.SubElement(item, "HEADER")
    for k, v in [
        ("PROGRAM", "ZPPI_SR_PROCESS"),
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

    # CONTAINERS
    c_xml = "".join(x["LINE"] for x in data["CONTAINERS_JSON"]).lstrip("\ufeff")
    c_root = ET.fromstring(c_xml)
    containers = ET.SubElement(item, "CONTAINERS")
    for row in c_root.findall(".//RPY_DYCATT"):
        containers.append(row)

    # FIELDS
    f_xml = "".join(x["LINE"] for x in data["FIELDS_JSON"]).lstrip("\ufeff")
    f_root = ET.fromstring(f_xml)
    fields = ET.SubElement(item, "FIELDS")
    for row in f_root.findall(".//RPY_DYFATC"):
        outstyle = row.find("OUTPUTSTYLE")
        if outstyle is not None and outstyle.text is not None and outstyle.text.strip() == "":
            outstyle.text = ""
        fields.append(row)

    # FLOW_LOGIC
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


def main() -> None:
    main_abap = (SRC_DIR / "ZPPI_SR_PROCESS.abap").read_text(encoding="utf-8")
    top_orig = (SRC_DIR / "ZPPI_SR_PROCESS_TOP.abap").read_text(encoding="utf-8")
    f01_abap = (SRC_DIR / "ZPPI_SR_PROCESS_F01.abap").read_text(encoding="utf-8")

    # Apply strictly the approved 2-line V_ZZ01 comment fix in TOP
    top_lines = top_orig.splitlines()
    assert len(top_lines) == 1585, f"Unexpected TOP line count: {len(top_lines)}"
    assert top_lines[242] == "DATA: V_ZZ01  LIKE  ZZ01,", f"Line 243 mismatch: {top_lines[242]!r}"
    assert top_lines[244] == "      LINE  TYPE  P,", f"Line 245 mismatch: {top_lines[244]!r}"

    top_patched_lines = list(top_lines)
    top_patched_lines[242] = '*DATA: V_ZZ01  LIKE  ZZ01, " W4 PoC: unused ECC table reference'
    top_patched_lines[244] = "DATA: LINE  TYPE  P,"
    top_abap = "\n".join(top_patched_lines)

    # Assert exact 2-line diff on TOP
    diff_indices = [
        i + 1
        for i, (a, b) in enumerate(zip(top_lines, top_patched_lines))
        if a != b
    ]
    assert diff_indices == [243, 245], f"Unexpected diff indices: {diff_indices}"
    assert len(main_abap.splitlines()) == 34
    assert len(f01_abap.splitlines()) == 16605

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

    # Main PROG XML (PROGDIR + DYNPROS + CUA + TPOOL)
    dynpros_el = ET.Element("DYNPROS")
    dynpros_el.append(build_dynpro_item("2000", "027", "120", SRC_DIR / "dynpro_2000.json"))
    dynpros_el.append(build_dynpro_item("3000", "020", "100", SRC_DIR / "dynpro_3000.json"))

    cua_el = build_cua_element(SRC_DIR / "cua.json")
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

    files: dict[str, str] = {
        ".abapgit.xml": dot_abapgit,
        "src/package.devc.xml": pkg_xml,
        "src/zppi_sr_process.prog.abap": main_abap,
        "src/zppi_sr_process.prog.xml": main_xml,
        "src/zppi_sr_process_top.prog.abap": top_abap,
        "src/zppi_sr_process_top.prog.xml": top_xml,
        "src/zppi_sr_process_f01.prog.abap": f01_abap,
        "src/zppi_sr_process_f01.prog.xml": f01_xml,
        "src/zpp001.tran.xml": zpp001_tran_xml,
        "src/zpp001_wo_val.tran.xml": zpp001_wo_val_tran_xml,
    }

    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for fname, content in files.items():
            if fname.endswith(".xml"):
                ET.fromstring(content.encode("utf-8"))
            zf.writestr(fname, content.encode("utf-8"))

    # Verify ZIP integrity and every XML member
    with zipfile.ZipFile(OUT_ZIP, "r") as zf:
        bad = zf.testzip()
        assert bad is None, f"Corrupt ZIP entry: {bad}"
        names = zf.namelist()
        assert names == list(files.keys()), f"File list mismatch: {names}"
        for fname in names:
            raw = zf.read(fname).decode("utf-8")
            if fname.endswith(".xml"):
                ET.fromstring(raw)

    print(f"Created {OUT_ZIP} ({OUT_ZIP.stat().st_size} bytes) with {len(files)} entries.")
    print("Verified TOP diff lines:", diff_indices)
    for ln in difflib.unified_diff(top_lines, top_patched_lines, lineterm="", n=1):
        print(" ", ln)


if __name__ == "__main__":
    main()
