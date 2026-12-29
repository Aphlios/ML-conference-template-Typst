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
from check_modes import MODES
import pymupdf
from check import (BASELINES, PROOF_KEYWORDS, check_appendix, compile_checked, font_order,
                   tex_paths, validate, verify_faces)

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "universe" / "catalog.json"
VERSION = "0.1.0"
COMPILER = "0.15.0"
LICENSE = "MIT AND MIT-0"
THEOREM_API = [
    "theorem", "definition", "lemma", "proposition", "corollary", "assumption",
    "example", "remark", "proof", "qedhere", "new-theorem", "qed-square",
]
SUPPORT_API = ["named-only", "acknowledgments", "funding", "author-contributions"]
SUPPORT_API += ["algo", "algorithm", "input", "output", "step", "for-loop", "while-loop", "if-else", "repeat-until", "return-value", "comment"]
SUPPORT_API += ["subfigures", "subtables", "subfigure", "subtable", "refs", "listing"]
SUPPORT_API += ["ai-disclosure", "ethics", "impact", "reproducibility"]
HELPERS = {
    "run-in": "`run-in(title, body)` starts a paragraph with an inline heading.",
    "checklist": "`checklist(source, answers: ())` takes the official questionnaire as a string and an array of answer and justification pairs.",
}
EXTRAS = {
    "neurips": ["checklist"], "aaai": ["run-in"], "icaps": ["run-in"],
    "kr": ["run-in"],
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
    roles = {"serif": "Body", "display": "Display", "caps": "Small caps", "sans": "Sans serif",
             "equation": "Math", "mono": "Monospace"}
    families = font_order(v)
    items = [f"- {roles[role]} uses " + " → ".join(names) + "."
             for role, names in families.items()]
    if "sans" in families:
        items.append("\nThe last sans-serif fallback is monospaced. For closer spacing, "
                     "install a proportional family earlier in the list.")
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
    legacy = ""
    if v in {"colt", "kr"}:
        legacy = '\nOlder calls such as `#theorem(kind: "Lemma", title: [A bound])[For $x > 0$, $x < 2x$.]` still work.\n'
    if v == "rlj":
        params = '\n  contributions: ((claim: [Repeated keys change the attention distribution.], contextualization: [The query stays fixed.]),),'
    elif v == "kr":
        params = '\n  keywords: ("self-attention", "softmax"),'
    else:
        params = ""
    notes = (ROOT / v / "NOTES.md").read_text()
    usage = notes.partition("## Manuscript tools\n")[2].split("\n\nKeep the complete `support/`", 1)[0].strip()
    require(usage, f"Missing authoring instructions for {v}")
    appendix = notes.partition("## Appendices\n")[2].split("\n## ", 1)[0].strip()
    require(appendix, f"No appendix usage documented for {v}")
    # The registry checker compiles each example in a fresh document.
    helpers = ", ".join(name for name in starter_api(v) if name in {"appendix", "supplementary"})
    appendix = appendix.replace("```typst\n", f'```typst\n#import "{spec}": {helpers}\n\n')
    sources = re.findall(r'\[([^]]+)\]\((https://[^)\s]+)\)', notes.split("## Native")[0])
    require(sources, f"No venue source for {v}")
    source = sources[0][1]
    if v in {"neurips", "iccv", "siggraph"}:
        source = sources[1][1]
    fields = "`title`, `authors`, `keywords`, `abstract`"
    if v in {"iccv", "eccv", "siggraph", "ijcai", "aamas"}:
        fields += " and `paper-id`"
    if v in PROOF_KEYWORDS:
        extra += "- `keywords` sets PDF metadata in named proofs only. Review drafts omit it.\n"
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
#import "{spec}": paper, theorem, proof, qedhere

#show: paper.with(
  title: [When Attention Sees Double],
  authors: ((name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),),
  abstract: [We examine how repeated keys affect softmax attention.],{params}
  review: true,
)

= Introduction
A camera sees a red kite against a blue sky. What happens if the model sees the kite patch twice?

#theorem[Uniform duplication][
  If the scores stay fixed, duplicating every patch preserves each patch's combined share of attention.
] <thm:duplicate>

#proof[
  Let $w$ be the patch weight and $S$ the sum of all weights.
  The two copies together receive
  $ (2 w) / (2 S) = w / S. #qedhere $
]

By @thm:duplicate, duplicating the whole image leaves the kite's share unchanged.
```

- `paper` formats the document. Each author record contains a name, affiliation and email. Use `running-title` to shorten long headers where supported.
- `bib-style` supplies the bibliography style. The starter calls `#bibliography(bib-data(read("references.bib")), style: bib-style)`.
- A plain `#figure` stays in the text. Use `placement: top`, `bottom` or `auto` to float it. Set `gap` on an individual figure to adjust the space between the content and its caption.
{extra}
## Writing tools

Keep the `paper.with` rule in `main.typ`. In `paper.typ` import the functions you use.

```typst
#import "{spec}": paper, algorithm, input, step, return-value, listing

#show: paper.with(title: [Counting copies],{params} review: true)
= Method
We check @count using @code.

#algorithm(caption: [Count copies], line-numbers: true)[
  #input[Positive weights $a$ and $b$]
  #step[$m <- ceil(b/a)$]
  #return-value[$m$]
] <count>

#listing("def count(a, b):\\n    return (b + a - 1) // a",
  lang: "python", caption: [Integer division.], line-numbers: true) <code>
```

For multiple affiliations supply `affiliations: (lab: "Example Lab", uni: "Example University")` in `paper.with`. Refer to the keys as `affiliations: ("lab", "uni")` in an author record. Optional author fields include `equal`, `corresponding`, `note` and `orcid`. Wrap identifying credits in `acknowledgments`, `author-contributions`, `funding` or `named-only`. Check the rest of the text and links separately.

Use `subfigures` with labeled `subfigure` entries, or `subtables` with `subtable`. Use `refs` to group labels. The starter imports `end-main` for local page checks. These helpers preserve Typst's figure placement.

## Theorems and proofs

`paper` applies the venue's theorem settings automatically. To use the example in the starter, put its import and statements in `paper.typ` and keep the existing `paper.with` in `main.typ`. Imports in `main.typ` are local to that file.

The package exports {", ".join(f"`{item}`" for item in THEOREM_API)}. Use `#lemma[body]` or `#lemma[title][body]`. Add a label after the statement to cite it with `@`. In a proof ending with a displayed equation, place `#qedhere` before the closing dollar sign to move the proof mark onto that equation when space permits. Use `#proof(qed: qed-square)[body]` to request an open square explicitly.
{legacy}
## Venue settings

{row['options']}

{row['caveat']}

{usage}

## Appendices

{appendix}

## Fonts and fidelity

{fonts(v)} Fonts, line breaks, figures, footnotes, citation punctuation and publication metadata can differ from LaTeX.

## Credits and license

{row['name_note']} This project has no venue endorsement.

The files in `template/` use MIT-0. The remaining package files use MIT. See `LICENSE` for both texts. The bundled amsthmst sources include their own MIT notice in `amsthmst/LICENSE`.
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


def starter_api(venue):
    """Use the same layout helpers in the local starter and the published package."""
    first = (ROOT / venue / "main.typ").read_text().splitlines()[0]
    prefix = '#import "lib.typ": '
    require(first.startswith(prefix), f"Missing standalone import for {venue}")
    names = first.removeprefix(prefix).split(", ")
    require("appendix" in names, f"Missing appendix in {venue}")
    return names


def stage(row, destination):
    v = row["key"]
    source = ROOT / v
    tpl = destination / "template"
    tpl.mkdir(parents=True, exist_ok=False)
    (destination / "typst.toml").write_text(manifest(row))
    (destination / "README.md").write_text(readme(row))
    (destination / "LICENSE").write_text(licenses())
    api = starter_api(v) + THEOREM_API + [n for n in EXTRAS.get(v, []) if n != "checklist"]
    if v in {"cvpr", "iccv"}:
        api.append("rebuttal")
    if v in {"aaai", "icaps"}:
        api.append("reproducibility-checklist")
        shutil.copyfile(source / "reproducibility.typ", destination / "reproducibility.typ")
        checklist = (source / "checklist.typ").read_text().replace('#import "lib.typ": ', f'#import "{row["spec"]}": ')
        (tpl / "checklist.typ").write_text(checklist)
    api = list(dict.fromkeys([*api, *SUPPORT_API]))
    entry = '#import "layout.typ": ' + ", ".join(api) + "\n"
    if v == "neurips":
        entry += '#import "checklist.typ": checklist\n'
        shutil.copyfile(source / "checklist.typ", destination / "checklist.typ")
    (destination / "lib.typ").write_text(entry)
    # The registry package uses precisely the same font selection as the standalone copy.
    layout = (source / "lib.typ").read_text().replace("NOTES.md", "README.md")
    (destination / "layout.typ").write_text(layout)
    # Keep layout.typ's relative imports valid without adding files to typst init.
    runtime = source / "amsthmst"
    bundled = destination / "amsthmst"
    (bundled / "src").mkdir(parents=True)
    for path in (runtime / "lib.typ", runtime / "LICENSE", *(runtime / "src").glob("*.typ")):
        shutil.copyfile(path, bundled / path.relative_to(runtime))
    shutil.copytree(source / "support", destination / "support")
    for style in source.glob("*.csl"):
        shutil.copyfile(style, destination / style.name)
    main = (source / "main.typ").read_text()
    main = main.replace('#import "lib.typ": ', f'#import "{row["spec"]}": ', 1)
    if v == "neurips":
        main = main.replace("\n", ", checklist\n", 1)
        main = main.replace('  import "checklist.typ": checklist\n', "")
        main = main.replace("See NOTES.md to load the official\n// text.",
                            "Place the official checklist.tex beside main.typ.\n//")
    if v == "jmlr":
        main = main.replace('editor: "...", volume: 27, year: 2026, history: [Submitted ...]',
                            'editor: "Assigned name", volume: 27, year: 2026, history: [Submitted May 2026]')
    (tpl / "main.typ").write_text(main)
    require("NOTES.md" not in main, f"{v} starter refers to an unpackaged file")
    for extra in ("response.typ", "supplement.typ"):
        if (source / extra).exists():
            data = (source / extra).read_text().replace('#import "lib.typ": ', f'#import "{row["spec"]}": ')
            (tpl / extra).write_text(data)
    shutil.copyfile(source / "paper.typ", tpl / "paper.typ")
    shutil.copyfile(source / "references.bib", tpl / "references.bib")


def init_project(cmd, cwd):
    result = subprocess.run([str(x) for x in cmd], cwd=cwd, capture_output=True, text=True)
    require(result.returncode == 0,
            f"{cwd.name} / {cmd[1]}\n{result.stderr or result.stdout}")


def check_authoring(row, compile_cmd, project, tmp):
    """Verify the exports and additional starter files through the package boundary."""
    venue = row["key"]
    features = (ROOT / "scripts/authoring.typ").read_text().replace(
        '#import "lib.typ": ', f'#import "{row["spec"]}": ')
    main = (project / "main.typ").read_text()
    source = main.replace('#include "paper.typ"', features + '\n#include "paper.typ"')
    cmd = [*compile_cmd, "--ignore-system-fonts", "--input", "fonts=builtin"]
    dest = tmp / "authoring.pdf"
    compile_checked([*cmd, "-", dest], project, venue, source=source, strict=True)
    with pymupdf.open(dest) as doc:
        text = "".join("".join(page.get_text().split()) for page in doc)
        require(all(key in text for key in ("Algorithm1", "Listing1", "1(a)")), "Authoring exports")
    extras = [m for m, venues in MODES.items() if m not in ("review", "final") and venue in venues]
    for mode in extras:
        compile_checked([*cmd, "--input", "mode=" + mode, "main.typ", tmp / f"{mode}.pdf"],
                        project, venue, strict=True)
    return extras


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
        expected = {"main.typ", "paper.typ", "references.bib"}
        if v in {"cvpr", "iccv"}:
            expected.add("response.typ")
        if v in {"aaai", "icaps", "aamas", "kr", "ijcai"}:
            expected.add("supplement.typ")
        if v in {"aaai", "icaps"}:
            expected.add("checklist.typ")
        require({p.name for p in project.iterdir()} == expected,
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
            check_appendix([*compile_cmd, *font_paths, *opts], project, v, mode, tmp / "appendix.pdf")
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
        report["additional_modes"] = check_authoring(row, compile_cmd, project, tmp)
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
        # Check all public examples independently, just like the registry.
        snippets = re.findall(r"```typst\n(.*?)```", (pkg / "README.md").read_text(), re.S)
        require(snippets and row["spec"] in snippets[0], "Missing README example")
        for snippet in snippets:
            (tmp / "example.typ").write_text(snippet)
            compile_checked([*compile_cmd, "--ignore-system-fonts", "example.typ", "example.pdf"], tmp, v)
        report["examples"] = len(snippets)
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
    examples = sum(r["examples"] for r in reports)
    print(f"{len(reports)} packages built, {count} preview pages checked, {examples} README examples compiled.")


if __name__ == "__main__":
    main()
