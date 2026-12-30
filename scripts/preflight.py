"""Check a paper locally. A successful check does not establish submission eligibility."""

import argparse
import json
from pathlib import Path
import re
import subprocess
import sys
import unicodedata
from urllib.parse import unquote

import pymupdf

# Review defaults for the editions in the repository. See each venue's NOTES.md
# for the source and scope. Do not apply these limits to the named editions.
MAIN = dict(aaai=7, aamas=8, colt=12, cvpr=8, eccv=14, icaps=8, iccv=8, iclr=9,
            icml=8, ijcai=7, kdd=8, kr=9, neurips=9, rlj=12, www=8)
TOTAL = dict(aaai=9, ijcai=9, www=12)
REQUIRED = dict(cvpr=("LLM Usage Statement",), iclr=("AI use statement",),
                icml=("AI Disclosure Statement", "Impact Statement"))
IJCAI_ORDER = ("Ethical Statement", "Acknowledgments", "Contribution Statement",
               "Use of AI", "References")
QUERY = ('query(metadata).map(m => m.value).filter(v => type(v) == dictionary '
         'and "paper-check" in v)')


def normalize(text):
    text = unicodedata.normalize("NFKC", text).casefold().replace("\xad", "")
    return re.sub(r"\s+", "", text).replace("acknowledgements", "acknowledgments")


def run(cmd, cwd):
    result = subprocess.run(cmd, cwd=cwd, capture_output=True)
    if result.returncode:
        raise ValueError(result.stderr.decode(errors="replace").strip())
    return result.stdout


def typeset(path, mode, inputs, fonts):
    flags = ["--input", f"mode={mode}", *fonts]
    for item in inputs:
        if "=" not in item or item.split("=", 1)[0] in {"mode", "inspect-paper"}:
            raise ValueError("Use --mode for the mode, and --input key=value for other settings.")
        flags += ["--input", item]
    # Keep the query private. Never serialize identities into the report or PDF.
    data = run(["typst", "eval", *flags, "--input", "inspect-paper=on",
                "--in", path.name, "--format", "json", QUERY], path.parent)
    records = json.loads(data)
    papers = [r for r in records if r["paper-check"] == "paper"]
    if len(papers) != 1:
        raise ValueError("Expected one paper() layout with preflight support.")
    pdf = run(["typst", "compile", *flags, "--format", "pdf", path.name, "-"], path.parent)
    return papers[0], records, pdf


def limits(venue, mode, track, short=False):
    if mode == "rebuttal":
        return None, 1
    if mode != "review" or (venue == "neurips" and track != "main"):
        return None, None
    if short:
        if venue not in {"www", "icaps", "kr"}:
            raise ValueError("Use --max-pages for this track. --short covers WWW, ICAPS and KR.")
        return (None, 4) if venue == "www" else (4, None)
    return MAIN.get(venue), TOTAL.get(venue)


def inspect_pdf(doc, info, mode, warnings, errors):
    raw_text = " ".join(page.get_text() for page in doc)
    text = normalize(raw_text)
    if info["blind"]:
        links = [link.get("uri", "") for page in doc for link in page.get_links()]
        other = [str(doc.metadata), doc.get_xml_metadata(), str(doc.get_toc()), *links]
        other += info["descriptions"]
        data = text + normalize(unquote(" ".join(other)))
        if doc.metadata.get("author"):
            errors.append("Blind copy contains author metadata.")
        if any(normalize(s) in data for s in info["identities"] if len(normalize(s)) >= 4):
            warnings.append("Check for an author name, affiliation, email or ORCID in the blind PDF.")
        if any("orcid.org/" in u or u.startswith("mailto:") for u in links):
            warnings.append("Check ORCID or email links in the blind copy.")
        if any(normalize(h["title"]) in {"acknowledgments", "authorcontributions",
                "contributionstatement", "funding", "acknowledgmentsanddisclosureoffunding"}
               for h in info["headings"]):
            warnings.append("Review a potentially identifying credit section in the blind copy.")
    if (re.search(r"\bTODO\b", raw_text, re.I) or "replacethis" in text
            or "whenattentionseesdouble" in text or "codexgeneratedthis" in text):
        warnings.append("Sample text or a TODO may still be present.")
    if info["undescribed"]:
        pages = ", ".join(map(str, sorted(set(info["undescribed"]))))
        warnings.append("Check figure descriptions (alt) on physical pages " + pages + ".")
    if info["venue"] in {"iccv", "eccv", "aamas", "siggraph", "ijcai"} and (
        mode in {"review", "rebuttal"} and str(info["id"]) in {"0000", "0042", "*****", ""}):
        warnings.append("Verify the submission ID. It matches a placeholder.")
    # Only the source kits can certify their template versions. The AAAI
    # submission option deliberately disables the example's pdfinfo block.
    venue = info["venue"]
    expected = {"ijcai": "IJCAI.2027.1", "kr": "KR.2026.0"}.get(venue)
    if venue in {"aaai", "icaps"} and mode == "final":
        expected = "2027.2"
    if expected and mode in {"review", "final"}:
        kind, value = doc.xref_get_key(-1, "Info")
        if kind != "xref" or doc.xref_get_key(int(value.split()[0]), "TemplateVersion")[1] != expected:
            issues = warnings if venue in {"aaai", "icaps"} else errors
            issues.append(f"Missing /TemplateVersion ({expected}). Check the official {venue.upper()} author kit.")
    if "\ufffd" in text or "\x00" in text:
        warnings.append("Check for missing or unextractable glyphs.")
    for page in doc:
        if any(x < -1 or y < -1 or r > page.rect.width + 1 or b > page.rect.height + 1
               for x, y, r, b, *_ in page.get_text("words", clip=pymupdf.INFINITE_RECT())):
            warnings.append(f"Text may extend beyond physical page {page.number + 1}.")
    return text


def inspect_sections(info, text, args, warnings, errors):
    venue = info["venue"]
    titles = [normalize(h["title"]) for h in info["headings"]]
    required = list(REQUIRED.get(venue, ()))
    if venue == "icml" and args.position:
        required.remove("Impact Statement")
    if venue == "ijcai" and args.ai_used:
        required.append("Use of AI")
    for title in required:
        key = normalize(title)
        if key not in titles:
            errors.append(f"Missing {title} heading.")
        elif info["headings"][titles.index(key)]["numbered"]:
            warnings.append(f"Use an unnumbered heading for {title}.")
        elif "references" in titles and titles.index(key) > titles.index("references"):
            errors.append(f"Move {title} before the references.")
    if venue == "ijcai":
        order = [titles.index(normalize(h)) for h in IJCAI_ORDER if normalize(h) in titles]
        if order != sorted(order):
            errors.append("IJCAI statements and references are out of order.")
    if venue == "neurips" and info["track"] == "main":
        if "neuripspaperchecklist" not in titles:
            errors.append("Add the official NeurIPS checklist and run with --input checklist=strict.")
        elif "[todo]" in text or "justification:todo" in text:
            errors.append("The NeurIPS checklist has unfinished answers or justifications.")
        elif "references" in titles and titles.index("neuripspaperchecklist") < titles.index("references"):
            errors.append("Move the NeurIPS checklist after references and supplemental material.")
    if venue == "aaai":
        warnings.append("Verify the separate AAAI reproducibility checklist for your track.")
    if not info["references"] and "references" not in titles:
        warnings.append("No bibliography or References heading found.")


def check(path, args):
    path = path.resolve()
    if path.is_dir():
        path /= "main.typ"
    if not path.is_file():
        raise ValueError(f"Cannot find {path}")
    flags = []
    if args.builtin:
        flags = ["--ignore-system-fonts", "--input", "fonts=builtin"]
    if args.tex:
        from check import tex_paths
        flags = tex_paths()
    info, records, pdf = typeset(path, args.mode, args.input, flags)
    return assess(info, records, pdf, args)


def assess(info, records, pdf, args):
    venue = info["venue"]
    main_limit, total_limit = limits(venue, args.mode, info["track"], args.short)
    if args.max_pages is not None:
        main_limit = args.max_pages
    if args.max_total is not None:
        total_limit = args.max_total
    warnings, errors = [], []
    with pymupdf.open(stream=pdf, filetype="pdf") as doc:
        total = len(doc)
        text = inspect_pdf(doc, info, args.mode, warnings, errors)
    if args.mode in {"review", "final"}:
        inspect_sections(info, text, args, warnings, errors)
    ends = [r["page"] for r in records if r["paper-check"] == "end"]
    # Older RLJ layouts always included a cover and did not report this flag.
    has_cover = info["features"].get("cover", venue == "rlj")
    main_pages = ends[0] - int(has_cover) if len(ends) == 1 else None
    if main_limit is not None:
        if main_pages is None:
            warnings.append("Add exactly one #end-main() after the counted text to check its length.")
        elif main_pages > main_limit:
            errors.append(f"Main text uses {main_pages} pages, limit {main_limit}.")
    if total_limit is not None and total > total_limit:
        errors.append(f"The PDF has {total} pages, limit {total_limit}.")
    if venue in {"siggraph", "kdd", "www"} and args.mode in {"review", "final"}:
        if args.mode == "review" and not info["blind"]:
            warnings.append("Named ACM review. Confirm that this track permits author names.")
        if total > 2:
            for key, name in (("ccs", "CCS concepts"), ("keywords", "keywords")):
                if not info["features"].get(key):
                    warnings.append(f"ACM papers over two pages should include {name}.")
    if venue == "siggraph" and args.mode == "review" and main_pages and main_pages > 9:
        warnings.append("Check the nine-page threshold for the Conference Paper outcome.")
    if (args.mode in {"review", "final"} and venue in {"cvpr", "iccv"}
            and any(r["paper-check"] == "supplement" for r in records)):
        warnings.append("Separate the supplementary pages from the main submission.")
    return dict(venue=venue, mode=args.mode, pages=total, main_pages=main_pages,
                main_limit=main_limit, total_limit=total_limit, errors=errors, warnings=warnings)


def arguments():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("paper", type=Path, nargs="?", default=Path("main.typ"))
    parser.add_argument("--mode", choices=["review", "final", "preprint", "draft", "rebuttal", "supplement"],
                        default="review")
    parser.add_argument("--input", action="append", default=[], metavar="KEY=VALUE")
    parser.add_argument("--short", action="store_true", help="Short track for ICAPS, KR or WWW")
    parser.add_argument("--position", action="store_true", help="ICML position paper")
    parser.add_argument("--ai-used", action="store_true", help="IJCAI use beyond language polishing")
    parser.add_argument("--max-pages", type=int, help="Override the main-text page limit")
    parser.add_argument("--max-total", type=int, help="Override the whole-document page limit")
    fonts = parser.add_mutually_exclusive_group()
    fonts.add_argument("--tex", action="store_true")
    fonts.add_argument("--builtin", action="store_true")
    parser.add_argument("--strict", action="store_true", help="Fail on warnings too")
    parser.add_argument("--json", action="store_true")
    return parser


def main():
    parser = arguments()
    args = parser.parse_args()
    try:
        result = check(args.paper, args)
    except (ValueError, OSError) as error:
        parser.error(str(error))
    if args.json:
        print(json.dumps(result))
    else:
        count = result["main_pages"] if result["main_pages"] is not None else "unmarked"
        print(f"{result['venue']} {args.mode}, {result['pages']} PDF pages, {count} main pages")
        for item in result["errors"]:
            print("ERROR", item)
        for item in result["warnings"]:
            print("CHECK", item)
        print("Confirm the venue's source requirements and current track limits separately.")
    sys.exit(int(bool(result["errors"] or (args.strict and result["warnings"]))))


if __name__ == "__main__":
    main()
