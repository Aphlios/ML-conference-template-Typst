# COLT 2026

The [COLT 2026 author instructions](https://www.learningtheory.org/colt2026/cfp.html) link to the [PMLR class and sample](https://www.learningtheory.org/colt2026/colt2026-style.zip). The [2027 call](https://www.learningtheory.org/colt2027/cfp.html) still listed its submission instructions as forthcoming on 20 December 2026. To preview a 2027 draft, pass `year: 2027`. This changes the conference label and omits 2026-specific publication data. Check the 2027 kit when released.

## Drafting

- Run `typst compile main.typ` for double-blind review or `typst compile --input mode=final main.typ final.pdf` for the named preview. Remove any identifying acknowledgments manually from review text.
- Set `running-title` for odd pages. In named mode, `running-authors` and `copyright-authors` override the automatically derived surnames and initials. Set `volume` and `editors` from the proceedings instructions if needed.
- Import `theorem` and `proof` from `lib.typ` for statement numbering and proof-end marks.

```typst
#import "lib.typ": theorem, proof
#theorem(kind: "Lemma", title: [A bound])[For $x > 0$, $x < 2x$.]
#proof[Subtract $x$ from both sides.]
```

## Layout checks

The sample passes a 12-point option to the outer class, but the included PMLR class produces a 10.91 PDF-point body on 13.55-point lines. This layout matches the compiled sample's 6-inch measure, first header baseline at 48.0 points and title baseline at 101.8 points. The 2026 volume and editors match [PMLR volume 336](https://proceedings.mlr.press/v336/).

Times New Roman approximates the LaTeX Times face. Small capitals are simulated. Keep the bundled `references.csl` with the sample for a plainnat-like style. Line breaking, pagination, names and bibliography details can differ from the official class.
