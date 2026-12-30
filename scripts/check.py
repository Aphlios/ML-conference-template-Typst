"""Compile every standalone example. Run with Python 3.10+, PyMuPDF and Typst 0.15.1."""
import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import re
import subprocess

import pymupdf

ROOT = Path(__file__).resolve().parent.parent
# Review title baselines (in PDF points) from the venue samples. RLJ uses the cover.
BASELINES = {
    "aaai": 108.9, "aamas": 95.6, "colt": 101.8, "cvpr": 116.9,
    "eccv": 44.0, "icaps": 108.9, "iccv": 116.9, "iclr": 93.6,
    "icml": 100.9, "ijcai": 99.9, "jmlr": 112.8, "kdd": 95.6,
    "kr": 99.9, "neurips": 113.0, "rlj": 84.8, "siggraph": 90.5,
    "tmlr": 93.8, "www": 95.6,
}

# Review ruler size in PDF points, TeX Live font, bundled sans-serif font.
RULERS = {
    "neurips": (5.978, "TeXGyreHeros-Regular", "DejaVuSansMono"),
    "ijcai": (5.978, "TeXGyreHeros-Regular", "DejaVuSansMono"),
    "rlj": (8.966, "TeXGyreHeros-Regular", "DejaVuSansMono"),
    "iclr": (7.970, "TeXGyreHeros-Bold", "DejaVuSansMono-Bold"),
    "cvpr": (7.970, "TeXGyreHeros-Bold", "DejaVuSansMono-Bold"),
    "iccv": (7.970, "TeXGyreHeros-Bold", "DejaVuSansMono-Bold"),
    "eccv": (6.974, "LMSans8-Regular", "DejaVuSansMono"),
}
PROOF_KEYWORDS = {"aaai", "icaps", "ijcai", "cvpr", "iccv"}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def validate(doc, venue, mode):
    expected = (612, 792)
    if venue == "eccv" and mode == "review":
        expected = (146 * 72 / 25.4, 217 * 72 / 25.4)
    require(len(doc) >= 2, "expected a multipage example")
    text = []
    font_refs = set()
    for page in doc:
        w, h = page.rect.width, page.rect.height
        require(abs(w - expected[0]) < .2 and abs(h - expected[1]) < .2, f"size {w} × {h}")
        page_text = page.get_text()
        font_refs.update(font[0] for font in page.get_fonts())
        text.append(page_text)
        require(len(page_text.strip()) >= 3, f"blank page {page.number + 1}")
        require("\ufffd" not in page_text and "\x00" not in page_text, "missing glyph")
        # An infinite clip includes text accidentally pushed beyond the media box.
        for x0, y0, x1, y1, word, *_ in page.get_text("words", clip=pymupdf.INFINITE_RECT()):
            require(x0 >= -1 and y0 >= -1 and x1 <= w + 1 and y1 <= h + 1,
                    f"page {page.number + 1} has off-page text {word!r}")
        page.get_pixmap(matrix=pymupdf.Matrix(.5, .5))
    require(font_refs and all(doc.extract_font(i)[-1] for i in font_refs), "unembedded font")
    sample = " ".join(text).lower().replace("\u00ad", "")
    compact = re.sub(r"\s+", "", sample)
    require(all(t in compact for t in ("references", "2017", "vaswani", "bolya", "zhang")),
            "references missing")
    require(all(t in compact for t in ("copyall", "start2×3×4×8×", "copieseachgroupoutput", "conclusion")),
            "missing table, figure or conclusion")
    identities = ("mira chen", "sam rivera", "example university", "example institute", "@example.org")
    if mode == "review" and venue != "jmlr":
        haystack = sample + str(doc.metadata).lower() + doc.get_xml_metadata().lower()
        require(not any(i in haystack for i in identities), "review leaked example identity")
    else:
        require(all(i in sample for i in identities[:2]), "author names missing")
    if venue in PROOF_KEYWORDS:
        metadata = doc.metadata.get("keywords") or ""
        if mode == "review":
            require(not metadata and "token merging" not in doc.get_xml_metadata(),
                    "review contains proof-only keywords")
        else:
            require(metadata == "self-attention, token merging, softmax", "missing proof keywords")
    if venue in ("kdd", "www"):
        require("Submission Id:" not in " ".join(text), "unexpected sample submission ID")
    if venue == "tmlr":
        require("Published in Transactions on Machine Learning Research" not in " ".join(text),
                "sample claims publication")
        require(("Under review as submission to TMLR" in text[0]) == (mode == "review"),
                "incorrect TMLR review header")
    if mode == "review":
        spans = [s for b in doc[0].get_text("dict")["blocks"] for line in b.get("lines", [])
                 for s in line["spans"] if "ttention" in s["text"].lower()]
        require(spans, "title missing")
        y = spans[0]["origin"][1]
        require(abs(y - BASELINES[venue]) < 1, f"title baseline {y:.2f} vs {BASELINES[venue]}")
    if venue == "rlj":
        has_cover = mode != "preprint"
        require(("Contribution(s)" in text[0]) == has_cover, f"RLJ {mode} cover")
        require("Abstract" in text[int(has_cover)], f"RLJ {mode} first manuscript page")
        for page in doc:
            if mode == "preprint":
                header = page.get_text(clip=pymupdf.Rect(107, 0, 505, 48.3)).strip()
                require(header and "In submission" not in header, f"RLJ preprint header on page {page.number + 1}")
                require(not page.get_text(clip=pymupdf.Rect(107, 48.3, 505, 70)).strip(),
                        f"RLJ preprint title below the header rule on page {page.number + 1}")
            # Text can reach y=721 pt. The page number is centered near y=751 pt.
            footer = page.get_text(clip=pymupdf.Rect(245, 735, 367, 770)).strip()
            page_no = page.number + 1 - int(has_cover)
            expected = str(page_no) if page_no and mode != "final" else ""
            require(footer == expected, f"RLJ {mode} footer: {footer!r}, expected {expected!r}")
    if venue in ("icml", "iclr"):
        count = 55 if venue == "icml" else 54
        for idx, page_text in enumerate(text):
            numbers = re.findall(r"^\d{3,}$", page_text, re.M)
            expected_numbers = [f"{idx * count + n:03}" for n in range(count)] if mode == "review" else []
            require(numbers == expected_numbers, f"review ruler mismatch on page {idx + 1}")


def font_order(venue):
    """Read family order from the standalone layout, also used in package READMEs."""
    source = (ROOT / venue / "lib.typ").read_text()
    block = source.split("#let font-order = (\n", 1)[1].split("\n)", 1)[0]
    result = {role: re.findall(r'"([^"]+)"', line)
              for role, line in re.findall(r"^  (\w+): \((.+)\),$", block, re.M)}
    require({"serif", "mono", "equation"}.issubset(result), f"Incomplete font order in {venue}")
    return result


def tex_paths():
    """Expose stock TeX Live OTFs without changing the layout's selection mode."""
    path = subprocess.check_output(["kpsewhich", "-var-value=TEXMFDIST"], text=True).strip()
    require(path, "Could not locate TeX Live")
    public = Path(path) / "fonts/opentype/public"
    dirs = [public / d for d in ("tex-gyre", "newtx", "lm", "lm-math", "libertine",
                                 "libertinus-fonts", "inconsolata")]
    require(all(d.is_dir() for d in dirs), f"Missing font directories: {[str(d) for d in dirs if not d.is_dir()]}")
    return ["--ignore-system-fonts"] + [arg for d in dirs for arg in ("--font-path", str(d))]


def verify_faces(doc, venue, mode, tex):
    """Check the fonts actually embedded in the two reproducible test environments."""
    acm = venue in {"kdd", "www", "siggraph", "aamas"}
    modern = venue in {"jmlr", "tmlr", "eccv"}
    if tex:
        body = "TeXGyreTermes-Regular"
        if venue in {"aaai", "icaps"}:
            body = "TeXGyreTermesX-Regular"
        if acm:
            body = "LinLibertineO"
        if modern:
            body = "LMRoman10-Regular"
        math = "LibertinusMath" if acm else "LatinModernMath"
    else:
        body = "NewCM10-Regular" if modern else "LibertinusSerif-Regular"
        math = "NewCMMath"
    spans = [span for page in doc for block in page.get_text("dict")["blocks"]
             for line in block.get("lines", []) for span in line["spans"]]
    fonts = {span["font"] for span in spans}
    actual = {s["font"] for s in spans if "camera sees" in s["text"].lower()}
    require(actual == {body}, f"{venue} body font {actual}, expected {body}")
    size = next(s["size"] for s in spans if "camera sees" in s["text"].lower())
    for tag in ("(1)", "(2)"):
        labels = [s for s in spans if s["text"].strip() == tag]
        require(labels and all(s["font"] == body and abs(s["size"] - size) < .01 for s in labels),
                f"{venue} equation tag {tag} must match the body face and size")
    if venue == "iclr":
        require(any(s["text"] == "paper.typ" and abs(s["size"] - size) < .01 for s in spans),
                "ICLR inline code does not match the body size")
    if tex and venue in {"jmlr", "eccv"}:
        require(any("Attention" in s["text"] and s["font"] == "LMRoman12-Bold"
                    and abs(s["size"] - 14.346) < .01 for s in spans),
                f"{venue} missing 12-point optical cut in the title")
    if tex and venue == "jmlr":
        require("LMRomanCaps10-Regular" in fonts, "JMLR small capitals missing")
    require(any(name.startswith(math) for name in fonts), f"{venue} math font missing: {fonts}")
    if tex and acm:
        require("LinBiolinumOB" in fonts or "LinBiolinumO" in fonts, f"{venue} display font")
    if venue == "tmlr":
        face = "LMSans10-Bold" if tex else "DejaVuSansMono-Bold"
        require(any("Attention" in s["text"] and s["font"] == face
                    and abs(s["size"] - 17.215) < .01 for s in spans), "TMLR title font")
    if mode == "review" and venue in RULERS:
        size, native, builtin = RULERS[venue]
        face = native if tex else builtin
        # The cropped ECCV review page has 12 mm margins. A fraction at the
        # edge of its text area can have the same point size as a line number.
        left, right = (12 * 72 / 25.4,) * 2 if venue == "eccv" else (99, 54)
        lines = [s for s in spans if s["text"].strip().isdigit()
                 and (s["origin"][0] < left or s["origin"][0] > doc[0].rect.width - right)
                 and abs(s["size"] - size) < .01]
        require(len(lines) > 10 and all(s["font"] == face for s in lines),
                f"{venue} line numbers must use {face} at {size} pt")


def compile_checked(cmd, cwd, venue, *, strict=False, source=None):
    """Accept only unavailable optional families actually listed in this layout."""
    cmd = [*cmd[:2], "--diagnostic-format", "short", *cmd[2:]]
    result = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, input=source)
    require(result.returncode == 0, result.stderr)
    optional = {name.lower() for names in font_order(venue).values() for name in names[:-1]}
    missing = set()
    for line in result.stderr.splitlines():
        m = re.fullmatch(r"(?:.*/)?(?:lib|layout)\.typ:\d+:\d+: warning: unknown font family: (.+)", line)
        require(not strict and m and m[1] in optional, result.stderr)
        missing.add(m[1])
    return sorted(missing)


def check_supplementary(cmd, project, venue, mode, dest, *, strict, module):
    """Exercise the actual starter files, including the isolated typst init project."""
    separate = (project / "supplement.typ").is_file()
    standalone = separate or venue == "siggraph"
    if standalone and mode != "review":
        return  # A separate supplement always uses the anonymous layout.
    files = ["main.typ", "paper.typ", "supplementary.typ"]
    if separate:
        files.append("supplement.typ")
    for filename in files:
        first = (project / filename).read_text().splitlines()[0]
        require(first == f'#import "{module}": *', f"{venue}/{filename} needs its own wildcard import")

    source = (project / "main.typ").read_text()
    expected = "A Additional experiments"
    if separate:
        cmd = [*cmd, "--input", "mode=supplement"]
        if venue in {"aaai", "icaps"}:
            expected = "Additional experiments"
    elif venue == "siggraph":
        source = (project / "supplementary.typ").read_text()
    else:
        combined = venue in {"cvpr", "iccv", "rlj"}
        rule = "supplementary" if combined else "appendix"
        block = f'// #show: {rule}\n// #include "supplementary.typ"'
        require(source.count(block) == 1, f"{venue} missing {rule} instructions")
        source = source.replace(block, block.replace("// ", ""))
        if not combined:
            expected = "A. Proofs" if venue in {"icml", "colt"} else "A Proofs"
        if venue == "rlj":
            source = source.replace('#include "paper.typ"', '#include "paper.typ"\nSee @app:experiments.')

    compile_checked([*cmd, "-", dest], project, venue, strict=strict, source=source)
    with pymupdf.open(dest) as doc:
        titles = [title for level, title, _ in doc.get_toc() if level == 1]
        if venue in {"cvpr", "iccv"}:
            # The CVF supplementary title continues the main section sequence.
            last = next(title for title in titles if title.endswith(" Conclusion"))
            expected = f"{int(last.split('.')[0]) + 1}. Additional experiments"
        require(expected in titles, f"{venue} expected {expected!r} in {titles}")
        if standalone:
            require(len(doc) == 1 and titles == [expected], f"{venue} supplement contains the paper")
        if venue == "rlj":
            text = " ".join(" ".join(page.get_text().split()) for page in doc)
            require("Appendix A" in text, "RLJ supplement reference without a prior appendix")


def check_appendix(cmd, project, venue, mode, dest, *, strict=False, module="lib.typ"):
    """Exercise the actual starter and imports without changing the user's sample."""
    source = (project / "main.typ").read_text()
    check_supplementary(cmd, project, venue, mode, dest.with_stem(dest.stem + "-supplement"),
                        strict=strict, module=module)
    numbered = venue not in {"aaai", "icaps"}
    appendix = """#show: appendix
= Proofs <app:proofs>
Here is the proof.

== Lemmas <app:lemmas>
The first two terms cancel.

=== Special case
Both inputs agree.

= Experiments
We repeat each run twice.
"""
    marker = "// #show: appendix"
    require(source.count(marker) == 1, f"Missing appendix example in {venue}")
    source = source.replace(marker, appendix)
    if numbered:
        source = source.replace('#include "paper.typ"', '#include "paper.typ"\n\nSee @app:proofs and @app:lemmas.')
    supplement = venue in {"rlj", "cvpr", "iccv"}
    if supplement:
        source = source.replace("// #show: supplementary", "#show: supplementary")
        source = source.replace('// #include "supplementary.typ"', '#include "supplementary.typ"')
    compile_checked([*cmd, "-", dest], project, venue, strict=strict, source=source)
    with pymupdf.open(dest) as doc:
        validate(doc, venue, mode)
        toc = {title: page for _, title, page in doc.get_toc()}
        text = " ".join(" ".join(page.get_text().split()) for page in doc)
        dot = "." if venue in {"icml", "iccv", "cvpr", "colt"} else ""
        headings = (("A", "Proofs"), ("A.1", "Lemmas"), ("A.1.1", "Special case"), ("B", "Experiments"))
        for number, title in headings:
            hidden = number == "A.1.1" and venue in {"eccv", "ijcai", "kr"}
            key = f"{number}{dot} {title}" if numbered and not hidden else title
            require(key in toc, f"{venue} missing {key!r} in {list(toc)}")
        if numbered:
            require("Appendix A and Appendix A.1" in text, f"{venue} appendix references")
        if venue in {"jmlr", "colt"}:
            require("Appendix A. Proofs" in text, f"{venue} missing appendix prefix")
        if venue == "icml":
            require(toc["A. Proofs"] > toc["References"], "ICML appendix should start a new page")
        if supplement:
            page = doc[-1].get_text()
            title = "Supplementary Materials" if venue == "rlj" else "Supplementary Material"
            require(toc.get(f"C{dot} Additional experiments") == len(doc),
                    f"{venue} supplement must continue the two existing appendices")
            require(title in page and toc["References"] < len(doc),
                    f"{venue} supplementary page")
            if venue == "rlj":
                require("not necessarily subject to peer review" in page, "RLJ review notice")
                require(toc["B Experiments"] <= toc["References"], "RLJ appendix follows references")
            else:
                require("When Attention Sees Double" in page, f"{venue} supplementary title")


def build(job, args):
    venue, mode = job
    source = ROOT / venue
    dest = args.out / f"{venue}-{mode}.pdf"
    cmd = ["typst", "compile", "--creation-timestamp", "1797724800"]
    cmd += ["--input", f"mode={mode}"]
    if args.builtin:
        cmd += ["--ignore-system-fonts", "--input", "fonts=builtin"]
    if args.tex:
        cmd.extend(args.font_paths)
    missing = compile_checked(cmd + ["main.typ", str(dest)], source, venue, strict=args.builtin)
    if args.appendices:
        check_appendix(cmd, source, venue, mode, args.out / "appendices" / dest.name, strict=args.builtin)
    with pymupdf.open(dest) as doc:
        validate(doc, venue, mode)
        if args.tex or args.builtin:
            verify_faces(doc, venue, mode, args.tex)
        if args.thumbs and mode == "review":
            scale = 540 / doc[0].rect.width
            pixmap = doc[0].get_pixmap(matrix=pymupdf.Matrix(scale, scale))
            pixmap.save(args.out / (venue + ".png"))
        return len(doc), missing


def check_variants():
    """Exercise optional branches without editing starter files or downloading a venue kit."""
    def render(venue, source, mode="review"):
        result = subprocess.run(
            ["typst", "compile", "--ignore-system-fonts", "--input", "fonts=builtin",
             "--input", f"mode={mode}", "-f", "pdf", "-", "-"],
            cwd=ROOT / venue, input=source.encode(), capture_output=True,
        )
        require(result.returncode == 0 and not result.stderr, result.stderr.decode())
        with pymupdf.open(stream=result.stdout, filetype="pdf") as doc:
            return [page.get_text() for page in doc]

    def starter(venue, options):
        source = (ROOT / venue / "main.typ").read_text()
        return source.replace("#show: paper.with(", f"#show: paper.with({options},", 1)

    for venue in ("kdd", "www"):
        source = starter(venue, 'paper-id: "R-0815"')
        for mode in ("review", "final"):
            pages = render(venue, source, mode)
            for n, page in enumerate(pages, start=1):
                expected = mode == "review" and (n == 1 or n % 2 == 0)
                require(page.count("R-0815") == int(expected), f"{venue} {mode} ID on page {n}")

    fields = 'publication-date: "01/2026", openreview: "https://example.org/forum"'
    for mode, options, published in (("review", fields, False), ("final", fields, True),
                                     ("preprint", fields, False)):
        first = render("tmlr", starter("tmlr", options), mode)[0]
        require(("Published in Transactions" in first) == published, "TMLR publication status")
        require(("Reviewed on OpenReview" in first) == published, "TMLR forum link")

    # Both empty-label spellings must yield a single question per entry.
    snippet = r'''#import "checklist.typ": checklist
#let item = "\\item {\\bf Example}\n\\item[] Question: Example?\n\\item [] Guidelines:\n\\item Note.\n"
#checklist((item + item.replace("item[]", "item []")) * 8, answers: (("Yes", [Reason.]),))'''
    text = "\n".join(render("neurips", snippet))
    require(text.count("Example?") == 16 and text.count("[TODO]") == 15
            and text.count("[Yes]") == 1, "NeurIPS checklist fields or placeholders")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build")
    parser.add_argument("--thumbs", action="store_true", help="render first-page PNGs")
    parser.add_argument("--appendices", action="store_true", help="also verify appendix and supplement examples")
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument("--builtin", action="store_true", help="only use Typst's built-in fonts")
    fonts.add_argument("--tex", action="store_true", help="expose TeX Live fonts for automatic selection")
    args = parser.parse_args()
    args.font_paths = tex_paths() if args.tex else []
    args.out = args.out.resolve()
    args.out.mkdir(parents=True, exist_ok=True)
    if args.appendices:
        (args.out / "appendices").mkdir(exist_ok=True)
    jobs = [(v, m) for v in BASELINES for m in ("review", "final")]
    failures, pages = 0, 0
    unavailable = set()
    # Run separate processes. PyMuPDF does not support multithreaded document access.
    with ProcessPoolExecutor(max_workers=4) as pool:
        results = [(job, pool.submit(build, job, args)) for job in jobs]
        for job, result in results:
            try:
                count, missing = result.result()
                pages += count
                unavailable.update(missing)
            except Exception as error:
                failures += 1
                print("FAILED", *job, error)
    if unavailable:
        print("Unavailable optional font families:", ", ".join(sorted(unavailable)))
    if args.builtin:
        check_variants()
        print("Submission IDs, TMLR publication modes and NeurIPS checklist passed.")
    if args.appendices and not failures:
        print("All appendix and supplementary checks passed in both modes.")
    print(f"{len(jobs) - failures}/{len(jobs)} examples passed, {pages} pages checked")
    raise SystemExit(bool(failures))


if __name__ == "__main__":
    main()
