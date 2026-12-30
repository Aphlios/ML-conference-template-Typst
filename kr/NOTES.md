# KR 2026

The [KR 2026 submission instructions](https://kr.org/KR2026/submission.html) provide the [KR26 author kit](https://kr.org/KR2026/files/KR26_authors_kit.zip). The [preliminary 2027 call](https://kr.org/KR2027/call_main_track.html) had no replacement style when checked on 20 December 2026. The [camera-ready system](https://kr.proceedings.confdna.com/info) requires LaTeX or Word sources.

## Drafting

- Run `typst compile main.typ` for anonymous review. The kit places content areas in the author position, so supply those as `keywords`. Run `typst compile --input mode=final main.typ final.pdf` for the named preview.
- Sections and subsections are numbered. For unnumbered acknowledgments use `#heading(numbering: none)[Acknowledgments]` only in the named draft.
- Import `run-in`, `theorem` and `proof` from `lib.typ` to use the paragraph and mathematical styles.

```typst
#import "lib.typ": run-in, theorem, proof
#run-in[Example.][Consider a strict order.]
#theorem(title: [Transitivity])[If $x < y$ and $y < z$, then $x < z$.]
#proof[This follows from the definition of a strict order.]
```

## Manuscript tools

Edit `supplementary.typ` and compile `main.typ` with `--input mode=supplement` for a separate anonymous document. The KR 2026 kit requires `/TemplateVersion (KR.2026.0)`. This Typst draft omits the custom field. Prepare the submission using the official sources.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Use `placement: top` for a column float or
`placement: top, scope: "parent"` to span both columns. Typst handles
pagination. The 10-point `article` class supplies 12 TeX points around
in-text illustrations and 20 points between floats and text. The default
caption gap is 10 TeX points. Set `gap` on an individual figure to change
that distance.

Following `kr.sty` and the kit’s sample, both figure and table
captions go below their content in 9-point roman type. Short captions are
centered. Longer captions are justified across the available width. Tables
use 6 TeX points of horizontal cell padding. The template adds 2 TeX
points to the line gap between list items and uses the regular 7-point
skip around display equations.

## Appendices

Place appendices after the main text and any acknowledgments, before the references. They count toward the page limit. Upload any supplementary material separately.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Sections and subsections use `A` and `A.1`. Third-level headings stay unnumbered. Cite the first section with `@app:proofs` for “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code follows the surrounding text size. Equation numbers use the body face.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked PDF below predate the native figure placement
and spacing changes. Page breaks and line positions may differ in new builds.

The anonymous draft of *Memory Limits in Delayed Prediction* produced two US Letter pages in pdfLaTeX with `kr.sty` and Typst 0.15.1 with TeX Gyre Termes. Body text uses a 10.96-point baseline interval. Section and subsection numbers use the kit's one-em gap. Third-level headings run into the next paragraph in plain manuscript text. The positions below are PDF points from the top of each page.

| Baseline | Page | LaTeX | Typst |
| --- | --- | ---: | ---: |
| Title | 1 | 99.9 | 99.9 |
| Content areas | 1 | 148.3 | 148.3 |
| Abstract heading | 1 | 226.0 | 226.0 |
| Introduction | 1 | 350.0 | 350.0 |
| First body line | 1 | 363.9 | 363.9 |
| Table caption | 1 | 518.7 | 518.8 |
| Figure caption | 2 | 105.6 | 112.9 |
| References | 2 | 481.2 | 481.2 |

The kit uses Nimbus Roman. Fonts, math and TeX's flexible column spacing affect wrapping. The hand-built chart places its caption 7.3 points lower in the sample.

The bundled `references.csl` uses all three names in three-author citations, following the supplied `kr.bst`. Check title capitalization and name delimiters for longer bibliographies. Typst does not emit the publisher's custom PDF template tag. Use the required official source format for publication.

[Side-by-side PDF](../comparison/kr.pdf) · [LaTeX test source](../comparison/tex/kr.tex) · [Measurements](../comparison/README.md)
