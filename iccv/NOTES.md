# ICCV 2025

The latest ICCV-specific kit located was the [2025 author kit](https://media.eventhosts.cc/Conferences/ICCV2025/ICCV2025-Author-Kit-Feb.zip), linked in the [official guidelines](https://iccv.thecvf.com/Conferences/2025/AuthorGuidelines). Check the [ICCV site](https://iccv.thecvf.com/Conferences/2027) for the 2027 release before using this layout for a later meeting.

Run `typst compile main.typ` for a review draft. Replace `paper-id` with your submission identifier. It appears in the two corners, the confidentiality notice and the author area. Use `typst compile --input mode=final main.typ final.pdf` for a proof with author details and no review marks.

- Keep `cvf.csl` with `lib.typ` for numeric citations and full author names in the alphabetized reference list.
- Only the named proof includes `keywords` in its PDF metadata. The ICCV layout has no visible keyword list.
- Set `serif`, `sans` and `mono` in `paper.with` to override the default font lists.
- The type area measures 6.875 × 8.875 inches with a 0.3125-inch gutter.
- Page links after each entry point to the first citation on each cited page. Set `backrefs: false` in `paper.with` to hide these links. Keep the bundled `cvf.csl` paired with the template, as it supplies citation keys to the page-link code.

## Manuscript tools

Edit `response.typ` and use `--input mode=rebuttal` on `main.typ` for a compact anonymous response with the submission ID. The same rule is available as `#show: rebuttal.with(title: [Paper title], paper-id: "0042")`. Use `page-numbers: true` or `--input page-numbers=on` to enable folios. Review the response page limit against your kit.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Use `placement: top` for a column float or
`placement: top, scope: "parent"` to span both columns. Typst handles
pagination. The 10-point `article` class supplies 12 TeX points around
in-text illustrations and 20 points between floats and text. The default
caption gap is 10 TeX points. Set `gap` on an individual figure to change
that distance.

Following `iccv.sty` and the kit’s example, 9-point roman captions
appear above tables and below figures. The label ends in a period. Short
captions are centered and longer captions are justified. Tables use 6 TeX
points of horizontal cell padding. Lists use regular line spacing with
no extra space between items. Display equations use the regular 10-point
skip. Section headings have the same spacing in the body and appendices.

## Appendices

Use `#show: appendix` for lettered sections (`A.`, `A.1.`, `B.`) within the main page limit. Label a section with `<app:proofs>` and cite it with `@app:proofs` for “Appendix A”.

For a combined proof, place `#show: supplementary` after the bibliography. It starts a new two-column page with the paper title and “Supplementary Material” across both columns. The kit’s `\maketitlesupplementary` keeps page, section and line numbers continuous. Separate the supplementary pages before submitting the main paper.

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

The review draft of *Memory Limits in Delayed Prediction* occupies two US Letter pages in both engines using the TeX Live fonts listed above. The chart follows subsection 3.1 in both versions. Its caption begins at 214.5 points in Typst and 214.2 in LaTeX. The line counters end at 99 in Typst and 100 in LaTeX. Typst numbers paragraph lines and uses its own page-breaking rules. Display math, hyphenation and floating figures can shift the rulers. The local CSL approximates the kit's BibTeX output. Capitalization of hyphenated words and formatting of uncommon entry types can differ. The page links assume ordinary, continuously numbered pages.

Use the official kit for submission. This unofficial template is for drafting and visual checks.

[Side-by-side PDF](../comparison/iccv.pdf) · [LaTeX test source](../comparison/tex/iccv.tex) · [Measurements](../comparison/README.md)
