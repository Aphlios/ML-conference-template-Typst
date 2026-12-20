# Transactions on Machine Learning Research

Based on the [journal](https://www.jmlr.org/tmlr/) and its [official source, review and accepted samples](https://github.com/JmlrOrg/tmlr-style-file). Follow the journal's source requirements when submitting.

The template uses 6.5 × 9 in of text on US Letter, bold sans-serif headings and a ruled header. The default families are New Computer Modern and Arial. TeX Live's Latin Modern fonts give a closer match to the official PDF.

```sh
typst compile --input lm-fonts=tex --font-path "$(dirname "$(kpsewhich lmsans10-bold.otf)")" main.typ lm.pdf
```

For a named preview set `review: false`. Supply `publication-date` as a month/year string and `openreview` as the public forum URL when assigned. Set `preprint: true` for a named preprint with no journal claim. Keep `tmlr.csl` with the source. Line wrapping, math and some bibliography fields differ from LaTeX.
