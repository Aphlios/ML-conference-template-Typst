"""Measure the common review paper and render equal-scale LaTeX and Typst pairs."""
import argparse
import csv
from pathlib import Path
import re

import pymupdf as pdf

ROOT = Path(__file__).resolve().parent.parent
VENUES = ("NeurIPS ICML ICLR AAAI ICAPS IJCAI AAMAS KR COLT CVPR ICCV ECCV "
          "KDD WWW SIGGRAPH JMLR RLJ TMLR").split()
PREFIXES = {"title": "memorylimits", "abstract": "westudy",
            "body": "asensorrecords", "references": "references"}
LABELS = {"table": "uniform", "chart": "firstbit"}
ANCHORS = (*PREFIXES, *LABELS)


def anchors(doc, venue, fonts=None):
    """Report the first span origin per line. Ignore RLJ's separate cover."""
    found = {}
    for page in doc:
        if venue == "rlj" and page.number == 0:
            continue
        for block in page.get_text("dict")["blocks"]:
            for line in block.get("lines", []):
                spans = line["spans"]
                text = "".join(s["text"] for s in spans).lower()
                key = re.sub("[^a-z]", "", text)
                x, y = spans[0]["origin"]
                for name, prefix in PREFIXES.items():
                    if key.startswith(prefix) or (name == "abstract" and key.startswith("abstractwestudy")):
                        if fonts is not None and name not in found and name in ("title", "body"):
                            fonts[name + "_face"] = max(spans, key=lambda s: len(s["text"]))["font"]
                            if name == "title":
                                fonts["title_width"] = line["bbox"][2] - line["bbox"][0]
                        found.setdefault(name, (page.number + 1, x, y))
                for name, label in LABELS.items():
                    if key == label:
                        found.setdefault(name, (page.number + 1, x, y))
    if missing := set(ANCHORS).difference(found):
        raise ValueError(f"{doc.name} missing sample text for {missing}")
    return found


def pair(label, left, right, dest):
    """Place PDF content streams at their original size. Do not copy annotations."""
    width = max(page.rect.width for doc in (left, right) for page in doc)
    height = max(page.rect.height for doc in (left, right) for page in doc)
    count = max(len(left), len(right))
    with pdf.open() as output:
        output.set_metadata({"title": f"{label} | LaTeX and Typst review comparison"})
        for index in range(count):
            page = output.new_page(width=width * 2 + 36, height=height + 54)
            page.draw_rect(page.rect, fill=(.93, .95, .96), color=None)
            for side, (doc, engine) in enumerate(((left, "LaTeX"), (right, "Typst"))):
                x = 12 + side * (width + 12)
                accent = (.13, .22, .33) if side == 0 else (0, .36, .36)
                page.draw_rect((x, 10, x + width, 40), fill=accent, color=None)
                page.insert_text((x + 12, 29), f"{label}    /    {engine}", fontname="hebo",
                                 fontsize=12, color=(1, 1, 1))
                current = f"{index + 1:02}" if index < len(doc) else "-"
                page.insert_text((x + width - 106, 29), f"REVIEW     {current}  /  {len(doc):02}",
                                 fontsize=9, color=(1, 1, 1))
                rect = pdf.Rect(x, 40, x + width, 40 + height)
                page.draw_rect(rect, fill=(1, 1, 1), color=None)
                if index < len(doc):
                    src = doc[index].rect
                    page.show_pdf_page(pdf.Rect(x, 40, x + src.width, 40 + src.height), doc, index)
                else:
                    page.insert_text((x + 24, 86), "End of manuscript", color=accent)
        output.save(dest, garbage=4, deflate=True, no_new_id=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("latex", type=Path, help="Directory of <venue>.pdf files")
    parser.add_argument("--typst", type=Path, default=ROOT / "build" / "typst")
    parser.add_argument("--previous", type=Path, help="Optional directory of previous <venue>-review.pdf files")
    parser.add_argument("--out", type=Path, default=ROOT / "build" / "comparison")
    parser.add_argument("--check", action="store_true", help="Check the calibrated sample's layout tolerances")
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    rows, font_rows, issues = [], [], []
    for label in VENUES:
        v = label.lower()
        filename = f"{v}-review.pdf"
        sources = {"latex": args.latex / f"{v}.pdf", "typst": args.typst / filename}
        if args.previous:
            sources["previous"] = args.previous / filename
        measurements, faces = {}, {}
        for kind, path in sources.items():
            with pdf.open(path) as doc:
                faces[kind] = {}
                measurements[kind] = anchors(doc, v, faces[kind])
                data = {"venue": v, "version": kind, "pages": len(doc)}
                for name in ANCHORS:
                    page, x, y = measurements[kind][name]
                    data.update({name + "_page": page, name + "_x": f"{x:.3f}", name + "_y": f"{y:.3f}"})
                rows.append(data)
        native, current = faces["latex"], faces["typst"]
        delta = 100 * (current["title_width"] / native["title_width"] - 1)
        font_rows.append(dict(
            venue=v, latex_body=native["body_face"], typst_body=current["body_face"],
            latex_title=native["title_face"], typst_title=current["title_face"],
            latex_width=f'{native["title_width"]:.3f}', typst_width=f'{current["title_width"]:.3f}',
            difference_percent=f"{delta:.3f}",
        ))
        # This limit is for the single-line title of the fixed comparison manuscript.
        if abs(delta) > 1:
            issues.append(f"{label} title width difference {delta:+.2f}%")
        with pdf.open(sources["latex"]) as left, pdf.open(sources["typst"]) as right:
            pair(label, left, right, args.out / f"{v}.pdf")
            if len(left) != len(right):
                issues.append(f"{label} page count {len(left)} vs {len(right)}")
        for name in ANCHORS:
            p, x, y = measurements["latex"][name]
            q, u, z = measurements["typst"][name]
            x_limit = 3 if name in LABELS else 20
            y_limit = {"references": 10, "table": 12, "chart": 12}.get(name, .5)
            if p != q or abs(x - u) > x_limit or abs(y - z) > y_limit:
                issues.append(f"{label} {name} on pages {p}/{q}, dx={u-x:+.2f}, dy={z-y:+.2f}")
    for name, records in (("measurements.csv", rows), ("typography.csv", font_rows)):
        with (args.out / name).open("w", encoding="utf-8", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=list(records[0]), lineterminator="\n")
            writer.writeheader()
            writer.writerows(records)
    print(f"{len(VENUES)} pairs, {len(issues)} outside tolerance")
    if issues:
        print("\n".join(issues))
        if args.check:
            raise SystemExit(1)


if __name__ == "__main__":
    main()
