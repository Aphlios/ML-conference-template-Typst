# Writing and checking a paper

[中文说明](AUTHORING.zh-CN.md) · [Template index](README.md#template-index) · [Review collection](previews/papers-review.pdf) · [Named collection](previews/papers-final.pdf)

Copy a complete template directory, including `support/`, `amsthmst/` and its CSL files. Use `main.typ` for the edition, authors and section order. Write the manuscript in `paper.typ`. Keep `#import "lib.typ": *` at the top of `main.typ`, `paper.typ` and `supplementary.typ`. These files can call all template helpers directly. Add the same import to any new chapter file in that directory. Apply `paper.with` once per document. The first page of each collection links to examples of pseudocode, listings and a three-panel chart for all 18 layouts.

## Authors and affiliations

Here is a complete ICML example. In an existing paper, replace just the author and affiliation fields. Keep the starter's `review` variable and venue-specific settings.

```typst
#import "lib.typ": *

#show: paper.with(
  title: [Counting repeated patches],
  affiliations: (
    uni: "Example University",
    lab: (institution: "Example Lab", city: "Lima", country: "Peru"),
  ),
  authors: (
    (name: "Mira Chen", affiliations: ("uni", "lab"), equal: true,
     corresponding: true, email: "mira@example.org"),
    (name: "Sam Rivera", affiliations: ("lab",), equal: true,
     note: [Work completed during a visit to Example Lab.]),
  ),
  review: true,
)

= Introduction
How much attention goes to a repeated patch?
```

- A single `affiliation: "Example University"` still works. Several authors can share an affiliation key. Address records also accept `department` and `state`. Unknown keys in `affiliations` raise an error when a key table is supplied.
- Use `equal: true` for equal contributions and `corresponding: true` for contacts. Identical author notes are printed once. An `orcid` can be a hyphenated identifier or its full HTTPS URL. AAAI and ICAPS print the ID as plain text.
- ICML accepts zero-based indices such as `corresponding: (0, 1)`, or flags on individual authors. Without flags the first author is the contact. Set `corresponding: none` to omit the contact line.
- KDD, WWW and SIGGRAPH accept plain `concepts` content or records such as `((area: [Computing methodologies], topic: [Neural networks], weight: 500),)`. The layout groups entries by area. Values over 499 use bold type, and 300 through 499 use italics. See the venue's `NOTES.md` for DOI, ISBN, volume, issue and rights fields. Enter only assigned publication details. They appear in named final proofs.

## Pseudocode and listings

Put this in `paper.typ`. Algorithms and listings use separate counters. Line numbers restart for each block. Listings share the native `figure(raw(...))` counter.

```typst
#algorithm(caption: [First count to reach half], line-numbers: true)[
  #input[Positive integer weights $a$ and $b$]
  #step[$m <- 1$]
  #while-loop[$m a < b$][#step[$m <- m + 1$]]
  #return-value[$m$]
] <count>

#listing("def count(a, b):\n    return (b + a - 1) // a",
  lang: "python", line-numbers: true, caption: [Integer division.]) <code>

Compare @count with @code.
```

You can also use `output`, `for-loop`, `if-else`, `repeat-until` and `comment`. Write a conditional as `#if-else([$a > b$], [#step[Use $a$]], otherwise: [#step[Use $b$]])`. Put a comment on the same line with `#step(comment: [Initialize])[$m <- 1$]`. The `algo` module exposes `algo.state` as an alias for `step`. Pass `start: 40` to a numbered listing to continue a sequence. Break long source lines at the column width and split oversized algorithms into shorter figures.

## Panels and cross-references

```typst
#subfigures(
  subfigure(label: <bar:a>, caption: [Original], alt: "A bar at 40 percent.")[
    #rect(width: 40%, height: 8pt, fill: teal)
  ],
  subfigure(label: <bar:b>, caption: [Repeated], alt: "A bar at 57 percent.")[
    #rect(width: 57%, height: 8pt, fill: teal)
  ],
  caption: [Group share of attention.],
) <bars>

Compare #refs(<bar:a>, <bar:b>) in @bars.
```

Cite an individual panel with `@bar:a`. For tables, place a table inside each `subtable` and group them with `subtables`. Pass `columns: (1fr, 1fr)` to make a two-column grid. By default `refs` compresses compatible runs of three or more consecutive numbers. Use `compress: false` for individual numbers. Set `style: "short"` or `style: "long"` to select abbreviated or full labels. Keep using `@key` for ordinary references.

These helpers use native Typst figures. They stay in the text until you set `placement: top`, `bottom` or `auto`. Use `placement: top, scope: "parent"` to span both columns. Supply `alt` to describe the group. If every panel has a description and the group has none, the template combines the panel descriptions.

## Credits, disclosures and references

Use only the sections your paper needs. Put them in the order specified by the venue. Replace the example text with your own.

```typst
#named-only[Project contact: mira\@example.org.]
#acknowledgments[We thank the lab for access to its computers.]
#funding[Example University funded the visit.]
#author-contributions[M. Chen ran the analysis. S. Rivera checked the results.]
```

Blind review hides these blocks. NeurIPS also hides acknowledgments in named review tracks. JMLR shows names by default. Set `anonymous: true` there for blind review. Check manually written credits, filenames, text in images and link destinations yourself.

Use `ai-disclosure`, `impact`, `ethics` and `reproducibility` for unnumbered statements. They remain visible during review. Read your venue's instructions, replace the sample statements and verify every claim.

The starters call `#bibliography(bib-data(read("references.bib")), style: bib-style)`. The adapter handles common legacy `howpublished` URLs, arXiv `eprint` identifiers with a source, and software or dataset versions. An explicit `url` takes priority. Start each record on a new line and expand complex macros before use. Native `#bibliography("references.bib", style: bib-style)` still works and skips normalization. Typst and the venue CSL handle citations and sorting. Punctuation can differ from BibTeX.

## Editions

All starters default to `mode=review`. Use `mode=final` for a named proof. Pass inputs with `--input` at the command line or change the default value of `mode` in the web editor.

| Templates | Additional options |
| --- | --- |
| ICML, JMLR, NeurIPS, TMLR | `mode=preprint`. ICML accepts `preprint-date`. JMLR also supports `bib=short`. |
| RLC / RLJ | `mode=preprint` skips the cover and shows the authors, running title and page numbers starting at 1. |
| AAAI, ICAPS | `mode=preprint` or `mode=draft` for a named paper without the copyright block |
| CVPR, ICCV | `mode=rebuttal` reads `response.typ`. Use `page-numbers=on` to show folios. |
| AAAI, ICAPS, AAMAS, IJCAI, KR | `mode=supplement` builds a separate anonymous PDF. Edit `supplementary.typ`. The existing `supplement.typ` applies the appendix rule and includes it. |
| CVPR, ICCV, RLJ | Uncomment `#show: supplementary` and `#include "supplementary.typ"` together after the bibliography. |
| SIGGRAPH | Set the submission ID in `supplementary.typ` and compile that file separately. |
| COLT, ECCV, ICLR, ICML, JMLR, KDD, NeurIPS, TMLR, WWW | Uncomment `#show: appendix` and `#include "supplementary.typ"` together at the indicated position in `main.typ`. |
| KDD, WWW, IJCAI | Set `anonymous: false` in `paper.with` when a track requires names with review rulers. |

RLJ’s `supplementary.typ` starts at A or continues an earlier appendix sequence. CVPR and ICCV continue the section sequence in effect at the bibliography. AAAI and ICAPS omit heading numbers by default.

A separate response or supplement has its own counters and bibliography. Labels in another document are unavailable.

### Questionnaires

- **NeurIPS** uses the original `checklist.tex`. Follow the [venue notes](neurips/NOTES.md#required-checklist) and supply the 16 answers with justifications at the end of `main.typ`. Use `--input checklist=on` to draft, then `--input checklist=strict` to catch unfinished items.
- **AAAI and ICAPS** use the original `ReproducibilityChecklist.tex` beside `checklist.typ`. Enter values such as `"1.1": "yes"` or `"1.1": ("partial", [See Section 2.])` in the Typst file. Run `typst compile --input checklist=strict checklist.typ answers.pdf` in the template directory. The reader validates each question's options and uses 2.1, 3.1 and 4.1 to decide which follow-up questions apply. ICAPS makes this form optional.

Obtain the forms from the official kits. The readers treat the forms as text, execute no TeX and supply no answers. Where an original form is required, transfer your answers to the permitted fields.

## Local submission checks

Run these commands from the repository root. The checker needs Python, PyMuPDF and Typst. Pass a template directory or a path to your own `main.typ`. The starters intentionally trigger sample-text warnings. With `--strict`, warnings cause a nonzero exit code.

```sh
typst compile --input mode=preprint icml/main.typ preprint.pdf
typst compile --input mode=rebuttal cvpr/main.typ response.pdf
typst compile --input mode=supplement aaai/main.typ appendix.pdf
python3 scripts/preflight.py icml --builtin
python3 scripts/preflight.py cvpr --mode rebuttal --json
python3 scripts/preflight.py www --short --max-total 4 --strict
```

- Put `#end-main()` after the last counted content. Follow the venue's appendix rules. The checker reports main and total pages separately. The RLJ cover counts only toward the total. A missing or duplicate marker leaves the main count unknown.
- Override defaults with `--max-pages` and `--max-total`. Use `--short` for WWW, KR or ICAPS, `--position` for ICML position papers and `--ai-used` to require the IJCAI disclosure. Repeat `--input` for additional Typst inputs. Check with the same fonts and inputs as your intended proof.
- Checks include possible identity leaks, sample text, missing figure descriptions, selected statement requirements and PDF fields. Exit code 0 means no blocking issue, 1 indicates a check failure or a strict warning, and 2 means invalid arguments or a build failure.
- These checks cannot certify a submission. IJCAI and KR require a custom `/TemplateVersion` field absent from these PDFs. The checker flags both. It also warns about the AAAI-format camera-ready field. Use the official sources where required.

For maintenance, edit `shared/` and run `python3 scripts/sync_support.py`. Add `--check` to verify the copies. Test authoring features with `python3 scripts/check_features.py --builtin` and editions and expected failures with `python3 scripts/check_modes.py`.
