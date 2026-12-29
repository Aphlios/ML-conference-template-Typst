# NeurIPS 2026

Measured against the [2026 author kit](https://media.neurips.cc/Conferences/NeurIPS2026/Formatting_Instructions_For_NeurIPS_2026.zip) linked by the [call for papers](https://neurips.cc/Conferences/2026/CallForPapers). The [main track handbook](https://neurips.cc/Conferences/2026/MainTrackHandbook) requires the official LaTeX template. Use these files to draft and inspect a layout.

## Modes

| Setting in `paper.with` | Result |
| --- | --- |
| `review: true` | Main-track double-blind layout, continuous margin numbers, submission notice |
| `review: false` | Named paper with the track notice and no line numbers |
| `preprint: true` | Named preprint, no line numbers or conference claim |

Select `track` from `"main"`, `"position"`, `"eandd"`, `"creativeai"`, `"education"` or `"workshop"`. Supply `workshop-title` for a workshop. The Creative AI and Education settings show names in review, following the style file. Workshops default to anonymous review. Use `anonymous: false` for single-blind review or `anonymous: true` to withhold names. Preprint mode always shows names. Add an optional `address` to an author. Supply real funding and competing-interest disclosures in the named manuscript.

## Required checklist

The short PDF example omits the checklist. The conference requires all 16 items, their guidelines, answers and justifications after references and any supplemental material. The template can typeset them directly from the unmodified 2026 `checklist.tex`. It reads the file as text without executing TeX.

Put the official file next to `main.typ` and run the last command below. On macOS or Linux, the first two commands retrieve it from the conference if needed.

```sh
curl -fL https://media.neurips.cc/Conferences/NeurIPS2026/Formatting_Instructions_For_NeurIPS_2026.zip -o neurips-2026.zip
unzip -n neurips-2026.zip checklist.tex
typst compile --input checklist=on main.typ with-checklist.pdf
```

Edit the `answers` array at the end of `main.typ`. Entries are ordered pairs of a string (`"Yes"`, `"No"` or `"N/A"`) and a justification, such as `("Yes", [See Section 2.])`. Unanswered items are marked in red. Inspect the result for remaining TODOs. The importer targets this release only and checks the question count.

## Layout

The US Letter body is 5.5 × 9 in with 10 TeX point Times and approximately 11 TeX point line spacing. For a one-line title the 4 pt top bar starts at 79.2 PDF points and the title baseline is at 113.0. The abstract is inset by half an inch per side. The footer changes after page one. Differences from LaTeX include line numbering around equations, font metrics, float placement and citation details. The example uses numeric citations.

## Manuscript tools

Use `--input mode=preprint` for the named preprint. The acknowledgments block is hidden in submissions, including tracks that show author names. After supplying the official form and replacing the sample answers, use `--input checklist=strict` to reject missing answers and justifications.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

The NeurIPS style leaves 7 TeX points before an image caption or after a table title. An image caption starts on a fresh text line, so its default Typst `gap` includes the normal leading as well. Short captions are centered and longer captions use the full text width with justified lines. Display equations use a 7-point skip. Review line numbers skip figure and table contents.

A plain `#figure` stays in the text with 12 TeX points of outer spacing. Set `placement: top`, `bottom` or `auto` for a native float with 20 TeX points of clearance. Table titles go above the table. Cells have 6 TeX points of horizontal padding on each side. An explicit `gap` on a figure overrides its caption spacing.

## Appendices

Place `#show: appendix` once after the references and before the paper checklist. The rule keeps the current page and switches section numbering to letters.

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
- Monospace uses Latin Modern Mono → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

These figures and the linked comparison PDF describe the earlier layout. See the [gallery](../previews/README.md) for the current templates.

The LaTeX sample embeds Nimbus Roman and Nimbus Sans. The TeX Live comparison uses TeX Gyre Termes for prose, TeX Gyre Heros for review numbers and Latin Modern Mono for email and inline code. Latin Modern Math approximates the Computer Modern equation glyphs. The default equation numbers use the text face. Inline code follows the surrounding font size, including inside footnotes.

In PDF points, the title is 17.215, the Abstract heading and section headings are 11.955, and body text and captions are 9.963. Review numbers are 5.978, the first-page notice and footnotes are 7.970, and the bibliography is 8.966. These values account for the difference between TeX points and PDF points. The comparison title measures 277.81 points in LaTeX and 276.65 in Typst because the two fonts apply different kerning.

The comparison manuscript uses numbered citations in order of first appearance, following the test driver's choice of `unsrtnat`. Names in the bibliography are spelled out. The equation remains on page one and both samples end on line 70. Review numbers skip the interiors of figures and tables. Math glyphs, breaks around equations, capitalized compound titles and DOI wrapping can still differ. The tests omit the submission checklist in both engines.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 113.05 | 113.01 |
| Abstract text | 1 | 266.40 | 266.35 |
| First body line | 1 | 388.57 | 388.49 |
| Table heading row | 2 | 212.77 | 211.73 |
| First bar label | 2 | 395.97 | 393.59 |
| References | 3 | 119.42 | 117.84 |

[Side-by-side PDF](../comparison/neurips.pdf) · [LaTeX test source](../comparison/tex/neurips.tex) · [Measurements](../comparison/README.md)
