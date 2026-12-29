// Standalone pseudocode. Layouts may apply styles.with(...) to the document.
// Native figures own the counter, label, placement and cross-references.
#let numbered = state("ml-paper.algorithm.numbered", false)
#let depth = state("ml-paper.algorithm.depth", 0)
#let lines = counter("ml-paper.algorithm.lines")

#let row(body, number: true, comment: none) = context {
  let tail = if comment != none { [#h(1fr) #sym.triangle.r.stroked #emph(comment)] }
  let line = pad(left: 1.25em * depth.get(), [#body#tail])
  block(width: 100%, spacing: .33em, {
    set par(first-line-indent: 0pt, justify: false, spacing: .2em)
    if number and numbered.get() {
      lines.step()
      grid(columns: (2.2em, 1fr), column-gutter: .55em,
        align(right, text(size: .85em)[#context lines.display("1:")]),
        line)
    } else {
      line
    }
  })
}

#let input(body) = row([*Input:* #body], number: false)
#let output(body) = row([*Output:* #body], number: false)
#let step(body, comment: none) = row(body, comment: comment)
#let return-value(body) = row([*return* #body])
#let comment(body) = row([#sym.triangle.r.stroked #emph(body)], number: false)

#let branch(header, body) = {
  row(header)
  depth.update(n => n + 1)
  body
  depth.update(n => n - 1)
}

#let for-loop(condition, body) = {
  branch([*for* #condition *do*], body)
  row([*end for*])
}
#let while-loop(condition, body) = {
  branch([*while* #condition *do*], body)
  row([*end while*])
}
#let if-else(condition, body, otherwise: none) = {
  branch([*if* #condition *then*], body)
  if otherwise != none { branch([*else*], otherwise) }
  row([*end if*])
}
#let repeat-until(condition, body) = {
  branch([*repeat*], body)
  row([*until* #condition])
}

// Keep the bottom rule with the content even when Typst floats the figure.
#let ruled(body, caption: none) = block(
  width: 100%, inset: (x: .28em, y: .38em),
  stroke: (top: if caption == none { .75pt }, bottom: .75pt),
  {
    set align(start)
    set par(justify: false, first-line-indent: 0pt)
    set par.line(numbering: none)
    body
  },
)

#let algorithm(caption: none, line-numbers: false, placement: none, scope: "column",
               supplement: [Algorithm], numbering: "1", alt: none, gap: 0pt, body) = {
  figure(
    kind: "algorithm", supplement: supplement, numbering: numbering, alt: alt,
    caption: caption, placement: placement, scope: scope, gap: gap,
    ruled(caption: caption, {
      numbered.update(line-numbers)
      set text(top-edge: .75em, bottom-edge: .2em)
      depth.update(0)
      lines.update(0)
      body
    }),
  )
}

#let styles(size: 1em, separator: [ ], clearance: 12pt, wide: auto, body) = {
  let kinds = selector(figure.where(kind: "algorithm")).or(figure.where(kind: raw))
  let titles = selector(figure.caption.where(kind: "algorithm")).or(figure.caption.where(kind: raw))
  show kinds: set figure.caption(position: top, separator: separator)
  show kinds: set place(clearance: clearance)
  show figure.where(kind: "algorithm", scope: "parent"): set place(clearance: if wide == auto { clearance } else { wide })
  show figure.where(kind: raw, scope: "parent"): set place(clearance: if wide == auto { clearance } else { wide })
  show kinds: set text(size: size)
  show kinds: set par.line(numbering: none)
  show kinds: set par(justify: false, first-line-indent: 0pt)
  show kinds: it => if it.placement == none { block(spacing: .9em, it) } else { it }
  show titles: it => block(
    width: 100%, stroke: (top: .75pt, bottom: .4pt), inset: (x: .28em, y: .42em),
    {
      set align(start)
      if it.supplement != none and it.numbering != none {
        strong([#it.supplement~#it.counter.display(it.numbering)])
        it.separator
      }
      it.body
    },
  )
  body
}

// Import explicitly as algo.state to leave Typst's state() available in papers.
#let state = step
