# KR 2026

The [KR 2026 submission instructions](https://kr.org/KR2026/submission.html) provide the [KR26 author kit](https://kr.org/KR2026/files/KR26_authors_kit.zip). The [preliminary 2027 call](https://kr.org/KR2027/call_main_track.html) had no replacement style when checked on 20 December 2026. The [camera-ready system](https://kr.proceedings.confdna.com/info) requires LaTeX or Word sources.

## Drafting

- Run `typst compile main.typ` for anonymous review. The kit places content areas in the author position, so supply those as `keywords`. Run `typst compile --input mode=final main.typ final.pdf` for the named preview.
- Sections and subsections are numbered. For unnumbered acknowledgments use `#heading(numbering: none)[Acknowledgments]` only in the named draft.
- Import `run-in`, `theorem` and `proof` from `lib.typ` to use the paragraph and mathematical styles.

```typst
#import "lib.typ": run-in, theorem, proof
#run-in[Example.][Consider a strict order.]
#theorem(title: [Transitivity])[If $x < y$ and $y < z$, then $x < z$.]
#proof[This follows from the definition of a strict order.]
```

## Layout checks

The PDF compiled from the kit places a one-line title at 99.9 PDF points and the abstract heading at 226.0 points below the top edge. The example matches both baselines with Times New Roman. Its two 3.3125-inch columns use a 0.375-inch gutter, 10-point body and 9-point captions.

Keep `references.csl` with the example. Line wrapping, float placement, citation punctuation and capitalization can differ from LaTeX. The draft omits the publisher-specific PDF template tag. Use the official files for submission.
