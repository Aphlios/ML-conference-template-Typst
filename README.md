# ML Conference Templates for Typst

[中文说明](README.zh-CN.md) · [Templates](#template-index) · [Writing guide](AUTHORING.md) · [Preview gallery](previews/README.md) · [LaTeX comparison](comparison/README.md)

Typst templates for **15 conferences and 3 journals**. Copy a single folder to start writing.

| NeurIPS 2026 | ICML 2027 | CVPR 2027 |
| :---: | :---: | :---: |
| [![NeurIPS review](previews/neurips.png)](previews/neurips-review.pdf) | [![ICML review](previews/icml.png)](previews/icml-review.pdf) | [![CVPR review](previews/cvpr.png)](previews/cvpr-review.pdf) |

> These templates are unofficial. Check the venue’s submission rules. [NeurIPS 2026](https://neurips.cc/Conferences/2026/MainTrackHandbook) requires its official LaTeX template.

## Start a paper

1. Copy a template folder or upload its contents to the Typst web app.
2. Edit the title, authors and abstract in `main.typ`, the manuscript in `paper.typ` and the references in `references.bib`. Keep `#import "lib.typ": *` at the top of `main.typ`, `paper.typ` and `supplementary.typ` to use theorems, proofs and algorithms in each file.
3. Open `main.typ` in the web app or compile from the repository root. Build review and named versions of the [NeurIPS example](neurips/main.typ) with Typst 0.15.1.

```sh
typst compile neurips/main.typ review.pdf
typst compile --input mode=final neurips/main.typ final.pdf
```

For NeurIPS, [add the required checklist](neurips/NOTES.md#required-checklist) separately. JMLR shows author names by default.

Write optional appendices or supporting material in `supplementary.typ`. Follow the comments in `main.typ` and the [edition guide](AUTHORING.md#editions) for placement or separate compilation. The [RLJ starter](rlj/NOTES.md#appendices) starts at A or continues any appendices before the references.

## Writing tools

Keep `support/` and `amsthmst/` when copying a template. See the [writing guide](AUTHORING.md) for shared affiliations, ORCID, blind-review credits, disclosures, bibliography fields and additional editions. It includes examples of `algorithm`, `listing`, `subfigures`, `subtables` and `refs`.

Use `python3 scripts/preflight.py icml --builtin` to check a draft locally. Replace `icml` with a template directory or a path to `main.typ`. The checker reports main and total pages separately. It flags possible identity leaks, missing statements and selected PDF requirements. Confirm the actual track and source rules before submitting.

## Figures and spacing

Use Typst’s `#figure` for both images and tables. By default each stays in source order and moves to the next column or page if needed. The venue’s `NOTES.md` describes caption placement, type and spacing.

```typst
#figure(image("result.pdf", width: 100%), alt: "Accuracy improves across three trials.", caption: [Experimental results.]) <result>
#figure(table(columns: 2, [Method], [Score], [A], [92]), caption: [Test scores.])
```

Set `placement: top`, `bottom` or `auto` to float a figure. Use `placement: top, scope: "parent"` to span both columns. Set `gap: 4pt` on one figure or use `#show figure.where(kind: image): set figure(gap: 4pt)` in the manuscript for all subsequent images. Typst handles line and page breaks, so page counts can differ from LaTeX.

The templates account for line height when converting TeX skips to Typst spacing. A caption’s first baseline sits below its top edge, so the distance from the image to that baseline includes more than `gap`. Consecutive headings use the preceding heading’s trailing space. You can put a subsection directly after a section without adding a manual `#v`.

See the longer sample across all 18 templates in the [review collection](previews/papers-review.pdf) or the [named collection](previews/papers-final.pdf). The first page links to each paper, its theorem, three-panel chart, algorithm and code listing. To rebuild both collections, run `python3 scripts/render_papers.py --tex`. Omit `--tex` to use bundled fonts. Output goes to `build/papers/`.

## Theorems and proofs

Each template includes [amsthmst](https://github.com/Aphlios/amsthmst) 0.1.0.
Keep the `amsthmst/` folder when copying the template. The `paper` rule in
`lib.typ` applies the settings. Add this example to `paper.typ` after a section heading.

```typst
#theorem[Parity][The sum of two even integers is even.] <thm:sum>
#proof[For integers $a$ and $b$, we have
  $ 2a + 2b = 2(a + b). #qedhere $
]
By @thm:sum, adding an even integer preserves evenness.
```

You can also use `lemma`, `proposition`, `corollary`, `definition`, `assumption`,
`example`, `remark`, `new-theorem` and `qed-square`. Use `#lemma[body]` or
`#lemma[title][body]`. A proof ends with a square by default except in ECCV.
For a short proof, `#proof(breakable: false)[...]` keeps it on one page or column.

| Numbering in the examples | Templates |
| --- | --- |
| Shared within each section | ICML, AAMAS, KDD, WWW, SIGGRAPH |
| Shared across the paper, with a separate sequence for examples | JMLR, COLT |
| Separate sequence for each environment | All other templates |

These are example settings. Adjust `statements` in the template's `lib.typ` using
the [public API](https://github.com/Aphlios/amsthmst#template-authors).
Run `python3 scripts/check_theorems.py --builtin` to test the layouts. Maintainers
can run `python3 scripts/sync_amsthmst.py --check /path/to/amsthmst` with Python
3.11+ to compare all bundled sources, then omit `--check` to refresh them.

## Template index

The previews and the [current LaTeX comparison](previews/LaTeX-Typst-18.pdf) use the current templates. The “Compare” links preserve the earlier layout and its measurements for reference.

| Template | Edition | PDF previews | Details |
| --- | --- | --- | --- |
| [NeurIPS](neurips/) | 2026 | [Review](previews/neurips-review.pdf) · [Final](previews/neurips-final.pdf) | [Notes](neurips/NOTES.md) · [Compare](comparison/neurips.pdf) |
| [ICML](icml/) | 2027 | [Review](previews/icml-review.pdf) · [Final](previews/icml-final.pdf) | [Notes](icml/NOTES.md) · [Compare](comparison/icml.pdf) |
| [ICLR](iclr/) | 2027 | [Review](previews/iclr-review.pdf) · [Final](previews/iclr-final.pdf) | [Notes](iclr/NOTES.md) · [Compare](comparison/iclr.pdf) |
| [AAAI](aaai/) | 2027 | [Review](previews/aaai-review.pdf) · [Final](previews/aaai-final.pdf) | [Notes](aaai/NOTES.md) · [Compare](comparison/aaai.pdf) |
| [ICAPS](icaps/) | 2027 | [Review](previews/icaps-review.pdf) · [Final](previews/icaps-final.pdf) | [Notes](icaps/NOTES.md) · [Compare](comparison/icaps.pdf) |
| [IJCAI](ijcai/) | 2027 | [Review](previews/ijcai-review.pdf) · [Final](previews/ijcai-final.pdf) | [Notes](ijcai/NOTES.md) · [Compare](comparison/ijcai.pdf) |
| [AAMAS](aamas/) | 2027 | [Review](previews/aamas-review.pdf) · [Final](previews/aamas-final.pdf) | [Notes](aamas/NOTES.md) · [Compare](comparison/aamas.pdf) |
| [KR](kr/) | 2026 | [Review](previews/kr-review.pdf) · [Final](previews/kr-final.pdf) | [Notes](kr/NOTES.md) · [Compare](comparison/kr.pdf) |
| [COLT](colt/) | 2026 | [Review](previews/colt-review.pdf) · [Final](previews/colt-final.pdf) | [Notes](colt/NOTES.md) · [Compare](comparison/colt.pdf) |
| [CVPR](cvpr/) | 2027 | [Review](previews/cvpr-review.pdf) · [Final](previews/cvpr-final.pdf) | [Notes](cvpr/NOTES.md) · [Compare](comparison/cvpr.pdf) |
| [ICCV](iccv/) | 2025 | [Review](previews/iccv-review.pdf) · [Final](previews/iccv-final.pdf) | [Notes](iccv/NOTES.md) · [Compare](comparison/iccv.pdf) |
| [ECCV](eccv/) | 2026 | [Review](previews/eccv-review.pdf) · [Final](previews/eccv-final.pdf) | [Notes](eccv/NOTES.md) · [Compare](comparison/eccv.pdf) |
| [KDD](kdd/) | 2027 | [Review](previews/kdd-review.pdf) · [Final](previews/kdd-final.pdf) | [Notes](kdd/NOTES.md) · [Compare](comparison/kdd.pdf) |
| [The Web Conference (WWW)](www/) | 2027 | [Review](previews/www-review.pdf) · [Final](previews/www-final.pdf) | [Notes](www/NOTES.md) · [Compare](comparison/www.pdf) |
| [SIGGRAPH](siggraph/) | 2027 | [Review](previews/siggraph-review.pdf) · [Final](previews/siggraph-final.pdf) | [Notes](siggraph/NOTES.md) · [Compare](comparison/siggraph.pdf) |
| [JMLR](jmlr/) | jmlr2e | [Review](previews/jmlr-review.pdf) · [Final](previews/jmlr-final.pdf) | [Notes](jmlr/NOTES.md) · [Compare](comparison/jmlr.pdf) |
| [RLC / RLJ](rlj/) | 2026.8.11 | [Review](previews/rlj-review.pdf) · [Final](previews/rlj-final.pdf) | [Notes](rlj/NOTES.md) · [Compare](comparison/rlj.pdf) |
| [TMLR](tmlr/) | TMLR | [Review](previews/tmlr-review.pdf) · [Final](previews/tmlr-final.pdf) | [Notes](tmlr/NOTES.md) · [Compare](comparison/tmlr.pdf) |

<details>
<summary>Fonts and local checks</summary>

Templates select available fonts automatically. See `NOTES.md` for each template’s font preferences. If Typst warns about missing fonts, add a directory with `--font-path` or use `--input fonts=builtin` for bundled fonts.

To check all 36 PDFs, install Python 3.10+, PyMuPDF and Typst, then run `python3 scripts/check.py --builtin`. Add `--appendices` to test appendices and supplements. With TeX Live installed, use `--tex` to check embedded fonts. Run `python3 scripts/check_layout.py` for relative spacing, captions, floats and page breaks. Add `--tex` to repeat the checks with TeX Live fonts.

Use `python3 scripts/check_features.py --builtin` for authoring examples and `python3 scripts/check_modes.py` for editions, questionnaires and failure cases. Run `python3 scripts/sync_support.py --check` to verify standalone copies against `shared/`.

</details>

[Reference overview](https://github.com/daskol/typst-templates#overview) · [ACL and EMNLP template](https://typst.app/universe/package/tracl/) · [MIT License](LICENSE)
