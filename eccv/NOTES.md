# ECCV 2026

Based on the [ECCV submission policies](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) and the [official paper template](https://github.com/paolo-favaro/paper-template), including its LNCS class, review stylesheet and sample PDF.

Run `typst compile main.typ` for the review draft. Change `paper-id`, supply keywords, and keep the rest of the manuscript anonymous. Run `typst compile --input mode=final main.typ final.pdf` for an author proof.

- The review page is cropped to **146 × 217 mm**. Both blue rulers are tied to the same line counter. The first page has no running head. Later pages alternate the position of the submission ID and page number.
- The author proof uses the US Letter output of the supplied LNCS class in TeX Live 2024. Both modes preserve the 122 × 193 mm text area. Set `running-title` or `running-authors` to shorten long running heads.
- For run-in headings, end a third- or fourth-level heading with a period and put the paragraph directly on the next line, with no blank line.
- The one-line-title review example matches the sample PDF's title, byline, paper ID and abstract baselines at 44.0, 78.6, 99.5 and 140.4 PDF points from the top.

The default fonts are New Computer Modern and Arial. This unofficial approximation uses Typst's LNCS bibliography in citation order. Font metrics, float placement and line breaks can vary. It omits citation back-links and ORCID graphics. Use the official source format for submission.
