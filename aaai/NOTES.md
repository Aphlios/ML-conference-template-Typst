# AAAI 2027

The [AAAI-27 submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) link to the [2027 author kit](https://aaai.org/authorkit27/). This Typst layout follows the October revision of `aaai2027.sty`. The [publication instructions](https://aaai.org/conference/aaai/aaai-27/paper-publication-and-conference-attendance/) require LaTeX or Word sources for accepted papers. Prepare the official submission with the required kit.

## Drafting

- Run `typst compile main.typ` for an anonymous draft. Use `typst compile --input mode=final main.typ final.pdf` to inspect attribution. Author names are omitted from review PDF metadata. Check the manuscript, links and supplements separately.
- The technical track allows seven content pages and up to two additional pages for references. Complete the official reproducibility checklist separately.
- Use `#import "lib.typ": run-in` and `#run-in[Training.][We optimize …]` for an inline third-level heading. Ordinary `===` headings start their own line.
- The first-column notice is a preview. Set `notice: [Your approved wording]` or `notice: none` for a preprint. The review text is paraphrased. A body footnote may appear below it in Typst.

The sample rights line illustrates the default kit layout. Confirm the rights holder and license with the proceedings team before release. If a different license applies, supply its authorized wording through `notice`.

## Layout checks

The kit uses US Letter, two 3.3125-inch columns, a 0.375-inch gutter and a 2.25-inch minimum title area. On a one-line review title the reference PDF places the title, anonymous byline and abstract heading at 108.9, 143.0 and 226.0 PDF points from the top. The supplied draft matches these baselines to within 0.1 point with Times New Roman.

Use `font: "TeX Gyre Termes"` if installed. Line breaking, math, floats and references can differ from pdfLaTeX. Keep `references.csl` beside the example for its author–year style. This compact CSL covers the common entry types and does not implement every BibTeX rule.
