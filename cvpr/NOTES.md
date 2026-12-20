# CVPR 2027

Based on the [2027 author guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) and the [official 2027 LaTeX kit](https://media.eventhosts.cc/Conferences/CVPR2027/author-kit-CVPR2027-v1-latex.zip). The [CVF changelog](https://github.com/cvpr-org/author-kit) explains the removal of paper IDs.

Use `typst compile main.typ` for the anonymous draft or `typst compile --input mode=final main.typ final.pdf` for an author proof. Keep `cvf.csl` with `lib.typ`. Set `serif`, `sans` and `mono` to change the default Times New Roman, Arial and Courier New families.

- The review PDF has blue corner labels, a confidentiality notice, line numbers and centered page numbers. **No paper ID is printed**, even if you set `paper-id`. The author proof drops the review marks.
- Replace the example LLM Usage Statement with your own disclosure before the references. The review guidelines require this section even when there was no use. Follow the conference instructions on acknowledgments for the final paper.
- For the reference check, the official kit was compiled locally. In the one-line-title review sample, the title, anonymous byline and abstract heading baselines were 116.9, 154.8 and 195.8 PDF points from the top in both versions. The type area is 6.875 × 8.875 inches, with a 0.3125-inch gutter.

This is an unofficial drafting aid. The conference requires its own submission template. Typst line breaks and float placement differ, and the local numeric citation style approximates the kit's alphabetized full-name bibliography without page back-links.
