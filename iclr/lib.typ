// ICLR 2027. The review ruler is a fixed page overlay in the official style.
#let bib-style = read("iclr.csl", encoding: none)
// The Times faces supplied by some systems have no smcp glyphs.
#let caps(body) = {
  show regex("[a-z]+"): it => text(size: .8em, upper(it.text))
  body
}

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: if builtin { "Libertinus Serif" } else { "Times New Roman" },
  sans: if builtin { "Libertinus Serif" } else { "Arial" },
  mono: if builtin { "DejaVu Sans Mono" } else { "Courier New" },
  body,
) = {
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  set par(justify: true, leading: 4.18pt, spacing: 10.16pt)
  let status = if review [Under review] else [Published]
  set page(
    paper: "us-letter", margin: (x: 1.5in, top: 81.9pt, bottom: 62.1pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: {
      place(top + left, dy: 28.6pt)[#status as a conference paper at ICLR 2027]
      place(top + left, dy: 39.15pt, line(length: 100%, stroke: .4pt))
    },
    footer: context place(top + center, dy: 23.1pt, counter(page).display()),
    background: if review { context {
      let start = 54 * (counter(page).get().first() - 1)
      set text(font: sans, size: 7.97pt, weight: "bold", fill: rgb("#b3b3b3"))
      for i in range(54) {
        let n = str(start + i)
        place(top + left, dx: 73.13pt, dy: 81.78pt + 11.955pt * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "regular", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 16pt, below: 12pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 24.5pt, below: 16.6pt)
  show heading: it => caps(it)
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8pt)
  set figure.caption(separator: [: ])
  set figure(gap: 9pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show cite: set text(fill: rgb("#006400"))
  show link: set text(fill: rgb("#000080"))

  block(width: 100%, below: 16.5pt, {
    set par(justify: false, leading: 8.2pt, spacing: 0pt)
    text(size: 17.215pt, hyphenate: false, caps(title))
    v(24.3pt)
    set par(leading: 4.18pt)
    pad(x: 6pt, if review {
      [*Anonymous authors* \ Paper under double-blind review]
    } else if authors.len() > 0 {
      grid(columns: (1fr,) * calc.min(2, authors.len()), gutter: 10pt,
        ..authors.map(a => [
          *#a.name* \ #a.affiliation
          #if a.email != "" { linebreak() + text(font: mono, size: 9pt, a.email) }
        ]))
    })
    v(33.1pt)
    align(center, text(size: 11.955pt, caps[Abstract]))
  })
  pad(bottom: 14.3pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  columns(1, body)
}
