# The Web Conference 2027 · Research Track

The [WWW 2027 research call](https://www2027.thewebconf.org/research-track-papers/)
specifies two columns and recommends `sigconf,anonymous,review`. Review
uses an anonymous byline, page numbers and continuous red rulers with 58
marks per side. A long submission allows eight pages of main text and
twelve pages overall.
A short submission allows four pages including references and any appendix.
Explain relevance to the Web and the selected track on page one.

The layout was measured against a review PDF compiled with
[acmart 2.22](https://ctan.org/pkg/acmart). It uses US Letter, 53.8 pt
side margins, a 23.91 pt gutter and 8.97 pt text on a 10.96 pt baseline.

The submission ID defaults to `none`. If your track requests an ID, set
`paper-id: "R-0042"` in `paper.with` using your assigned value. Like
`\acmSubmissionID`, it appears below the anonymous byline and in even-page
review headers. The author copy omits it.

Run `typst compile main.typ` or `typst compile --input mode=final main.typ final.pdf`
inside this folder. The final preview prints each author's name, affiliation,
optional `location` and email. Set `running-title` for long titles. Optional
`paper.with` fields include `concepts` for CCS content, `rights` for an assigned
notice and `doi` for a bare DOI. Set `print-reference: false` to hide the ACM
reference block during drafting.

This unofficial preview omits unassigned publication identifiers and legal
notices. Check the current call and use the publisher's production sources
when required.

## Manuscript tools

The research-track default is anonymous. If another track explicitly requires names, set `anonymous: false` to retain the review rulers. Pass structured CCS entries with `area`, `topic` and numeric `weight`, or use free-form `concepts`. Supply `conference-info`, `booktitle`, `isbn`, `publication-year`, `doi` and `rights` only when assigned. The local `acm.csl` provides numeric citations.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

The layout follows `acmart` 2.22 in `sigconf` mode and its `amsart` base.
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

Place the optional appendix after the references in the same PDF. It counts toward the total page limit for both short and long papers.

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

The two-page review draft of *Memory Limits in Delayed Prediction* was compiled with acmart 2.22 in `sigconf,anonymous,review` mode
and with Typst 0.15.1 using the TeX fonts above. Values are text
baselines in PDF points from the top of the respective page.

| Landmark | Page | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 1 | 95.6 | 95.6 |
| Abstract heading | 1 | 140.0 | 140.0 |
| Introduction | 1 | 336.1 | 335.9 |
| Table heading row | 1 | 359.0 | 359.1 |
| Conclusion | 2 | 125.8 | 126.4 |
| References | 2 | 204.5 | 205.7 |

The table’s body rows are 11.0 pt apart in both samples. The sample omits the publisher's
rights text, and CSL prints full DOI URLs. The final text baselines of
the two columns differ by 18.3 pt in Typst and 20.4 pt in LaTeX.

Typst uses 6.97 pt references on a 7.97 pt baseline. The pdfLaTeX kit uses
Libertine with newtx math. In the TeX Live comparison, Typst uses Libertinus
Math and sets first-level subscripts at 7.18 pt versus 7.27 pt in pdfLaTeX.
Line breaks and third-level headings can still differ.

[Side-by-side PDF](../comparison/www.pdf) · [LaTeX test source](../comparison/tex/www.tex) · [Measurements](../comparison/README.md)
