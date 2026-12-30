# AAMAS 2027 · Research Paper Track

**LaTeX is mandatory for this submission.** Use this Typst version to draft
or compare layouts. Submit with the [official AAMAS 2027 archive](https://warwick.ac.uk/fac/sci/dcs/aamas2027/aamas_2027_template.zip)
and follow the [submission instructions](https://warwick.ac.uk/fac/sci/dcs/aamas2027/guidelines-and-policies/instructions/).
The main track allows eight pages plus bibliographic references.

The reference is the supplied `AAMAS_2027_sample.pdf` and the custom
`aamas.cls` in `sigconf,anonymous` mode. There are no red rulers or page
numbers. The track and Hanoi conference information appear on every page.
Both text columns are 240.25 pt wide with a 23.91 pt gap on US Letter paper.

Run `typst compile main.typ` from this folder. Replace `paper-id` with
the OpenReview number and set `track` if needed. To examine author names,
affiliations, optional `location` values and emails, run
`typst compile --input mode=final main.typ final.pdf`. The common
`running-title` argument is unused in the AAMAS header.

The IFAAMAS proceedings line is included. The official CC BY badge,
copyright and license text are omitted from the draft. An optional
`rights` content block reserves space for a notice. Keep the official
copyright block unchanged in the required LaTeX source.

## Manuscript tools

For a separate anonymous appendix, edit `supplementary.typ` and compile `main.typ` with `--input mode=supplement`. Keep the submission ID current. Use `rights` for an assigned publication notice in the named proof. The local `acm.csl` uses numeric references.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

The layout follows the 2027 kit’s `aamas.cls` (v2.19) and its `amsart` base.
A plain `#figure` stays in the text. Add `placement: top` for a column
float or `placement: top, scope: "parent"` for a two-column float.
Typst chooses the column and page. The default in-text separation and
caption gap are 12 TeX points. Float clearance is 15 TeX points. Override
`gap` on an individual figure to change the space next to its caption.

Captions use bold type and a colon after the number.
Table captions go above the table and figure captions below the artwork.
Short captions are centered and longer captions are justified. Tables use
5 TeX points of horizontal cell padding. List markers have a 4 TeX point
gap. Display math uses the regular `amsart` medium skip plus the body leading.

The last page fills in reading order. The legacy `balance` argument is
accepted for compatibility and has no effect. Use `#colbreak()` for a
deliberate column break.

## Appendices

Keep the extra pages of the main submission for references. For a technical appendix, prepare a separate anonymous document and include it in the supplementary archive.

```typst
#show: appendix
= Proofs <app:proofs>
== Lemmas
= Additional experiments
```

Sections and subsections use `A` and `A.1`. Third-level headings such as `=== Case analysis` use `A.1.1`. Text on the next source line shares the heading line in the PDF. Leave a blank line to start a separate paragraph. Cite the first section with `@app:proofs` for “Appendix A”.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Linux Libertine O → Libertinus Serif.
- Display uses Linux Biolinum O → Libertinus Sans → Libertinus Serif.
- Monospace uses Inconsolatazi4 → Inconsolata → DejaVu Sans Mono.
- Math uses Libertinus Math → New Computer Modern Math.

Inline code uses the surrounding point size. The default equation tag uses the body face and appears as `(1)`. A cross-reference such as `@score` prints “Equation 1” in English.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

These measurements and the linked PDF predate the switch to native column
flow and class-based spacing. Layouts compiled today can differ.

The two-page review draft of *Memory Limits in Delayed Prediction* was compiled with the 2027 `aamas.cls` in `sigconf,anonymous` mode
and with Typst 0.15.1 using the TeX fonts above. Values are text
baselines in PDF points from the top of the respective page.

| Landmark | Page | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 95.6 | 95.6 |
| Abstract heading | 1 | 151.3 | 151.3 |
| Introduction | 1 | 351.5 | 351.5 |
| Table heading row | 1 | 421.7 | 421.7 |
| Conclusion | 2 | 147.7 | 148.3 |
| References | 2 | 226.4 | 227.6 |

Table rows are 11.0 pt apart in both samples. The publisher's license block occupies more
space on page one. The final text baselines of the two columns differ
by 2.2 pt in Typst and 0.3 pt in LaTeX.

Typst uses 6.97 pt references on a 7.97 pt baseline. The pdfLaTeX kit uses
Libertine with newtx math. In the TeX Live comparison, Typst uses Libertinus
Math and sets first-level subscripts at 7.18 pt versus 7.27 pt in pdfLaTeX.
Line breaks and third-level headings can still differ.

[Side-by-side PDF](../comparison/aamas.pdf) · [LaTeX test source](../comparison/tex/aamas.tex) · [Measurements](../comparison/README.md)
