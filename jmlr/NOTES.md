# Journal of Machine Learning Research

References include the [journal submission policy](https://www.jmlr.org/author-info.html), [formatting instructions](https://www.jmlr.org/format/format.html), and [jmlr2e class and sample](https://github.com/JmlrOrg/jmlr-style-file). The journal requires its LaTeX style for submission.

The 6 × 8.5 in body is set in Computer Modern. The sample places the first-page header at 48.0 PDF points, title baseline at 112.8 and first author at 143.9. Even running heads show surnames and odd heads show the short title. The example uses New Computer Modern. To use TeX Live Latin Modern, run

```sh
typst compile --input lm-fonts=tex --font-path "$(dirname "$(kpsewhich lmsans10-bold.otf)")" main.typ lm.pdf
```

The journal example retains author names. Use `anonymous: true` separately to hide them. Set `short-authors` for compound surnames. With `review: false`, add the confirmed `editor`, `volume`, `year`, `history` (date line) and `article-url` only after assignment. The footer uses the sample's CC BY 4.0 license when a publication year and authors are supplied. Verify the license for your paper. Unassigned details are absent in the previews. Font metrics, email capitals and the author–year citation format approximate the published style.
