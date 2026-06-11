"""Convert a resume Markdown file to a clean, ATS-friendly PDF.

Usage:
    python scripts/md_to_pdf.py output/curriculo_company_2026-06-11.md

Saves the PDF next to the source .md file, same basename.
"""

import re
import sys
from pathlib import Path

import markdown
from xhtml2pdf import pisa

# Resume sections are written as "── SECTION TITLE ────...", convert to real
# Markdown headings so they render as proper <h2> elements in the PDF.
SECTION_HEADER_RE = re.compile(r"^─+\s*(.+?)\s*─+$")

CSS = """
@page {
    size: A4;
    margin: 1.8cm 2cm;
}
body {
    font-family: 'Calibri', 'Carlito', 'Arial', sans-serif;
    font-size: 10.5pt;
    line-height: 1.35;
    color: #1a1a1a;
}
h1 {
    font-size: 18pt;
    margin: 0 0 2pt 0;
    color: #111111;
}
h1 + p {
    font-size: 11pt;
    font-weight: bold;
    letter-spacing: 1px;
    margin: 0 0 3pt 0;
    color: #333333;
}
h1 + p + p {
    font-size: 9pt;
    margin: 0 0 4pt 0;
    color: #444444;
}
h2 {
    font-size: 11pt;
    text-transform: uppercase;
    letter-spacing: 1px;
    border-bottom: 1px solid #999999;
    padding-bottom: 2pt;
    margin: 14pt 0 6pt 0;
    color: #222222;
}
h3 {
    font-size: 10.5pt;
    margin: 8pt 0 2pt 0;
    color: #111111;
    page-break-after: avoid;
}
p {
    margin: 2pt 0;
}
ul {
    margin: 2pt 0 6pt 0;
    padding-left: 14pt;
}
li {
    margin: 1pt 0;
}
a {
    color: #1a4fba;
    text-decoration: underline;
}
strong {
    color: #000000;
}
hr {
    border: none;
    border-top: 1px solid #cccccc;
    margin: 6pt 0;
}
"""


def preprocess(text: str) -> str:
    raw_lines = text.splitlines()
    lines = []
    in_header = True
    first_content_seen = False
    prev_was_list = False

    for line in raw_lines:
        stripped = line.strip()
        match = SECTION_HEADER_RE.match(stripped)

        if match:
            lines.append(f"## {match.group(1)}")
            in_header = False
            prev_was_list = False
            continue

        if in_header and stripped:
            if not first_content_seen:
                # First non-empty line: candidate's name becomes the H1.
                lines.append(f"# {stripped}")
                first_content_seen = True
            else:
                # Headline / contact line: own paragraph under the H1.
                if lines and lines[-1].strip():
                    lines.append("")
                lines.append(stripped)
            prev_was_list = False
            continue

        is_list_item = stripped.startswith("- ")
        if is_list_item and not prev_was_list and lines and lines[-1].strip():
            lines.append("")
        elif not is_list_item and stripped and not prev_was_list:
            # Force a line break for each intentional line within a block
            # (e.g. Core Competencies categories, Education lines).
            line = line.rstrip() + "  "
        lines.append(line)
        prev_was_list = is_list_item

    return "\n".join(lines)


def convert(md_path: Path) -> Path:
    text = preprocess(md_path.read_text(encoding="utf-8"))
    body_html = markdown.markdown(text, extensions=["extra", "sane_lists"])
    html = f"<html><head><meta charset='utf-8'><style>{CSS}</style></head><body>{body_html}</body></html>"

    pdf_path = md_path.with_suffix(".pdf")
    with open(pdf_path, "wb") as f:
        result = pisa.CreatePDF(html, dest=f, encoding="utf-8")

    if result.err:
        raise RuntimeError(f"Failed to convert {md_path} to PDF")

    return pdf_path


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python scripts/md_to_pdf.py <path/to/file.md>")
        sys.exit(1)

    md_file = Path(sys.argv[1])
    if not md_file.exists():
        print(f"File not found: {md_file}")
        sys.exit(1)

    output = convert(md_file)
    print(f"PDF saved to: {output}")
