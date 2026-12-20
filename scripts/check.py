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
    slides = venue == "skoltech"
    expected = (960, 540) if slides else (612, 792)
    if venue == "eccv" and mode == "review":
        expected = (146 * 72 / 25.4, 217 * 72 / 25.4)
    require(len(doc) >= 2, "expected a multipage example")
    text = []
    for page in doc:
        w, h = page.rect.width, page.rect.height
        require(abs(w - expected[0]) < .2 and abs(h - expected[1]) < .2, f"size {w} × {h}")
        page_text = page.get_text()
        text.append(page_text)
        require(len(page_text.strip()) >= 3, f"blank page {page.number + 1}")
        require("\ufffd" not in page_text and "\x00" not in page_text, "missing glyph")
        # An infinite clip includes text accidentally pushed beyond the media box.
        for x0, y0, x1, y1, word, *_ in page.get_text("words", clip=pymupdf.INFINITE_RECT()):
            require(x0 >= -1 and y0 >= -1 and x1 <= w + 1 and y1 <= h + 1,
                    f"page {page.number + 1} has off-page text {word!r}")
        page.get_pixmap(matrix=pymupdf.Matrix(.5, .5))
    if slides:
        require(len(doc) == 6 and "Thx" in text[-1], "slide overflow")
        return
    sample = " ".join(text).lower().replace("\u00ad", "")
    compact = re.sub(r"\s+", "", sample)
    require("references" in compact and "1997" in compact and "elman" in compact, "references missing")
    require("uniform" in compact and "firstbit" in compact and "conclusion" in compact,
            "missing table, figure or conclusion")
    identities = ("mira chen", "sam rivera", "example university", "example institute", "@example.org")
    if mode == "review" and venue != "jmlr":
        haystack = sample + str(doc.metadata).lower() + doc.get_xml_metadata().lower()
        require(not any(i in haystack for i in identities), "review leaked example identity")
    else:
        require(all(i in sample for i in identities[:2]), "author names missing")
    if mode == "review":
        spans = [s for b in doc[0].get_text("dict")["blocks"] for line in b.get("lines", [])
                 for s in line["spans"] if "emory" in s["text"].lower()]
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


def build(job, args):
    venue, mode = job
    source = ROOT / venue
    if venue == "skoltech":
        source /= "slides"
    dest = args.out / (f"{venue}-{mode}.pdf" if mode else "skoltech.pdf")
    cmd = ["typst", "compile", "--creation-timestamp", "1797724800"]
    if mode:
        cmd += ["--input", f"mode={mode}"]
    if args.builtin:
        cmd += ["--ignore-system-fonts", "--input", "fonts=builtin"]
    if args.tex and venue in ("kdd", "www", "aamas", "siggraph", "tmlr", "jmlr"):
        modern = venue in ("tmlr", "jmlr")
        font = "lmsans10-bold.otf" if modern else "LinBiolinum_RB.otf"
        path = subprocess.check_output(["kpsewhich", font], text=True).strip()
        require(path, f"TeX font {font} unavailable")
        cmd += ["--font-path", str(Path(path).parent), "--input", ("lm" if modern else "acm") + "-fonts=tex"]
    result = subprocess.run(cmd + ["main.typ", str(dest)], cwd=source, capture_output=True, text=True)
    require(result.returncode == 0 and not result.stderr.strip(), result.stderr)
    with pymupdf.open(dest) as doc:
        validate(doc, venue, mode)
        if args.thumbs and mode != "final":
            scale = 540 / doc[0].rect.width
            pixmap = doc[0].get_pixmap(matrix=pymupdf.Matrix(scale, scale))
            pixmap.save(args.out / (venue + ".png"))
        return len(doc)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=ROOT / "build")
    parser.add_argument("--thumbs", action="store_true", help="render first-page PNGs")
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument("--builtin", action="store_true", help="only use Typst's built-in fonts")
    fonts.add_argument("--tex", action="store_true", help="match ACM and Latin Modern fonts with TeX Live")
    args = parser.parse_args()
    args.out = args.out.resolve()
    args.out.mkdir(parents=True, exist_ok=True)
    jobs = [(v, m) for v in BASELINES for m in ("review", "final")] + [("skoltech", "")]
    failures, pages = 0, 0
    # Run separate processes. PyMuPDF does not support multithreaded document access.
    with ProcessPoolExecutor(max_workers=4) as pool:
        results = [(job, pool.submit(build, job, args)) for job in jobs]
        for job, result in results:
            try:
                pages += result.result()
            except Exception as error:
                failures += 1
                print("FAILED", *job, error)
    print(f"{len(jobs) - failures}/{len(jobs)} examples passed, {pages} pages checked")
    raise SystemExit(bool(failures))


if __name__ == "__main__":
    main()
