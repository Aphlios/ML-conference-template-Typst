# AAAI 2027

The [AAAI-27 submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) link to the [2027 author kit](https://aaai.org/authorkit27/). This Typst layout follows the October revision of `aaai2027.sty`. The [publication instructions](https://aaai.org/conference/aaai/aaai-27/paper-publication-and-conference-attendance/) require LaTeX or Word sources for accepted papers. Prepare the official submission with the required kit.

## Drafting

- Run `typst compile main.typ` for an anonymous draft. Use `typst compile --input mode=final main.typ final.pdf` to inspect attribution. Check the manuscript, links and supplements separately.
- Only the named proof includes author names and `keywords` in its PDF metadata. The AAAI kit asks authors to clear PDF metadata before anonymous submission.
- The technical track allows seven content pages and up to two additional pages for references. Complete the official reproducibility checklist separately.
- Use `#import "lib.typ": run-in` and `#run-in[Training.][We optimize …]` for an inline third-level heading. An ordinary `===` heading also runs into the following paragraph in plain manuscript text.
- The first-column notice is a preview. Set `notice: [Your approved wording]` or `notice: none` for a preprint. The review text is paraphrased. A body footnote may appear below it in Typst.

The named preview reserves space for a rights statement without claiming a particular license. Before release, confirm the wording with the proceedings team and supply it through `notice`.

## Manuscript tools

For a named draft without a copyright block use `--input mode=preprint` or `mode=draft`. For an anonymous companion document edit `supplementary.typ` and use `mode=supplement`. An assigned `notice` is only printed in the named final proof. The submission style ignores the PDF version tag. Use the official kit for the camera-ready tag.

For the 31-item reproducibility form, place the original `ReproducibilityChecklist.tex` beside `checklist.typ` and edit the latter. Run `typst compile --input checklist=strict checklist.typ answers.pdf`. Replace only the permitted response fields when transferring your answers to the official form.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Use `placement: top` for a column float or
`placement: top, scope: "parent"` to span both columns. Typst handles
pagination. The 10-point `article` class supplies 12 TeX points around
in-text illustrations and 20 points between floats and text. The default
caption gap is 10 TeX points. Set `gap` on an individual figure to change
that distance.

Following `aaai2027.sty` and the kit’s sample, both figure and table
captions go below their content in 10-point roman type. Short captions are
centered. Longer captions are justified across the available width. Tables
use 6 TeX points of horizontal cell padding. The template adds 0.5 TeX
points to the line gap between list items and uses the regular 7-point
skip around display equations.

## Appendices

Place content appendices after the main text, before any ethics statement, acknowledgments and references. They count toward the content limit.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Headings stay unnumbered by default. To number them, set `#set heading(numbering: "1.1")` before the main text. Appendices then use `A`, `A.1` and `B`, and `@app:proofs` prints “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses TeXGyreTermesX → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code follows the surrounding text size. Equation numbers use the body face.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked PDF below predate the native figure placement
and spacing changes. Page breaks and line positions may differ in new builds.

The anonymous draft of *Memory Limits in Delayed Prediction* produced two US Letter pages in pdfLaTeX with the October `aaai2027.sty` and Typst 0.15.1 with TeXGyreTermesX. The 3.3125-inch columns are separated by 0.375 inches. Body baselines are 10.96 PDF points apart. The measured positions below are PDF points from the top of each page, rounded to one decimal.

| Baseline | Page | LaTeX | Typst |
| --- | --- | ---: | ---: |
| Title | 1 | 108.9 | 108.9 |
| Anonymous byline | 1 | 143.0 | 143.0 |
| Abstract heading | 1 | 226.0 | 226.0 |
| Introduction | 1 | 348.4 | 348.4 |
| First body line | 1 | 362.0 | 361.9 |
| Table caption | 1 | 544.2 | 544.2 |
| Figure caption | 2 | 106.3 | 113.6 |
| References | 2 | 505.1 | 502.6 |

The kit uses newtxtext. Font metrics, justified line endings and TeX's elastic vertical spaces can change page breaks. The example draws its own chart and uses stacked inline fractions. Its figure caption starts 7.3 points lower.

The kit's submission notice is paraphrased. Typst places ordinary footnotes below the notice when they share the first column. Explicit links print as text, but automated citation and reference links can still be embedded in the PDF. Keep `references.csl` beside `lib.typ`. It approximates the author–year rules for common entries. Check special reference types and publisher metadata in the official source before submission.

[Side-by-side PDF](../comparison/aaai.pdf) · [LaTeX test source](../comparison/tex/aaai.tex) · [Measurements](../comparison/README.md)
