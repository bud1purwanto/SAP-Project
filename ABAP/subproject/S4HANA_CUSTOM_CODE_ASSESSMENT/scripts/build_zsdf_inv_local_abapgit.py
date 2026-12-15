#!/usr/bin/env python3
"""Build offline abapGit ZIP for ZSDF_INV_LOCAL PoC on S/4HANA ADB 130."""

from __future__ import annotations

import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path
from xml.sax.saxutils import escape

BASE = Path("/data/Projects/SAP/ABAP/subproject/S4HANA_CUSTOM_CODE_ASSESSMENT")
SRC_DIR = BASE / "outputs" / "ZSDF_INV_LOCAL_TRD_20261215"
OUT_ZIP = BASE / "outputs" / "ZSDF_INV_LOCAL_POC_ABAPGIT_20261215.zip"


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


def add_dict_fields(parent: ET.Element, data: dict[str, object]) -> None:
    for k, val in data.items():
        if val is None:
            continue
        sval = str(val)
        if sval == "":
            continue
        el = ET.SubElement(parent, k)
        el.text = sval


def build_dtel_xml(dd04v_data: dict[str, str]) -> str:
    dd04v = ET.Element("DD04V")
    add_dict_fields(dd04v, dd04v_data)
    return wrap_abapgit_xml("LCL_OBJECT_DTEL", [dd04v])


def build_tabl_xml(
    dd02v_data: dict[str, str],
    fields: list[dict[str, str]],
    dd09l_data: dict[str, str] | None = None,
) -> str:
    children: list[ET.Element] = []

    dd02v = ET.Element("DD02V")
    add_dict_fields(dd02v, dd02v_data)
    children.append(dd02v)

    if dd09l_data is not None:
        dd09l = ET.Element("DD09L")
        add_dict_fields(dd09l, dd09l_data)
        children.append(dd09l)

    dd03p_table = ET.Element("DD03P_TABLE")
    for fld in fields:
        row = ET.SubElement(dd03p_table, "DD03P")
        add_dict_fields(row, fld)
    children.append(dd03p_table)

    return wrap_abapgit_xml("LCL_OBJECT_TABL", children)


def build_prog_xml(
    name: str,
    subc: str,
    title: str,
    fixpt: str = "",
    uccheck: str = "X",
) -> str:
    progdir = ET.Element("PROGDIR")
    add_dict_fields(
        progdir,
        {
            "NAME": name,
            "SUBC": subc,
            "RLOAD": "E",
            "FIXPT": fixpt,
            "UCCHECK": uccheck,
        },
    )
    tpool = ET.Element("TPOOL")
    item = ET.SubElement(tpool, "item")
    add_dict_fields(
        item,
        {
            "ID": "R",
            "ENTRY": title,
            "LENGTH": str(len(title)),
        },
    )
    return wrap_abapgit_xml("LCL_OBJECT_PROG", [progdir, tpool])


def elem_field(
    fieldname: str,
    rollname: str,
    keyflag: str = "",
    notnull: str = "",
    shlporigin: str = "",
) -> dict[str, str]:
    return {
        "FIELDNAME": fieldname,
        "KEYFLAG": keyflag,
        "ROLLNAME": rollname,
        "ADMINFIELD": "0",
        "NOTNULL": notnull,
        "SHLPORIGIN": shlporigin,
        "COMPTYPE": "E",
    }


def predef_field(
    fieldname: str,
    inttype: str,
    intlen: str,
    datatype: str,
    leng: str,
    decimals: str = "",
    keyflag: str = "",
    notnull: str = "",
) -> dict[str, str]:
    return {
        "FIELDNAME": fieldname,
        "KEYFLAG": keyflag,
        "ADMINFIELD": "0",
        "INTTYPE": inttype,
        "INTLEN": intlen,
        "NOTNULL": notnull,
        "DATATYPE": datatype,
        "LENG": leng,
        "DECIMALS": decimals,
    }


def main() -> None:
    main_abap = (SRC_DIR / "ZSDF_INV_LOCAL.abap").read_text(encoding="utf-8")
    top_abap = (SRC_DIR / "ZSDF_INV_LOCAL_TOP.abap").read_text(encoding="utf-8")
    f01_abap = (SRC_DIR / "ZSDF_INV_LOCAL_F01_s4.abap").read_text(encoding="utf-8")

    assert len(main_abap.splitlines()) == 15
    assert len(top_abap.splitlines()) == 294
    assert len(f01_abap.splitlines()) == 3192

    dot_abapgit = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<asx:abap xmlns:asx="http://www.sap.com/abapxml" version="1.0">\n'
        " <asx:values>\n"
        "  <DATA>\n"
        "   <NAME>ZSDF_INV_LOCAL PoC</NAME>\n"
        "   <MASTER_LANGUAGE>E</MASTER_LANGUAGE>\n"
        "   <STARTING_FOLDER>/src/</STARTING_FOLDER>\n"
        "   <FOLDER_LOGIC>PREFIX</FOLDER_LOGIC>\n"
        "  </DATA>\n"
        " </asx:values>\n"
        "</asx:abap>\n"
    )

    devc_el = ET.Element("DEVC")
    ET.SubElement(devc_el, "CTEXT").text = "ZSDF_INV_LOCAL PoC (Invoice Local 9999)"
    pkg_xml = wrap_abapgit_xml("LCL_OBJECT_DEVC", [devc_el])

    dtel_zinv_street = build_dtel_xml(
        {
            "ROLLNAME": "ZINV_STREET",
            "DDLANGUAGE": "E",
            "DATATYPE": "CHAR",
            "LENG": "000160",
            "OUTPUTLEN": "000160",
            "DDTEXT": "Invoice Street",
            "DTELMASTER": "E",
        }
    )
    dtel_zzjabatan = build_dtel_xml(
        {
            "ROLLNAME": "ZZJABATAN",
            "DDLANGUAGE": "E",
            "DOMNAME": "CHAR50",
            "HEADLEN": "08",
            "SCRLEN1": "10",
            "SCRLEN2": "20",
            "SCRLEN3": "40",
            "DDTEXT": "Jabatan",
            "SCRTEXT_S": "Jabatan",
            "SCRTEXT_M": "Jabatan",
            "SCRTEXT_L": "Jabatan",
            "DTELMASTER": "E",
            "REFKIND": "D",
        }
    )
    dtel_zznama = build_dtel_xml(
        {
            "ROLLNAME": "ZZNAMA",
            "DDLANGUAGE": "E",
            "DOMNAME": "CHAR50",
            "HEADLEN": "08",
            "SCRLEN1": "10",
            "SCRLEN2": "20",
            "SCRLEN3": "40",
            "DDTEXT": "Nama",
            "SCRTEXT_S": "Nama",
            "SCRTEXT_M": "Nama",
            "SCRTEXT_L": "Nama",
            "DTELMASTER": "E",
            "REFKIND": "D",
        }
    )

    tabl_zconv_flw = build_tabl_xml(
        dd02v_data={
            "TABNAME": "ZCONV_FLW",
            "DDLANGUAGE": "E",
            "TABCLASS": "TRANSP",
            "CLIDEP": "X",
            "DDTEXT": "Table Conversion Maintenance 3 Digit to 2 Digit - Flow",
            "CONTFLAG": "A",
            "EXCLASS": "0",
        },
        dd09l_data={
            "TABNAME": "ZCONV_FLW",
            "AS4LOCAL": "A",
            "TABKAT": "2",
            "TABART": "APPL1",
            "BUFALLOW": "N",
        },
        fields=[
            elem_field("MANDT", "MANDT", keyflag="X", notnull="X"),
            elem_field("VBELN", "VBELN_VA", keyflag="X", notnull="X"),
            elem_field("VBELNL", "VBELN_VL", keyflag="X", notnull="X"),
            elem_field("VBELNF", "VBELN_VF"),
            elem_field("STDLV", "FLAG", shlporigin="F"),
            elem_field("STINV", "FLAG", shlporigin="F"),
            elem_field("CHGBY", "UNAME"),
            elem_field("CHGON", "DATUM", shlporigin="T"),
            elem_field("CHGAT", "UZEIT", shlporigin="T"),
        ],
    )

    tabl_znast = build_tabl_xml(
        dd02v_data={
            "TABNAME": "ZNAST",
            "DDLANGUAGE": "E",
            "TABCLASS": "TRANSP",
            "CLIDEP": "X",
            "DDTEXT": "Message Status",
            "CONTFLAG": "A",
            "EXCLASS": "0",
        },
        dd09l_data={
            "TABNAME": "ZNAST",
            "AS4LOCAL": "A",
            "TABKAT": "4",
            "TABART": "APPL1",
            "BUFALLOW": "N",
        },
        fields=[
            elem_field("MANDT", "MANDT", keyflag="X", notnull="X"),
            elem_field("OBJKY1", "NA_OBJKEY", keyflag="X", notnull="X"),
            elem_field("OBJKY2", "NA_OBJKEY", keyflag="X", notnull="X"),
            elem_field("USER1", "USER"),
            elem_field("USER2", "USER"),
            elem_field("COUNTER", "COUNT"),
        ],
    )

    tabl_zsign = build_tabl_xml(
        dd02v_data={
            "TABNAME": "ZSIGN",
            "DDLANGUAGE": "E",
            "TABCLASS": "TRANSP",
            "DDTEXT": "Invoice Signaturer",
            "CONTFLAG": "A",
            "EXCLASS": "0",
        },
        dd09l_data={
            "TABNAME": "ZSIGN",
            "AS4LOCAL": "A",
            "TABKAT": "2",
            "TABART": "APPL1",
            "BUFALLOW": "N",
        },
        fields=[
            elem_field("VTWEG", "VTWEG", keyflag="X", notnull="X", shlporigin="D"),
            elem_field("VKBUR", "VKBUR", keyflag="X", notnull="X"),
            elem_field("VBTYP", "VBTYP", keyflag="X", notnull="X", shlporigin="F"),
            elem_field("BUKRS", "BUKRS", keyflag="X", notnull="X", shlporigin="D"),
            elem_field("JABATAN", "ZZJABATAN"),
            elem_field("NAMA", "ZZNAMA"),
            predef_field("SIGN", inttype="C", intlen="000140", datatype="CHAR", leng="000070"),
        ],
    )

    tabl_zsf_invoice = build_tabl_xml(
        dd02v_data={
            "TABNAME": "ZSF_INVOICE",
            "DDLANGUAGE": "E",
            "TABCLASS": "INTTAB",
            "DDTEXT": "Invoice 4 Local form",
            "EXCLASS": "0",
        },
        fields=[
            elem_field("ZNO", "CHAR5"),
            predef_field("SURATJ", inttype="C", intlen="000016", datatype="CHAR", leng="000008"),
            elem_field("PONO", "BSTKD"),
            elem_field("ZQTY", "CHAR15"),
            elem_field("ZNAMA_BARANG", "CHAR100"),
            elem_field("ZNETWR", "CHAR18"),
            elem_field("ZKBETR", "CHAR22"),
            elem_field("SAT", "CHAR5"),
            predef_field(
                "ZZQTY",
                inttype="F",
                intlen="000008",
                datatype="FLTP",
                leng="000016",
                decimals="000016",
            ),
            elem_field("VBELN", "VBELN_VF"),
            elem_field("POSNR", "POSNR_VF"),
        ],
    )

    files: dict[str, str] = {
        ".abapgit.xml": dot_abapgit,
        "src/package.devc.xml": pkg_xml,
        "src/zinv_street.dtel.xml": dtel_zinv_street,
        "src/zzjabatan.dtel.xml": dtel_zzjabatan,
        "src/zznama.dtel.xml": dtel_zznama,
        "src/zconv_flw.tabl.xml": tabl_zconv_flw,
        "src/znast.tabl.xml": tabl_znast,
        "src/zsign.tabl.xml": tabl_zsign,
        "src/zsf_invoice.tabl.xml": tabl_zsf_invoice,
        "src/zsdf_inv_local.prog.abap": main_abap,
        "src/zsdf_inv_local.prog.xml": build_prog_xml(
            "ZSDF_INV_LOCAL", "1", "Form Billing", fixpt="X", uccheck="X"
        ),
        "src/zsdf_inv_local_top.prog.abap": top_abap,
        "src/zsdf_inv_local_top.prog.xml": build_prog_xml(
            "ZSDF_INV_LOCAL_TOP", "I", "Include ZSDF_INV_LOCAL_TOP", fixpt="", uccheck="X"
        ),
        "src/zsdf_inv_local_f01.prog.abap": f01_abap,
        "src/zsdf_inv_local_f01.prog.xml": build_prog_xml(
            "ZSDF_INV_LOCAL_F01", "I", "Include ZSDF_INV_LOCAL_F01", fixpt="", uccheck="X"
        ),
    }

    with zipfile.ZipFile(OUT_ZIP, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for fname, content in files.items():
            if fname.endswith(".xml"):
                ET.fromstring(content.encode("utf-8"))
            zf.writestr(fname, content.encode("utf-8"))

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


if __name__ == "__main__":
    main()
