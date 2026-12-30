# IJCAI 2027

Based on the [IJCAI Author’s Kit](https://ijcai.org/authors_kit/) and its [2027 formatting files](https://ijcai.org/sites/default/files/Guidelines/FormattingGuidelines-IJCAI-27.zip). The kit requires a custom PDF information entry, `/TemplateVersion (IJCAI.2027.1)`. **Typst does not emit that entry here.** Use this design for drafting and the conference kit for submission.

Run `typst compile main.typ` for an anonymous draft or `typst compile --input mode=final main.typ final.pdf` for a named proof.

- For a track requiring named review, set `anonymous: false` and leave `review: true` to keep line numbers. In blind review, `paper-id: none` hides the optional submission number. Neither mode sets PDF author or title metadata.
- Only a non-anonymous proof with `review: false` includes `keywords` in PDF metadata. Set `keywords: ()` to omit them. Leave the official LaTeX kit’s `\pdfinfo` block unchanged for submission and publication.
- Keep `ijcai.csl` with the template. It implements author–year citations with square brackets and labels in the bibliography. Bibliography punctuation and line wrapping can differ from the official BibTeX style.
- The teaching example *When Attention Sees Double* is for layout testing only. IJCAI requires authors to write the manuscript themselves. Replace the sample and provide your own Use of AI disclosure when required. Follow the [conference policy](https://ijcai.org/generative_ai_policy/) and your track's instructions.
- Two 3.375-inch columns are separated by a quarter-inch gutter. The title area grows beyond 2.25 inches if needed.

## Manuscript tools

Use the starter's order for `ethics`, `acknowledgments`, `author-contributions`, `ai-disclosure` and the bibliography. Only include applicable sections. Author credits are hidden in blind review. A required AI statement stays visible. Edit `supplementary.typ` and use `--input mode=supplement` to generate an independent anonymous document.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Use `placement: top` for a column float or
`placement: top, scope: "parent"` to span both columns. Typst handles
pagination. The `ijcai27.sty` file sets 12 TeX points around an in-text
illustration, 16 points for a column float and 18 points for a full-width
float. The default
caption gap is 10 TeX points. Set `gap` on an individual figure to change
that distance.

Following `ijcai27.sty` and the kit’s sample, both figure and table
captions go below their content in 9-point roman type. Short captions are
centered. Longer captions are justified across the available width. Tables
use 6 TeX points of horizontal cell padding. The template adds 2 TeX
points to the line gap between list items and uses the regular 7-point
skip around display equations.

## Appendices

Place content appendices after the main text and before the unnumbered statements and references. They count toward the page limit. Upload any supplementary material separately.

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
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code follows the surrounding text size. Equation numbers use the body face.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked PDF below predate the native figure placement
and spacing changes. Page breaks and line positions may differ in new builds.

The review draft of *Memory Limits in Delayed Prediction* spanned two pages and had 105 numbered lines in both engines. The abstract text began 245.2 PDF points from the top. The reference heading was about 0.7 points higher on page two in Typst. Paragraph line numbers can diverge around equations and floats, and the CSL can differ in author disambiguation and title capitalization. The PDF lacks the kit-specific version entry described above. Only the official template provides the required submission metadata.

[Side-by-side PDF](../comparison/ijcai.pdf) · [LaTeX test source](../comparison/tex/ijcai.tex) · [Measurements](../comparison/README.md)
