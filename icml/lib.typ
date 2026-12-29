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

// ICML 2027. The template PDF uses a 0.77 in left margin and a 6.75 in block.
#let bib-style = read("icml.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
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

// TeX lengths use 72.27 points per inch. Typst leading excludes the text box.
#let tex-pt = 1in / 72.27
#let leading = (12 - 6.8) * tex-pt // article resets normalsize at document start.
#let paragraph-gap = leading + 6 * tex-pt

#let appendix(columns: 1, body) = {
  checkpoint("appendix")
  assert(columns in (1, 2), message: "Choose one or two appendix columns.")
  pagebreak(weak: true)
  set page(columns: columns)
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Appendix])
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

// Follow the ICML example paper's section-based theorem sequence.
#let statements = thm.amsthmst.with(
  shared: true, within: 1,
  above: leading + 8 * tex-pt, below: leading + 8 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  preprint: sys.inputs.at("mode", default: "") == "preprint", preprint-date: auto,
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  stretch-abstract: auto, volume: none, font: families("serif", system: "Times New Roman"), corresponding: auto,
  body,
) = {
  let review = review and not preprint
  let authors = credits.prepare(authors, affiliations)
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: paragraph-gap)
  let short = if running-title == none { title } else { running-title }
  set columns(gutter: .25in)
  set page(
    paper: "us-letter", columns: 2,
    margin: (left: .77in, right: .98in, top: 67.05pt, bottom: 76.95pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: context if counter(page).get().first() > 1 {
      let head = text(size: 8.966pt, weight: "bold", short)
      assert(measure(head).width <= 6.75in, message: "Supply a shorter running-title.")
      place(top + center, dy: 48pt, head)
      place(top + left, dy: 57.6pt, line(length: 100%, stroke: 1pt))
    },
    footer: context place(top + center, dy: 18.15pt, counter(page).display()),
    background: if review { context {
      let start = 55 * (counter(page).get().first() - 1)
      // The review ruler uses normal Times at a pitch of 12 TeX points.
      set text(size: 9.963pt, weight: "regular", fill: rgb("#b3b3b3"))
      // Keep the fixed number of marks inside a shorter, rotated sheet.
      let height = if page.flipped { page.width } else { page.height }
      let pitch = calc.min(12 * tex-pt, (height - 69.95pt - 1in) / 54)
      for i in range(55) {
        let n = str(start + i)
        place(top + left, dx: 25.55pt, dy: 69.95pt + pitch * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  // The kit's equation tags use Times. Preserve string numbering for refs.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  // Reserve the marker and label separation inside the first-level margin.
  let item-space = leading + 4 * tex-pt
  let margin = 2em
  set list(indent: margin - 1em, body-indent: .5em, spacing: item-space)
  set enum(indent: margin - 1.25em, body-indent: .5em, spacing: item-space)
  show selector(list).or(enum): it => block(spacing: paragraph-gap + 8 * tex-pt, it)
  show math.equation.where(block: true): set block(spacing: 10 * tex-pt)
  set heading(numbering: "1.1.")
  show heading: set text(size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  // icml2027.sty: three progressively smaller heading skips.
  // A 12pt section title sits on a 14pt baseline.
  let section-leading = (14 - 12 * .68) * tex-pt
  let section-gap = section-leading + (paragraph-gap - leading) + .12in
  show heading.where(level: 1): set par(leading: section-leading)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading: set par(spacing: paragraph-gap + .08in)
  show heading: set block(above: auto, below: paragraph-gap + .01in, sticky: true)
  show heading.where(level: 2): set par(spacing: paragraph-gap + .10in)
  show heading.where(level: 1): set text(size: 12 * tex-pt)
  show heading.where(level: 1): set block(above: section-gap, below: paragraph-gap + .02in)
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 3): smallcaps
  set footnote.entry(separator: line(length: .8in, stroke: .4pt), clearance: 9 * tex-pt, gap: 4 * tex-pt)
  show footnote: set super(typographic: false, size: 6.974pt, baseline: -3.615pt)
  show footnote.entry: set super(typographic: false, size: 5.978pt, baseline: -3.81pt)
  show footnote.entry: set text(size: 8.966pt)
  show footnote.entry: set par(leading: 3.87pt)

  // Keep in-flow spacing outside the artwork. Typst handles all placements,
  // including parent-scoped floats. Theorem anchors use a separate kind.
  let visuals = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show visuals: set figure(gap: .1in)
  show visuals: set place(clearance: 20 * tex-pt)
  // Body boxes end at the baseline. Reserve the normal depth here and
  // leave it in the caption leading so it is counted only once.
  let body-depth = .2 * 10 * tex-pt
  let in-text = 12 * tex-pt
  show visuals: it => {
    if it.placement == none {
      block(above: in-text + body-depth, below: in-text + leading, it)
    } else { it }
  }
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show visuals: set figure.caption(separator: [. ])
  // The caption strut uses a 70/30 split above and below its baseline.
  let caption-line = 10 * tex-pt
  show captions: set text(
    size: 9 * tex-pt,
    top-edge: .7 * caption-line, bottom-edge: body-depth - .3 * caption-line,
  )
  show captions: set par(leading: body-depth, first-line-indent: 0pt, justify: false)
  show captions: it => layout(region => {
    let caption = if it.numbering == none or it.supplement == none { it } else {
      [#emph[#it.supplement #it.counter.display(it.numbering)#it.separator]#it.body]
    }
    if measure(caption).width <= region.width {
      align(center, caption)
    } else {
      align(start, block(width: 100%, caption))
    }
  })

  show ref: set text(fill: rgb("#001473"))
  show cite: set text(fill: rgb("#001473"))
  show link: set text(fill: rgb("#001473"))

  let affiliations = credits.institutions(authors)
  let marker(aff) = super(str(1 + affiliations.position(a => a == aff)))
  // Closing the author list adds partopsep, then .3in before the first column.
  let title-gap = .3in + (1 + 10 - 12 * .68) * tex-pt
  place(top + center, scope: "parent", float: true, clearance: title-gap, block(width: 100%, {
    set align(center)
    set par(justify: false, leading: 8.17pt, spacing: 0pt)
    v(5pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(.25in)
    text(size: 14.346pt, weight: "bold", hyphenate: false, title)
    // Text ends on its baseline. Reserve the title descenders before the rule.
    v(.22in + .2 * 14.4 * tex-pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    if review or authors.len() > 0 { v(.3in) }
    // Include the raised affiliation mark in the byline's top edge.
    let rise = 3.615pt
    let ascender = .68 * 7 * tex-pt + rise
    set text(top-edge: ascender, bottom-edge: "bounds")
    set par(leading: 10 * tex-pt - ascender)
    set super(typographic: false, size: 7 * tex-pt, baseline: -rise)
    if review {
      [*Anonymous Authors*#super[1]]
    } else {
      authors.map(a => box[
        *#credits.name(a, contact: false)*#h(1em / 6)#credits.marks(a, affiliations, always: true, separator: h(.15em))
      ]).join(h(10pt))
    }
  }))
  // A float reserves space in column one and grows with the list of affiliations.
  place(bottom + left, float: true, clearance: 9 * tex-pt, block(width: 100%, {
    set text(size: 8.966pt)
    set super(typographic: false, size: 5.978pt, baseline: -3.81pt)
    set par(leading: 3.87pt, spacing: 4.5pt)
    line(length: 57.6pt, stroke: .4pt)
    parbreak()
    h(11.4pt)
    if review {
      [#super[1]Anonymous Institution, Anonymous City, Anonymous Region, Anonymous Country.
        Correspondence to: Anonymous Author \<anon.email\@domain.com>.]
    } else if authors.len() > 0 {
      credits.notes(authors, contact: false, inline: true)
      if affiliations.len() > 0 {
        affiliations.map(a => [#marker(a)#a]).join([. ])
        [. ]
      }
      let contacts = credits.contacts(authors, corresponding)
      if contacts.len() > 0 { [Correspondence to: #contacts.join([, ]).] }
    }
    v(9 * tex-pt)
    if preprint {
      let date = if preprint-date == auto {
        datetime.today().display("[month repr:long] [day], [year]")
      } else { preprint-date }
      emph([Preprint.#if date != none [ #date.]])
    } else if review {
      [Preliminary work. Under review by the International Conference on Machine Learning (ICML). Do not distribute.]
    } else {
      [_Proceedings of the 44th International Conference on Machine Learning_, Rio de Janeiro, Brazil.
        #if volume != none [PMLR #volume, ]2027. Copyright 2027 by the author(s).]
    }
  }))
  // Keep the abstract in normal flow. Stretching is an explicit opt-in.
  if abstract != none and abstract != [] {
    let quote-skip = (8 + 1) * tex-pt // topsep + partopsep
    block(below: paragraph-gap + quote-skip - .12in,
      align(center, text(size: 12 * tex-pt, weight: "bold")[Abstract]))
    if stretch-abstract == true { v(1fr) }
    pad(x: 2em, bottom: quote-skip, abstract)
    if stretch-abstract == true { v(1fr) }
  }
  paper-settings.update((venue: "icml", private: review))
  report("icml", authors, review, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
