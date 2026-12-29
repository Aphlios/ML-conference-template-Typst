#import "support/inspection.typ": report, checkpoint, end-main
#import "support/manuscript.typ": ai-disclosure, ethics, impact, reproducibility
#import "support/panels.typ": subfigures, subtables, subfigure, subtable
#import "support/references.typ": refs
#import "support/listing.typ": listing
#import "support/authors.typ" as credits
#import "support/algorithm.typ" as algo
#import algo: algorithm, input, output, step, for-loop, while-loop, if-else, repeat-until, return-value, comment
#import "support/bibliography.typ": bib-data
#import "support/manuscript.typ": paper-settings, named-only, acknowledgments, funding, author-contributions

// IJCAI 2027. See NOTES.md for the official PDF metadata requirement.
// Typst leading excludes the text box between the top edge and the baseline.
#let tex-pt = 1in / 72.27
#let leading = (11 - 7) * tex-pt
#let bib-style = read("ijcai.csl", encoding: none)

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
  sans: ("Nimbus Sans", "TeX Gyre Heros", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("TeX Gyre Cursor", "Courier New", "DejaVu Sans Mono"),
  equation: ("Latin Modern Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let families(role, system: none) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if font-mode == "system" {
    if system != none { return system }
    return names.last()
  }
  names
}

// Use once before the first appendix. Keep figure, table and equation counters.
#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

#let statements = thm.amsthmst.with(
  base-styles: (definition: thm.plain-style, remark: thm.plain-style),
  above: leading + 4 * tex-pt, below: leading + 4 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  supplement: none,
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  anonymous: auto, serif: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  body,
) = {
  // A separate supplement inherits the title and suppresses all author data.
  let review = review or supplement != none
  let title = if supplement == none { title } else { [#title — Supplementary Material] }
  let abstract = if supplement == none { abstract } else { none }
  let body = if supplement == none { body } else { supplement }
  let authors = credits.prepare(authors, affiliations)
  let blind = supplement != none or if anonymous == auto { review } else { anonymous }
  // IJCAI keeps the title and names out of PDF metadata in both modes.
  set document(
    title: none, author: (),
    keywords: if review or blind { () } else { keywords },
  )
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: 10 * tex-pt)
  let item-gap = leading + 2 * tex-pt
  set list(indent: 1.1em, body-indent: .5em, spacing: item-gap)
  set enum(indent: .75em, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: leading + 4 * tex-pt, it)
  set table(stroke: .4 * tex-pt, inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: .75in, top: 57pt, bottom: 1.25in),
  )
  set columns(gutter: .25in)
  set heading(numbering: "1.1")
  show heading.where(level: 1): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 2): set par(justify: false, first-line-indent: 0pt)
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 2): set text(size: 10.959pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading.where(level: 3): set heading(numbering: none)
  // Keep the body leading and use 14pt and 12pt heading baselines.
  show heading.where(level: 1): set text(top-edge: 14 * tex-pt - leading)
  show heading.where(level: 1): set block(above: leading + 10 * tex-pt, below: leading + 4 * tex-pt)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading.where(level: 2): set text(top-edge: 12 * tex-pt - leading)
  show heading.where(level: 2): set par(spacing: leading + 8 * tex-pt)
  show heading.where(level: 2): set block(above: auto, below: leading + 3 * tex-pt)
  show heading.where(level: 3): set par(spacing: leading + 6 * tex-pt)
  show heading.where(level: 3): set block(above: auto, below: leading + 1 * tex-pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(1em) }#it.body
  ]
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 9.963pt)
  show heading.where(level: 4): it => [#v(8 * tex-pt, weak: true)#it.body#h(1em)]

  // IJCAI specifies separate column and full-width float clearances.
  let illustrations = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show illustrations: set figure(gap: 10 * tex-pt)
  show illustrations: set place(clearance: 16 * tex-pt)
  show figure.where(kind: image, scope: "parent"): set place(clearance: 18 * tex-pt)
  show figure.where(kind: table, scope: "parent"): set place(clearance: 18 * tex-pt)
  show illustrations: set par.line(numbering: none)
  show illustrations: set figure.caption(separator: [: ])
  // Body boxes end at the baseline. Reserve the normal depth here and
  // leave it in the caption leading so it is counted only once.
  let body-depth = .2 * 10 * tex-pt
  let in-text = 12 * tex-pt
  show illustrations: it => {
    if it.placement == none {
      block(above: in-text + body-depth, below: in-text + leading, it)
    } else { it }
  }
  // The caption strut uses a 70/30 split above and below its baseline.
  let caption-line = 10 * tex-pt
  show captions: set text(
    size: 9 * tex-pt, weight: "regular", style: "normal",
    top-edge: .7 * caption-line, bottom-edge: body-depth - .3 * caption-line,
  )
  show captions: set par(first-line-indent: 0pt, leading: body-depth)
  show captions: caption => layout(size => {
    if measure(caption).width > size.width {
      set par(justify: true)
      align(start, block(width: 100%, caption))
    } else {
      align(center, caption)
    }
  })

  show bibliography: set par(leading: leading, spacing: leading + 4 * tex-pt, first-line-indent: 0pt)
  set footnote.entry(
    separator: line(length: 60 * tex-pt, stroke: .4 * tex-pt),
    clearance: 9 * tex-pt, indent: 1em, gap: 3.7 * tex-pt,
  )
  show footnote.entry: set text(size: 9 * tex-pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.7 * tex-pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }
  show math.equation.where(block: true): set block(spacing: 7 * tex-pt)

  let byline = {
    set text(size: 11.955pt)
    set par(leading: 5.6pt)
    if blind {
      if paper-id != none and paper-id != "" { [*Submission #paper-id*] }
    } else {
      let places = credits.institutions(authors)
      let label(i) = if places.len() > 1 { super(str(i + 1)) }
      let names = authors.map(a => strong(credits.name(a)) + credits.marks(a, places))
      names.join([, ], last: [ and ])
      for (i, institution) in places.enumerate() {
        if institution != "" {
          linebreak()
          label(i)
          institution
        }
      }
      let mail = authors.map(a => a.email).filter(e => e != "")
      if mail.len() > 0 {
        linebreak()
        mail.join([, ])
      }
      credits.notes(authors)
    }
  }

  // Reserve the kit's 2.25-inch title box, expanding it for long lists.
  place(top + center, scope: "parent", float: true, clearance: 0pt, layout(size => {
    set align(center)
    set par(spacing: 0pt, first-line-indent: 0pt, justify: false)
    let name = block(width: 100%, text(size: 14.346pt, weight: "bold", title))
    let names = block(width: 100%, byline)
    let occupied = measure(name, width: size.width).height + measure(names, width: size.width).height
    let height = calc.max(2.25in, occupied + 1in)
    block(width: 100%, height: height)[
      #v(.5in - 3pt)
      #name
      #v(.2in)
      #v(1fr)
      #names
      #v(.3in)
      #v(2fr)
    ]
  }))

  let quote-skip = (4 + 1) * tex-pt // topsep + partopsep
  let ex = 4.5 * tex-pt
  if abstract != none and abstract != [] {
    // The first baseline shares the column's normal top inset.
    block(below: .5 * ex + quote-skip + leading,
      align(center, text(size: 12 * tex-pt, top-edge: 7 * tex-pt, weight: "bold")[Abstract]))
  }
  set par.line(
    numbering: n => move(dx: 1.65pt, text(font: sans, size: 5.978pt, str(n))),
    number-clearance: 11.65pt,
  ) if review
  if abstract != none and abstract != [] {
    block(inset: (x: 2em, bottom: quote-skip), below: ex, abstract)
  }
  paper-settings.update((venue: "ijcai", private: blind))
  report("ijcai", authors, blind, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 16 * tex-pt, wide: 18 * tex-pt)
  statements(body)
}
