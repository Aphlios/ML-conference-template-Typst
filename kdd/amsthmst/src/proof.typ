// A proof is a normal, breakable paragraph block. Template presets can
// override the defaults in a scope without changing call-site options.
#let proof-options = state("amsthmst.proof-options", (:))
#let qed-square = box(width: .67em, height: .67em, stroke: .04em)
#let qedhere = metadata("amsthmst.qedhere")

#let defaults = (
  title: [Proof],
  punctuation: [.],
  format-head: head => text(style: "italic", weight: "regular", head),
  head-gap: .5em,
  indent: 0pt,
  above: 1em,
  below: 1em,
  breakable: true,
  qed: qed-square,
)

// Each open proof owns a mark. Replacing its location with none consumes
// just that mark, even when an inner proof also uses qedhere.
#let pending = state("amsthmst.proof-marks", ())

#let marked-equation(eq, mark, multiline) = layout(size => {
  // Keep the original equation (including label, numbering and supplement)
  // centered. Reserve space on both sides so its number clears the mark.
  let inset = measure(mark).width + .5em.to-absolute()
  block(width: 100%, breakable: false, {
    if measure(eq).width + 2 * inset <= size.width {
      place(end + (if multiline { bottom } else { horizon }), mark)
      pad(x: inset, eq)
    } else {
      eq
      align(end, mark)
    }
  })
})

#let proof(..args) = {
  let parts = args.pos()
  assert(parts.len() in (1, 2), message: "proof expects [body] or [title][body]")
  let named = args.named()
  assert(parts.len() == 1 or "title" not in named, message: "proof received two titles")
  for key in named.keys() {
    assert(key in defaults, message: "unknown proof option: " + key)
  }

  context {
    let opts = defaults + proof-options.get() + named
    let title = if parts.len() == 2 { parts.first() } else { opts.title }
    let owner = here()
    block(width: 100%, breakable: opts.breakable, above: opts.above, below: opts.below, {
      set par(first-line-indent: (all: false,))
      set text(style: "normal", weight: "regular")
      show math.equation.where(block: true): eq => {
        let items = eq.body.at("children", default: (eq.body,))
        if opts.qed != none and qedhere in items and pending.get().last() == owner {
          pending.update(s => s.slice(0, -1) + (none,))
          marked-equation(eq, opts.qed, items.any(it => it.func() == linebreak))
        } else {
          eq
        }
      }

      pending.update(s => s + (owner,))
      if opts.indent != 0pt { h(opts.indent) }
      if title != none {
        (opts.format-head)([#title#opts.punctuation])
        h(opts.head-gap, weak: true)
      }
      parts.last()
      context if opts.qed != none and pending.get().last() == owner {
        // Bind the space and mark to the last word on tight lines.
        "\u{2060}"
        h(1fr)
        "\u{2060}"
        box(inset: (left: .5em), opts.qed)
      }
      pending.update(s => s.slice(0, -1))
    })
  }
}
