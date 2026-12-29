# COLT 2026

The [COLT 2026 author instructions](https://www.learningtheory.org/colt2026/cfp.html) link to the [PMLR class and sample](https://www.learningtheory.org/colt2026/colt2026-style.zip). The [2027 call](https://www.learningtheory.org/colt2027/cfp.html) still listed its submission instructions as forthcoming on 20 December 2026. To preview a 2027 draft, pass `year: 2027`. This changes the conference label and omits 2026-specific publication data. Check the 2027 kit when released.

## Drafting

- Run `typst compile main.typ` for double-blind review or `typst compile --input mode=final main.typ final.pdf` for the named preview. Use `#acknowledgments[...]` to hide this section in review and check any manually written credits.
- Set `running-title` for odd pages. In named mode, `running-authors` and `copyright-authors` override the automatically derived surnames and initials. Set `volume` and `editors` from the proceedings instructions if needed.
- Import `theorem` and `proof` from `lib.typ` for statement numbering and proof-end marks.

```typst
#import "lib.typ": theorem, proof
#theorem(kind: "Lemma", title: [A bound])[For $x > 0$, $x < 2x$.]
#proof[Subtract $x$ from both sides.]
```

## Manuscript tools

Use `refs` for grouped cross-references, `subfigures` and `subtables` for individually labeled panels. The byline groups consecutive authors who share the same affiliations. Keep `#end-main()` before the bibliography and the appendix in the starter.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Set `placement: top` or
`placement: bottom` to let Typst float it. Use `gap` to override the
caption gap on one figure. In-flow figures and tables use 12 TeX points
of surrounding space. Explicit floats use 20 TeX points of clearance.
Table cells have 6 TeX points of horizontal padding on each side.

The template follows `colt2026.cls` and its PMLR `jmlr.cls` base. Image
captions start one baseline after a 10 TeX point skip. The default
`gap` includes the normal leading. Short captions are centered.
Long numbered captions use the label width as a hanging indent. Below
an image, their list uses a 12 TeX point opening skip in place of the
usual 10. An explicit `gap` overrides the opening skip. Table captions
sit one baseline above the table, following `\tableconts`.

The 11 TeX point display skips and 4.5 TeX point list item separation
come from the underlying 11pt article settings.
Running heads, email and third-level headings use native small capitals.

## Appendices

Place `#show: appendix` once after the references. The rule keeps the current page and switches section numbering to letters.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

The first two headings read “Appendix A. Proofs” and “A.1. Lemmas”. Cite the first with `@app:proofs` to print “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code uses the surrounding point size. Equation numbers use the body face. The math font supplies the subscript and superscript sizes.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked comparison PDF predate the changes to figure
placement and spacing. New drafts can have different page and line breaks.

The official sample requests 12pt from `colt2026.cls`. Its PMLR class actually emits a 10.91 PDF-point body on 13.55-point lines. The Typst template uses these measured dimensions and a six-inch text width. The anonymous draft of *Memory Limits in Delayed Prediction* produced three US Letter pages in both pdfLaTeX and Typst 0.15.1 with TeX Gyre Termes.

| Baseline from page top in PDF points | Page | LaTeX | Typst |
| --- | --- | ---: | ---: |
| Proceedings header | 1 | 48.0 | 48.0 |
| Title | 1 | 101.8 | 101.8 |
| Anonymous byline | 1 | 123.6 | 123.6 |
| Abstract heading | 1 | 186.6 | 186.5 |
| Introduction | 1 | 305.6 | 305.7 |
| First body line | 1 | 326.4 | 326.4 |
| Table caption | 2 | 245.3 | 244.1 |
| Figure caption | 2 | 532.1 | 532.3 |
| References | 3 | 285.6 | 284.7 |

The kit uses Nimbus Roman. The simulated small capitals use 0.07 em of tracking. The short title on page three measures 158.9 pt in Typst and 159.1 pt in pdfLaTeX. Long running titles are shortened to fit. The anonymous copyright line omits the trailing period after the year. Citation links are blue, but link boundaries and line wrapping can differ. Tables retain their caption above the body. First-level math subscripts measure 7.64 pt in Typst and 7.97 pt in pdfLaTeX. The first display sits about 6 pt higher in Typst. Both versions keep it on page one.

The volume and editors follow [PMLR volume 336](https://proceedings.mlr.press/v336/). The page range is local to the draft. Keep `references.csl` beside `lib.typ` and check special entries against plainnat when preparing publication files.

[Side-by-side PDF](../comparison/colt.pdf) · [LaTeX test source](../comparison/tex/colt.tex) · [Measurements](../comparison/README.md)
