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
    if mode == "review":
        spans = [s for b in doc[0].get_text("dict")["blocks"] for line in b.get("lines", [])
                 for s in line["spans"] if "ttention" in s["text"].lower()]
        require(spans, "title missing")
        y = spans[0]["origin"][1]
        require(abs(y - BASELINES[venue]) < 1, f"title baseline {y:.2f} vs {BASELINES[venue]}")
    if venue == "rlj":
        require("Contribution(s)" in text[0] and "Abstract" in text[1], "cover spilled")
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
    if tex and venue == "tmlr":
        require("LMSans10-Bold" in fonts, "TMLR title font")
    if mode == "review" and venue in ("neurips", "rlj"):
        lines = [s for s in spans if s["origin"][0] < 99 and s["text"].isdigit()]
        size = 5.978 if venue == "neurips" else 8.966
        face = "TeXGyreHeros-Regular" if tex else "LibertinusSerif-Regular"
        require(len(lines) > 10 and all(abs(s["size"] - size) < .01 and s["font"] == face for s in lines),
                f"{venue} line numbers must use {face} at {size} pt")


def compile_checked(cmd, cwd, venue, *, strict=False):
    """Accept only unavailable optional families actually listed in this layout."""
    cmd = [*cmd[:2], "--diagnostic-format", "short", *cmd[2:]]
    result = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    require(result.returncode == 0, result.stderr)
    optional = {name.lower() for names in font_order(venue).values() for name in names[:-1]}
    missing = set()
    for line in result.stderr.splitlines():
        m = re.fullmatch(r"(?:.*/)?(?:lib|layout)\.typ:\d+:\d+: warning: unknown font family: (.+)", line)
        require(not strict and m and m[1] in optional, result.stderr)
        missing.add(m[1])
    return sorted(missing)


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
    with pymupdf.open(dest) as doc:
        validate(doc, venue, mode)
        if args.tex or args.builtin:
            verify_faces(doc, venue, mode, args.tex)
        if args.thumbs and mode == "review":
            scale = 540 / doc[0].rect.width
            pixmap = doc[0].get_pixmap(matrix=pymupdf.Matrix(scale, scale))
            pixmap.save(args.out / (venue + ".png"))
        return len(doc), missing


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build")
    parser.add_argument("--thumbs", action="store_true", help="render first-page PNGs")
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument("--builtin", action="store_true", help="only use Typst's built-in fonts")
    fonts.add_argument("--tex", action="store_true", help="expose TeX Live fonts for automatic selection")
    args = parser.parse_args()
    args.font_paths = tex_paths() if args.tex else []
    args.out = args.out.resolve()
    args.out.mkdir(parents=True, exist_ok=True)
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
    print(f"{len(jobs) - failures}/{len(jobs)} examples passed, {pages} pages checked")
    raise SystemExit(bool(failures))


if __name__ == "__main__":
    main()
