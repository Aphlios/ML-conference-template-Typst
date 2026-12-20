// ICLR 2027. The review ruler is a fixed page overlay in the official style.
#let bib-style = read("iclr.csl", encoding: none)
// The Times faces supplied by some systems have no smcp glyphs.
#let caps(body) = {
  show regex("[a-z]+"): it => text(size: .8em, upper(it.text))
  body
}

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
  sans: ("Nimbus Sans", "TeX Gyre Heros", "Arial", "Libertinus Serif"),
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

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  set par(justify: true, leading: 4.18pt, spacing: 10.16pt)
  let status = if review [Under review] else [Published]
  set page(
    paper: "us-letter", margin: (x: 1.5in, top: 81.6pt, bottom: 62.4pt),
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
  show math.equation.where(block: true): set block(above: 14.3pt, below: 15pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "regular", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 18pt, below: 14.4pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 22.1pt, below: 18pt)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1.08em)
    }
    caps(it.body)
  })
  set footnote.entry(separator: line(length: 144pt, stroke: .4pt))
  show footnote.entry: set text(size: 8.966pt)
  show figure: set par(spacing: 2pt)
  set figure.caption(separator: [: ])
  set figure(gap: 9pt)
  show figure.where(kind: table): set block(above: 24pt, below: 12.2pt)
  show table: set text(top-edge: 0.5em)
  show figure.where(kind: table): set figure(gap: 3.5pt)
  show figure.where(kind: table): set figure.caption(position: top)

  block(width: 100%, below: 18.7pt, {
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
  pad(bottom: 18.7pt, x: 36pt, abstract)
  // Keep first-page floats below the title and abstract. Within this single
  // column a column break has the effect of a physical page break.
  show pagebreak: it => colbreak(weak: it.weak)
  // Allow for the wider sentence spaces in TeX prose.
  set text(spacing: 110%) if font == "Times New Roman" or font == font-order.serif
  columns(1, body)
}
