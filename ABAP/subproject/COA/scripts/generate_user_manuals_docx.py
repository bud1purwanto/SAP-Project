#!/usr/bin/env python3
"""
Generator 5 Dokumen SOP / User Manual (.docx) Modul COA & Barrier Inspection
berdasarkan file Markdown di subproject/COA/docs/user_manual/ dan screenshot QA TRQ 320.
"""
import io
import os
import re
import shutil
from pathlib import Path
from PIL import Image, ImageOps
from docx import Document
from docx.shared import Inches, Pt, Cm, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT, WD_ALIGN_VERTICAL
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn

BASE_DIR = Path("/data/Projects/SAP/ABAP/subproject")
COA_MANUAL_DIR = BASE_DIR / "COA" / "docs" / "user_manual"
BARRIER_DOCS_DIR = BASE_DIR / "BARRIER" / "docs"

MANUALS = [
    ("USER_MANUAL_ZQM001A_MAPPING_COA.md", "USER_MANUAL_ZQM001A_MAPPING_COA.docx", "ZQM001A - Mapping COA"),
    ("USER_MANUAL_ZQM001B_BATCHLIST_HEADER_COA.md", "USER_MANUAL_ZQM001B_BATCHLIST_HEADER_COA.docx", "ZQM001B - Batch List & Header COA"),
    ("USER_MANUAL_ZQM002_PRINT_COA_BATCHLIST.md", "USER_MANUAL_ZQM002_PRINT_COA_BATCHLIST.docx", "ZQM002 - Print COA & Batch List"),
    ("USER_MANUAL_ZQM003_REPORT_COA.md", "USER_MANUAL_ZQM003_REPORT_COA.docx", "ZQM003 - Report COA"),
    ("USER_MANUAL_ZQM004_BARRIER_INSPECTION.md", "USER_MANUAL_ZQM004_BARRIER_INSPECTION.docx", "ZQM004 - Barrier Inspection Process"),
]

NAVY = RGBColor(0x1B, 0x36, 0x5D)
SLATE = RGBColor(0x33, 0x41, 0x55)
BLACK = RGBColor(0x00, 0x00, 0x00)
GRAY = RGBColor(0x64, 0x74, 0x8B)


def set_cell_shading(cell, fill_hex: str):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)


def set_cell_margins(cell, top=80, bottom=80, left=120, right=120):
    tcPr = cell._tc.get_or_add_tcPr()
    tcMar = OxmlElement("w:tcMar")
    for m, val in [("top", top), ("bottom", bottom), ("left", left), ("right", right)]:
        node = OxmlElement(f"w:{m}")
        node.set(qn("w:w"), str(val))
        node.set(qn("w:type"), "dxa")
        tcMar.append(node)
    tcPr.append(tcMar)


def set_table_borders(table, color="CBD5E1"):
    tblPr = table._tbl.tblPr
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        f'<w:top w:val="single" w:sz="6" w:space="0" w:color="{color}"/>'
        f'<w:bottom w:val="single" w:sz="6" w:space="0" w:color="{color}"/>'
        f'<w:left w:val="single" w:sz="6" w:space="0" w:color="{color}"/>'
        f'<w:right w:val="single" w:sz="6" w:space="0" w:color="{color}"/>'
        f'<w:insideH w:val="single" w:sz="4" w:space="0" w:color="{color}"/>'
        f'<w:insideV w:val="single" w:sz="4" w:space="0" w:color="{color}"/>'
        f'</w:tblBorders>'
    )
    tblPr.append(borders)


def add_formatted_runs(p, text: str, base_size=11, base_color=BLACK, base_italic=False):
    # Parse **bold**, *italic*, `code`
    token_re = re.compile(r"(\*\*[^*]+\*\*|`[^`]+`|\*[^*]+\*)")
    pos = 0
    for m in token_re.finditer(text):
        if m.start() > pos:
            r = p.add_run(text[pos:m.start()])
            r.font.name = "Calibri"
            r.font.size = Pt(base_size)
            r.font.color.rgb = base_color
            r.italic = base_italic
        tok = m.group(0)
        if tok.startswith("**"):
            r = p.add_run(tok[2:-2])
            r.bold = True
            r.font.name = "Calibri"
            r.font.size = Pt(base_size)
            r.font.color.rgb = base_color
            r.italic = base_italic
        elif tok.startswith("`"):
            r = p.add_run(tok[1:-1])
            r.font.name = "Consolas"
            r.font.size = Pt(base_size - 1)
            r.font.color.rgb = NAVY
            r.italic = base_italic
        elif tok.startswith("*"):
            r = p.add_run(tok[1:-1])
            r.italic = True
            r.font.name = "Calibri"
            r.font.size = Pt(base_size)
            r.font.color.rgb = base_color
        pos = m.end()
    if pos < len(text):
        r = p.add_run(text[pos:])
        r.font.name = "Calibri"
        r.font.size = Pt(base_size)
        r.font.color.rgb = base_color
        r.italic = base_italic


def add_page_number_footer(section, doc_label: str):
    footer = section.footer
    p = footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    r1 = p.add_run(f"SOP / User Manual {doc_label}  |  SAP QA (TRQ 320)  |  Halaman ")
    r1.font.name = "Calibri"
    r1.font.size = Pt(9)
    r1.font.color.rgb = GRAY

    fldSimple = OxmlElement("w:fldSimple")
    fldSimple.set(qn("w:instr"), "PAGE")
    r_pg = OxmlElement("w:r")
    rPr = OxmlElement("w:rPr")
    rFonts = OxmlElement("w:rFonts")
    rFonts.set(qn("w:ascii"), "Calibri")
    rFonts.set(qn("w:hAnsi"), "Calibri")
    sz = OxmlElement("w:sz")
    sz.set(qn("w:val"), "18")
    rPr.append(rFonts)
    rPr.append(sz)
    r_pg.append(rPr)
    fldSimple.append(r_pg)
    p._p.append(fldSimple)


def add_callout_box(doc: Document, lines: list[str]):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    set_cell_shading(cell, "FFF8E7")
    set_cell_margins(cell, top=120, bottom=120, left=160, right=160)
    tcPr = cell._tc.get_or_add_tcPr()
    borders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>'
        f'<w:left w:val="single" w:sz="24" w:space="0" w:color="D97706"/>'
        f'<w:top w:val="single" w:sz="4" w:space="0" w:color="FDE68A"/>'
        f'<w:right w:val="single" w:sz="4" w:space="0" w:color="FDE68A"/>'
        f'<w:bottom w:val="single" w:sz="4" w:space="0" w:color="FDE68A"/>'
        f'</w:tcBorders>'
    )
    tcPr.append(borders)
    for idx, ln in enumerate(lines):
        p = cell.paragraphs[0] if idx == 0 else cell.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        add_formatted_runs(p, ln, base_size=10.5, base_color=BLACK)
    sp = doc.add_paragraph()
    sp.paragraph_format.space_before = Pt(0)
    sp.paragraph_format.space_after = Pt(4)


def render_table(doc: Document, rows: list[list[str]]):
    if len(rows) < 2:
        return
    header = rows[0]
    # Skip separator row (---)
    data_rows = [r for r in rows[1:] if not all(re.fullmatch(r"[:\-\s]+", c) for c in r)]
    ncols = len(header)
    tbl = doc.add_table(rows=1 + len(data_rows), cols=ncols)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    set_table_borders(tbl)

    for j, h in enumerate(header):
        cell = tbl.cell(0, j)
        set_cell_shading(cell, "D9E2F3")
        set_cell_margins(cell, top=80, bottom=80, left=100, right=100)
        cell.vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        p = cell.paragraphs[0]
        p.paragraph_format.space_before = Pt(1)
        p.paragraph_format.space_after = Pt(1)
        add_formatted_runs(p, f"**{h.strip()}**", base_size=10, base_color=NAVY)

    for i, rdata in enumerate(data_rows, start=1):
        for j in range(ncols):
            val = rdata[j].strip() if j < len(rdata) else ""
            cell = tbl.cell(i, j)
            if i % 2 == 0:
                set_cell_shading(cell, "F8FAFC")
            set_cell_margins(cell, top=70, bottom=70, left=100, right=100)
            cell.vertical_alignment = WD_ALIGN_VERTICAL.TOP
            p = cell.paragraphs[0]
            p.paragraph_format.space_before = Pt(1)
            p.paragraph_format.space_after = Pt(1)
            add_formatted_runs(p, val, base_size=10, base_color=BLACK)

    sp = doc.add_paragraph()
    sp.paragraph_format.space_before = Pt(0)
    sp.paragraph_format.space_after = Pt(4)


def convert_md_to_docx(md_path: Path, docx_path: Path, doc_label: str):
    doc = Document()
    section = doc.sections[0]
    section.top_margin = Cm(2.0)
    section.bottom_margin = Cm(2.0)
    section.left_margin = Cm(2.0)
    section.right_margin = Cm(2.0)

    normal_style = doc.styles["Normal"]
    normal_style.font.name = "Calibri"
    normal_style.font.size = Pt(11)
    normal_style.font.color.rgb = BLACK

    add_page_number_footer(section, doc_label)

    lines = md_path.read_text(encoding="utf-8").splitlines()
    i = 0
    n = len(lines)

    while i < n:
        line = lines[i].rstrip()

        if not line.strip():
            i += 1
            continue

        if line.strip() == "---":
            i += 1
            continue

        # Heading 1
        if line.startswith("# "):
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(4)
            p.paragraph_format.space_after = Pt(8)
            add_formatted_runs(p, f"**{line[2:].strip()}**", base_size=18, base_color=NAVY)
            # Bottom border under title
            pPr = p._p.get_or_add_pPr()
            pBdr = parse_xml(f'<w:pBdr {nsdecls("w")}><w:bottom w:val="single" w:sz="12" w:space="4" w:color="1B365D"/></w:pBdr>')
            pPr.append(pBdr)
            i += 1
            continue

        # Heading 2
        if line.startswith("## "):
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(12)
            p.paragraph_format.space_after = Pt(4)
            p.paragraph_format.keep_with_next = True
            add_formatted_runs(p, f"**{line[3:].strip()}**", base_size=13.5, base_color=NAVY)
            i += 1
            continue

        # Heading 3
        if line.startswith("### "):
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(8)
            p.paragraph_format.space_after = Pt(3)
            p.paragraph_format.keep_with_next = True
            add_formatted_runs(p, f"**{line[4:].strip()}**", base_size=11.5, base_color=SLATE)
            i += 1
            continue

        # Heading 4
        if line.startswith("#### "):
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(6)
            p.paragraph_format.space_after = Pt(2)
            p.paragraph_format.keep_with_next = True
            add_formatted_runs(p, f"**{line[5:].strip()}**", base_size=11, base_color=SLATE)
            i += 1
            continue

        # Image ![alt](path)
        img_m = re.match(r"^!\[([^\]]*)\]\(([^)]+)\)$", line.strip())
        if img_m:
            alt_text, rel_path = img_m.group(1), img_m.group(2)
            img_file = (md_path.parent / rel_path).resolve()
            if not img_file.exists():
                raise FileNotFoundError(f"Screenshot tidak ditemukan: {img_file}")
            p_img = doc.add_paragraph()
            p_img.alignment = WD_ALIGN_PARAGRAPH.CENTER
            p_img.paragraph_format.space_before = Pt(6)
            p_img.paragraph_format.space_after = Pt(2)
            p_img.paragraph_format.keep_with_next = True
            with Image.open(img_file) as im:
                bordered = ImageOps.expand(im.convert("RGB"), border=2, fill="#CBD5E1")
                buf = io.BytesIO()
                bordered.save(buf, format="PNG")
                buf.seek(0)
            p_img.add_run().add_picture(buf, width=Inches(6.5))

            # Check next line for caption (*Gambar ...*)
            if i + 1 < n and lines[i + 1].strip().startswith("*") and lines[i + 1].strip().endswith("*"):
                cap_text = lines[i + 1].strip()[1:-1]
                p_cap = doc.add_paragraph()
                p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
                p_cap.paragraph_format.space_before = Pt(0)
                p_cap.paragraph_format.space_after = Pt(8)
                add_formatted_runs(p_cap, cap_text, base_size=9.5, base_color=GRAY, base_italic=True)
                i += 2
            else:
                p_cap = doc.add_paragraph()
                p_cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
                p_cap.paragraph_format.space_before = Pt(0)
                p_cap.paragraph_format.space_after = Pt(8)
                add_formatted_runs(p_cap, alt_text, base_size=9.5, base_color=GRAY, base_italic=True)
                i += 1
            continue

        # Blockquote callout
        if line.startswith(">"):
            q_lines = []
            while i < n and lines[i].lstrip().startswith(">"):
                q_lines.append(lines[i].lstrip()[1:].strip())
                i += 1
            add_callout_box(doc, [ql for ql in q_lines if ql])
            continue

        # Markdown Table
        if line.startswith("|"):
            t_rows = []
            while i < n and lines[i].strip().startswith("|"):
                cells = [c.strip() for c in lines[i].strip().strip("|").split("|")]
                t_rows.append(cells)
                i += 1
            render_table(doc, t_rows)
            continue

        # Bullet or numbered list (supports 1 level indent)
        list_m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)$", line)
        if list_m:
            indent_spaces = len(list_m.group(1))
            marker = list_m.group(2)
            content = list_m.group(3).strip()
            p = doc.add_paragraph()
            p.paragraph_format.space_before = Pt(1)
            p.paragraph_format.space_after = Pt(2)
            left_cm = 0.6 if indent_spaces < 2 else 1.2
            p.paragraph_format.left_indent = Cm(left_cm)
            p.paragraph_format.first_line_indent = Cm(-0.4)
            prefix = "•  " if marker in ("-", "*") else f"{marker} "
            r_pre = p.add_run(prefix)
            r_pre.font.name = "Calibri"
            r_pre.font.size = Pt(11)
            r_pre.bold = marker not in ("-", "*")
            add_formatted_runs(p, content, base_size=11, base_color=BLACK)
            i += 1
            continue

        # Normal paragraph
        p = doc.add_paragraph()
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(4)
        add_formatted_runs(p, line.strip(), base_size=11, base_color=BLACK)
        i += 1

    doc.save(str(docx_path))


def main():
    for md_name, docx_name, label in MANUALS:
        md_file = COA_MANUAL_DIR / md_name
        docx_file = COA_MANUAL_DIR / docx_name
        convert_md_to_docx(md_file, docx_file, label)
        print(f"Generated: {docx_file}")

    # Copy ZQM004 docx to BARRIER/docs/
    src_004 = COA_MANUAL_DIR / "USER_MANUAL_ZQM004_BARRIER_INSPECTION.docx"
    dst_004 = BARRIER_DOCS_DIR / "USER_MANUAL_ZQM004_BARRIER_INSPECTION.docx"
    shutil.copy2(src_004, dst_004)
    print(f"Copied: {dst_004}")


if __name__ == "__main__":
    main()
