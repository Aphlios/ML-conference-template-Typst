# KDD 2027 · Research Track

The [2027 call](https://kdd2027.kdd.org/research-track-call-for-papers/) recommends
`sigconf,anonymous,review`. The review PDF has two columns, an anonymous byline,
page numbers and continuous red rulers with 58 marks per side. The template
accepts the common `paper-id` argument but omits it from this layout. The
Research Track permits eight main pages, followed by references and an
optional appendix. The camera-ready limits differ. Other KDD tracks may
require visible author names.

The layout was measured against a review PDF compiled with
[acmart 2.22](https://ctan.org/pkg/acmart). It uses US Letter, 53.8 pt
side margins, a 23.91 pt gutter and 8.97 pt text on a 10.96 pt baseline.
The title, anonymous byline and abstract heading start on baselines
95.6, 119.6 and 140.0 pt from the top for a one-line title.

Run `typst compile main.typ` or `typst compile --input mode=final main.typ final.pdf`
inside this folder. The final preview prints each author's name, affiliation,
optional `location` and email. Set `running-title` for long titles. Optional
`paper.with` fields include `concepts` for CCS content, `rights` for an assigned
notice and `doi` for a bare DOI. Set `print-reference: false` to hide the ACM
reference block during drafting.

This unofficial preview omits unassigned publication identifiers and legal
notices. Check the current call and use the publisher's production sources
when required. Typst leaves the last columns unbalanced. Its math fonts,
line breaks and third-level headings can differ from LaTeX.

The standalone example uses the bundled Libertinus Serif. To match the ACM
text and display fonts more closely with a TeX Live installation, run

```sh
typst compile --input acm-fonts=tex \
  --font-path "$(dirname "$(kpsewhich LinBiolinum_RB.otf)")" main.typ acm.pdf
```
