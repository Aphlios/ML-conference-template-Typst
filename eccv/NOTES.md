# ECCV 2026

Based on the [ECCV submission policies](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) and the [official paper template](https://github.com/paolo-favaro/paper-template), including its LNCS class, review stylesheet and sample PDF.

Run `typst compile main.typ` for the review draft. Change `paper-id`, supply keywords, and keep the rest of the manuscript anonymous. Run `typst compile --input mode=final main.typ final.pdf` for an author proof.

- The review page is cropped to **146 × 217 mm**. Both blue rulers are tied to the same line counter. The first page has no running head. Later pages alternate the position of the submission ID and page number.
- The author proof uses the US Letter output of the supplied LNCS class in TeX Live 2024. Both modes preserve the 122 × 193 mm text area. Set `running-title` or `running-authors` to shorten long running heads.
- For run-in headings, end a third- or fourth-level heading with a period and put the paragraph directly on the next line, with no blank line.
- Keep `lncs.csl` beside `lib.typ`. It orders references by author and supplies citation keys for page links. By default, page links appear only in review. Override this with `backrefs: true` or `backrefs: false`. Links target the first citation on each continuously numbered page.
- A final author record can include an `orcid` field with a hyphenated iD or a full HTTPS ORCID URL. The template checks the format only. Supply `orcid-icon: image("orcid.svg", width: 7pt)` with a local [official icon](https://info.orcid.org/documentation/integration-guide/orcid-id-display-guidelines/) if desired. Without an icon the link reads “ORCID”. Blind review suppresses both the label and the link.

## Native LaTeX differences

The same review sample occupied three pages in both engines. The title baseline was 44.0 PDF points from the top and the abstract began at 141.7 points in both versions. Typst uses New Computer Modern and Arial. The original uses Computer Modern with different optical sizes. The line counters ended at 86 in Typst and 87 in LaTeX. The two rulers follow paragraph lines, so display equations and the placement of floats can change subsequent numbers.

The local CSL approximates LNCS punctuation and ordering. Check conference proceedings, edited volumes, capitalization and DOI wrapping against the kit. The template does not bundle the ORCID logo. Use the official source format for submission.

[Side-by-side PDF](../comparison/eccv.pdf) · [LaTeX test source](../comparison/tex/eccv.tex) · [Measurements](../comparison/README.md)
