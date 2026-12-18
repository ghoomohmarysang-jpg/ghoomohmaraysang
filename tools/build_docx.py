"""Build the combined Deliverable-I Word document from the Markdown sources.

Order follows the official university structure:
  Project Proposal, Chapter 1, Chapter 2, Chapter 3, Chapter 4.
Chapters whose Markdown file does not exist yet are skipped (and listed).
Usage: python tools/build_docx.py
Requires: pip install python-docx
"""
import re
import sys
from pathlib import Path

from docx import Document
from docx.enum.section import WD_ORIENT  # noqa: F401  (kept for future landscape pages)
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.image.image import Image as DocxImage
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs"
OUT = ROOT / "output" / "Deliverable-I_Ghoomo_Hamary_Sang.docx"

PARTS = [
    ("Project Proposal", DOCS / "00-proposal" / "proposal.md"),
    ("Chapter 1", DOCS / "01-chapter1-gathering-analyzing" / "chapter1.md"),
    ("Chapter 2", DOCS / "02-chapter2-srs" / "chapter2.md"),
    ("Chapter 3", DOCS / "03-chapter3-analysis" / "chapter3.md"),
    ("Chapter 4", DOCS / "04-chapter4-design" / "chapter4.md"),
]

TITLE = "Ghoomo Hamary Sang"
SUBTITLE = "AI Tourism and Travel Planning System With AI Heritage Recognition"
TEAM = ["Iqra Kiran", "Atiqa", "Samreen", "Mariyam"]
MAX_W, MAX_H = 6.3, 8.2  # inches

INLINE_RE = re.compile(r"(\*\*[^*]+\*\*|\*[^*\s][^*]*\*|`[^`]+`|\[[^\]]+\]\([^)]+\))")


# ---------- helpers ----------
def add_inline(par, text, size=None, bold=False, italic=False):
    """Add Markdown inline text (bold, italic, code, links) to a paragraph."""
    for piece in INLINE_RE.split(text):
        if not piece:
            continue
        b, i, mono = bold, italic, False
        if piece.startswith("**") and piece.endswith("**"):
            piece, b = piece[2:-2], True
        elif piece.startswith("`") and piece.endswith("`"):
            piece, mono = piece[1:-1], True
        elif piece.startswith("[") and "](" in piece:
            piece = piece[1:piece.index("](")]
        elif piece.startswith("*") and piece.endswith("*") and len(piece) > 2:
            piece, i = piece[1:-1], True
        run = par.add_run(piece)
        run.bold, run.italic = b, i
        if mono:
            run.font.name = "Consolas"
            run.font.size = Pt(9)
        elif size:
            run.font.size = size


def shade(cell, hex_fill):
    tc_pr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_fill)
    tc_pr.append(shd)


def add_toc(doc):
    par = doc.add_paragraph()
    run = par.add_run()
    for tag, text in (("begin", None), (None, 'TOC \\o "1-3" \\h \\z \\u'), ("separate", None), ("end", None)):
        if tag:
            el = OxmlElement("w:fldChar")
            el.set(qn("w:fldCharType"), tag)
            run._r.append(el)
            if tag == "separate":
                t = OxmlElement("w:t")
                t.text = "Right-click and choose 'Update Field' to build the table of contents."
                run._r.append(t)
        else:
            instr = OxmlElement("w:instrText")
            instr.set(qn("xml:space"), "preserve")
            instr.text = text
            run._r.append(instr)


def add_page_number_footer(section):
    par = section.footer.paragraphs[0]
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = par.add_run()
    for tag, text in (("begin", None), (None, "PAGE"), ("end", None)):
        if tag:
            el = OxmlElement("w:fldChar")
            el.set(qn("w:fldCharType"), tag)
        else:
            el = OxmlElement("w:instrText")
            el.text = text
        run._r.append(el)


def add_image(doc, path: Path, caption: str, counters):
    img = DocxImage.from_file(str(path))
    w_in = img.px_width / (img.horz_dpi or 96)
    h_in = img.px_height / (img.vert_dpi or 96)
    scale = min(MAX_W / w_in, MAX_H / h_in, 1.0) if w_in and h_in else 1.0
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.add_run().add_picture(str(path), width=Inches(w_in * scale))
    cap = doc.add_paragraph(style="Caption")
    cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
    add_inline(cap, caption)
    counters["images"] += 1


def add_table(doc, rows, counters):
    cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
    header, body = cells[0], [r for r in cells[2:]]
    ncol = len(header)
    table = doc.add_table(rows=1 + len(body), cols=ncol)
    table.style = "Table Grid"
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    for r_idx, row in enumerate([header] + body):
        for c_idx in range(ncol):
            text = row[c_idx] if c_idx < len(row) else ""
            cell = table.cell(r_idx, c_idx)
            cell.paragraphs[0].text = ""
            add_inline(cell.paragraphs[0], text.replace("<br/>", " "), size=Pt(9), bold=(r_idx == 0))
            if r_idx == 0:
                shade(cell, "D9E2F3")
    doc.add_paragraph()
    counters["tables"] += 1


# ---------- markdown conversion ----------
def convert(doc, md_path: Path, counters, missing_images):
    lines = md_path.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        line = lines[i]
        s = line.strip()

        if s.startswith("```"):  # code block
            lang = s[3:].strip()
            block = []
            i += 1
            while i < len(lines) and not lines[i].strip().startswith("```"):
                block.append(lines[i])
                i += 1
            i += 1
            if lang == "mermaid":
                continue  # inline mermaid is only used in team docs; chapters use rendered images
            par = doc.add_paragraph()
            run = par.add_run("\n".join(block))
            run.font.name, run.font.size = "Consolas", Pt(9)
            continue

        if not s or s == "---":
            i += 1
            continue

        m = re.match(r"^(#{1,4})\s+(.*)", s)
        if m:
            level = len(m.group(1))
            doc.add_heading(re.sub(r"\*+", "", m.group(2)), level=level)
            i += 1
            continue

        m = re.match(r"^!\[([^\]]*)\]\(([^)]+)\)", s)
        if m:
            caption, rel = m.group(1), m.group(2)
            path = (md_path.parent / rel).resolve()
            if path.exists():
                add_image(doc, path, caption, counters)
            else:
                missing_images.append(rel)
                doc.add_paragraph(f"[Missing figure: {caption}]")
            i += 1
            continue

        if s.startswith("|"):
            rows = []
            while i < len(lines) and lines[i].strip().startswith("|"):
                rows.append(lines[i])
                i += 1
            if len(rows) >= 2:
                add_table(doc, rows, counters)
            continue

        if s.startswith(">"):
            text = []
            while i < len(lines) and lines[i].strip().startswith(">"):
                text.append(lines[i].strip().lstrip(">").strip())
                i += 1
            par = doc.add_paragraph()
            par.paragraph_format.left_indent = Inches(0.3)
            add_inline(par, " ".join(t for t in text if t), size=Pt(10), italic=True)
            continue

        m = re.match(r"^(\s*)([-*]|\d+\.)\s+(.*)", line)
        if m:
            indent = len(m.group(1)) // 2
            style = "List Number" if m.group(2)[0].isdigit() else "List Bullet"
            if indent:
                style += " 2"
            par = doc.add_paragraph(style=style)
            add_inline(par, m.group(3))
            i += 1
            continue

        # paragraph: merge consecutive plain lines
        text = [s]
        i += 1
        while i < len(lines) and lines[i].strip() and not re.match(r"^\s*(#|\||>|!\[|```|[-*]\s|\d+\.\s|---)", lines[i]):
            text.append(lines[i].strip())
            i += 1
        add_inline(doc.add_paragraph(), " ".join(text))


def title_page(doc, included):
    for _ in range(5):
        doc.add_paragraph()
    for text, size, bold in (("Final Year Project · Deliverable-I", 14, False), (TITLE, 28, True),
                             (SUBTITLE, 16, True), ("Web Application + Mobile Application (Android/iOS)", 12, False)):
        par = doc.add_paragraph()
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        run = par.add_run(text)
        run.font.size, run.bold = Pt(size), bold
        if bold:
            run.font.color.rgb = RGBColor(0x1F, 0x3A, 0x5F)
    doc.add_paragraph()
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.add_run("Submitted by\n").bold = True
    par.add_run("\n".join(TEAM))
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    par.add_run("\nSupervisor: [TO BE FILLED]\nDepartment of Computer Science, [University, TO BE FILLED]\nSession: [TO BE FILLED]")
    par = doc.add_paragraph()
    par.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = par.add_run("\nContents of this build: " + ", ".join(included))
    run.font.size, run.italic = Pt(9), True
    doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)


def main() -> int:
    doc = Document()
    normal = doc.styles["Normal"]
    normal.font.name, normal.font.size = "Times New Roman", Pt(12)
    normal.element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    for lvl, size in ((1, 18), (2, 14), (3, 12), (4, 12)):
        st = doc.styles[f"Heading {lvl}"]
        st.font.name, st.font.size = "Times New Roman", Pt(size)
        st.element.rPr.rFonts.set(qn("w:eastAsia"), "Times New Roman")
    sec = doc.sections[0]
    sec.left_margin = sec.right_margin = Inches(1)
    add_page_number_footer(sec)

    included = [name for name, p in PARTS if p.exists()]
    skipped = [name for name, p in PARTS if not p.exists()]
    title_page(doc, included)

    doc.add_heading("Table of Contents", level=1)
    add_toc(doc)

    counters = {"images": 0, "tables": 0}
    missing = []
    for name, path in PARTS:
        if not path.exists():
            continue
        doc.add_paragraph().add_run().add_break(WD_BREAK.PAGE)
        convert(doc, path, counters, missing)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(f"Wrote {OUT.relative_to(ROOT)}")
    print(f"  included: {', '.join(included)}")
    if skipped:
        print(f"  not yet written: {', '.join(skipped)}")
    print(f"  {counters['images']} figures, {counters['tables']} tables")
    if missing:
        print("  MISSING images (run tools/render_diagrams.py):", ", ".join(missing))
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
