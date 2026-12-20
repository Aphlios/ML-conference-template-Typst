// ICML 2027. The template PDF uses a 0.77 in left margin and a 6.75 in block.
#let bib-style = read("icml.csl", encoding: none)
// Opt into bundled typefaces on machines without the default system fonts.
#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  volume: none, font: if builtin { "Libertinus Serif" } else { "Times New Roman" }, corresponding: 0,
  body,
) = {
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  set par(justify: true, leading: 5.18pt, spacing: 11.16pt)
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
      set text(fill: rgb("#b3b3b3"))
      for i in range(55) {
        let n = str(start + i)
        place(top + left, dx: 25.55pt, dy: 69.95pt + 11.955pt * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  set heading(numbering: "1.1.")
  show heading: set text(size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  show heading: set block(above: 16pt, below: 11pt, sticky: true)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: 19.7pt, below: 12.6pt)
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 3): it => {
    show regex("[a-z]+"): w => text(size: .8em, upper(w.text))
    it
  }
  set footnote.entry(separator: line(length: 57.6pt, stroke: .4pt))
  show footnote.entry: set text(size: 8.966pt)
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8.966pt)
  show figure.caption: it => {
    if it.numbering == none or it.supplement == none {
      it
    } else {
      [#emph[#it.supplement #counter(figure.where(kind: it.kind)).display(it.numbering).] #it.body]
    }
  }
  set figure(gap: 9pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show cite: set text(fill: rgb("#000080"))
  show link: set text(fill: rgb("#000080"))

  let affiliations = authors.map(a => a.affiliation).dedup()
  let marker(aff) = super(str(1 + affiliations.position(a => a == aff)))
  place(top + center, scope: "parent", float: true, clearance: 26.45pt, block(width: 100%, {
    set align(center)
    set par(justify: false, leading: 8.17pt, spacing: 0pt)
    v(5pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(18.12pt)
    text(size: 14.346pt, weight: "bold", hyphenate: false, title)
    v(18.75pt)
    rect(width: 100%, height: 1pt, fill: black, stroke: none)
    v(23.2pt)
    if review {
      [*Anonymous Authors*#super[1]]
    } else {
      authors.map(a => [*#a.name*#marker(a.affiliation)]).join(h(10pt))
    }
  }))
  // A float reserves space in column one and grows with the list of affiliations.
  place(bottom + left, float: true, clearance: 10pt, block(width: 100%, {
    set text(size: 8.966pt)
    set par(leading: 3.87pt, spacing: 13.85pt)
    line(length: 57.6pt, stroke: .4pt)
    v(1.8pt)
    h(11.4pt)
    if review {
      [#super[1]Anonymous Institution, Anonymous City, Anonymous Region, Anonymous Country.
        Correspondence to: Anonymous Author \<anon.email\@domain.com>.]
    } else if authors.len() > 0 {
      let contact = authors.at(corresponding)
      affiliations.map(a => [#marker(a)#a]).join([. ])
      [. Correspondence to: #contact.name \<#contact.email>.]
    }
    parbreak()
    if review {
      [Preliminary work. Under review by the International Conference on Machine Learning (ICML). Do not distribute.]
    } else {
      [_Proceedings of the 44th International Conference on Machine Learning_, Rio de Janeiro, Brazil.
        #if volume != none [PMLR #volume, ]2027. Copyright 2027 by the author(s).]
    }
  }))
  block(width: 100%, below: 29.75pt, inset: (x: 19.93pt), {
    align(center, text(size: 11.955pt, weight: "bold")[Abstract])
    v(0.65pt)
    abstract
  })
  body
}
