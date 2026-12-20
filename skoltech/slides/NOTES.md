# Skoltech slides

A 16:9 talk template adapted from the [Skoltech slides in the reference repository](https://github.com/daskol/typst-templates/tree/main/skoltech/slides). The original color palette and exclamation mark motif are used under the [upstream MIT license](LICENSE.upstream). This is an independent layout implementation, with no claim of institutional endorsement.

Run `typst compile main.typ`. A level-one heading starts a numbered section divider. A level-two heading starts a content slide. Use `#pagebreak()` for a continuation. The sample includes a title page, two dividers, two content slides and a closing slide. Set `closing: none` to omit the latter. The example leaves out an automatic outline.

The default is Futura. Use `font: "Futura PT"` when the brand face is available or specify an installed Jost family. Adjust `title-size` for long titles. Use `--input fonts=builtin` for a portable fallback. The fonts are not redistributed.
