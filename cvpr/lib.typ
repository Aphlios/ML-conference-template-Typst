#import "support/inspection.typ": report, checkpoint, end-main
#import "support/manuscript.typ": ai-disclosure, ethics, impact, reproducibility
#import "support/panels.typ": subfigures, subtables, subfigure, subtable
#import "support/references.typ": refs
#import "support/listing.typ": listing
#import "support/authors.typ" as credits
#import "support/algorithm.typ" as algo
#import algo: algorithm, input, output, step, for-loop, while-loop, if-else, repeat-until, return-value, comment
#import "support/bibliography.typ": bib-data
#import "support/manuscript.typ": paper-settings, named-only, acknowledgments, funding, author-contributions

// CVPR 2027. Dimensions in PDF points unless an inch unit is explicit.
// Typst leading excludes the text box between the top edge and the baseline.
#let tex-pt = 1in / 72.27
#let leading = (12 - 7) * tex-pt
#let bib-style = read("cvf.csl", encoding: none)
#let link-color = rgb("#367dbd")
#let review-color = rgb("#8080ff")

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
  sans: ("Nimbus Sans", "TeX Gyre Heros", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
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

// Use the same heading skips for the main text, appendices and supplement.
#let backmatter(body) = {
  // Keep the body leading and use 14pt and 12pt heading baselines.
  show heading.where(level: 1): set text(top-edge: 14 * tex-pt - leading)
  show heading.where(level: 1): set block(above: leading + 10 * tex-pt, below: leading + 7 * tex-pt)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading.where(level: 2): set text(top-edge: 12 * tex-pt - leading)
  show heading.where(level: 2): set par(spacing: leading + 8 * tex-pt)
  show heading.where(level: 2): set block(above: auto, below: leading + 5 * tex-pt)
  show heading.where(level: 3): set par(spacing: leading + 6 * tex-pt)
  show heading.where(level: 3): set block(above: auto, below: leading + 3 * tex-pt)
  body
}

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Appendix])
  backmatter(body)
}

// The kit's supplementary title spans both columns without a byline.
#let supplementary(body) = {
  pagebreak(weak: true)
  checkpoint("supplement")
  // Only the page number restarts in sec/X_suppl.tex.
  counter(page).update(1)
  state("cvpr.supplement", false).update(true)
  let size = 14.4 * tex-pt
  place(top + center, scope: "parent", float: true, clearance: size + leading, block(width: 100%)[
    #set align(center)
    #set par(justify: false, first-line-indent: 0pt, leading: 18 * tex-pt - .7 * size)
    #set par.line(numbering: none)
    #set text(size: size)
    #context text(weight: "bold", document.title)
    #v(.5em)
    Supplementary Material
  ])
  backmatter(body)
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

#let statements = thm.amsthmst.with(
  above: leading + 8 * tex-pt, below: leading + 8 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  serif: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  backrefs: true, page-numbers: auto, rebuttal: false, response: none,
  body,
) = {
  let reply = rebuttal or response != none
  let review = review or reply
  let abstract = if reply { none } else { abstract }
  let pages = if page-numbers == auto {
    review and not reply or sys.inputs.at("page-numbers", default: "") == "on"
  } else { page-numbers }
  let authors = credits.prepare(authors, affiliations)
  set document(
    title: title,
    author: if review { () } else { authors.map(a => a.name) },
    keywords: if review { () } else { keywords },
  )
  set text(font: serif, size: 9.963pt, lang: "en", top-edge: .7em, bottom-edge: 0pt)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set text(overhang: false)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: 12 * tex-pt)
  // CVF uses compact lists with the marker at the left margin.
  set list(indent: 0pt, body-indent: .5em, spacing: leading)
  set enum(indent: 0pt, body-indent: .5em, spacing: leading)
  set table(stroke: .4 * tex-pt, inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  set columns(gutter: .3125in)
  let marks = {
    set text(font: sans, fill: review-color, size: 8.966pt)
    set par(justify: false)
    for x in (29.75pt, 577.5pt) {
      place(top + left, dx: x - 27pt, dy: 21.6pt, block(width: 54pt, align(center)[CVPR]))
    }
    place(top + center, dy: 38.4pt, text(size: 7.970pt, weight: "bold")[
      CVPR 2027 Submission. CONFIDENTIAL REVIEW COPY. DO NOT DISTRIBUTE.
    ])
  }
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: .8125in, top: 75pt, bottom: 1.125in),
    background: if review { marks },
    footer-descent: 23pt,
    footer: if pages { context align(center, counter(page).display()) },
  )
  set heading(numbering: "1.1.")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set text(weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 2): set text(size: 10.959pt)
  show heading.where(level: 3): set text(size: 9.963pt)
  show heading: it => block(sticky: true)[
    #if it.numbering != none { counter(heading).display(it.numbering) + h(.25em) }#it.body
  ]
  show link: set text(fill: link-color)
  show ref: set text(fill: link-color)
  show cite: set text(fill: link-color)

  // Article defaults from size10.clo and the caption package.
  let illustrations = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show illustrations: set figure(gap: 10 * tex-pt)
  show illustrations: set place(clearance: 20 * tex-pt)
  show illustrations: set par.line(numbering: none)
  show figure.where(kind: table): set figure.caption(position: top)
  show illustrations: set figure.caption(separator: [. ])
  // Body boxes end at the baseline. Reserve the normal depth here and
  // leave it in the caption leading so it is counted only once.
  let body-depth = .2 * 10 * tex-pt
  let in-text = 12 * tex-pt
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
    show regex("⋮[^⋮]+⋮"): token => context {
      let key = label(token.text.trim("⋮"))
      let citations = query(cite.where(key: key)).filter(c => c.form != none)
      let pages = (:)
      for c in citations {
        let location = c.location()
        // Body and supplement both start at 1. Deduplicate physical pages only.
        let key = str(location.page())
        let prefix = if state("cvpr.supplement", false).at(location) { "S" } else { "" }
        let number = prefix + str(counter(page).at(location).first())
        if key not in pages { pages.insert(key, link(location, number)) }
      }
      if backrefs and pages.len() > 0 {
        h(.3em)
        text(fill: link-color, pages.values().join([, ]))
      }
    }
    it
  }
  let bib-leading = (11 - 9 * .7) * tex-pt
  show bibliography: set text(size: 9 * tex-pt)
  show bibliography: set par(leading: bib-leading, spacing: bib-leading + 1 * tex-pt, first-line-indent: 0pt)
  set footnote.entry(
    separator: line(length: 40%, stroke: .4 * tex-pt),
    clearance: 9 * tex-pt, indent: 1em, gap: 3.9 * tex-pt,
  )
  show footnote.entry: set text(size: 8 * tex-pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.9 * tex-pt)
  set math.equation(numbering: "(1)")
  // Keep equation tags in the body face and preserve reference numbering.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }
  show math.equation.where(block: true): set block(spacing: 10 * tex-pt)

  if reply {
    // The CVF rebuttal has a compact title without a byline, abstract or folio.
    set heading(numbering: "A.1.", supplement: [Appendix])
    place(top + center, scope: "parent", float: true, clearance: 1em,
      block(width: 100%, align(center, text(size: 12 * tex-pt, weight: "bold", title))))
  } else {
    place(top + center, scope: "parent", float: true, clearance: 33 * tex-pt, block(width: 100%)[
      #set align(center)
      #set par(justify: false, first-line-indent: 0pt, leading: 6.9pt)
      #v(.375in + leading)
      #text(size: 14.346pt, weight: "bold", title)
      #let author-leading = (14 - 12 * .7) * tex-pt
      #set par(leading: author-leading, spacing: author-leading)
      #if review or authors.len() > 0 { v(24 * tex-pt) }
      #set text(size: 12 * tex-pt)
      #if review {
        [Anonymous CVPR submission]
      } else if authors.len() > 0 {
        for row in authors.chunks(2) {
          grid(
            columns: (1fr,) * row.len(), gutter: 10pt,
            ..row.map(a => [
              #credits.name(a)
              #if a.affiliation != "" { linebreak() + a.affiliation }
              #if a.email != "" { linebreak() + text(font: mono, size: 8.966pt, a.email) }
            ]),
          )
        }
        credits.notes(authors)
      }
    ])

  }
  if abstract != none and abstract != [] {
    align(center, text(size: 11.955pt, weight: "bold")[Abstract])
    v(12 * tex-pt)
  }
  set par.line(
    // The two outer margins in the kit have slightly different offsets.
    numbering: n => move(dx: -1.64pt,
      text(font: sans, size: 7.970pt, weight: "bold", fill: review-color,
        "0" * calc.max(0, 3 - str(n).len()) + str(n))),
    number-clearance: 19.56pt,
  ) if review
  if abstract != none and abstract != [] {
    // The kit adds one blank line before the regular section spacing.
    block(inset: (bottom: 12 * tex-pt), text(style: "italic", abstract))
  }
  paper-settings.update((venue: "cvpr", private: review))
  report("cvpr", authors, review, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  backmatter(statements(if response == none { body } else { response }))
}

#let rebuttal = paper.with(rebuttal: true)
