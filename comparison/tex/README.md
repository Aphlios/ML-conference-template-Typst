# Reproduce the review comparisons

These LaTeX entry files reproduce the fictional manuscript *Memory Limits in Delayed Prediction*. The [Typst version](../typst/main.typ) shares `references.bib` with these files. The [preview gallery](../../previews/README.md) now uses a different manuscript, *When Attention Sees Double*. Obtain the official class, style and bibliography files separately from the sources in the venue notes. The kits and their submission metadata, boilerplate, checklists and publication workflows remain authoritative.

Use a clean directory for each venue. Some author kits ship different versions of files with the same name. The original builds used pdfLaTeX and BibTeX from TeX Live 2024. These groups have additional instructions.

- [AAAI, ICAPS, COLT and KR](ai.md)
- [CVPR, ICCV, ECCV and IJCAI](vision.md)
- [KDD, WWW, SIGGRAPH and AAMAS](acm.md)

For the six remaining venues, copy the indicated entry file, `front.tex`, `body.tex` and `references.bib` into the clean directory. Place the files below from the corresponding style kit beside them.

| Sources and edition | Entry file | Kit files in the local build |
| --- | --- | --- |
| [NeurIPS 2026](../../neurips/NOTES.md) | `neurips.tex` | `neurips_2026.sty`. The review example uses numeric natbib citations and TeX Live's `unsrtnat`. |
| [ICML 2027](../../icml/NOTES.md) | `icml.tex` | `icml2027.sty`, `icml2027.bst`, `fancyhdr.sty`. The archive's algorithm packages are unused by this example. |
| [ICLR 2027](../../iclr/NOTES.md) | `iclr.tex` | `iclr2027_conference.sty`, `iclr2027_conference.bst`, `natbib.sty`, `fancyhdr.sty` |
| [JMLR](../../jmlr/NOTES.md) | `jmlr.tex` | `jmlr2e.sty`. Editorial fields are illustrative. |
| [RLJ](../../rlj/NOTES.md) | `rlj.tex` | `rlj.sty`, `rlj.bst` |
| [TMLR](../../tmlr/NOTES.md) | `tmlr.tex` | `tmlr.sty`, `tmlr.bst`, `fancyhdr.sty` |

Run the following commands in the clean directory, changing the value of `venue` to the entry filename without its extension.

```sh
venue=neurips
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
bibtex "$venue"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
```

The 18 test drivers were rebuilt with the shared files. Their 44 pages matched the original LaTeX reference builds at 144 dpi. The PDF files can differ in timestamps, identifiers, annotations and metadata.

## Render and measure

Collect the 18 LaTeX PDFs in `build/native/` at the repository root, named `neurips.pdf`, `icml.pdf` and so on. See the [font notes](../../README.md) before rebuilding the original manuscript with the current Typst layouts. These commands require Python 3.10+, PyMuPDF, Typst 0.15.1 and TeX Live. Run them at the repository root.

```sh
python3 comparison/render.py --out build/typst
python3 scripts/compare.py build/native --typst build/typst --out build/comparison
```

Always pass `--typst build/typst` so the comparison reads the original manuscript. The gallery examples produced by `scripts/check.py` have different text and anchors. The two commands work without Git and measure the current templates. The tracked coordinates and optional `--check` tolerances describe the earlier layout. Use `python3 scripts/check_layout.py` to check native figure placement and spacing. To include the optional `previous` rows, add `--previous path/to/previous/previews` to the second command using the [previews from fd324a4](https://github.com/Aphlios/ML-conference-template-Typst/tree/fd324a4/previews). PDF artwork is placed at its original scale, without copying annotations, links or document metadata into the comparison pages.

Coordinates are first-span origins measured from the upper-left corner of each physical sheet. The abstract anchor is the line containing “We study” and the body anchor starts with “A sensor records”. The table and chart anchors are “Uniform” and “First bit”. The check requires matching page counts and sheet numbers for all six anchors. Vertical tolerances are 0.5 PDF points for the title, abstract and body, 10 for References and 12 for the table and chart. Horizontal tolerances are 3 points for the table and chart, 20 elsewhere to allow for font widths and indentation. The generated `typography.csv` records text faces and the width of the full title line across spans. The relative difference in title width must remain within 1%. These are regression tolerances chosen for this fixture. They have no role in conference submission checks.
