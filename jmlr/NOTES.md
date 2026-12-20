# Journal of Machine Learning Research

References include the [journal submission policy](https://www.jmlr.org/author-info.html), [formatting instructions](https://www.jmlr.org/format/format.html), and [jmlr2e class and sample](https://github.com/JmlrOrg/jmlr-style-file). The journal requires its LaTeX style for submission.

The 6 × 8.5 in body is set in Computer Modern. The sample places the first-page header at 48.0 PDF points, title baseline at 112.8 and first author at 143.9. Even running heads show surnames and odd heads show the short title. The example uses New Computer Modern. To use TeX Live Latin Modern, run

```sh
typst compile --input lm-fonts=tex --font-path "$(dirname "$(kpsewhich lmsans10-bold.otf)")" main.typ lm.pdf
```

The journal example retains author names. Use `anonymous: true` separately to hide them. Set `short-authors` for compound surnames. With `review: false`, add the confirmed `editor`, `volume`, `year`, `history` (date line) and `article-url` only after assignment. The footer uses the sample's CC BY 4.0 license when a publication year and authors are supplied. Verify the license for your paper. Font metrics, email capitals and the author–year citation format approximate the published style.

## Native LaTeX differences

As in the comparison driver, a named manuscript reserves an `Editor: Unassigned` line. Set `editor: none` to omit it. An anonymous manuscript suppresses the line, and review mode hides any assigned editor name. The LaTeX fixture prints dashes in unassigned publication fields and a license footer. The Typst draft leaves those details out. It also uses a different small-cap treatment in running heads. Top floats and equations can cause different page breaks.

The table reports baseline positions in PDF points from the top of each physical sheet for the same review paper.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 112.78 | 112.75 |
| Abstract text | 1 | 279.21 | 279.18 |
| First body line | 1 | 413.19 | 413.24 |
| Table heading row | 2 | 379.34 | 378.60 |
| First bar label | 3 | 97.86 | 99.92 |
| References | 3 | 487.31 | 487.93 |

[Side-by-side PDF](../comparison/jmlr.pdf) · [LaTeX test source](../comparison/tex/jmlr.tex) · [Measurements](../comparison/README.md)
