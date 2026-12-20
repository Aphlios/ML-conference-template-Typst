// TMLR uses Latin Modern with bold sans-serif display type.
#let bib-style = read("tmlr.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  sans: ("Latin Modern Sans", "Arial", "Libertinus Serif"),
  mono: ("Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
  equation: ("Latin Modern Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let lm = not builtin and sys.inputs.at("lm-fonts", default: "") == "tex"
#let families(role) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if lm {
    if role in ("equation", "mono") { return names.last() }
    return names.first()
  }
  names
}

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  publication-date: none, openreview: none, preprint: false,
  font: families("serif"),
  sans: families("sans"),
  body,
) = {
  let anonymous = review and not preprint
  set document(title: title, keywords: keywords, author: if anonymous { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  set par(justify: true, leading: 5.18pt, spacing: 11.16pt)
  let status = if anonymous { [Under review as submission to TMLR] } else if not preprint {
    [Published in Transactions on Machine Learning Research]
    if publication-date != none { [ (#publication-date)] }
  }
  set page(
    paper: "us-letter", margin: (x: 1in, top: 81.9pt, bottom: 62.1pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: {
      place(top + left, dy: 28.6pt, status)
      place(top + left, dy: 39.15pt, line(length: 100%, stroke: .4pt))
    },
    footer: context place(top + center, dy: 23.1pt, counter(page).display()),
  )
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 4.3pt, below: 12.6pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 17.6pt, below: 14.7pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 20.5pt, below: 17.6pt)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
  })
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8pt)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 10pt)
  show figure.where(kind: table): set figure(gap: 2pt)
  show figure.where(kind: table): set block(above: 21.8pt, below: 13pt)
  show figure.where(kind: table): set figure.caption(position: top)

  block(width: 100%, below: 22.4pt, {
    set par(justify: false, leading: 10.2pt, spacing: 0pt)
    text(font: sans, weight: "bold", size: 17.215pt, hyphenate: false, title)
    v(32.8pt)
    set par(leading: 5.18pt)
    if anonymous {
      [*Anonymous authors \ Paper under double-blind review*]
    } else {
      for (i, a) in authors.enumerate() {
        if i > 0 { v(13.2pt) }
        [*#a.name*#h(1fr)#text(size: 9pt, style: "italic", a.email)\
          #text(size: 9pt, style: "italic", a.affiliation)]
      }
      if not preprint and openreview != none {
        v(18pt)
        [*Reviewed on OpenReview:* #link(openreview)]
      }
    }
    v(32.8pt)
    align(center, text(font: sans, size: 11.955pt, weight: "bold")[Abstract])
  })
  pad(bottom: 18.4pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
