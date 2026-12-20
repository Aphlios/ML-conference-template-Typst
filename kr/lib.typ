// KR 2026, based on the published KR author kit.
// Typesetting dimensions use PDF points (1/72 in). TeX's 10 pt is 9.963 pt.
#let bib-style = read("references.csl", encoding: none)

#let byline(authors, review, keywords) = {
  let affiliations = authors.map(a => a.at("affiliation", default: "")).filter(a => a != "").dedup()
  let mark(value) = if affiliations.len() > 1 and value != "" {
    text(weight: "regular", super(str(affiliations.position(a => a == value) + 1)))
  }
  set text(size: 11.955pt)
  set par(leading: 5.815pt, spacing: 0pt)
  if review {
    strong(keywords.join(", "))
  } else {
    strong(authors.map(a => [#a.name#mark(a.at("affiliation", default: ""))]).join([, ]))
    let institutions = affiliations.map(a => [#mark(a)#a])
    let emails = authors.map(a => a.at("email", default: "")).filter(e => e != "")
    if institutions.len() > 0 {
      v(9.4pt)
      institutions.join(linebreak())
    }
    if emails.len() > 0 {
      v(6.4pt)
      emails.join(", ")
    }
  }
}

#let theorem(kind: "Theorem", title: none, body) = {
  let sequence = counter("kr-" + kind)
  sequence.step()
  block(spacing: 7.2pt)[
    *#kind #context sequence.display()*#if title != none [ (#title)]. #emph(body)
  ]
}

#let proof(body) = block(spacing: 7.2pt)[
  _Proof._ #body #h(1fr)#box(square(size: 0.75em, stroke: 0.4pt))
]

// Use this for a third-level heading that shares a line with its paragraph.
#let run-in(title, body) = block(above: 10.2pt, below: 4.185pt)[
  #strong(title)#h(1em)#body
]

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: if builtin { "Libertinus Serif" } else { ("Times New Roman", "Libertinus Serif") },
  body,
) = {
  set bibliography(style: bib-style)
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  // A 7 × 9 in area, with the first baseline 9.963 pt from its top.
  set page(paper: "us-letter", columns: 2, margin: (x: 54pt, top: 57.188pt, bottom: 90pt))
  set columns(gutter: 0.375in)
  set text(font: font, lang: "en", size: 9.963pt, top-edge: 0.68em, bottom-edge: 0pt, overhang: false)
  set par(justify: true, leading: 4.185pt, spacing: 4.185pt, first-line-indent: 9.963pt)
  set list(indent: 4pt, body-indent: 5pt, spacing: 4pt)
  set enum(body-indent: 5pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(spacing: 9pt)
  set footnote.entry(separator: line(length: 59.78pt, stroke: 0.4pt), clearance: 8pt)
  show footnote.entry: set text(size: 8.966pt)
  show footnote.entry: set par(leading: 3.866pt)
  set figure(gap: 10pt)
  show figure: set block(above: 12pt, below: 12pt)
  show figure.caption: set figure.caption(position: bottom, separator: [: ])
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: set par(leading: 3.866pt)
  set heading(numbering: "1.1")
  show heading.where(level: 3): set heading(numbering: none)
  show heading: set block(above: 13pt, below: 7.3pt)
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 3): set text(size: 9.963pt, style: "normal", weight: "bold")
  show heading.where(level: 3): set block(above: 10.2pt, below: 4.185pt)

  // Reserve the minimum title area, allowing long author lists to expand it.
  place(top + center, scope: "parent", float: true, clearance: 0pt, context {
    set par(justify: false, first-line-indent: 0pt)
    let headline = block(width: 7in, spacing: 0pt)[
      #set text(size: 14.346pt, weight: "bold")
      #set par(leading: 6.185pt)
      #title
    ]
    let names = block(width: 7in, spacing: 0pt, byline(authors, review, keywords))
    let free = 162pt - 32.94pt - measure(headline).height - measure(names).height
    let gap = 16pt + calc.max(0pt, free - 36pt) / 3
    block(width: 7in, height: 162pt + calc.max(0pt, 36pt - free), breakable: false)[
      #v(32.94pt)
      #headline
      #v(gap)
      #names
    ]
  })

  if abstract != [] and abstract != none {
    block(width: 100%, above: 0pt, below: 20.5pt, inset: (x: 9.963pt))[
      #align(center)[*Abstract*]
      #v(7.45pt)
      #set text(size: 8.966pt)
      #set par(leading: 3.866pt, first-line-indent: 0pt)
      #abstract
    ]
  }
  body
}
