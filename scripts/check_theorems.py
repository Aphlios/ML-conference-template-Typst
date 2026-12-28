"""Check each template's built-in theorem settings in review and final mode."""
import argparse
from pathlib import Path
import re
import shutil
import tempfile
import unicodedata

import pymupdf

from check import BASELINES, ROOT, compile_checked, require, tex_paths, validate, verify_faces


# Definition, theorem, lemma, next section's theorem and appendix theorem.
NUMBERS = {
    **dict.fromkeys("aaai cvpr eccv icaps iccv iclr ijcai kr neurips rlj tmlr".split(), "1 1 1 2 3"),
    **dict.fromkeys(("colt", "jmlr"), "1 2 3 4 5"),
    **dict.fromkeys(("aamas", "icml", "kdd", "siggraph", "www"), "1.1 1.2 1.3 2.1 A.1"),
}
LEGACY = {"kr": "2", "colt": "6"}
IMPORTS = '#import "lib.typ": definition, theorem, lemma, example, proof, qedhere\n'
FIRST = """
#definition[Uniform replication][Replace every key–value pair by the same
  positive number $m$ of identical copies.] <def:uniform>

#theorem[Invariance of attention under uniform replication of all key–value
  pairs for a fixed query][Under @def:uniform, each patch retains its total
  share of attention.] <thm:uniform>

#proof[By @lem:denom, the denominator grows by a factor of $m$. The
  combined weight of the copies grows by the same factor.]

#lemma[
  #context {
    let numbered = "VENUE" in ("cvpr", "eccv", "iccv", "ijcai", "neurips", "rlj")
    assert.eq(par.line.numbering != none, numbered and sys.inputs.at("mode") == "review")
    assert.eq(align.alignment.x, start)
  }
  Uniform replication multiplies the sum of unnormalized weights by $m$.
] <lem:denom>

"""
EXAMPLE = """
#example[With two equally weighted patches, duplicating both leaves each
  patch with half of the total weight.] <ex:half>

#context {
  let el = query(<ex:half>).first()
  assert.eq(numbering(el.numbering, ..el.counter.at(el.location())), "1")
}

"""
SECOND = """
#theorem[If only one patch with initial share $0 < p < 1$ is replicated,
  its total share increases strictly with $m$.] <thm:gain>

#proof[By @mass, the ratio of the patch's share to the remaining share
  is $m p / (1 - p)$, which increases with $m$.]

This differs from @thm:uniform. See @thm:limit and @eq:limit for the limiting case.

"""
APPENDIX = """
#show: appendix
= Limiting attention

#theorem[In the setting of @thm:gain, the group's share tends to one
  as $m$ tends to infinity.] <thm:limit>

#proof(breakable: false)[Divide the numerator and denominator in @mass by $m$ to obtain
  $ lim_(m -> infinity) P_m = p / p = 1. #qedhere $ <eq:limit>
]

#context {
  let number(target) = {
    let el = query(target).first()
    numbering(el.numbering, ..el.counter.at(el.location()))
  }
  let targets = (<def:uniform>, <thm:uniform>, <lem:denom>, <thm:gain>, <thm:limit>)
  assert.eq(targets.map(number).join(" "), "EXPECTED")
  assert.eq((<patches>, <thresholds>, <outputs>).map(number), ("1", "2", "1"))
  assert.eq(counter(math.equation).at(<eq:limit>), (3,))
}
"""
LEGACY_LEMMA = """
#theorem(kind: "Lemma", title: [Single copy])[When $m = 1$, the share is unchanged.]
"""


def prepare(work, venue):
    """Keep main.typ and paper.typ in separate scopes as in the real starter."""
    project = shutil.copytree(ROOT / venue, work / venue)
    source = (project / "main.typ").read_text()
    paper = (project / "paper.typ").read_text()
    marker = "// #show: appendix"
    headings = [m.start() for m in re.finditer("^= ", paper, re.M)]
    require(source.count(marker) == 1 and len(headings) >= 3, f"{venue} starter structure changed")
    start, end = headings[1:3]
    first = FIRST.replace("VENUE", venue)
    if venue in ("jmlr", "colt"):
        first += EXAMPLE
    paper = IMPORTS + paper[:start] + first + paper[start:end] + SECOND + paper[end:]
    appendix = APPENDIX.replace("EXPECTED", NUMBERS[venue])
    if venue in LEGACY:
        appendix += LEGACY_LEMMA
    (project / "main.typ").write_text(IMPORTS + source.replace(marker, appendix))
    (project / "paper.typ").write_text(paper)
    return project


def check_statements(doc, venue):
    """Check rendered references as well as the counters asserted by Typst."""
    text = unicodedata.normalize("NFKC", "".join(p.get_text() for p in doc)).lower()
    compact = re.sub(r"[\s\u00ad-]", "", text)
    kinds = ("definition", "theorem", "lemma", "theorem", "theorem")
    for kind, number in zip(kinds, NUMBERS[venue].lower().split()):
        require(compact.count(kind + number) >= 2, f"missing {kind} {number} or its reference")
    if venue in ("jmlr", "colt"):
        require("example1" in compact, "expected independent Example 1")
    if venue in LEGACY:
        require(f"lemma{LEGACY[venue]}(singlecopy)" in compact, "legacy kind/title call changed")
    require("equation3" in compact and compact.count("proof") >= 3, "missing proof or equation reference")

    # The three proofs each end with a square except in ECCV. The last one
    # must sit alongside the equation tag, even in a two-column appendix.
    squares, tags = [], []
    for page in doc:
        tags.extend((page.number, box) for box in page.search_for("(3)"))
        for drawing in page.get_drawings():
            box = drawing["rect"]
            if 5 < box.width < 8.5 and abs(box.width - box.height) < .05:
                squares.append((page.number, box, drawing["type"]))
    require(len(tags) == 1, "expected one equation tag (3)")
    require(len(squares) == (0 if venue == "eccv" else 3), f"unexpected QED marks: {squares}")
    if squares:
        style = "f" if venue in ("jmlr", "colt") else "s"
        require(all(kind == style for _, _, kind in squares), "wrong QED fill or stroke")
        page, tag = tags[0]
        require(any(n == page and tag.x1 < box.x0 < tag.x1 + 10 and tag.y0 < box.y0 < tag.y1
                    for n, box, _ in squares), "qedhere mark is not next to (3)")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("venues", nargs="*", type=str.lower, help="default: all 18 templates")
    parser.add_argument("--out", type=Path, default=ROOT / "build/theorems")
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument("--builtin", action="store_true", help="use bundled fonts (default)")
    fonts.add_argument("--tex", action="store_true", help="use TeX Live fonts")
    args = parser.parse_args()
    require(NUMBERS.keys() == BASELINES.keys(), "update the expected numbers for all templates")
    venues = list(dict.fromkeys(args.venues)) or sorted(NUMBERS)
    if unknown := set(venues) - NUMBERS.keys():
        parser.error(f"unknown venues: {sorted(unknown)}")
    out = args.out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    font_args = tex_paths() if args.tex else ["--ignore-system-fonts", "--input", "fonts=builtin"]
    failures, missing = 0, set()
    with tempfile.TemporaryDirectory() as tmp:
        for venue in venues:
            project = prepare(Path(tmp), venue)
            for mode in ("review", "final"):
                dest = out / f"{venue}-{mode}.pdf"
                cmd = ["typst", "compile", *font_args, "--input", f"mode={mode}", "main.typ", dest]
                try:
                    missing.update(compile_checked(cmd, project, venue, strict=not args.tex))
                    with pymupdf.open(dest) as doc:
                        validate(doc, venue, mode)
                        verify_faces(doc, venue, mode, args.tex)
                        check_statements(doc, venue)
                except Exception as error:
                    failures += 1
                    print("FAILED", venue, mode, error)
    if missing:
        print("Unavailable optional font families:", ", ".join(sorted(missing)))
    total = len(venues) * 2
    print(f"{total - failures}/{total} theorem examples passed")
    raise SystemExit(bool(failures))


if __name__ == "__main__":
    main()
