"""Render a longer, shared manuscript and a linked reader for each publication mode."""
import argparse
import json
from pathlib import Path
import re
import unicodedata

import pymupdf as pdf

from check import BASELINES, ROOT, compile_checked, require, tex_paths, validate, verify_faces
from check_layout import TWO_COLUMNS


def manuscript(venue, extra):
    project = ROOT / venue
    starter = (project / "main.typ").read_text()
    paper = (project / "paper.typ").read_text()
    require(paper.count("= Conclusion") == 1 and starter.count('#include "paper.typ"') == 1,
            f"{venue} starter structure changed")
    paper = paper.replace("= Conclusion", extra + "\n= Conclusion")
    return starter.replace('#include "paper.typ"', paper)


def locations(doc, venue):
    """Find the new proof and artwork without assuming a fixed page or column."""
    pages = [re.sub(r"[^a-z]+", "", unicodedata.normalize("NFKC", page.get_text()).lower())
             for page in doc]

    def locate(phrase):
        matches = [i for i, text in enumerate(pages) if phrase in text]
        require(len(matches) == 1, f"{venue} could not locate {phrase}, pages {matches}")
        return matches[0]

    proof = locate("recoveryfromthegroupshare")
    chart = locate("eachdotrepresentsanintegercount")
    locate("weightofthesecondpatch")
    locate("signederrorfromusing")
    require(pages[chart].count("initialshare") == 3, f"{venue} chart split from its caption")
    labels = doc[chart].search_for("Initial share")
    require(len(labels) == 3 and max(r.y0 for r in labels) - min(r.y0 for r in labels) < 1,
            f"{venue} chart panels misaligned")
    if venue in TWO_COLUMNS:
        require(max(r.x0 for r in labels) - min(r.x0 for r in labels) > doc[chart].rect.width * .45,
                f"{venue} chart did not span both columns")
    return proof, chart, locate("firstcounttoreachhalf"), locate("integerimplementationinpython")


def reader(out, mode, entries):
    """Link each paper and its worked examples from the contents page."""
    ink = (.11, .19, .24)
    teal = (.07, .38, .41)
    muted = (.32, .39, .42)
    toc = [[1, "Contents", 1]]
    with pdf.open() as book:
        book.new_page(width=612, height=792)
        rows = []
        for name, *locations in entries:
            start = len(book)
            venue = name.lower()
            with pdf.open(out / f"{venue}-{mode}.pdf") as doc:
                book.insert_pdf(doc)
            rows.append((name, start, *(start + offset for offset in locations)))
            toc.append([1, name, start + 1])
        page = book[0]

        def put(x, y, value, size=10, font="helv", color=ink):
            page.insert_text((x, y), value, fontname=font, fontsize=size, color=color)

        put(48, 48, f"TYPST    /    {mode.upper()}    /    18 TEMPLATES", 10, "hebo", teal)
        put(48, 94, "When Attention Sees Double", 34, "tibo")
        put(48, 120, "A worked example of how duplicating a key changes its share of attention.", 12, "tiro")
        put(48, 141, "Select a page number to open a paper or jump to one of its worked examples.",
            color=muted)
        columns = (48, 222, 283, 358, 414, 501)
        for x, title in zip(columns, ("VENUE", "PAPER", "THEOREM", "CHART", "ALGORITHM", "LISTING")):
            put(x, 183, title, 9, "hebo", teal)
        for i, (name, *destinations) in enumerate(rows):
            y = 209 + 28 * i
            page.draw_line((48, y - 17), (564, y - 17), color=(.78, .84, .84), width=.5)
            put(48, y, name, 11, "hebo")
            put(137, y, "Two columns" if name.lower() in TWO_COLUMNS else "One column", 9, color=muted)
            for x, target in zip(columns[1:], destinations):
                put(x, y, f"{target + 1:02}", 11, "hebo", teal)
                page.insert_link({"kind": pdf.LINK_GOTO, "from": pdf.Rect(x - 4, y - 15, x + 46, y + 6),
                                  "page": target, "to": pdf.Point(0, 0)})
        put(48, 735, "Page numbers above refer to this collection. Each paper keeps its own numbering.", 9,
            color=muted)
        put(48, 751, "The authors and examples are fictional. The charts use the probabilities given in the text.",
            9, color=muted)
        book.set_toc(toc)
        book.set_metadata({"title": f"When Attention Sees Double | 18 Typst templates | {mode}"})
        dest = out / f"papers-{mode}.pdf"
        book.save(dest, garbage=4, deflate=True)
    with pdf.open(dest) as book:
        targets = sorted(link["page"] for link in book[0].get_links())
        require(targets == sorted(page for _, *pages in rows for page in pages), "missing contents links")
        print(f"{mode}: {len(rows)} manuscripts, {len(book) - 1} paper pages, {len(targets)} index links")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build/papers")
    parser.add_argument("--tex", action="store_true", help="expose TeX Live fonts")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(exist_ok=True, parents=True)
    fonts = tex_paths() if args.tex else ["--ignore-system-fonts", "--input", "fonts=builtin"]
    extra = Path(__file__).with_name("extended.typ").read_text()
    names = [row["venue"] for row in json.loads((ROOT / "universe/catalog.json").read_text())]
    require({name.lower() for name in names} == set(BASELINES), "venue list changed")
    for mode in ("review", "final"):
        entries = []
        for name in names:
            venue = name.lower()
            path = out / f"{venue}-{mode}.pdf"
            wide = "yes" if venue in TWO_COLUMNS else "no"
            cmd = ["typst", "compile", *fonts, "--input", f"mode={mode}", "--input", f"wide={wide}", "-", path]
            compile_checked(cmd, ROOT / venue, venue, source=manuscript(venue, extra), strict=not args.tex)
            with pdf.open(path) as doc:
                validate(doc, venue, mode)
                verify_faces(doc, venue, mode, args.tex)
                entries.append((name, *locations(doc, venue)))
        reader(out, mode, entries)


if __name__ == "__main__":
    main()
