# Transactions on Machine Learning Research

Based on the [journal](https://www.jmlr.org/tmlr/) and its [official source, review and accepted samples](https://github.com/JmlrOrg/tmlr-style-file). Follow the journal's source requirements when submitting.

The template uses 6.5 × 9 in of text on US Letter, bold sans-serif headings and a ruled header.

`review: false` (or `--input mode=final` in the example) shows a named preprint until you supply `publication-date` as a month/year string. Add the public forum URL with `openreview` when assigned. Explicit `preprint: true` suppresses both the publication header and the forum link even when a date is present. Keep `tmlr.csl` with the source. Line wrapping, math and some bibliography fields differ from LaTeX.

## Manuscript tools

Compile with `--input mode=preprint` to inspect a named copy with no publication claim. Keep `publication-date` and `openreview` for confirmed publication details. Place identifying credits inside `author-contributions`, `funding` or `acknowledgments` to hide them in anonymous review.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Set `placement: top` or
`placement: bottom` to let Typst float it. Use `gap` to override the
caption gap on one figure. In-flow figures and tables use 12 TeX points
of surrounding space. Explicit floats use 20 TeX points of clearance.
Table cells have 6 TeX points of horizontal padding on each side.

The template follows `tmlr.sty` and the instructions in its `main.tex`.
Image captions start a fresh line after a 10 TeX point skip. Their
default `gap` includes the normal leading. Table titles sit one line
above the table. Short captions are centered and longer ones justified.
The 10pt article class restores its 10 TeX point display skips and 4 TeX
point list item separation at the start of the document. TMLR reserves
a three-pica list margin including the marker.

## Appendices

Place `#show: appendix` once after the references. The rule keeps the current page and switches section numbering to letters.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

The first two headings read “A Proofs” and “A.1 Lemmas”. Cite the first with `@app:proofs` to print “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Latin Modern Roman → New Computer Modern.
- Sans serif uses Latin Modern Sans → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code uses the surrounding point size. The default equation numbers use the body face. The formula uses the math face, including its script sizes.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. For proportional titles and headings, make Latin Modern Sans available.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked comparison PDF predate the changes to figure
placement and spacing. New drafts can have different page and line breaks.

The comparison uses Latin Modern Roman for body text, Latin Modern Sans Bold for the title and headings, and Latin Modern Math for formulas. It matches the black citations, full bibliographic names and DOI labels in the LaTeX sample. The title baseline is within 0.01 PDF points of the native sample. The two systems break lines near display math and set bibliography entries differently. Switching to the bundled fonts may also shift the page breaks.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 93.82 | 93.81 |
| Abstract text | 1 | 215.34 | 215.29 |
| First body line | 1 | 337.17 | 337.13 |
| Table heading row | 2 | 178.84 | 180.06 |
| First bar label | 2 | 379.69 | 379.26 |
| References | 3 | 91.82 | 90.03 |

[Side-by-side PDF](../comparison/tmlr.pdf) · [LaTeX test source](../comparison/tex/tmlr.tex) · [Measurements](../comparison/README.md)
