# AAMAS 2027 · Research Paper Track

**LaTeX is mandatory for this submission.** Use this Typst version to draft
or compare layouts. Submit with the [official AAMAS 2027 archive](https://warwick.ac.uk/fac/sci/dcs/aamas2027/aamas_2027_template.zip)
and follow the [submission instructions](https://warwick.ac.uk/fac/sci/dcs/aamas2027/guidelines-and-policies/instructions/).
The main track allows eight pages plus bibliographic references.

The reference is the supplied `AAMAS_2027_sample.pdf` and the custom
`aamas.cls` in `sigconf,anonymous` mode. There are no red rulers or page
numbers. The track and Hanoi conference information appear on every page.
For the one-line example title, the first title baseline is at 95.6 pt
and the abstract heading is at 151.3 pt. Both text columns are
240.25 pt wide with a 23.91 pt gap on US Letter paper.

Run `typst compile main.typ` from this folder. Replace `paper-id` with
the OpenReview number and set `track` if needed. To examine author names,
affiliations, optional `location` values and emails, run
`typst compile --input mode=final main.typ final.pdf`. The common
`running-title` argument is unused in the AAMAS header.

The IFAAMAS proceedings line is included. The official CC BY badge,
copyright and license text are omitted from the draft. An optional
`rights` content block reserves space for a notice. Keep the official
copyright block unchanged in the required LaTeX source.

The standalone example uses the bundled Libertinus Serif. To match the ACM
text and display fonts more closely with a TeX Live installation, run

```sh
typst compile --input acm-fonts=tex \
  --font-path "$(dirname "$(kpsewhich LinBiolinum_RB.otf)")" main.typ acm.pdf
```

## Native LaTeX differences

The same two-page review manuscript was compiled with the 2027 `aamas.cls` in `sigconf,anonymous` mode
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

Typst uses 6.97 pt references on a 7.97 pt baseline. Equation fonts,
line breaks and third-level headings can still differ. On a short final
page with an empty right column and a heading near the top, the template
tries to balance the columns automatically. For complex floats
or manual breaks, set
`balance: false` in `paper.with` and use `#colbreak()` where needed.

[Side-by-side PDF](../comparison/aamas.pdf) · [LaTeX test source](../comparison/tex/aamas.tex) · [Measurements](../comparison/README.md)
