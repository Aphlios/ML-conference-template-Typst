# Reinforcement Learning Journal / Conference

Based on the [RLJ authors guide](https://rlj.org/authors-guide) and [style files](https://rlj.org/authors-guide/style-files), version 2026.8.11 of [the rolling template](https://rlj.org/RLJ_Submission_Template.zip). This is the journal associated with [RLC](https://rl-conference.cc/). Use the required LaTeX kit for submission.

The first sheet is a cover with keywords, summary and contextualized contributions. Use `summary` to override the abstract on that sheet. Each entry of `contributions` has a `claim` and `contextualization`. The template stops with a diagnostic if the cover grows beyond its one-page allowance. Shorten the text before continuing.

In review, the manuscript starts on the next sheet with logical page number 1, alternating running heads and line numbers. Named mode removes the headers, rules, visible pagination and line numbers, leaving pagination to RLJ. The title baselines in the review reference are 84.8 pt on the cover and 101.6 pt on the first manuscript page. The two panels and the main text use the 5.5 in measure. Math, list spacing, line numbering near figures and citation punctuation can differ from LaTeX.

## Appendices

Place the appendices before the bibliography. RLJ counts these pages towards
the main text limit. Put supplementary material after the bibliography.

```typst
#show: appendix
= Proofs <app:proofs>
== First lemma
= Experiments

// Keep your bibliography here.

#show: supplementary
We report the parameters used in each run.
```

The headings use A, A.1 and B. Cite the first with `@app:proofs` for “Appendix A”.
For one unnumbered appendix, use `#heading(numbering: none)[Appendix]` instead.

The supplement starts a new page with the RLJ title, peer review notice and rule. Page, line
and section numbers continue. Either rule can also wrap a block of content,
for example `#supplementary[Additional results.]`.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code uses the surrounding point size. Equation numbers use the body face. In the TeX Live build the review line numbers use regular TeX Gyre Heros at 8.97 pt.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Native LaTeX differences

The comparison includes the cover. The first text page is physical sheet 2. The comparison manuscript ends at line 70 in both versions. The Typst panels use local block styling and the equation sits about six points higher in this example. The bibliography uses full names and an uppercase DOI label. Check the cover height and reference wrapping after changing fonts or contributions.

The table gives baseline positions for *Memory Limits in Delayed Prediction* in PDF points from the top of each sheet.

| Baseline | Sheet | LaTeX | Typst |
| --- | ---: | ---: | ---: |
| Title | 2 | 101.60 | 101.61 |
| Abstract text | 2 | 221.47 | 221.54 |
| First body line | 2 | 348.51 | 348.58 |
| Table heading row | 3 | 229.41 | 229.35 |
| First bar label | 3 | 431.24 | 429.61 |
| References | 4 | 172.34 | 172.70 |

[Side-by-side PDF](../comparison/rlj.pdf) · [LaTeX test source](../comparison/tex/rlj.tex) · [Measurements](../comparison/README.md)
