#import "reproducibility.typ": reproducibility-checklist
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

// AAAI Press layout used by AAAI-27 and ICAPS-27.
// Typesetting dimensions use PDF points (1/72 in). TeX's 10 pt is 9.963 pt.
// Typst leading excludes the text box between the top edge and the baseline.
#let tex-pt = 1in / 72.27
#let leading = (11 - 6.8) * tex-pt
#let bib-style = read("references.csl", encoding: none)
#let review-notice = [
  This anonymous manuscript is intended exclusively for peer review.
  Do not distribute it, cite it, or share it publicly. If the paper is accepted,
  its final version will include the copyright notice and publication details.
]
#let publication-notice = [
  Named draft for layout review. Confirm the copyright holder and publication terms before inserting the authorized rights notice.
]

#let byline(authors, review) = {
  let affiliations = credits.institutions(authors)
  let mark(value) = if affiliations.len() > 1 and value != "" {
    text(weight: "regular", super(str(affiliations.position(a => a == value) + 1)))
  }
  set text(size: 11.955pt)
  set par(leading: 5.815pt, spacing: 0pt)
  if review {
    strong[Anonymous submission]
  } else {
    strong(authors.map(a => [#credits.name(a, print-id: true)#text(weight: "regular", credits.marks(a, affiliations))]).join([, ]))
    let institutions = affiliations.map(a => [#mark(a)#a])
    let emails = authors.map(a => a.at("email", default: "")).filter(e => e != "")
    set text(size: 9.963pt)
    set par(leading: 4.185pt)
    if institutions.len() > 0 {
      v(9.6pt)
      institutions.join(linebreak())
    }
    if emails.len() > 0 {
      v(4.185pt)
      emails.join(", ")
    }
    credits.notes(authors)
  }
}

// Use this for a third-level heading that shares a line with its paragraph.
#let run-in(title, body) = block(above: leading + 6 * tex-pt, below: leading)[
  #strong(title)#h(1em)#body
]

// Keep ordinary markup headings on the same line as their first sentence.
// Leave paragraphs, equations and figures to Typst.
#let manuscript(body) = {
  if body.func() != [].func() { return body }
  let run-in = false
  for node in body.children {
    if run-in and node.func() in (parbreak, [ ].func()) { continue }
    run-in = node.func() == heading and (
      node.at("level", default: auto) == 3 or node.at("depth", default: 1) == 3
    )
    if node.func() == [].func() { manuscript(node) } else { node }
  }
}

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("TeXGyreTermesX", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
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

// AAAI Press leaves headings unnumbered unless the author enables numbering.
#let appendix(body) = context {
  checkpoint("appendix")
  counter(heading).update(0)
  let numbered = heading.numbering != none
  set heading(numbering: if numbered { "A.1" }, supplement: [Appendix])
  manuscript(body)
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

#let statements = thm.amsthmst.with(
  above: leading + 4 * tex-pt, below: leading + 4 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  supplement: none,
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  notice: auto, preprint: false,
  body,
) = {
  // A separate supplement inherits the title and suppresses all author data.
  let review = (review and not preprint) or supplement != none
  let title = if supplement == none { title } else { [#title — Supplementary Material] }
  let abstract = if supplement == none { abstract } else { none }
  let body = if supplement == none { body } else { supplement }
  let authors = credits.prepare(authors, affiliations)
  set bibliography(style: bib-style)
  set document(
    title: title,
    author: if review { () } else { authors.map(a => a.name) },
    keywords: if review { () } else { keywords },
  )
  // A 7 × 9 in area, with the first baseline 9.963 pt from its top.
  set page(paper: "us-letter", columns: 2, margin: (x: 54pt, top: 57.188pt, bottom: 90pt))
  paper-settings.update((venue: "icaps", private: review))
  set columns(gutter: 0.375in)
  set text(font: font, lang: "en", size: 9.963pt, top-edge: 0.68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: 10 * tex-pt)
  let item-gap = leading + .5 * tex-pt
  set list(indent: 4 * tex-pt, body-indent: .5em, spacing: item-gap)
  set enum(indent: 0pt, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: leading + 4 * tex-pt, it)
  set table(stroke: .4 * tex-pt, inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 7 * tex-pt)
  set footnote.entry(
    separator: line(length: 60 * tex-pt, stroke: .4 * tex-pt),
    clearance: 9 * tex-pt, indent: 1em, gap: 3.88 * tex-pt,
  )
  show footnote.entry: set text(size: 9 * tex-pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.88 * tex-pt)

  // Article defaults from size10.clo and the caption package.
  let illustrations = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show illustrations: set figure(gap: 10 * tex-pt)
  show illustrations: set place(clearance: 20 * tex-pt)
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
  let caption-line = 11 * tex-pt
  show captions: set text(
    size: 10 * tex-pt, weight: "regular", style: "normal",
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

  show link: it => it.body
  show bibliography: set par(spacing: leading + 2.5 * tex-pt)
  // Keep the body leading and use 14pt and 12pt heading baselines.
  let before-heading = leading + 9 * tex-pt
  show heading: set block(above: before-heading, below: leading + 3 * tex-pt)
  show heading.where(level: 1): set par(justify: false)
  show heading.where(level: 1): set text(size: 12 * tex-pt, top-edge: 14 * tex-pt - leading)
  show heading.where(level: 1): set align(center)
  // After a section, keep its trailing space instead of a second skip.
  show heading.where(level: 2): set par(justify: false, spacing: before-heading)
  show heading.where(level: 2): set block(above: auto)
  show heading.where(level: 2): set text(size: 11 * tex-pt, top-edge: 12 * tex-pt - leading)
  show heading: it => if it.level <= 2 and it.numbering != none {
    block(sticky: true, width: 100%)[
      #text(weight: "bold")[#context counter(heading).display(it.numbering)#h(1em)#it.body]
    ]
  } else { it }
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 3): it => {
    // Scope the paragraph skip to the anchor so the heading stays run-in.
    {
      set par(spacing: leading + 6 * tex-pt)
      block(height: 0pt, sticky: true, above: auto, below: 0pt)[]
    }
    text(size: 9.963pt, weight: "bold", it.body)
    h(1em)
  }

  // Reserve the minimum title area, allowing long author lists to expand it.
  place(top + center, scope: "parent", float: true, clearance: 0pt, context {
    set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
    let headline = block(width: 7in, spacing: 0pt)[
      #set text(size: 14.346pt, weight: "bold")
      #set par(leading: 6.185pt)
      #title
    ]
    let names = block(width: 7in, spacing: 0pt, byline(authors, review))
    // The page margin already includes the body baseline offset.
    let top-space = .625in - 3.2 * tex-pt
    let name-gap = .1in + (14 - 12 * .68) * tex-pt
    let tail = 12 * tex-pt
    let natural = top-space + measure(headline).height + name-gap + measure(names).height + tail
    block(width: 7in, height: calc.max(2.25in, natural), breakable: false)[
      #v(top-space)
      #headline
      #v(name-gap)
      #v(1fr)
      #names
      #v(tail)
      #v(4.5fr)
    ]
  })

  if notice != none and (review or not preprint) {
    // The footnote rule sits 3pt above the insert. The notice adds 2pt after it.
    let rule-offset = 3 * tex-pt
    place(bottom + left, float: true, clearance: 9 * tex-pt - rule-offset, block(width: 100%)[
      #set text(size: 9 * tex-pt)
      #set par(leading: (10 - 9 * .68) * tex-pt, first-line-indent: 0pt)
      #block(below: rule-offset + 2 * tex-pt)[#line(length: 60 * tex-pt, stroke: .4 * tex-pt)]
      #if review { review-notice } else if notice != auto { notice } else { publication-notice }
    ])
  }

  if abstract != [] and abstract != none {
    let ex = 4.5 * tex-pt
    let quote-skip = (4 + 1) * tex-pt // topsep + partopsep
    let small-leading = (10 - 9 * .68) * tex-pt
    block(width: 100%, above: 0pt, below: ex, inset: (x: 10 * tex-pt, bottom: quote-skip))[
      #block(below: .5 * ex + quote-skip + small-leading)[#align(center)[*Abstract*]]
      #set text(size: 9 * tex-pt)
      #set par(leading: small-leading, first-line-indent: 0pt)
      #abstract
    ]
  }
  report("icaps", authors, review, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(manuscript(body))
}
