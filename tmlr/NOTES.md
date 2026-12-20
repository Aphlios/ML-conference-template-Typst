# Transactions on Machine Learning Research

Based on the [journal](https://www.jmlr.org/tmlr/) and its [official source, review and accepted samples](https://github.com/JmlrOrg/tmlr-style-file). Follow the journal's source requirements when submitting.

The template uses 6.5 × 9 in of text on US Letter, bold sans-serif headings and a ruled header. The default families are New Computer Modern and Arial. TeX Live's Latin Modern fonts give a closer match to the official PDF.

```sh
typst compile --input lm-fonts=tex --font-path "$(dirname "$(kpsewhich lmsans10-bold.otf)")" main.typ lm.pdf
```

For a named preview set `review: false`. Supply `publication-date` as a month/year string and `openreview` as the public forum URL when assigned. Set `preprint: true` for a named preprint with no journal claim. Keep `tmlr.csl` with the source. Line wrapping, math and some bibliography fields differ from LaTeX.

## Native LaTeX differences

The checked-in sample uses Latin Modern. It matches the black citations, full bibliographic names and DOI labels in the LaTeX sample. The title is about 0.2 points higher in Typst. The two systems break lines near display math and set bibliography entries differently. Switching to the bundled fonts may also shift the page breaks.

The table reports baseline positions in PDF points from the top of each physical sheet for the same review paper.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 93.82 | 93.61 |
| Abstract text | 1 | 215.34 | 215.24 |
| First body line | 1 | 337.17 | 337.08 |
| Table heading row | 2 | 178.84 | 178.66 |
| First bar label | 2 | 379.69 | 379.26 |
| References | 3 | 91.82 | 90.03 |

[Side-by-side PDF](../comparison/tmlr.pdf) · [LaTeX test source](../comparison/tex/tmlr.tex) · [Measurements](../comparison/README.md)
