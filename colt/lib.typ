// COLT 2026. The published class loads the 11 pt PMLR body style,
// even though the sample passes a 12pt option to the outer COLT class.
#let bib-style = read("references.csl", encoding: none)

// Simulate small caps when the installed Times face lacks the OpenType feature.
#let capitals(body) = {
  show regex("[a-z]+"): it => text(size: 0.8em, upper(it.text))
  body
}

#let theorem(kind: "Theorem", title: none, body) = {
  let sequence = counter("colt-theorem")
  sequence.step()
  block(spacing: 12pt)[
    *#kind #context sequence.display()#if title != none [ (#title)]*
    #emph(body)
  ]
}

#let proof(body) = block(spacing: 12pt)[
  *Proof* #body #h(1fr)#box(square(size: 0.65em, fill: black))
]

// Initials for the copyright line. Supply a custom value for compound surnames.
#let credit(author) = {
  let words = author.name.split()
  if words.len() <= 1 { return author.name }
  words.slice(0, -1).map(word => word.first() + ".").join(" ") + " " + words.last()
}

// Use a short text fragment if an explicit running title was omitted.
#let title-fragment(value) = {
  if type(value) == str { value }
  else if type(value) != content { "" }
  else if value.has("text") { value.text }
  else if value.has("children") { value.children.map(title-fragment).join() }
  else if value.has("body") { title-fragment(value.body) }
  else { " " }
}

#let ordinal(n) = {
  let suffix = if (11, 12, 13).contains(calc.rem(n, 100)) { "th" }
    else { ("th", "st", "nd", "rd").at(calc.rem(n, 10), default: "th") }
  str(n) + suffix
}

// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: if builtin { "Libertinus Serif" } else { ("Times New Roman", "Libertinus Serif") },
  year: 2026, volume: auto, editors: auto,
  running-authors: auto, copyright-authors: auto,
  body,
) = {
  let names = authors.map(a => a.name)
  let surnames = names.map(name => name.split().last())
  let short-authors = if running-authors == auto { surnames.join(" ") } else { running-authors }
  let credits = if copyright-authors == auto {
    authors.map(credit).join(", ", last: " & ")
  } else { copyright-authors }
  let short-title = if running-title == none { title } else { running-title }
  let vol = if volume != auto { volume } else if year == 2026 { 336 }
  let editors = if editors != auto { editors } else if year == 2026 {
    [Steve Hanneke and Tor Lattimore]
  }

  set bibliography(style: bib-style)
  set document(title: title, author: if review { () } else { names })
  set text(font: font, lang: "en", size: 10.909pt, top-edge: 0.68em, bottom-edge: 0pt, overhang: false)
  set page(
    paper: "us-letter",
    margin: (x: 1.25in, top: 92.07pt, bottom: 89.14pt),
    header-ascent: 44.11pt, footer-descent: 24.47pt,
    header: context {
      let n = counter(page).get().first()
      if n == 1 {
        set text(size: 7.97pt)
        let last = counter(page).final().first()
        [Proceedings of Machine Learning Research#if vol != none [ vol #vol:] else [ ]#box[1–#last, #year]]
        h(1fr)
        [#ordinal(year - 1987) Annual Conference on Learning Theory]
      } else {
        set text(size: 9.963pt)
        let label = if calc.odd(n) { short-title } else if not review { short-authors }
        if label != none {
          let running = capitals(label)
          if measure(running).width <= 6in {
            align(center, running)
          } else if calc.odd(n) {
            let words = title-fragment(label).split()
            let phrase = ""
            for word in words {
              let next = (phrase + " " + word).trim()
              if measure(capitals(next + "…")).width > 6in { break }
              phrase = next
            }
            align(center, capitals(phrase + "…"))
          } else if surnames.len() > 0 {
            align(center, capitals[#surnames.first() et al.])
          }
        }
      }
    },
    footer: context {
      if counter(page).get().first() == 1 {
        set text(size: 7.97pt)
        [© #year]
        if not review and names.len() > 0 {
          let by = if measure([© #year #credits.]).width > 6in { [#credit(authors.first()) _et al._] } else { credits }
          [ #by.]
        }
      } else {
        align(center, text(size: 9.963pt, counter(page).display()))
      }
    },
  )
  set par(justify: true, first-line-indent: 16.94pt, leading: 6.13pt, spacing: 6.13pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(spacing: 11pt)
  set heading(numbering: "1.1.")
  show heading: set par(justify: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 23.1pt, below: 13.33pt)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 2): set block(above: 20.5pt, below: 11.9pt)
  show heading.where(level: 3): set text(size: 10.909pt, weight: "regular")
  show heading.where(level: 3): set block(above: 19.1pt, below: 11.9pt)
  show heading.where(level: 3): it => capitals(it)
  set figure(gap: 10pt)
  show figure: set block(spacing: 14pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set figure.caption(separator: [: ])

  {
    set par(first-line-indent: 0pt, spacing: 0pt, justify: false)
    align(center)[
      #set text(size: 14.346pt, weight: "bold")
      #set par(leading: 8.175pt)
      #title
    ]
    v(29pt)
    if review {
      strong[author names withheld]
    } else {
      for (i, author) in authors.enumerate() {
        if i > 0 { v(13pt) }
        strong(author.name)
        h(1fr)
        text(size: 9.963pt, capitals(author.at("email", default: "")))
        let affiliation = author.at("affiliation", default: "")
        if affiliation != "" {
          v(6.1pt)
          text(size: 9.963pt, style: "italic", affiliation)
        }
      }
    }
    if review or editors != none {
      v(29.8pt)
      text(size: 9.963pt, if review {
        [*Editor:* Under Review for COLT #year]
      } else { [*Editors:* #editors] })
    }
    v(29.7pt)
    if abstract != none and abstract != [] {
      align(center, text(size: 11.955pt, weight: "bold")[Abstract])
      v(8.8pt)
    }
    block(inset: (x: 19.93pt), spacing: 0pt)[
      #set text(size: 9.963pt)
      #set par(justify: true, leading: 5.18pt, spacing: 6.7pt)
      #abstract

      #if keywords.len() > 0 [*Keywords:* #keywords.join(", ")]
    ]
  }
  body
}
