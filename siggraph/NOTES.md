# SIGGRAPH 2027 · Technical Papers

Use this Typst layout for drafting. The [author instructions](https://www.siggraph.org/preparing-your-content/author-instructions/)
specify LaTeX for Technical Papers. Follow the [2027 call](https://s2027.siggraph.org/program/technical-papers/)
and its required `acmart` version for submission. One review process covers
both publication paths. Only submissions up to nine pages excluding
references are eligible for the Conference Paper outcome.

The template follows `acmtog,anonymous,review` as measured in
[acmart 2.22](https://ctan.org/pkg/acmart). It uses a left-aligned title,
uppercase authors, an uncaptioned abstract, 51.8 pt side margins, 23.91 pt
column gap and 57 red ruler marks on each side. The first ruler mark sits
at 87.1 pt from the top on every sheet. The one-line title baseline
is at 90.5 pt. The anonymous author and ID lines sit at 114.6 and 128.5 pt.

Run `typst compile main.typ` here. Replace `paper-id` with the assigned ID.
The footer repeats it with the page number on every review page. Set
`teaser` to a wide figure, `concepts` to CCS content and `running-title` for
a short header. The standalone `siggraph.csl` supplies square-bracket
author–year citations. Check unusual publication types and the year-specific
SIGGRAPH citation guidance manually.

Run `typst compile --input mode=final main.typ final.pdf` to preview names
and affiliations without review marks. The preview follows the journal
layout. Optional `journal`, `doi` and `rights` fields accept publication
details, a bare DOI and a notice. No article number, rights grant or DOI
is assumed. Use the assigned publisher template for production.

## Manuscript tools

Pass CCS entries as `concepts: ((area: [Computing methodologies], topic: [Neural networks], weight: 500),)` or supply preformatted content. The named proof accepts assigned `volume`, `issue`, `article-number`, `publication-date`, `publication-year`, `journal`, `doi` and `rights`. Keep the author–year `siggraph.csl` with the template.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

The layout follows `acmart` 2.22 in `acmtog` mode and its `amsart` base.
A plain `#figure` stays in the text. Add `placement: top` for a column
float or `placement: top, scope: "parent"` for a two-column float.
Typst chooses the column and page. The default in-text separation and
caption gap are 12 TeX points. Float clearance is 15 TeX points. Override
`gap` on an individual figure to change the space next to its caption.

Captions use the smaller sans-serif face and the figure label “Fig.”.
Table captions go above the table and figure captions below the artwork.
Short captions are centered and longer captions are justified. Tables use
5 TeX points of horizontal cell padding. List markers have a 4 TeX point
gap. Display math uses the regular `amsart` medium skip plus the body leading.

The last page fills in reading order. The legacy `balance` argument is
accepted for compatibility and has no effect. Use `#colbreak()` for a
deliberate column break.

## Appendices

To remain eligible for the Conference Paper track, keep appendices out of the main PDF. Set the same submission ID in `supplementary.typ` and compile it separately for an anonymous supplement.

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

The two-page review draft of *Memory Limits in Delayed Prediction* was compiled with acmart 2.22 in `acmtog,anonymous,review` mode
and with Typst 0.15.1 using the TeX fonts above. Values are text
baselines in PDF points from the top of the respective page.

| Landmark | Page | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 90.5 | 90.5 |
| Abstract first line | 1 | 142.4 | 142.4 |
| Introduction | 1 | 287.1 | 287.1 |
| Table heading row | 1 | 302.3 | 302.3 |
| Conclusion | 2 | 88.7 | 89.2 |
| References | 2 | 166.4 | 167.8 |

The Introduction occupies one extra line in Typst. Table rows are 11.0 pt apart in both samples. The review footer repeats the paper ID in place of provisional
journal metadata. The final text baselines of the two columns differ
by 19.9 pt in Typst and 17.7 pt in LaTeX.

Typst uses 6.97 pt references on a 7.97 pt baseline. The pdfLaTeX kit uses
Libertine with newtx math. In the TeX Live comparison, Typst uses Libertinus
Math and sets first-level subscripts at 7.18 pt versus 7.27 pt in pdfLaTeX.
Line breaks and third-level headings can still differ.

[Side-by-side PDF](../comparison/siggraph.pdf) · [LaTeX test source](../comparison/tex/siggraph.tex) · [Measurements](../comparison/README.md)
