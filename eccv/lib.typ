#import "support/algorithm.typ" as algo
#import algo: algorithm, input, output, step, for-loop, while-loop, if-else, repeat-until, return-value, comment
#import "support/bibliography.typ": bib-data
#import "support/manuscript.typ": paper-settings, named-only, acknowledgments, funding, author-contributions

// ECCV 2026, LNCS manuscript with a cropped review edition.
// Typst leading excludes the text box between the top edge and the baseline.
#let tex-pt = 1in / 72.27
#let leading = (12 - 7) * tex-pt
#let bib-style = read("lncs.csl", encoding: none)
#let review-blue = rgb("#1f7dd9")

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  display: ("Latin Modern Roman 12", "Latin Modern Roman", "New Computer Modern"),
  sans: ("Latin Modern Sans 8", "Latin Modern Sans", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("Latin Modern Mono 9", "Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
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

#let appendix(body) = {
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

#let lncs = thm.plain-style + (format-note: thm.plain-style.format-head)
#let statements = thm.amsthmst.with(
  above: leading + 7 * tex-pt, below: leading + 7 * tex-pt,
  proof: (above: leading + 7 * tex-pt, below: leading + 7 * tex-pt, qed: none),
  base-styles: (plain: lncs, definition: lncs), styles: (example: "remark"),
)

#let paper(
  title: [], authors: (), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  running-authors: none, serif: families("serif"), sans: families("sans", system: "Arial"),
  mono: families("mono"), backrefs: auto, orcid-icon: none,
  body,
) = {
  let backrefs = if backrefs == auto { review } else { backrefs }
  let display = if serif == font-order.serif { families("display") } else { serif }
  set document(title: title, author: if review { () } else { authors.map(a => a.name) })
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: 15 * tex-pt)
  // LNCS uses a bold dash at the first level and a bullet at the second.
  set list(marker: ([*–*], [•]), indent: .7em, body-indent: .5em, spacing: leading)
  set enum(indent: .45em, body-indent: .5em, spacing: leading)
  show selector(list).or(enum): it => block(spacing: leading + 8 * tex-pt, it)
  set table(stroke: .4 * tex-pt, inset: (x: 1.4 * tex-pt, y: 2.35 * tex-pt))
  show table: set text(size: 9 * tex-pt)
  show table: set par(first-line-indent: 0pt, justify: false, leading: 4.7 * tex-pt)
  let page-width = if review { 146mm } else { 8.5in }
  let page-height = if review { 217mm } else { 11in }
  let left-inset = if review { 12mm } else { 134.76pt }
  let top-inset = if review { 12mm } else { 115.8pt }
  let running-head = context {
    set text(size: 8.966pt)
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
  show heading.where(level: 1): set text(font: display, size: 11.955pt)
  show heading.where(level: 2): set text(size: 9.963pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading.where(level: 3): set heading(numbering: none)
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): set text(size: 9.963pt, weight: "regular", style: "italic")
  // LNCS heading skips plus the 5 TeX pt between text edges.
  let section-leading = (14 - 12 * .7) * tex-pt
  show heading.where(level: 1): set par(leading: section-leading)
  show heading.where(level: 1): set block(above: section-leading + 18 * tex-pt, below: 17 * tex-pt)
  // Following a section directly, keep its trailing space instead of a second skip.
  show heading.where(level: 2): set par(spacing: 23 * tex-pt)
  show heading.where(level: 2): set block(above: auto, below: 13 * tex-pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(1.125em) }#it.body
  ]
  // Run-in headings should have the first sentence on the next source line.
  show heading.where(level: 3): it => {
    // Scope the paragraph skip to the anchor so the heading stays run-in.
    {
      set par(spacing: 23 * tex-pt)
      block(height: 0pt, sticky: true, above: auto, below: 0pt)[]
    }
    it.body
    h(.5em)
  }
  show heading.where(level: 4): it => [#v(17 * tex-pt, weak: true)#it.body#h(.5em)]
  show cite: set text(fill: if review { review-blue } else { black })

  // LNCS uses 8 mm for both inline and floating illustrations.
  let illustrations = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show illustrations: set figure(gap: 10 * tex-pt)
  show illustrations: set place(clearance: 8mm)
  show illustrations: set par.line(numbering: none)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show illustrations: set figure.caption(separator: [: ])
  // Body boxes end at the baseline. Reserve the normal depth here and
  // leave it in the caption leading so it is counted only once.
  let body-depth = .2 * 10 * tex-pt
  let in-text = 8mm
  show illustrations: it => {
    if it.placement == none {
      block(above: in-text + body-depth, below: in-text + leading, it)
    } else { it }
  }
  // The caption strut uses a 70/30 split above and below its baseline.
  let caption-line = 11 * tex-pt
  show captions: set text(
    size: 9 * tex-pt, weight: "regular", style: "normal",
    top-edge: .7 * caption-line, bottom-edge: body-depth - .3 * caption-line,
  )
  show captions: set par(first-line-indent: 0pt, leading: body-depth)
  show captions: caption => layout(size => {
    // Keep a custom separator and omit the label on unnumbered captions.
    let caption = if caption.numbering == none or caption.supplement == none {
      caption.body
    } else {
      strong([#caption.supplement~#caption.counter.display(caption.numbering)#caption.separator]) + caption.body
    }
    if measure(caption).width > size.width {
      set par(justify: true)
      align(start, block(width: 100%, caption))
    } else {
      align(center, caption)
    }
  })

  // The local CSL appends a key marker to each entry. Both @key and
  // explicit #cite calls produce cite locations. Link once per printed page.
  show bibliography: it => {
    // CSL emits the DOI prefix separately. Keep internal page links in Roman.
    show "https://doi.org/": set text(font: mono)
    show link: it => {
      set text(font: mono) if type(it.dest) == str
      it
    }
    show regex("⋮[^⋮]+⋮"): token => context {
      let key = label(token.text.trim("⋮"))
      let citations = query(cite.where(key: key)).filter(c => c.form != none)
      let pages = (:)
      for c in citations {
        let location = c.location()
        let number = str(counter(page).at(location).first())
        if number not in pages { pages.insert(number, location) }
      }
      if backrefs and pages.len() > 0 {
        h(.3em)
        text(fill: review-blue, pages.pairs().map(((n, dest)) => link(dest, n)).join([, ]))
      }
    }
    it
  }
  let bib-leading = (11 - 9 * .7) * tex-pt
  show bibliography: set text(size: 9 * tex-pt)
  show bibliography: set par(leading: bib-leading, spacing: bib-leading, first-line-indent: 0pt)
  set footnote.entry(
    separator: line(length: 20mm, stroke: .4 * tex-pt),
    clearance: 9 * tex-pt, indent: 1em, gap: 4.7 * tex-pt,
  )
  show footnote.entry: set text(size: 9 * tex-pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.7 * tex-pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }
  show math.equation.where(block: true): set block(spacing: 10 * tex-pt)

  // Both rulers follow the same line counter across the 122 mm type area.
  set par.line(numbering: n => {
    let mark = text(font: sans, size: 6.974pt, fill: review-blue,
      "0" * calc.max(0, 3 - str(n).len()) + str(n))
    box(width: 0pt, move(dx: 138.03mm, mark))
    mark
  }, number-clearance: 6.04mm) if review

  // Put the title before any top figures, leaving page styles and breaks
  // in the manuscript under the author's control.
  let small-leading = (11 - 9 * .7) * tex-pt
  let list-skip = (8 + 2) * tex-pt
  let abstract-skip = list-skip + 3.5mm
  let front = block(width: 100%, {
    v(-3pt) // The title starts at the type area edge, before the body inset.
    // The title center and abstract list each contribute their own skip.
    block(width: 100%, below: list-skip + abstract-skip + small-leading)[
      #set align(center)
      #set par(justify: false, first-line-indent: 0pt, spacing: 0pt)
      #text(font: display, size: 14.346pt, weight: "bold", hyphenate: false, title)
      #if review or authors.len() > 0 { v(8mm + leading) }
      #if review {
        [Anonymous ECCV 2026 Submission]
        v(3.5mm + small-leading)
        text(size: 8.966pt)[Paper ID \##paper-id]
      } else if authors.len() > 0 {
        let places = authors.map(a => a.affiliation).dedup()
        let label(i) = if places.len() > 1 { super(str(i + 1)) }
        let identifier(a) = {
          let id = a.at("orcid", default: none)
          if id != none and id != "" {
            let value = id.replace(regex("^https://orcid.org/"), "")
            assert(value.match(regex("^[0-9]{4}(-[0-9]{4}){2}-[0-9]{3}[0-9X]$")) != none,
              message: "Use the hyphenated ORCID iD or its https://orcid.org/ URL.")
            let badge = if orcid-icon != none { orcid-icon } else { super[ORCID] }
            h(.15em)
            link("https://orcid.org/" + value, badge)
          }
        }
        authors.map(a => a.name + label(places.position(p => p == a.affiliation)) + identifier(a)).join(
          [, ], last: if authors.len() > 2 { [, and ] } else { [ and ] },
        )
        v(3.5mm + small-leading)
        set text(size: 8.966pt)
        set par(leading: small-leading)
        for (i, institution) in places.enumerate() {
          if i > 0 { linebreak() }
          label(i)
          institution
          let emails = authors.filter(a => a.affiliation == institution and a.email != "")
          if emails.len() > 0 {
            linebreak()
            text(font: mono, size: 8.966pt, emails.map(a => a.email).join(", "))
          }
        }
      }
    ]

    if abstract != none and abstract != [] {
      block(inset: (x: 10mm))[
        #set text(size: 8.966pt)
        #set par(leading: small-leading, first-line-indent: 0pt)
        *Abstract.*#h(.5em)#abstract
        #if keywords.len() > 0 {
          block(above: small-leading + 11 * tex-pt)[*Keywords:*#h(.5em)#keywords.join([ · ])]
        }
      ]
    }
  })
  context {
    let margin = page.margin
    let width = page.width - margin.left.length - margin.right.length
    let height = page.height - margin.top.length - margin.bottom.length
    let gap = section-leading + if abstract != none and abstract != [] { abstract-skip } else { 18 * tex-pt }
    if measure(front, width: width).height + gap <= height {
      place(top + start, float: true, clearance: gap, front)
    } else {
      // Let a long author list or abstract break across pages.
      front
    }
  }
  paper-settings.update((venue: "eccv", private: review))
  show: algo.styles.with(separator: [ ], clearance: 8mm)
  statements(body)
}
