# The Web Conference 2027 · Research Track

The [WWW 2027 research call](https://www2027.thewebconf.org/research-track-papers/)
specifies two columns and recommends `sigconf,anonymous,review`. Review
uses an anonymous byline, page numbers and continuous red rulers with 58
marks per side. The common `paper-id` argument is unused here. A long
submission allows eight pages of main text and twelve pages overall.
A short submission allows four pages including references and any appendix.
Explain relevance to the Web and the selected track on page one.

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
when required.

The standalone example uses the bundled Libertinus Serif. To match the ACM
text and display fonts more closely with a TeX Live installation, run

```sh
typst compile --input acm-fonts=tex \
  --font-path "$(dirname "$(kpsewhich LinBiolinum_RB.otf)")" main.typ acm.pdf
```

## Native LaTeX differences

The same two-page review manuscript was compiled with acmart 2.22 in `sigconf,anonymous,review` mode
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

Typst uses 6.97 pt references on a 7.97 pt baseline. Equation fonts,
line breaks and third-level headings can still differ. On a short final
page with an empty right column and a heading near the top, the template
tries to balance the columns automatically. For complex floats
or manual breaks, set
`balance: false` in `paper.with` and use `#colbreak()` where needed.

[Side-by-side PDF](../comparison/www.pdf) · [LaTeX test source](../comparison/tex/www.tex) · [Measurements](../comparison/README.md)
