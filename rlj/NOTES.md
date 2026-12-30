# Reinforcement Learning Journal / Conference

Based on the [RLJ authors guide](https://rlj.org/authors-guide) and [style files](https://rlj.org/authors-guide/style-files), version 2026.8.11 of [the rolling template](https://rlj.org/RLJ_Submission_Template.zip). This is the journal associated with [RLC](https://rl-conference.cc/). Use the required LaTeX kit for submission.

## Editions

| Mode | Cover | Authors | Manuscript headers and numbering |
| --- | --- | --- | --- |
| `review` (default) | Yes | Anonymous | Alternating review headers, line numbers and page numbers |
| `final` | Yes | Named | RLJ adds headers and pagination at publication |
| `preprint` | No | Named | Running title and centered page number on every page, starting at 1 |

From the template directory, run `typst compile --input mode=preprint main.typ preprint.pdf`. In the web editor, change the `mode` default in `main.typ` to `"preprint"`. If you call `paper.with` directly, set `preprint: true`. Use `running-title` for a short header. It defaults to the paper title. Preprints omit review warnings and line numbers.

In `review` and `final`, the first sheet is a cover with keywords, summary and contextualized contributions. Use `summary` to override the abstract on that sheet. Each entry of `contributions` has a `claim` and `contextualization`. The template stops with a diagnostic if the cover grows beyond its one-page allowance. The manuscript starts on the next sheet with logical page number 1. The panels and the main text use a 5.5 in measure. Math, list spacing, line numbering near figures and citation punctuation can differ from LaTeX.

## Manuscript tools

Keep `#end-main()` after all counted appendices. Local page checks exclude the cover from the main-text count. Put acknowledgments before the bibliography and separate supporting material after it. The `impact` helper supplies an unnumbered heading when needed.

Keep the complete `support/` directory when copying a standalone template. See the [writing guide](../AUTHORING.md) for shared author records, pseudocode, listings, panels and local checks.

## Figures and spacing

A plain `#figure` stays in the text. Set `placement: top` or
`placement: bottom` to let Typst float it. Use `gap` to override the
caption gap on one figure. In-flow figures and tables use 12 TeX points
of surrounding space. Explicit floats use 20 TeX points of clearance.
Table cells have 6 TeX points of horizontal padding on each side.

The template follows `rlj.sty` and the instructions in its `main.tex`.
Figure captions appear below the artwork and table titles above the table.
The kit loads `subcaption`, which gives a 10 TeX point skip and a 12 TeX
point caption line. Short captions are centered and longer ones justified.
The body uses 10 TeX point display skips. Lists keep their markers at the
left margin. The kit combines 6 TeX points of paragraph separation with
−2 TeX points between items, giving an extra 4 TeX points between short
items. Review line numbers skip images and tables.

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

After the bibliography, uncomment both `#show: supplementary` and
`#include "supplementary.typ"` in `main.typ`. The supplementary rule starts a new
page with the title, review notice and horizontal line. It preserves the counters.
The supplied `supplementary.typ` starts lettered headings at A when there
are no earlier appendices, or continues at C after appendices A and B.
Use the show rule alone for ordinary continuing sections.

## Automatic font selection

The `paper` show rule selects fonts in the following order. Each list ends with a built-in face.

- Body uses Nimbus Roman → TeX Gyre Termes → Times New Roman → Liberation Serif → Libertinus Serif.
- Sans serif uses Nimbus Sans → TeX Gyre Heros → Arial → Liberation Sans → DejaVu Sans Mono.
- Monospace uses TeX Gyre Cursor → Courier New → DejaVu Sans Mono.
- Math uses Latin Modern Math → New Computer Modern Math.

Inline code uses the surrounding point size. Equation numbers use the body face. In the TeX Live build the review line numbers use regular TeX Gyre Heros at 8.97 pt.

Typst 0.15 bundles DejaVu Sans Mono as its only sans-serif family. Use TeX Gyre Heros for line numbers closer to the LaTeX sample.

No fonts are downloaded. Use `typst fonts` to check available families and `--font-path` to expose an additional directory. In the web app, use fonts available to the project. Typst may report `unknown font family` for a missing candidate even when an earlier font is used. To restrict the template to bundled faces, compile with `--input fonts=builtin`.

## Historical LaTeX comparison

The measurements and linked comparison PDF predate the changes to figure
placement and spacing. New drafts can have different page and line breaks.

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
