# Journal of Machine Learning Research

References include the [journal submission policy](https://www.jmlr.org/author-info.html), [formatting instructions](https://www.jmlr.org/format/format.html), and [jmlr2e class and sample](https://github.com/JmlrOrg/jmlr-style-file). The journal requires its LaTeX style for submission.

The LaTeX class sets the 6 × 8.5 in body in Computer Modern. The Typst layout selects the matching Latin Modern designs when available. Even running heads show surnames and odd heads show the short title.

The journal example retains author names. Use `anonymous: true` separately to hide them. Set `short-authors` for compound surnames. With `review: false`, add the confirmed `editor`, `volume`, `year`, `history` (date line) and `article-url` only after assignment. The footer uses the sample's CC BY 4.0 license when a publication year and authors are supplied. Verify the license for your paper. Font metrics, email capitals and the author–year citation format approximate the published style.

## Manuscript tools

Use `--input mode=preprint` to omit journal and editorial details. Use `--input bib=short` for the abbreviated bibliography in the starter, or import `bib-short` directly. Keep both CSL files. With `anonymous: true`, the byline, acknowledgments, funding, contributions and author metadata are hidden.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Set `placement: top` or
`placement: bottom` to let Typst float it. Use `gap` to override the
caption gap on one figure. In-flow figures and tables use 12 TeX points
of surrounding space. Explicit floats use 20 TeX points of clearance.
Table cells have 6 TeX points of horizontal padding on each side.

The template follows `jmlr2e.sty` with the 11pt article class. Image and
table captions both go below the content. Tables use a 10 TeX point gap.
Image captions start a fresh line after that skip, so their default
`gap` also includes the normal leading. Short captions are centered.
Long numbered captions use a hanging indent based on the label width.
Their list uses a 12 TeX point opening skip in place of the usual 10.
An explicit `gap` overrides the opening skip.

The 11 TeX point display skips and 4.5 TeX point list item separation
follow the class. Paragraphs use the normal line spacing and a 17 TeX
point first-line indent.

## Appendices

Place `#show: appendix` once after any acknowledgments and before the references. The rule keeps the current page and switches section numbering to letters.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

The first two headings read “Appendix A. Proofs” and “A.1 Lemmas”. Cite the first with `@app:proofs` to print “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Latin Modern Roman → New Computer Modern.
- Display uses Latin Modern Roman 12 → Latin Modern Roman → New Computer Modern.
- Small capitals use Latin Modern Roman Caps → Latin Modern Roman → New Computer Modern.
- Monospace uses Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked comparison PDF predate the changes to figure
placement and spacing. New drafts can have different page and line breaks.

As in the comparison driver, a named manuscript reserves an `Editor: Unassigned` line. Set `editor: none` to omit it. An anonymous manuscript suppresses the line, and review mode hides any assigned editor name. The LaTeX fixture prints dashes in unassigned publication fields and a license footer. The Typst draft leaves those details out. The title, Abstract and top-level headings use the 12-point optical design at their own sizes. Running heads, email addresses and third-level headings prefer Latin Modern Roman Caps. A custom `font` also applies to these roles. The default equation tags and inline code follow the surrounding text size. Top floats and equations can cause different page breaks.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 112.78 | 112.76 |
| Abstract text | 1 | 279.21 | 279.18 |
| First body line | 1 | 413.19 | 413.24 |
| Table heading row | 2 | 379.34 | 378.60 |
| First bar label | 3 | 97.87 | 99.92 |
| References | 3 | 487.31 | 487.93 |

[Side-by-side PDF](../comparison/jmlr.pdf) · [LaTeX test source](../comparison/tex/jmlr.tex) · [Measurements](../comparison/README.md)
