"""Build isolated Typst Universe release candidates, without network or Git operations."""

import argparse
from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
import tomllib

from PIL import Image
import pymupdf
from check import BASELINES, compile_checked, font_order, tex_paths, validate, verify_faces

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "universe" / "catalog.json"
VERSION = "0.1.0"
COMPILER = "0.15.0"
LICENSE = "MIT AND MIT-0"
HELPERS = {
    "theorem": "`theorem(kind: …, title: …, body)` sets a numbered theorem with an optional title.",
    "proof": "`proof(body)` sets a proof block.",
    "run-in": "`run-in(title, body)` starts a paragraph with an inline heading.",
    "checklist": "`checklist(source, answers: ())` takes the official questionnaire as a string and an array of answer and justification pairs.",
}
EXTRAS = {
    "neurips": ["checklist"], "aaai": ["run-in"], "icaps": ["run-in"],
    "colt": ["theorem", "proof"], "kr": ["theorem", "proof", "run-in"],
}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def load_catalog():
    rows = json.loads(CATALOG.read_text(encoding="utf-8"))
    for row in rows:
        v = row["venue"].lower()
        name = row["prefix"] + "-" + v
        require(re.fullmatch(r"[a-z]+(?:-[a-z]+)+", name), f"Bad package name {name!r}")
        row.update(key=v, name=name, spec=f"@preview/{name}:{VERSION}")
    require(len(rows) == len(BASELINES) and {r["key"] for r in rows} == set(BASELINES),
            "The catalog should contain each standalone paper exactly once")
    return rows


def manifest(row):
    keywords = [row["venue"], row["full"], row["topic"]]
    if row["key"] == "rlj":
        keywords.extend(["RLC", "Reinforcement Learning Conference"])
    if row["key"] == "www":
        keywords.append("The Web Conference")
    data = dict(name=row["name"], version=VERSION, entrypoint="lib.typ",
                authors=["Zekang Wang <@Aphlios>"], license=LICENSE,
                description=row["description"],
                categories=["paper"], disciplines=["computer-science"],
                keywords=keywords, compiler=COMPILER)
    if row.get("repository"):
        data["repository"] = row["repository"]
    tpl = dict(path="template", entrypoint="main.typ", thumbnail="thumbnail.png")

    def section(key, items):
        return f"[{key}]\n" + "".join(
            f"{k} = {json.dumps(v, ensure_ascii=False)}\n" for k, v in items.items()
        )

    return section("package", data) + "\n" + section("template", tpl)


def fonts(v):
    roles = {"serif": "Body", "display": "Display", "sans": "Sans serif",
             "equation": "Math", "mono": "Monospace"}
    items = [f"- {roles[role]} uses " + " → ".join(names) + "."
             for role, names in font_order(v).items()]
    return (
        "The `paper` show rule selects fonts in the following order. "
        "Each list ends with a built-in face.\n\n" + "\n".join(items) + "\n\n"
        "No fonts are downloaded. Use `typst fonts` to check available families and "
        "`--font-path` to expose an additional directory. In the web app, use fonts "
        "available to the project. Typst may report `unknown font family` for a missing "
        "candidate even when an earlier font is used. To restrict the template to bundled "
        "faces, compile with `--input fonts=builtin`."
    )


def readme(row):
    v, name, spec = row["key"], row["name"], row["spec"]
    extra = "".join(f"- {HELPERS[item]}\n" for item in EXTRAS.get(v, []))
    if v == "rlj":
        params = '\n  contributions: ((claim: [We give a bound.], contextualization: [It applies to finite windows.]),),'
    elif v == "kr":
        params = '\n  keywords: ("reasoning", "probability"),'
    else:
        params = ""
    notes = (ROOT / v / "NOTES.md").read_text()
    sources = re.findall(r'\[([^]]+)\]\((https://[^)\s]+)\)', notes.split("## Native")[0])
    require(sources, f"No venue source for {v}")
    source = sources[0][1]
    if v in {"neurips", "iccv", "siggraph"}:
        source = sources[1][1]
    fields = "`title`, `authors`, `keywords`, `abstract`"
    if v in {"iccv", "eccv", "siggraph", "ijcai"}:
        fields += " and `paper-id`"
    title = row["venue"] + (" " + row["edition"] if row["edition"] != "journal" else "")
    return f"""# {title} · {name}

{row['description']} This unofficial layout follows the [venue materials]({source}) for {row['full']}. Check the current author instructions before submission.

## Start a paper

```sh
typst init {spec} my-paper
cd my-paper
typst compile main.typ review.pdf
typst compile --input mode=final main.typ named.pdf
```

Edit {fields} in `main.typ`. Replace `paper.typ` and `references.bib` with your text and references. In the web editor, set `review: false` in `paper.with` to inspect a named proof. Check acknowledgments, metadata, links and supplemental files for identifying information.

## Use the layout in an existing document

```typst
#import "{spec}": paper, bib-style

#show: paper.with(
  title: [Memory and delayed observations],
  authors: ((name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),),
  abstract: [We study prediction with a finite memory window.],{params}
  review: true,
)

= Introduction
An observer can remember only a finite number of past events.
```

- `paper` formats the document. Each author record contains a name, affiliation and email. Use `running-title` to shorten long headers where supported.
- `bib-style` supplies the bibliography style. The starter calls `#bibliography("references.bib", style: bib-style)`.
{extra}
## Venue settings

{row['options']}

{row['caveat']}

## Fonts and fidelity

{fonts(v)} Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

{row['name_note']} The example uses fictional authors and an illustrative manuscript generated with OpenAI Codex. This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts.
"""


def licenses():
    # The proposed waiver is confined to the user-editable starter files.
    mit = (ROOT / "LICENSE").read_text()
    clause = ("the Software is\nfurnished to do so, subject to the following conditions:\n\n"
              "The above copyright notice and this permission notice shall be included in all\n"
              "copies or substantial portions of the Software.")
    require(clause in mit, "Review the updated root license before building release candidates")
    zero = mit.replace("MIT License", "MIT No Attribution").replace(
        clause, "the Software is\nfurnished to do so.")
    return ("All files outside template/ (SPDX: MIT)\n\n" + mit.strip()
            + "\n\nFiles inside template/ (SPDX: MIT-0)\n\n" + zero)


def stage(row, destination):
    v = row["key"]
    source = ROOT / v
    tpl = destination / "template"
    tpl.mkdir(parents=True, exist_ok=False)
    (destination / "typst.toml").write_text(manifest(row))
    (destination / "README.md").write_text(readme(row))
    (destination / "LICENSE").write_text(licenses())
    api = ["paper", "bib-style"] + [n for n in EXTRAS.get(v, []) if n != "checklist"]
    entry = '#import "layout.typ": ' + ", ".join(api) + "\n"
    if v == "neurips":
        entry += '#import "checklist.typ": checklist\n'
        shutil.copyfile(source / "checklist.typ", destination / "checklist.typ")
    (destination / "lib.typ").write_text(entry)
    # The registry package uses precisely the same font selection as the standalone copy.
    shutil.copyfile(source / "lib.typ", destination / "layout.typ")
    for style in source.glob("*.csl"):
        shutil.copyfile(style, destination / style.name)
    main = (source / "main.typ").read_text()
    main = main.replace('#import "lib.typ": paper, bib-style',
                        f'#import "{row["spec"]}": paper, bib-style')
    if v == "neurips":
        main = main.replace("paper, bib-style\n", "paper, bib-style, checklist\n", 1)
        main = main.replace('  import "checklist.typ": checklist\n', "")
        main = main.replace("See NOTES.md to load the official\n// text.",
                            "Place the official checklist.tex beside main.typ.\n//")
    if v == "jmlr":
        main = main.replace('editor: "...", volume: 27, year: 2026, history: [Submitted ...]',
                            'editor: "Assigned name", volume: 27, year: 2026, history: [Submitted May 2026]')
    (tpl / "main.typ").write_text(main)
    # Avoid stacked inline fractions and isolated one-character lines in narrow columns.
    paper = (source / "paper.typ").read_text()
    paper = re.sub(r"\$1/(D|2|14)\$", r"$1 \\/ \1$", paper)
    paper = paper.replace("to $d = 1$.", "to~#box[$d = 1$].").replace("equals $D$.", "equals~$D$.")
    # A concise conclusion keeps a single bibliography entry off a trailing sheet.
    closing = """A one-bit buffer answers 75% of recent queries correctly. Uniform
queries require four bits for the same result. Reporting scores by delay
helps separate the workload from the reader's ability to retrieve a bit.
"""
    head, section, _ = paper.partition("= Conclusion\n\n")
    require(section, f"Check the conclusion heading in {v}/paper.typ")
    (tpl / "paper.typ").write_text(head + section + closing)
    shutil.copyfile(source / "references.bib", tpl / "references.bib")


def init_project(cmd, cwd):
    result = subprocess.run([str(x) for x in cmd], cwd=cwd, capture_output=True, text=True)
    require(result.returncode == 0,
            f"{cwd.name} / {cmd[1]}\n{result.stderr or result.stdout}")


def build_one(row, out, compiler, font_paths):
    v = row["key"]
    packages = out / "packages"
    pkg = packages / "preview" / row["name"] / VERSION
    stage(row, pkg)
    metadata = tomllib.loads((pkg / "typst.toml").read_text())
    require(metadata["package"]["name"] == pkg.parent.name and
            metadata["package"]["version"] == pkg.name, "Mismatched registry path")
    report = dict(venue=v, spec=row["spec"])
    with TemporaryDirectory(prefix=v + "-") as d:
        tmp = Path(d)
        project = tmp / "project"
        flags = ["--package-path", packages, "--package-cache-path", tmp / "cache"]
        init_project([compiler, "init", *flags, row["spec"], project], tmp)
        require({p.name for p in project.iterdir()} == {"main.typ", "paper.typ", "references.bib"},
                "Unexpected project contents")
        for file in project.iterdir():
            require(file.read_bytes() == (pkg / "template" / file.name).read_bytes(), file.name)
        compile_cmd = [compiler, "compile", *flags, "--creation-timestamp", "1797724800"]
        missing = set()
        for mode in ("review", "final"):
            pdf_path = out / "proofs" / f"{v}-{mode}.pdf"
            opts = [] if mode == "review" else ["--input", "mode=final"]
            missing.update(compile_checked(
                [*compile_cmd, *font_paths, *opts, "main.typ", pdf_path], project, v))
            # The automatic list must fall back without any user configuration.
            portable = tmp / f"portable-{mode}.pdf"
            compile_checked([*compile_cmd, "--ignore-system-fonts", *opts, "main.typ", portable], project, v)
            with pymupdf.open(portable) as doc:
                validate(doc, v, mode)
                verify_faces(doc, v, mode, False)
                report[mode + "_portable_pages"] = len(doc)
            with pymupdf.open(pdf_path) as doc:
                validate(doc, v, mode)
                if font_paths:
                    verify_faces(doc, v, mode, True)
                report[mode + "_pages"] = len(doc)
        report["unavailable_optional_fonts"] = sorted(missing)
        # Test the explicit bundled-only mode independently, with no warnings.
        compile_checked([*compile_cmd, "--ignore-system-fonts", "--input", "fonts=builtin",
                         "main.typ", tmp / "default.pdf"], project, v, strict=True)
        with pymupdf.open(tmp / "default.pdf") as doc:
            validate(doc, v, "review")
            require(len(doc) == report["review_portable_pages"], f"Fallback page count mismatch in {v}")
        thumbnail = pkg / "thumbnail.png"
        compile_checked([*compile_cmd, *font_paths, "--pages", "1", "--ppi", "180",
                         "main.typ", thumbnail], project, v)
        with Image.open(thumbnail) as image:
            require(max(image.size) >= 1080 and image.format == "PNG", "Invalid thumbnail")
            image.verify()
            report["thumbnail"] = list(image.size)
        require(thumbnail.stat().st_size <= 3 * 1024**2, "Thumbnail exceeds 3 MiB")
        # Compile the public documentation independently of the starter files.
        snippets = re.findall(r"```typst\n(.*?)```", (pkg / "README.md").read_text(), re.S)
        require(len(snippets) == 1, "Expected one README example")
        (tmp / "example.typ").write_text(snippets[0])
        compile_checked([*compile_cmd, "--ignore-system-fonts", "example.typ", "example.pdf"], tmp, v)
    report["bytes"] = sum(p.stat().st_size for p in pkg.rglob("*") if p.is_file())
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="New output directory")
    parser.add_argument("--repository", help="Optional verified public repository URL")
    parser.add_argument("--typst", default="typst", help="Typst executable")
    parser.add_argument("--tex", action="store_true", help="Expose TeX Live fonts for proofs and thumbnails")
    args = parser.parse_args()
    font_paths = tex_paths() if args.tex else []
    compiler = shutil.which(args.typst)
    require(compiler, "Compiler not found")
    compiler = str(Path(compiler).resolve())
    out = args.out.resolve()
    rows = load_catalog()
    if args.repository:
        require(re.fullmatch(r"https://github.com/[A-Za-z0-9-]+/[A-Za-z0-9_.-]+", args.repository),
                "Supply a public GitHub URL without credentials or a branch")
        for row in rows:
            row["repository"] = args.repository
    out.mkdir(parents=True, exist_ok=False)
    (out / "proofs").mkdir()
    with ProcessPoolExecutor(max_workers=4) as pool:
        jobs = [pool.submit(build_one, row, out, compiler, font_paths) for row in rows]
        reports = [job.result() for job in jobs]
    (out / "checks.json").write_text(json.dumps(reports, indent=2) + "\n")
    count = sum(r["review_pages"] + r["final_pages"] for r in reports)
    print(f"{len(reports)} packages built, {count} preview pages checked, {len(reports)} README examples compiled.")


if __name__ == "__main__":
    main()
