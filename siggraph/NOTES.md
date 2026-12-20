# SIGGRAPH 2027 · Technical Papers

Use this Typst layout for drafting. The [author instructions](https://www.siggraph.org/preparing-your-content/author-instructions/)
specify LaTeX for Technical Papers. Follow the [2027 call](https://s2027.siggraph.org/program/technical-papers/)
and its required `acmart` version for submission. One review process covers
both publication paths. Only submissions up to nine pages excluding
references are eligible for the Conference Paper outcome.

The template follows `acmtog,anonymous,review` as measured in
[acmart 2.22](https://ctan.org/pkg/acmart). It uses a left-aligned title,
uppercase authors, an uncaptioned abstract, 51.8 pt side margins, 23.91 pt
column gap and 57 red ruler marks on each side. The one-line title baseline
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

Typst leaves the last columns unbalanced. Math fonts, line breaks and
third-level headings can differ from LaTeX. The standalone example uses
the bundled Libertinus Serif. To match the Linux Libertine and Biolinum
fonts more closely with TeX Live, run

```sh
typst compile --input acm-fonts=tex \
  --font-path "$(dirname "$(kpsewhich LinBiolinum_RB.otf)")" main.typ acm.pdf
```
