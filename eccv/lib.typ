// ECCV 2026, LNCS manuscript with a cropped review edition.
#let bib-style = "springer-lecture-notes-in-computer-science"
#let review-blue = rgb("#1f7dd9")

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  running-authors: none, serif: "New Computer Modern", sans: if builtin { "Libertinus Serif" } else { "Arial" },
  body,
) = {
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  set text(font: serif, size: 10pt, lang: "en", top-edge: .7em, bottom-edge: 0pt, overhang: false)
  set par(leading: .5em, spacing: .5em, justify: true, first-line-indent: 15pt)
  let page-width = if review { 146mm } else { 8.5in }
  let page-height = if review { 217mm } else { 11in }
  let left-inset = if review { 12mm } else { 134.76pt }
  let top-inset = if review { 12mm } else { 115.8pt }
  let running-head = context {
    set text(size: 9pt)
    set par(justify: false, first-line-indent: 0pt)
    let n = counter(page).get().first()
    let short-name(a) = {
      let pieces = a.name.split(" ").filter(piece => piece != "")
      if pieces.len() < 2 { a.name } else { pieces.first().first() + ". " + pieces.last() }
    }
    let short-names = if running-authors != none {
      running-authors
    } else if authors.len() > 2 {
      [#short-name(authors.first()) et al.]
    } else {
      authors.map(short-name).join(" and ")
    }
    let head = if review {
      [ECCV 2026 Submission \##paper-id]
    } else if calc.even(n) {
      short-names
    } else if running-title != none {
      running-title
    } else {
      title
    }
    if n > 1 {
      if calc.even(n) {
        grid(columns: (11.66mm, 1fr), str(n), head)
      } else {
        align(right)[#head#h(10mm)#n]
      }
    }
  }
  set page(
    width: page-width, height: page-height,
    margin: (
      left: left-inset, top: top-inset + 3pt,
      right: page-width - 122mm - left-inset,
      bottom: page-height - 193mm - top-inset,
    ),
    header-ascent: 18.94pt, header: running-head,
  )
  set heading(numbering: "1.1")
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 2): set par(justify: false, first-line-indent: 0pt)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 2): set text(size: 10pt)
  show heading.where(level: 3): set text(size: 10pt)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 1): set block(above: 24pt, below: 17pt)
  show heading.where(level: 2): set block(above: 23pt, below: 13pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(1.125em) }#it.body
  ]
  // Run-in headings should have the first sentence on the next source line.
  show heading.where(level: 3): it => [#v(23pt)#it.body#h(.5em)]
  show heading.where(level: 4): it => [#v(17pt)#it.body#h(.5em)]
  show cite: set text(fill: if review { review-blue } else { black })
  show figure: set block(above: 13pt, below: 13pt)
  show figure: set par.line(numbering: none)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(leading: 4.7pt)
  // Center single-line captions and justify longer ones.
  show figure.caption: it => layout(size => {
    let caption = if it.numbering == none { it.body } else {
      [*#it.supplement~#it.counter.display(it.numbering).* #it.body]
    }
    if measure(caption).width > size.width {
      set par(justify: true, first-line-indent: 0pt)
      align(left, caption)
    } else {
      align(center, caption)
    }
  })
  set figure(gap: 10pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show bibliography: set text(size: 9pt)
  show bibliography: set par(leading: 4.7pt, spacing: 5.7pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 8pt)
  set math.equation(numbering: "(1)")

  // Both rulers follow the same line counter across the 122 mm type area.
  set par.line(numbering: n => {
    let mark = text(font: sans, size: 7pt, fill: review-blue,
      "0" * calc.max(0, 3 - str(n).len()) + str(n))
    box(width: 0pt, move(dx: 138mm, mark))
    mark
  }, number-clearance: 6.25mm) if review

  v(-3.05pt)
  block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
    // Narrow a multi-line title only if it costs no additional line.
    #layout(size => {
      let display-title = text(size: 14.35pt, weight: "bold", hyphenate: false, title)
      let width = size.width
      let full = measure(display-title, width: width)
      if full.height > 14pt {
        for rate in (95%, 90%, 85%, 80%, 75%, 70%, 65%, 60%) {
          let new-width = rate * size.width
          if measure(display-title, width: new-width).height > full.height { break }
          width = new-width
        }
      }
      block(width: width, display-title)
    })
    #v(27.6pt)
    #if review {
      [Anonymous ECCV 2026 Submission]
      v(14.6pt)
      text(size: 9pt)[Paper ID \##paper-id]
    } else if authors.len() > 0 {
      let places = authors.map(a => a.affiliation).dedup()
      let label(i) = if places.len() > 1 { super(str(i + 1)) }
      authors.map(a => a.name + label(places.position(p => p == a.affiliation))).join(
        [, ], last: if authors.len() > 2 { [, and ] } else { [ and ] },
      )
      v(14.6pt)
      set text(size: 9pt)
      set par(leading: 4.7pt)
      for (i, institution) in places.enumerate() {
        if i > 0 { linebreak() }
        label(i)
        institution
        let emails = authors.filter(a => a.affiliation == institution and a.email != "")
        if emails.len() > 0 {
          linebreak()
          text(font: "DejaVu Sans Mono", size: 8pt, emails.map(a => a.email).join(", "))
        }
      }
    }
  ]

  if abstract != none and abstract != [] {
    v(29.6pt)
    block(inset: (x: 10mm), below: 25.5pt)[
      #set text(size: 9pt)
      #set par(leading: 4.7pt, first-line-indent: 0pt)
      *Abstract.*#h(.5em)#abstract
      #if keywords.len() > 0 {
        v(11.2pt)
        [*Keywords:*#h(.5em)#keywords.join([ · ])]
      }
    ]
  }
  // Isolate floats so they cannot move ahead of the title or abstract.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
