// NeurIPS 2026, using the dimensions of neurips_2026.sty in PDF points.
#let bib-style = read("natbib.csl", encoding: none)

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  preprint: false, track: "main", workshop-title: none, anonymous: auto,
  font: if builtin { "Libertinus Serif" } else { "Times New Roman" },
  sans: if builtin { "Libertinus Serif" } else { "Arial" },
  mono: if builtin { "DejaVu Sans Mono" } else { "Courier New" },
  body,
) = {
  let conference = [40th Conference on Neural Information Processing Systems (NeurIPS 2026).]
  let tracks = (
    main: [], position: [Position Paper Track.],
    eandd: [Track on Evaluations and Datasets.],
    creativeai: [Creative AI Track.], education: [Education Track.],
    workshop: [Workshop: #workshop-title.],
  )
  assert(track in tracks, message: "Unknown NeurIPS track.")
  assert(track != "workshop" or workshop-title != none, message: "Set workshop-title.")
  let submission = review and not preprint
  let anonymous = submission and if anonymous == auto {
    track not in ("creativeai", "education")
  } else { anonymous }
  let notice = if preprint { [Preprint.] } else if submission {
    [Submitted to #conference Do not distribute.]
  } else {
    [#conference #tracks.at(track)]
  }
  set document(title: title, keywords: keywords, author: if anonymous { () } else { authors.map(a => a.name) })
  set page(
    paper: "us-letter", margin: (x: 1.5in, y: 1in),
    footer-descent: 0pt,
    footer: context if counter(page).get().first() == 1 {
      place(top + left, dy: 14.5pt, text(size: 8pt, notice))
    } else {
      place(top + center, dy: 23pt, counter(page).display())
    },
  )
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  set par(justify: true, leading: 4.18pt, spacing: 9.66pt)
  set math.equation(numbering: "(1)")
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, hyphenate: false, weight: "bold")
  show heading: set par(justify: false)
  show heading: set block(above: 16pt, below: 10pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 20pt, below: 16.7pt)
  set figure(gap: 9pt)
  set figure.caption(separator: [: ])
  show figure.where(kind: table): set figure.caption(position: top)
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 4pt)
  show bibliography: set text(size: 9pt)
  show bibliography: set par(leading: 3.9pt, spacing: 7pt)
  show par.line: set text(font: sans, size: 6pt, weight: "regular")

  // The title rules sit at 79.2 and 132.4 pt for a single-line title.
  block(width: 100%, inset: (top: 7.2pt), below: 17.2pt, {
    set align(center)
    set par(justify: false, leading: 8.2pt, spacing: 0pt)
    rect(width: 100%, height: 4pt, fill: black, stroke: none)
    v(18.1pt)
    text(size: 17.215pt, weight: "bold", hyphenate: false, title)
    v(18.9pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(29.1pt)
    set par(leading: 4.18pt)
    if anonymous {
      [*Anonymous Author(s)* \ Affiliation \ Address \ #text(font: mono)[email]]
    } else if authors.len() > 0 {
      grid(columns: (1fr,) * calc.min(2, authors.len()), gutter: 10pt,
        ..authors.map(a => [
          *#a.name* \ #a.affiliation
          #if "address" in a { linebreak() + a.address }
          #if a.email != "" { linebreak() + text(font: mono, size: 9pt, a.email) }
        ]))
    }
    v(33pt)
    text(weight: "bold", size: 11.955pt)[Abstract]
  })
  set par.line(numbering: "1", number-margin: left, number-align: right, number-clearance: 10pt) if submission
  pad(bottom: 16.6pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
