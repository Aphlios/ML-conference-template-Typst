"""Compile the same native figure and table cases in all standalone papers."""
import argparse
from collections import defaultdict
from pathlib import Path

import pymupdf

from check import BASELINES, ROOT, compile_checked, require, tex_paths

TWO_COLUMNS = set("aaai aamas cvpr icaps iccv icml ijcai kdd kr siggraph www".split())
ACM = {"aamas", "kdd", "siggraph", "www"}
RUN_IN = ACM | {"aaai", "eccv", "icaps", "kr"}
TEX_PT = 72 / 72.27


def inspect(doc, venue):
    """Check relative distances and explicit placement requests on the rendered pages."""
    words = defaultdict(list)
    baselines = defaultdict(list)
    caption_left = None
    for page in doc:
        # Use actual baseline origins. Ascenders and descenders in a PDF
        # word's bounding box vary with the font and can span adjacent lines.
        for block in page.get_text("dict")["blocks"]:
            for line in block.get("lines", []):
                spans = line["spans"]
                content = "".join(s["text"] for s in spans)
                position = (page.number, spans[-1]["origin"][1], spans[-1]["size"])
                for token in content.lower().split():
                    baselines[token.rstrip(".:")].append(position)
        lines = {}
        for x0, y0, x1, y1, token, block, line, *_ in page.get_text("words", clip=pymupdf.INFINITE_RECT()):
            left = lines.setdefault((block, line), x0)
            if token == "Longcaption":
                caption_left = left
            require(x0 >= -1 and y0 >= -1 and x1 <= page.rect.width + 1 and y1 <= page.rect.height + 1,
                    f"off-page text {token!r} on page {page.number + 1}")
            words[token.rstrip(".")].append((page.number, pymupdf.Rect(x0, y0, x1, y1)))

    def word(token):
        hits = words[token]
        require(len(hits) == 1, f"expected one {token}, got {len(hits)}")
        return hits[0]

    def baseline(token):
        hits = baselines[token.lower()]
        require(len(hits) == 1, f"expected one baseline for {token}, got {len(hits)}")
        return hits[0]

    def distance(first, second):
        p, y, _ = baseline(first)
        q, z, _ = baseline(second)
        require(p == q, f"{first} and {second} are on different pages")
        return z - y

    def close(label, actual, expected, tolerance=.25):
        require(abs(actual - expected) <= tolerance, f"{label}: got {actual:.2f}, expected {expected:.2f} pt")

    landscape, _ = word("Landscapecheck")
    require(doc[landscape].rect.width > doc[landscape].rect.height, "page style was lost")
    for token in ("Columnfloat", "Autofloat", "Bottomtable", "Footnotetext"):
        word(token)
    if venue in TWO_COLUMNS:
        word("Widefloat")
    else:
        early, floated = word("Earlytop")
        require(any(p == early and r.y1 < floated.y0 for p, r in words["Frontmarker"]),
                "early top float preceded the abstract")
    page, caption = word("Shortcaption")
    before_page, before = word("Beforeline")
    after_page, _ = word("Afterline")
    require(before_page == 2, f"expected a break to page 3, got page {before_page + 1}")
    require(before_page == page == after_page, "short figure moved away from surrounding text")

    def images(number):
        for drawing in doc[number].get_drawings():
            r = drawing["rect"]
            if abs(r.width - 80) < .1 and abs(r.height - 15) < .1:
                yield r

    # The first single-column float follows the title block and precedes
    # the opening heading. Measure to the art in that case.
    require(baselines["endabstract"], "missing end of abstract")
    front_page, end_abstract, _ = baselines["endabstract"][-1]
    if venue in {"neurips", "iclr", "rlj", "tmlr"}:
        quote = {"neurips": 5, "iclr": 5, "rlj": 10, "tmlr": 9}[venue]
        paragraph = 5.5 if venue == "neurips" else 6
        ex = 4.3055 if venue == "tmlr" else 4.5
        opening = next(images(front_page), None)
        require(opening is not None, "missing opening float")
        close("abstract to first float", opening.y0 - end_abstract,
              (quote + paragraph + 2 * ex + 14 - 12 * .68) * TEX_PT)
    elif venue in {"colt", "jmlr"}:
        ex = 4.715 if venue == "jmlr" else 10.95 * .45
        close("abstract to keywords", distance("Endabstract", "Keywords"), (12 + .25 * ex) * TEX_PT)
    elif venue in TWO_COLUMNS - ACM:
        extra = {"icml": 9 + 6 + .12 * 72.27, "ijcai": 5 + 10,
                 "cvpr": 12 + 10, "iccv": 12 + 10}.get(venue, 5 + 9)
        close("abstract to section", distance("Endabstract", "Openingcheck"), (14 + extra) * TEX_PT)

    art = next((r for r in images(page) if before.y1 < r.y0 < caption.y0), None)
    require(art is not None, "expected an 80 by 15 pt image before the caption")
    pitch = distance("Baselinecheck", "Beforeline")
    _, y, body_size = baseline("Beforeline")
    separation = 8 * 72 / 25.4 if venue == "eccv" else 12 * TEX_PT
    close("before image", art.y0 - y, separation + .2 * body_size)
    # A normal line follows the caption skip in the five classes without
    # a caption strut. The other classes use a 70/30 caption line box.
    after_caption = separation + pitch
    if venue in {"colt", "iclr", "jmlr", "neurips", "tmlr"}:
        caption_distance = (7 if venue == "neurips" else 10) * TEX_PT + pitch
    else:
        gap = 7.2 if venue == "icml" else (12 if venue in ACM else 10) * TEX_PT
        line = 10 if venue in {"icml", "ijcai", "kr", "siggraph"} else 11
        if venue == "rlj":
            line = 12
        caption_distance = gap + .7 * line * TEX_PT
        after_caption += .3 * line * TEX_PT - .2 * body_size
    close("image to caption", baseline("Shortcaption")[1] - art.y1, caption_distance)
    close("after caption", distance("Shortcaption", "Afterline"), after_caption)
    top, label = word("Tablecaption")
    row, cell = word("Firstcell")
    below = venue in {"aaai", "icaps", "ijcai", "kr", "jmlr"}
    require(top == row and (label.y0 > cell.y0) == below, "table title on wrong side")
    start, first = word("Longcaption")
    end, last = word("Endcaption")
    require(start == end and last.y0 > first.y0 + 6, "long caption split or did not wrap")
    tail = 12 * TEX_PT - .2 * body_size if venue in {"colt", "jmlr"} else 0
    close("after multiline caption", distance("Endcaption", "Resumedline"), after_caption + tail)
    if venue in {"colt", "jmlr"}:
        # Long captions have their own list skip unless the author chose a gap.
        for marker, expected in (("Longcaption", 12 * TEX_PT + pitch),
                                 ("Zerogap", .68 * body_size), ("Stylegap", 4 + .68 * body_size)):
            number, top, _ = baseline(marker)
            ends = [r.y1 for r in images(number) if r.y1 < top]
            require(ends, f"no image before {marker}")
            close(marker, top - max(ends), expected)
    require(caption_left is not None and abs(caption_left - before.x0) < 1,
            "multiline caption did not start at the text margin")
    unnumbered, text = word("Unnumbered")
    require(any(text.y0 < r.y0 < text.y1 + 7 for r in images(unnumbered)),
            "explicit caption position or gap lost")

    # A heading following another heading inherits the preceding after-skip.
    # Compare with the same level after prose, independent of column height.
    section_pitch = 12 if venue == "siggraph" else 13 if venue in ACM else 14
    close("wrapped section", distance("Maincheck", "Wrappedcheck"), section_pitch * TEX_PT)
    for joined, standalone in (
        (("Wrappedcheck", "Joinedcheck"), ("Firstsentence", "Separatecheck")),
        (("Joinedcheck", "Thirdcheck"), ("Middleline", "Latercheck")),
    ):
        require(pitch < distance(*joined) < distance(*standalone) - .1,
                f"incorrect spacing before {joined[1]} or {standalone[1]}")
    for title, sentence in (("Thirdcheck", "Firstsentence"), ("Latercheck", "Lastsentence")):
        gap = distance(title, sentence)
        require(abs(gap) < .1 if venue in RUN_IN else gap > .9 * pitch,
                f"unexpected paragraph break after {title}: {gap:.2f} pt")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build/layout")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--builtin", action="store_true", help="use bundled fonts (default)")
    group.add_argument("--tex", action="store_true", help="use TeX Live instead of bundled fonts")
    args = parser.parse_args()
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    fixture = Path(__file__).with_name("layout.typ").read_text()
    fonts = tex_paths() if args.tex else ["--ignore-system-fonts", "--input", "fonts=builtin"]
    errors = []
    for venue in BASELINES:
        project = ROOT / venue
        preamble, marker, _ = (project / "main.typ").read_text().partition('#include "paper.typ"')
        require(marker, f"missing paper include in {venue}")
        # Keep the early-float check independent of the wording of the example.
        prefix, opening, rest = preamble.partition("abstract: [")
        abstract, closing, suffix = rest.partition("\n  ],")
        require(opening and closing, f"missing sample abstract in {venue}")
        preamble = prefix + opening + "Frontmarker. " + abstract + " #box[Endabstract.]" + closing + suffix
        wide = "yes" if venue in TWO_COLUMNS else "no"
        for mode in ("review", "final"):
            path = out / f"{venue}-{mode}.pdf"
            cmd = ["typst", "compile", *fonts, "--input", f"venue={venue}", "--input", f"mode={mode}",
                   "--input", f"wide={wide}", "-", path]
            try:
                compile_checked(cmd, project, venue, source=preamble + fixture, strict=not args.tex)
                with pymupdf.open(path) as doc:
                    inspect(doc, venue)
            except (ValueError, RuntimeError) as exc:
                errors.append(f"{venue} {mode}: {exc}")
    if errors:
        raise SystemExit("\n".join(errors))
    print(f"Native layout checks passed for {len(BASELINES)} templates in review and final mode.")


if __name__ == "__main__":
    main()
