#import "algorithm.typ": ruled

// Keep source text and syntax highlighting in raw. The line-number gutter
// belongs to the column, so a double-column review ruler never covers it.
#let listing(caption: none, lang: none, line-numbers: false, start: 1,
             placement: none, scope: "column", supplement: [Listing],
             numbering: "1", alt: none, gap: 0pt, body) = {
  assert(type(start) == int and start >= 1, message: "Choose a positive starting line.")
  let code = if type(body) == str { raw(body, block: true, lang: lang) } else { body }
  figure(kind: raw, supplement: supplement, numbering: numbering,
    caption: caption, placement: placement, scope: scope, alt: alt, gap: gap,
    ruled(caption: caption, {
      set par(justify: false, first-line-indent: 0pt, leading: .42em)
      show raw.line: line => {
        if line-numbers {
          let n = str(start + line.number - 1)
          box(width: 100%, grid(columns: (auto, 1fr), column-gutter: .7em,
            box(width: calc.max(3, n.len()) * .6em, align(right, text(size: .85em, n))),
            line.body))
        } else { line }
      }
      code
    }))
}
