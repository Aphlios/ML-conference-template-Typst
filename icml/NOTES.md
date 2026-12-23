# ICML 2027

Based on the [2027 call](https://icml.cc/Conferences/2027/CallForPapers), [official source archive](https://icml.cc/media/icml-2027/styles/icml2027.zip) and [sample PDF](https://media.icml.cc/Conferences/ICML2027/styles/example_paper.pdf).

The measured text block starts at 55.44 pt on US Letter. Two 3.25 in columns are separated by 0.25 in. The first title rule is at 72.5 pt. The 55-position gray ruler starts at 000 in review. Subsequent pages carry a ruled running title. Set `running-title` to a shorter version if the full title does not fit.

The named preview deduplicates affiliation strings. Set `corresponding` to the zero-based index of the contact author. The proceedings line follows `icml2027.sty` (44th edition, Rio de Janeiro). The prose in the sample PDF still references a different edition and city. Set `volume` only once confirmed. The example includes the AI disclosure and impact sections for a regular paper.

Keep `icml.csl` beside the manuscript. The official kit specifies its own style and Type 1 font workflow. Typst uses embedded OpenType fonts. Check bibliography, float order, line breaks and footnotes when moving the draft to the official source.

## Appendices

After the bibliography, use `#show: appendix` to start a new page with one column, as in the ICML example. Use `#show: appendix.with(columns: 2)` to keep two columns. Headings follow `A.`, `A.1.`, `B.` and references such as `@app:proofs` print “Appendix A” for a section labeled `<app:proofs>`. Page numbers and review rulers continue across the break.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Native LaTeX differences

The 2027 style loads `times`. The LaTeX sample embeds Nimbus Roman. The TeX Live comparison uses TeX Gyre Termes for text, the gray review ruler and default equation numbers. Latin Modern Math approximates Computer Modern, and TeX Gyre Cursor supplies inline code at the surrounding text size. Third-level headings use scaled capitals with extra tracking to approximate the kit's small caps.

In PDF points, the title is 14.346, the Abstract heading and section headings are 11.955, and the body and review numbers are 9.963. The running title, figure and table captions, and footnotes are 8.966. Author superscripts are 6.974 and the corresponding affiliation markers are 5.978. The review ruler advances by 12 TeX points per line. Font kerning and LaTeX's character expansion can change line breaks, including in the affiliation block.

The two gaps around the abstract share spare space in the first column. With `stretch-abstract: auto`, a one-page draft or an excessive gap after a forced break uses compact spacing. Set it to `false` to keep compact spacing, or `true` to force stretching. The rule above the affiliations is at 654.6 points in both samples. The affiliation block is a bottom float. Its interaction with other footnotes differs from TeX. Author–year citations use an ampersand and the bibliography uses surname-first initials.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 100.92 | 100.93 |
| Abstract text | 1 | 229.04 | 229.06 |
| First body line | 1 | 431.05 | 431.11 |
| Table heading row | 1 | 616.45 | 616.78 |
| First bar label | 2 | 233.17 | 232.72 |
| References | 2 | 220.72 | 217.41 |

[Side-by-side PDF](../comparison/icml.pdf) · [LaTeX test source](../comparison/tex/icml.tex) · [Measurements](../comparison/README.md)
