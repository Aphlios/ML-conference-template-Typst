# IJCAI 2027

Based on the [IJCAI Author’s Kit](https://ijcai.org/authors_kit/) and its [2027 formatting files](https://ijcai.org/sites/default/files/Guidelines/FormattingGuidelines-IJCAI-27.zip). The kit requires a custom PDF information entry, `/TemplateVersion (IJCAI.2027.1)`. **Typst does not emit that entry here.** Use this design for drafting and the conference kit for submission.

Run `typst compile main.typ` for an anonymous draft or `typst compile --input mode=final main.typ final.pdf` for a named proof.

- For a track requiring named review, set `anonymous: false` and leave `review: true` to keep line numbers. In blind review, `paper-id: none` hides the optional submission number. Neither mode sets PDF author or title metadata.
- Keep `ijcai.csl` with the template. It implements author–year citations with square brackets and labels in the bibliography. Bibliography punctuation and line wrapping can differ from the official BibTeX style.
- The fictional sample is for layout testing only. IJCAI requires authors to write the manuscript themselves. Replace the sample and provide your own Use of AI disclosure when required. Follow the [conference policy](https://ijcai.org/generative_ai_policy/) and your track's instructions.
- The template uses Times New Roman and Arial by default. Two 3.375-inch columns are separated by a quarter-inch gutter. The title area grows beyond 2.25 inches if needed. In the single-line-title sample, the title and abstract heading match the compiled kit at 99.9 and 226.0 PDF points from the top.

The template puts both table and figure captions below their content. Use `placement: top` on a figure to float it, adding `scope: "parent"` for a two-column float. Check the resulting page breaks and the placement of any footnotes manually.

## Native LaTeX differences

The matched review example spanned two pages and had 105 numbered lines in both engines. The abstract text began 245.2 PDF points from the top. The reference heading was about 0.4 points higher on page two in Typst. Paragraph line numbers can diverge around equations and floats, and the CSL can differ in author disambiguation and title capitalization. The PDF lacks the kit-specific version entry described above. Only the official template provides the required submission metadata.

[Side-by-side PDF](../comparison/ijcai.pdf) · [LaTeX test source](../comparison/tex/ijcai.tex) · [Measurements](../comparison/README.md)
