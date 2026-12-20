# ICAPS 2027

The [ICAPS-27 call for papers](https://icaps27.icaps-conference.org/calls/cfp/) directs both tracks to use the [AAAI-27 author kit](https://aaai.org/authorkit27/). This folder therefore uses the same Typst layout and citation style as the AAAI folder. It can be copied independently.

## Drafting

- Run `typst compile main.typ` for a double-blind draft or `typst compile --input mode=final main.typ final.pdf` for a named preview. Check acknowledgments, links and supplemental files for identifying details.
- ICAPS allows eight content pages for long papers and four for short papers. The reference pages can include an optional ethical impact statement. The AAAI reproducibility checklist is optional for ICAPS. Upload supplementary appendices separately.
- Import `run-in` from `lib.typ` to write a third-level heading in the same paragraph, for example `#run-in[Search.][We expand …]`.
- The notice at the foot of column one uses preview wording. Set `notice: [Your approved wording]` to replace it or `notice: none` for a preprint. Body footnotes may appear below it.

The sample rights line illustrates the default kit layout. Confirm the rights holder and license with the proceedings team before release. If a different license applies, supply its authorized wording through `notice`.

## Layout checks

The 2027 kit places the first baselines of the review title and abstract heading at 108.9 and 226.0 PDF points. The example matches both on US Letter with Times New Roman. The body uses 10 TeX points on 11-point lines in two 3.3125-inch columns.

Keep `references.csl` with the sample. Citation details, line breaks, math and float placement can differ from the official kit. Use the requested official source format for submission.
