# Rebuild the ACM and AAMAS review comparisons

Use a separate scratch directory per venue. Copy its entry file
(`kdd.tex`, `www.tex`, `siggraph.tex` or `aamas.tex`) and the four shared
files `acm-paper.tex`, `front.tex`, `body.tex` and `references.bib`.

- **KDD, WWW and SIGGRAPH** use [acmart 2.22](https://ctan.org/pkg/acmart).
  Add `acmart.cls` and `ACM-Reference-Format.bst` from that release.
  If the archive contains only the class sources, run `latex acmart.ins`
  in the unpacked archive. SIGGRAPH uses author–year citations. Its
  December setting freezes the original build month for comparison.
- **AAMAS** uses the [2027 author kit](https://warwick.ac.uk/fac/sci/dcs/aamas2027/aamas_2027_template.zip).
  Add its own `aamas.cls`, `ACM-Reference-Format.bst`, `by.pdf` and
  `AAMAS_2027_sample.tex`. Run the following command in the scratch
  directory to extract the original anonymous preamble and rights block.

```sh
sed '/^\\acmSubmissionID{/,$d' AAMAS_2027_sample.tex > acm-aamas-preamble.tex
```

Set `venue` to the entry filename without its extension. The comparison
used pdfLaTeX and BibTeX from TeX Live 2024 with the local classes above.

```sh
venue=kdd
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
bibtex "$venue"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
```

Each example produced two pages. The classes warn about the bar chart's
missing description. AAMAS also reported a 2.099 pt overfull vertical
box. Different fonts or package versions can move line and column breaks.
These fixtures use fictional authors and omit unassigned identifiers.
Use the publisher's own sources and assigned metadata for production.
