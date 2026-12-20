# AAMAS 2027 · Research Paper Track

**LaTeX is mandatory for this submission.** Use this Typst version to draft
or compare layouts. Submit with the [official AAMAS 2027 archive](https://warwick.ac.uk/fac/sci/dcs/aamas2027/aamas_2027_template.zip)
and follow the [submission instructions](https://warwick.ac.uk/fac/sci/dcs/aamas2027/guidelines-and-policies/instructions/).
The main track allows eight pages plus bibliographic references.

The reference is the supplied `AAMAS_2027_sample.pdf` and the custom
`aamas.cls` in `sigconf,anonymous` mode. There are no red rulers or page
numbers. The track and Hanoi conference information appear on every page.
For a two-line title, the template places the first title baseline at
95.6 pt and the abstract heading near 174 pt. Both text columns are
240.25 pt wide with a 23.91 pt gap on US Letter paper.

Run `typst compile main.typ` from this folder. Replace `paper-id` with
the OpenReview number and set `track` if needed. To examine author names,
affiliations, optional `location` values and emails, run
`typst compile --input mode=final main.typ final.pdf`. The common
`running-title` argument is unused in the AAMAS header.

The IFAAMAS proceedings line is included. The official CC BY badge,
copyright and license text are omitted from the draft. An optional
`rights` content block reserves space for a notice. Keep the official
copyright block unchanged in the required LaTeX source. Typst leaves
the last columns unbalanced. Math fonts, line breaks and third-level
headings can differ from LaTeX.

The standalone example uses the bundled Libertinus Serif. To match the ACM
text and display fonts more closely with a TeX Live installation, run

```sh
typst compile --input acm-fonts=tex \
  --font-path "$(dirname "$(kpsewhich LinBiolinum_RB.otf)")" main.typ acm.pdf
```
