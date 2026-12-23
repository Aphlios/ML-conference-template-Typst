# ICLR 2027

Based on the [author guidelines](https://iclr.cc/Conferences/2027/AuthorGuidelines) and the [official style archive](https://media.iclr.cc/Conferences/ICLR2027/iclr-2027-style-files.zip). Use the required LaTeX source for submission.

The first header baseline is at 35.4 PDF points, with a thin rule at 39.15. The 5.5 × 9 in body uses Times and simulated small caps for headings. Review places a fixed 54-line gray ruler in the left margin beginning at 000. This ruler runs independently of the text. The named preview removes the ruler and updates the header.

The sample includes unnumbered AI use and reproducibility statements before the references. Replace the disclosure with one that accurately describes the work and consider an ethics statement. Keep `iclr.csl` beside the template. Font metrics, math, bibliography punctuation and page breaks can differ from the conference PDF.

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

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Native LaTeX differences

The review header and the two levels of small-cap headings use separate size and spacing rules. The test bibliography spells out author names and uses DOI labels. Citation text is black as in the reference PDF. Headings use 80% capitals with 0.025 em of space on either side of each letter, matching the Times virtual font. Kerning across a change of case is approximate. Inline code retains the surrounding point size and default equation tags use the body face. Word spacing approximates TeX sentence spacing. The gray ruler stays fixed when the text reflows.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 93.31 | 93.31 |
| Abstract text | 1 | 202.02 | 202.04 |
| First body line | 1 | 329.53 | 329.53 |
| Table heading row | 2 | 179.63 | 179.69 |
| First bar label | 2 | 368.87 | 365.62 |
| References | 3 | 208.69 | 207.64 |

[Side-by-side PDF](../comparison/iclr.pdf) · [LaTeX test source](../comparison/tex/iclr.tex) · [Measurements](../comparison/README.md)
