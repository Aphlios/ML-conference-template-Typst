// ICCV 2025. Dimensions in PDF points unless an inch unit is explicit.
#let bib-style = read("cvf.csl", encoding: none)
#let link-color = rgb("#367dbd")
#let review-color = rgb("#8080ff")

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  serif: if builtin { "Libertinus Serif" } else { "Times New Roman" },
  sans: if builtin { "Libertinus Serif" } else { "Arial" },
  mono: if builtin { "DejaVu Sans Mono" } else { "Courier New" },
  body,
) = {
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  set text(font: serif, size: 10pt, lang: "en", top-edge: .7em, bottom-edge: 0pt)
  set text(overhang: false)
  set par(leading: .5em, spacing: .5em, justify: true, first-line-indent: 12pt)
  set columns(gutter: .3125in)
  let marks = {
    set text(font: sans, fill: review-color, size: 9pt)
    set par(justify: false)
    for x in (29.75pt, 577.5pt) {
      place(top + left, dx: x - 27pt, dy: 16pt, block(width: 54pt, align(center)[ICCV\ \##paper-id]))
    }
    place(top + center, dy: 38.4pt, text(size: 8pt, weight: "bold")[
      ICCV 2025 Submission \##paper-id. CONFIDENTIAL REVIEW COPY. DO NOT DISTRIBUTE.
    ])
  }
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: .8125in, top: 75pt, bottom: 1.125in),
    background: if review { marks },
    footer-descent: 23pt,
    footer: if review { context align(center, counter(page).display()) },
  )
  set heading(numbering: "1.1.")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level: 3): set text(size: 10pt)
  show heading.where(level: 1): set block(above: 15pt, below: 12pt)
  show heading.where(level: 2): set block(above: 13pt, below: 10pt)
  show heading.where(level: 3): set block(above: 11pt, below: 8pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(.25em) }#it.body
  ]
  show link: set text(fill: link-color)
  show ref: set text(fill: link-color)
  show cite: set text(fill: link-color)
  show figure: set block(above: 12pt, below: 12pt)
  show figure: set par.line(numbering: none)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(leading: 4.7pt)
  set figure.caption(separator: [. ])
  // Center single-line captions and justify longer ones.
  show figure.caption: it => layout(size => {
    let caption = it
    if measure(caption).width > size.width {
      set par(justify: true, first-line-indent: 0pt)
      align(left, caption)
    } else {
      align(center, caption)
    }
  })
  set figure(gap: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show bibliography: set text(size: 9pt)
  show bibliography: set par(leading: 4.7pt, spacing: 5.7pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 8pt)
  set math.equation(numbering: "(1)")

  place(top + center, scope: "parent", float: true, clearance: 32.6pt, block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, leading: 6.9pt)
    #v(31.85pt)
    #text(size: 14.35pt, weight: "bold", title)
    #v(22.3pt)
    #set text(size: 12pt)
    #if review {
      [Anonymous ICCV submission]
      v(14.5pt)
      [Paper ID #paper-id]
    } else if authors.len() > 0 {
      set par(leading: 5.6pt)
      for row in authors.chunks(2) {
        grid(
          columns: (1fr,) * row.len(), gutter: 10pt,
          ..row.map(a => [
            #a.name
            #if a.affiliation != "" { linebreak() + a.affiliation }
            #if a.email != "" { linebreak() + text(font: mono, size: 9pt, a.email) }
          ]),
        )
      }
    }
  ])

  if abstract != none and abstract != [] {
    align(center, text(size: 12pt, weight: "bold")[Abstract])
    v(11pt)
  }
  set par.line(
    numbering: n => text(font: sans, size: 8pt, weight: "bold", fill: review-color,
      "0" * calc.max(0, 3 - str(n).len()) + str(n)),
    number-clearance: 20pt,
  ) if review
  if abstract != none and abstract != [] {
    block(below: 23pt, text(style: "italic", abstract))
  }
  body
}
