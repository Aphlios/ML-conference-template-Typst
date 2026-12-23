# CVPR 2027

Based on the [2027 author guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) and the [official 2027 LaTeX kit](https://media.eventhosts.cc/Conferences/CVPR2027/author-kit-CVPR2027-v1-latex.zip). The [CVF changelog](https://github.com/cvpr-org/author-kit) explains the removal of paper IDs.

Use `typst compile main.typ` for the anonymous draft or `typst compile --input mode=final main.typ final.pdf` for an author proof. Keep `cvf.csl` with `lib.typ`. Set `serif`, `sans` and `mono` to override the default font lists.

- The review PDF has blue corner labels, a confidentiality notice, line numbers and centered page numbers. **No paper ID is printed**, even if you set `paper-id`. The author proof drops the review marks.
- Only the named proof includes `keywords` in its PDF metadata. The CVPR layout has no visible keyword list.
- Replace the example LLM Usage Statement with your own disclosure before the references. The review guidelines require this section even when there was no use. Follow the conference instructions on acknowledgments for the final paper.
- For the reference check, the official kit was compiled locally. In the one-line-title review sample, the title, anonymous byline and abstract heading baselines agreed within 0.1 PDF point at approximately 116.9, 154.8 and 195.8 points from the top. The type area is 6.875 × 8.875 inches, with a 0.3125-inch gutter.
- Page links after each entry point to the first citation on each cited page. Set `backrefs: false` in `paper.with` to hide these links. Keep the bundled `cvf.csl` paired with the template, as it supplies citation keys to the page-link code.

## Appendices

Use `#show: appendix` for lettered sections (`A.`, `A.1.`, `B.`) within the main page limit. Label a section with `<app:proofs>` and cite it with `@app:proofs` for “Appendix A”.

For a combined proof, place `#show: supplementary` after the bibliography. It starts a new two-column page with the paper title and “Supplementary Material” across both columns. The page number resets to 1 as in `sec/X_suppl.tex`. Section and line numbers continue. Separate the supplementary pages before submitting the main paper.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code follows the surrounding text size. Equation numbers use the body face.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Native LaTeX differences

The review draft of *Memory Limits in Delayed Prediction* occupies two US Letter pages in both engines using the TeX Live fonts listed above. The reference heading begins about 5.3 points lower on page two in Typst. The line counters end at 101 in Typst and 103 in LaTeX. Typst numbers paragraph lines and uses its own page-breaking rules. Display math, hyphenation and floating figures can shift the rulers. The local CSL approximates the kit's BibTeX output. Capitalization of hyphenated words and formatting of uncommon entry types can differ. The page links assume ordinary, continuously numbered pages.

Use the official kit for submission. This unofficial template is for drafting and visual checks.

[Side-by-side PDF](../comparison/cvpr.pdf) · [LaTeX test source](../comparison/tex/cvpr.tex) · [Measurements](../comparison/README.md)
