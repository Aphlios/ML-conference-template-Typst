# Transactions on Machine Learning Research

Based on the [journal](https://www.jmlr.org/tmlr/) and its [official source, review and accepted samples](https://github.com/JmlrOrg/tmlr-style-file). Follow the journal's source requirements when submitting.

The template uses 6.5 × 9 in of text on US Letter, bold sans-serif headings and a ruled header.

`review: false` (or `--input mode=final` in the example) shows a named preprint until you supply `publication-date` as a month/year string. Add the public forum URL with `openreview` when assigned. Explicit `preprint: true` suppresses both the publication header and the forum link even when a date is present. Keep `tmlr.csl` with the source. Line wrapping, math and some bibliography fields differ from LaTeX.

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

## Native LaTeX differences

The gap below a table caption leaves room for descending letters above the first table rule.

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
