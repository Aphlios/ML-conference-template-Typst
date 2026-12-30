"""Exercise the standalone editions and negative submission checks offline."""

from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory

import pymupdf

from check import BASELINES, ROOT, require, validate
import preflight as check

FONTS = ["--ignore-system-fonts", "--input", "fonts=builtin"]
MODES = {
    "review": sorted(BASELINES),
    "final": sorted(BASELINES),
    "preprint": ["aaai", "icaps", "icml", "jmlr", "neurips", "rlj", "tmlr"],
    "draft": ["aaai", "icaps"],
    "rebuttal": ["cvpr", "iccv"],
    "supplement": ["aaai", "aamas", "icaps", "ijcai", "kr"],
}


def inspect(path, mode="review", *options):
    args = check.arguments().parse_args(["--mode", mode, "--builtin", *options])
    info, facts, pdf = check.typeset(path, mode, args.input, FONTS)
    result = check.assess(info, facts, pdf, args)
    with pymupdf.open(stream=pdf, filetype="pdf") as doc:
        if info["venue"] == "rlj" and mode == "preprint":
            validate(doc, "rlj", mode)
            end = next(r["page"] for r in facts if r["paper-check"] == "end")
            require(result["main_pages"] == end, "RLJ preprint lost a page to the cover count")
        text = check.normalize(" ".join(page.get_text() for page in doc))
        metadata = str(doc.metadata) + doc.get_xml_metadata()
        links = "".join(link.get("uri", "") for page in doc for link in page.get_links())
    return info, result, text, check.normalize(metadata + links)


def edition(job):
    venue, mode = job
    info, result, text, data = inspect(ROOT / venue / "main.typ", mode)
    label = f"{venue} {mode}"
    require(info["venue"] == venue, f"{label} incorrect venue")
    blind = mode in ("supplement", "rebuttal") or (mode == "review" and venue != "jmlr")
    require(info["blind"] == blind, f"{label} wrong anonymity flag")
    require(("mirachen" in text) != blind, f"{label} wrong byline")
    if blind:
        for term in ("mirachen", "samrivera", "exampleuniversity", "@example.org"):
            require(term not in text + data, f"{label} leaked identity")
        require("mirachen" not in check.normalize(json.dumps(result)), f"{label} report contains an identity")
    require(not any("physical page" in w for w in result["warnings"]), f"{label} {result['warnings']}")
    expected = None
    if mode in ("review", "final"):
        expected = {"neurips": "checklist", "ijcai": "IJCAI.2027.1", "kr": "KR.2026.0"}.get(venue)
        require(0 < result["main_pages"] <= result["pages"], f"{label} unmarked main text")
        if venue == "rlj":
            require(result["main_pages"] < result["pages"], f"{label} counted cover")
    if expected:
        require(len(result["errors"]) == 1 and expected in result["errors"][0], f"{label} {result}")
    else:
        require(not result["errors"], f"{label} {result}")
    if mode in ("preprint", "draft"):
        require("underreview" not in text and "anonymous" not in text, f"{label} review matter")
        if venue in ("icml", "neurips"):
            require("preprint" in text, f"{label} missing preprint label")
        if venue in ("aaai", "icaps"):
            require("nameddraft" not in text and "confirmthecopyright" not in text, f"{label} notice")
    if mode in ("supplement", "rebuttal"):
        marker = "reviewer1" if mode == "rebuttal" else "additionalexperiments"
        require(marker in text and "aqueryassigns40%" not in text and "references" not in text,
                f"{label} body selection")
        require(result["pages"] == 1 and result["main_pages"] is None, f"{label} page count")


def copy_project(parent, venue):
    source = ROOT / venue
    target = parent / venue
    target.mkdir()
    for folder in ("support", "amsthmst"):
        shutil.copytree(source / folder, target / folder)
    for pattern in ("*.typ", "*.bib", "*.csl"):
        for path in source.glob(pattern):
            shutil.copyfile(path, target / path.name)
    return target / "main.typ"


def reject(path, marker, *inputs):
    args = ["typst", "compile", *FONTS]
    for value in inputs:
        args += ["--input", value]
    result = subprocess.run([*args, "--format", "pdf", path.name, "-"], cwd=path.parent,
                            capture_output=True)
    require(result.returncode and marker in result.stderr.decode(), f"Expected {marker} in {path.name}")


def check_mistakes(parent):
    path = copy_project(parent, "rlj")
    source = path.read_text().replace("  contributions: (", "  summary: lorem(1200),\n  contributions: (")
    path.write_text(source.replace("running-title: [When Attention Sees Double]", r"running-title: [Two \ lines]"))
    for mode in ("review", "final"):
        reject(path, "RLJ cover exceeds one page", f"mode={mode}")
    _, report, text, data = inspect(path, "preprint")
    require(text.count("twolines") == report["pages"], "RLJ preprint running title")
    require("mirachen" in data and "mira@example.org" in text, "RLJ preprint author details")

    path = copy_project(parent, "icml")
    original = path.read_text()
    for old, new, message in [
        ('affiliation: "Example University"', 'affiliations: ("typo",)', "Unknown affiliation key"),
        ('name: "Mira Chen"', 'name: "Mira Chen", orcid: "bad"', "hyphenated ORCID"),
        ("  review: review,", "  review: review, corresponding: 4,", "zero-based author index"),
    ]:
        path.write_text(original.replace("  review: review,", '  affiliations: (north: "University",),\n  review: review,')
                        .replace(old, new, 1))
        reject(path, message, "mode=final")
    path.write_text(original.replace("#impact[", "#block[").replace("#ai-disclosure[", "#block["))
    _, report, *_ = inspect(path, "review", "--max-pages", "1", "--max-total", "1")
    for name in ("Impact Statement", "AI Disclosure Statement", "Main text uses", "The PDF has"):
        require(any(name in e for e in report["errors"]), f"Missed {name}")
    _, report, *_ = inspect(path, "review", "--position")
    require(not any("Impact Statement" in e for e in report["errors"]), "ICML position exemption")
    for content in [
        'Mira Chen',
        '#link("mailto:mira%40example.org")[Contact]',
        '#figure(rect(), alt: "Mira Chen", caption: [A shape])',
    ]:
        path.write_text(original.replace("#end-main()", content))
        _, report, *_ = inspect(path)
        require(any("ORCID" in w and "author name" in w for w in report["warnings"]), "Missing privacy warning")
        require(report["main_pages"] is None and any("end-main" in w for w in report["warnings"]),
                "Missing page marker warning")
        require("mirachen" not in check.normalize(json.dumps(report)), "Identity in diagnostic")
    path.write_text(original.replace('#include "paper.typ"', '#figure(rect(), caption: [Experiment])\n\n@transformer'))
    _, report, *_ = inspect(path)
    require(any("figure descriptions" in w for w in report["warnings"]), "Missing alt warning")

    path = copy_project(parent, "cvpr")
    reply = path.with_name("response.typ")
    reply.write_text(reply.read_text() + "\n#pagebreak()\nOverflow.\n")
    _, report, *_ = inspect(path, "rebuttal")
    require(any("limit 1" in e for e in report["errors"]), "Oversized rebuttal accepted")
    path.write_text(path.read_text() + "\n#show: supplementary\n= Additional results\nDetails.\n")
    _, report, *_ = inspect(path)
    require(any("Separate the supplementary" in w for w in report["warnings"]), "Combined supplement")

    path = copy_project(parent, "ijcai")
    original = path.read_text()
    path.write_text(original + "\n#ethics[Ethical considerations.]\n")
    _, report, *_ = inspect(path)
    require(any("out of order" in e for e in report["errors"]), "IJCAI order")
    path.write_text(original.replace("#ai-disclosure[", "#block["))
    _, report, *_ = inspect(path, "review", "--ai-used")
    require(any("Use of AI" in e for e in report["errors"]), "Missing IJCAI disclosure")

    for venue in ("kdd", "www"):
        path = copy_project(parent, venue)
        path.write_text(path.read_text().replace("  review: review,", "  review: review, anonymous: false,"))
        info, report, text, data = inspect(path)
        require(not info["blind"] and "mirachen" in text + data and "anonymousauthor" not in text,
                f"{venue} named review")
        require(any("Named ACM" in w for w in report["warnings"]), "Missing named review warning")
    require(check.limits("www", "review", "main", True) == (None, 4), "Short WWW")
    require(check.limits("kr", "review", "main", True) == (4, None), "Short KR")
    require(check.limits("icaps", "review", "main", True) == (4, None), "Short ICAPS")
    require(check.limits("neurips", "review", "workshop") == (None, None), "Workshop limits")


def check_questionnaires(parent):
    # Synthetic inputs exercise the parsers without redistributing the official files.
    path = copy_project(parent, "neurips")
    item = "\\item {\\bf Example}\n\\item[] Question: Example?\n\\item [] Guidelines:\n\\item Example.\n"
    path.with_name("checklist.tex").write_text(item * 16)
    reject(path, "Missing answer or justification", "checklist=strict")
    _, report, *_ = inspect(path, "review", "--input", "checklist=on")
    require(any("unfinished" in e for e in report["errors"]), "Unanswered checklist")
    source = path.read_text().replace("answers: ()", 'answers: (("No", [TODO]),) * 16')
    path.write_text(source)
    reject(path, "Missing answer or justification", "checklist=strict")
    path.write_text(source.replace("[TODO]", "[Example reason.]"))
    _, report, *_ = inspect(path, "review", "--input", "checklist=strict")
    require(not report["errors"] and report["main_pages"] < report["pages"], "Completed checklist")

    groups = "".join("\\checksubsection{Section " + str(i) + "}\n" +
                     "\\question{Example?}{(yes/no)}\n" * n
                     for i, n in enumerate((3, 8, 7, 13), start=1))
    for venue in ("aaai", "icaps"):
        path = copy_project(parent, venue).with_name("checklist.typ")
        path.with_name("ReproducibilityChecklist.tex").write_text(groups)
        reject(path, "Missing checklist answer 1.1", "checklist=strict")
        answers = ", ".join(f'"{key}": "no"' for key in ("1.1", "1.2", "1.3", "2.1", "3.1", "4.1"))
        source = path.read_text().replace("#let answers = (:", "#let answers = (" + answers + ",")
        path.write_text(source)
        pdf = check.run(["typst", "compile", *FONTS, "--input", "checklist=strict", "--format", "pdf",
                         path.name, "-"], path.parent)
        with pymupdf.open(stream=pdf, filetype="pdf") as doc:
            text = check.normalize(" ".join(p.get_text() for p in doc))
            require(text.count("example?") == 31 and "todo" not in text, f"{venue} conditional answers")
        path.write_text(source.replace('"2.1": "no"', '"2.1": "yes"'))
        reject(path, "Missing checklist answer 2.2", "checklist=strict")
        path.write_text(source.replace('"2.1": "no"', '"2.1": "other"'))
        reject(path, "2.1 expects", "checklist=strict")


def main():
    jobs = [(v, m) for m, venues in MODES.items() for v in venues]
    with ProcessPoolExecutor(max_workers=4) as pool:
        list(pool.map(edition, jobs))
    print(f"{len(jobs)} editions checked, including expected source-kit diagnostics.")
    with TemporaryDirectory() as work:
        check_mistakes(Path(work))
        check_questionnaires(Path(work))
    print("Negative tests and questionnaire checks passed.")


if __name__ == "__main__":
    main()
