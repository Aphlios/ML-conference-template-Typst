# Rebuilding the AAAI, COLT, ICAPS and KR review samples

Use a clean directory for each venue. Copy `front.tex`, `body.tex`, `references.bib` and the relevant entry point from this folder. Add the listed files from the official author kit.

| Venue | Entry point | Official files | Pages |
| --- | --- | --- | ---: |
| [AAAI 2027](https://aaai.org/authorkit27/) | `aaai.tex` | `aaai2027.sty` and `aaai2027.bst` from the October revision | 2 |
| [COLT 2026](https://www.learningtheory.org/colt2026/colt2026-style.zip) | `colt.tex` | `colt2026.cls`, `jmlr.cls` and `jmlrutils.sty` | 3 |
| [ICAPS 2027](https://icaps27.icaps-conference.org/calls/cfp/) | `icaps.tex` | Same AAAI 2027 files as above | 2 |
| [KR 2026](https://kr.org/KR2026/files/KR26_authors_kit.zip) | `kr.tex` | `kr.sty` and `kr.bst` | 2 |

Run these commands from that directory with a full TeX Live installation. Change `venue` to the entry point name without the extension.

```sh
venue=aaai
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
bibtex "$venue"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
```

ICAPS specifies the AAAI kit, so both samples produce the same layout. AAAI, ICAPS and KR define `\SampleTableBelow` to place the caption below the table. KR uses the author field for content areas. COLT retains the official sample’s `12pt` option. Its class loads `size11.clo` and warns that `12pt` is unused.

On TeX Live 2024 the extracted text and 144 dpi renderings of all nine pages matched the original LaTeX comparison PDFs. Other kit or font versions can change line breaks. PDF timestamps can also differ between builds.
