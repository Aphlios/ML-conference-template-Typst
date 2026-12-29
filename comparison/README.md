# Native LaTeX and Typst on the same manuscript

[中文说明](README.zh-CN.md) · [Templates](../README.md) · [Raw coordinates](measurements.csv) · [LaTeX build instructions](tex/README.md)

**Historical comparison.** The PDFs and measurements linked in the tables predate the change to native spacing. The current templates allow natural page breaks. Run `python3 scripts/check_layout.py` to verify current figure spacing and placement.

The [current side-by-side PDF](../previews/LaTeX-Typst-18.pdf) uses the archived LaTeX panels and newly rendered Typst pages. The 18 examples take 44 pages in LaTeX and 45 in Typst. The ECCV references extend to a fourth page. The other 17 page counts match.

These comparisons keep the original manuscript *Memory Limits in Delayed Prediction*. The [preview gallery](../previews/README.md) now shows *When Attention Sees Double*. The measurements below apply only to the original manuscript.

Select a venue to inspect each page. The left side shows pdfLaTeX with the venue style and the right side shows Typst at the same physical scale. **All 18 review examples match their LaTeX page counts, totaling 44 pages.** The mean absolute offset of the first line of body text fell from 11.00 to 0.07 PDF points. The references heading has a mean absolute offset of 1.55 points and a maximum of 5.30 points.

[Font names and title widths](typography.csv) come from the same 18 pairs. With TeX Live fonts, every title width differs by less than 0.42% from its LaTeX counterpart on this manuscript. The test permits a 1% relative difference in this single-line title. It also checks position and page count independently.

## Render the same manuscript with current templates

Build the [LaTeX sources](tex/README.md) into `build/native/`. From the project root, run the following commands with Python 3.10+, PyMuPDF, Typst 0.15.1 and TeX Live on your path.

```sh
python3 comparison/render.py --out build/typst
python3 scripts/compare.py build/native --typst build/typst --out build/comparison
```

The optional `--check` flag enforces the historical page counts and coordinate tolerances. Omit it for the current templates.

The [Typst entry point](typst/main.typ) combines each current `lib.typ` with the [preserved manuscript](typst/paper.typ) and the [bibliography shared with LaTeX](tex/references.bib). This works in an extracted project archive without Git. The commands leave the gallery, tracked pairs and measurements unchanged. Open `build/typst/<venue>-review.pdf` to test links and `build/comparison/<venue>.pdf` to compare page layouts.

## Baseline positions

Each pair gives **LaTeX / Typst** in PDF points from the top of the corresponding sheet. One inch equals 72 points. The body error column compares the absolute offsets for the [previous version](https://github.com/Aphlios/ML-conference-template-Typst/tree/fd324a4) and the current layouts. Abstract and body measurements use the first prose line. References uses the heading. The CSV includes the table and chart measurements.

| Paired PDF | Pages | Title | Abstract | Body | Body error, old → new | References |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [NeurIPS](neurips.pdf) | 3 | 113.05 / 113.01 | 266.40 / 266.35 | 388.57 / 388.49 | 1.77 → 0.08 | 119.42 / 117.84 |
| [ICML](icml.pdf) | 2 | 100.92 / 100.93 | 229.04 / 229.06 | 431.05 / 431.11 | 50.43 → 0.07 | 220.72 / 217.41 |
| [ICLR](iclr.pdf) | 3 | 93.31 / 93.31 | 202.02 / 202.04 | 329.53 / 329.53 | 7.69 → 0.01 | 208.69 / 207.64 |
| [AAAI](aaai.pdf) | 2 | 108.88 / 108.88 | 242.16 / 242.17 | 361.97 / 361.87 | 4.13 → 0.10 | 505.10 / 502.56 |
| [ICAPS](icaps.pdf) | 2 | 108.88 / 108.88 | 242.16 / 242.17 | 361.97 / 361.87 | 4.13 → 0.10 | 505.10 / 502.56 |
| [IJCAI](ijcai.pdf) | 2 | 99.88 / 99.89 | 245.18 / 245.19 | 402.13 / 402.12 | 4.93 → 0.01 | 552.92 / 552.18 |
| [AAMAS](aamas.pdf) | 2 | 95.63 / 95.60 | 165.02 / 164.96 | 365.20 / 365.15 | 6.65 → 0.05 | 226.40 / 227.64 |
| [KR](kr.pdf) | 2 | 99.88 / 99.88 | 242.84 / 242.80 | 363.85 / 363.92 | 2.25 → 0.07 | 481.19 / 481.16 |
| [COLT](colt.pdf) | 3 | 101.82 / 101.82 | 201.95 / 201.95 | 326.36 / 326.43 | 27.09 → 0.08 | 285.63 / 284.69 |
| [CVPR](cvpr.pdf) | 2 | 116.93 / 116.89 | 221.25 / 221.24 | 377.70 / 377.68 | 11.52 → 0.01 | 637.70 / 643.00 |
| [ICCV](iccv.pdf) | 2 | 116.93 / 116.89 | 248.73 / 248.72 | 399.53 / 399.61 | 4.46 → 0.08 | 658.85 / 657.20 |
| [ECCV](eccv.pdf) | 3 | 43.98 / 44.01 | 141.67 / 141.67 | 299.56 / 299.56 | 2.25 → 0.00 | 447.01 / 447.30 |
| [KDD](kdd.pdf) | 2 | 95.62 / 95.60 | 153.69 / 153.71 | 349.77 / 349.61 | 5.18 → 0.16 | 204.48 / 205.72 |
| [WWW](www.pdf) | 2 | 95.62 / 95.60 | 153.69 / 153.71 | 349.77 / 349.61 | 5.18 → 0.16 | 204.48 / 205.72 |
| [SIGGRAPH](siggraph.pdf) | 2 | 90.51 / 90.50 | 142.41 / 142.38 | 300.83 / 300.73 | 4.37 → 0.10 | 166.38 / 167.76 |
| [JMLR](jmlr.pdf) | 3 | 112.78 / 112.76 | 279.21 / 279.18 | 413.19 / 413.24 | 48.32 → 0.05 | 487.31 / 487.93 |
| [RLJ](rlj.pdf) | 4 | 101.60 / 101.61 | 221.47 / 221.54 | 348.51 / 348.58 | 7.53 → 0.07 | 172.34 / 172.70 |
| [TMLR](tmlr.pdf) | 3 | 93.82 / 93.81 | 215.34 / 215.29 | 337.17 / 337.13 | 0.09 → 0.05 | 91.82 / 90.03 |

## What to check in each template

| Venue notes | Changes and remaining differences |
| --- | --- |
| [NeurIPS](../neurips/NOTES.md) | The equation stays on page one. Both versions end at line 70. Fractions and DOI breaks differ. Both test files omit the required checklist. |
| [ICML](../icml/NOTES.md) | The affiliation rule aligns. Large gaps trigger compact abstract spacing. Multiple footnotes can stack differently. |
| [ICLR](../iclr/NOTES.md) | Small caps now include letter spacing and kerning. Sentence spaces and wrapping can differ. |
| [AAAI](../aaai/NOTES.md) | The chart caption is 7.3 points lower. The submission notice is paraphrased and may precede regular footnotes. |
| [ICAPS](../icaps/NOTES.md) | Uses the AAAI kit. The chart caption is 7.3 points lower. Generated citation links may persist. |
| [IJCAI](../ijcai/NOTES.md) | Both end at line 105. The layout fixtures omit the publisher's required TemplateVersion field. |
| [AAMAS](../aamas/NOTES.md) | Short final columns balance. The rights block differs and complex floats can require a manual break. |
| [KR](../kr/NOTES.md) | The chart caption is 7.3 points lower. Content areas replace authors. The publisher PDF tag is absent. |
| [COLT](../colt/NOTES.md) | Theorem and proof styles are provided. Small caps are simulated. The anonymous copyright year omits the trailing period. |
| [CVPR](../cvpr/NOTES.md) | Review lines end at 101 vs 103. References start 5.30 points lower. Citation page links are available. |
| [ICCV](../iccv/NOTES.md) | The chart follows subsection 3.1. Review lines end at 99 vs 100 in the 2025 kit. |
| [ECCV](../eccv/NOTES.md) | The review paper shrank from four pages to three. Lines end at 86 vs 87. The ORCID icon is optional and external. |
| [KDD](../kdd/NOTES.md) | The last page balances. Unassigned publication fields are omitted. References print full DOI URLs. |
| [WWW](../www/NOTES.md) | Uses sigconf. References now begin in the right column. Complex floats may require a manual break. |
| [SIGGRAPH](../siggraph/NOTES.md) | The review footer shows the paper ID. The introduction takes one extra line. Unassigned journal fields are left out. |
| [JMLR](../jmlr/NOTES.md) | The title uses the 12-point optical design. The editor line is hidden in anonymous mode. Unconfirmed publication and license fields are omitted. |
| [RLJ](../rlj/NOTES.md) | Includes a cover. Both manuscripts end at line 70. Panel spacing and the equation position differ. |
| [TMLR](../tmlr/NOTES.md) | The title baseline is within 0.01 points. Bundled fonts may change breaks around equations. |

## Scope

- The two versions use the same abstract, prose, plotted values and references. Charts are drawn independently. Inline fractions, footnotes, declarations and publisher fields can differ. The paired sheets preserve the page artwork.
- The comparison uses TeX Live 2024 with the styles linked in the venue notes, and Typst 0.15.1 with [fonts from TeX Live](../README.md). RLJ includes the cover and measures the title on physical sheet 2. JMLR retains names. The checks also compare page numbers and horizontal positions to detect column switches. Differences are rounded after calculation.
- These coordinates are regression checks for this manuscript. Other text, fonts, long equations, spanning floats, bibliography types and last-page content can change pagination. Named previews received compile and layout checks only. Verify source, font, anonymity, checklist and PDF metadata requirements before submission.
