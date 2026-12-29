#import "support/acm.typ" as acm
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

// SIGGRAPH 2027 — acmtog layout. See NOTES.md for the official sources.
#let bib-style = read("siggraph.csl", encoding: none)
#let publication = [ACM Trans. Graph.]

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Linux Libertine O", "Libertinus Serif"),
  display: ("Linux Biolinum O", "Libertinus Sans", "Libertinus Serif"),
  mono: ("Inconsolatazi4", "Inconsolata", "DejaVu Sans Mono"),
  equation: ("Libertinus Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let tex-fonts = not builtin and sys.inputs.at("acm-fonts", default: "") == "tex"
#let families(role) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if tex-fonts {
    if role in ("equation", "mono") { return names.last() }
    return names.first()
  }
  names
}
#let serif = families("serif")
#let display = families("display")

// acmart places a continuous ruler in each outer margin, including beside
// illustrations, the full-width title, and blank space.
#let rulers = context {
  let page-no = counter(page).get().first()
  let count = 57
  // The acmtog ruler starts at the same height on every sheet.
  let y = 87.1pt
  let width = if page.flipped { page.height } else { page.width }
  let height = if page.flipped { page.width } else { page.height }
  let pitch = calc.min(10.959pt, (height - y - 1in) / (count - 1))
  set text(fill: rgb("#ff0000"), size: 5.98pt, top-edge: "baseline", bottom-edge: "baseline")
  for (side, x) in (25.8pt, width - 31.9pt).enumerate() {
    let start = (2 * (page-no - 1) + side) * count + 1
    for i in range(count) {
      place(top + left, dx: x, dy: y + i * pitch, str(start + i))
    }
  }
}

// acmart uses amsart's 9 TeX point body on an 11 point baseline.
// Typst block skips replace the normal leading between text runs.
#let tex-pt = 1in / 72.27
#let baseline = 11 * tex-pt
#let leading = baseline - .9 * 9 * tex-pt
#let paragraph-indent = 9 * tex-pt
#let medium-skip = leading + .35 * baseline
#let half-line-skip = leading + .5 * baseline
#let proof-space = leading + 6 * tex-pt

// Use once before the first appendix. Keep figure, table and equation counters.
#let appendix(body) = {
  checkpoint("appendix")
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

// acmart uses a shared sequence per section and indents theorem heads.
#let theorem-indent = paragraph-indent
#let acm-plain = thm.plain-style + (
  format-head: smallcaps, format-note: smallcaps, indent: theorem-indent,
)
#let acm-definition = thm.remark-style + (
  format-note: thm.remark-style.format-head, indent: theorem-indent,
)
#let statements = thm.amsthmst.with(
  shared: true, within: 1, above: half-line-skip, below: half-line-skip,
  base-styles: (plain: acm-plain, definition: acm-definition, remark: acm-definition),
  proof: (format-head: smallcaps, indent: theorem-indent, above: proof-space, below: proof-space),
)

// Add a period after a title or run-in heading only when its last
// visible text lacks punctuation. Keep the original formatting intact.
#let period-after(part) = {
  if type(part) == content {
    if part.func() == [].func() {
      return period-after(part.children.rev().find(c => c.func() != [ ].func()))
    }
    if part.has("child") { return period-after(part.child) }
    if part.has("body") { return period-after(part.body) }
    if part.func() == text { part = part.text }
  }
  if type(part) != str or not part.trim().ends-with(regex("[.?!]$")) { [.] }
}

// Keep older imports working without inserting a balancing float.
#let balance-short-page(it, top-margin, bottom-margin) = it

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (), review: true,
  paper-id: "0000", running-title: none,
  concepts: none, doi: none, running-authors: auto,
  teaser: none, journal: publication,
  rights: none, print-reference: true, publication-year: 2027,
  volume: none, issue: none, article-number: none, publication-date: none,
  // Kept for existing callers. Typst fills the last page in reading order.
  balance: false, body,
) = {
  let authors = credits.prepare(authors, affiliations)
  let concepts = acm.ccs(concepts)
  let production = not review
  let journal = if review { publication } else {
    acm.journal-info(journal, volume, issue, article-number, publication-date)
  }
  let year = if production { publication-year } else { 2027 }
  let names = authors.map(a => a.name)
  let byline = if review { [Anonymous Author(s)] } else { names.join(", ", last: " and ") }
  let short-title = if running-title == none { title } else { running-title }
  set document(title: title, author: if review { () } else { names }, keywords: keywords)
  set text(font: serif, size: 9 * tex-pt, top-edge: 0.7em, bottom-edge: -0.2em, lang: "en")
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: leading, first-line-indent: paragraph-indent)
  set columns(gutter: 23.91pt)

  let short-authors = if review { [Anon. Submission Id: #paper-id] }
    else if running-authors != auto { running-authors }
    else if names.len() > 2 { [#names.first() et al.] }
    else { byline }
  set page(
    paper: "us-letter", columns: 2,
    margin: (x: 51.8pt, top: 82.2pt, bottom: 98.7pt),
    background: if review { rulers },
    header-ascent: 19.3pt,
    header: context {
      set text(font: display, size: 6.97pt)
      let n = counter(page).get().first()
      if n > 1 {
        if calc.even(n) {
          [#if review [#n #h(0.8em) • #h(0.8em)]#short-authors]
        } else {
          align(right)[#short-title#if review [#h(0.8em) • #h(0.8em) #n]]
        }
      }
    },
    footer-descent: 17.75pt,
    footer: context {
      set text(size: 6.97pt)
      let n = counter(page).get().first()
      align(if calc.odd(n) { right } else { left })[
        #journal#if review [ Submission ID: #paper-id • #n]
      ]
    },
  )

  set heading(numbering: "1.1")
  show heading: set text(font: display, size: 9.96pt, weight: "regular")
  // Use the body's descender depth so that the 12pt heading baseline
  // and the 11pt body baseline also hold at a change of text size.
  let depth = .2 * 9 * tex-pt
  let heading-top = 12 * tex-pt - leading - depth
  let before-heading = leading + .75 * baseline
  let after-heading = leading + .25 * baseline
  // Use the subsection skip after text and the section's own space after a heading.
  show heading.where(level: 2): set par(spacing: before-heading)
  show heading: it => {
    let num = if it.numbering != none { context counter(heading).display(it.numbering) + h(1em) }
    if it.level < 3 {
      let above = if it.level == 1 { before-heading } else { auto }
      block(sticky: true, above: above, below: after-heading, {
        set text(top-edge: heading-top, bottom-edge: -depth)
        set par(first-line-indent: 0pt, justify: false)
        num
        it.body
      })
    } else {
      // Run in with the next line, respecting explicit paragraph breaks.
      // Scope the paragraph skip to the anchor so the heading stays run-in.
      {
        set par(spacing: half-line-skip)
        block(height: 0pt, sticky: true, above: auto, below: 0pt)[]
      }
      text(font: display, size: 9 * tex-pt, weight: "regular", style: "italic", {
        num
        it.body
        period-after(it.body)
      })
      h(3.5 * tex-pt, weak: true)
    }
  }

  // First-level labels start at or after the paragraph indent. Nested items
  // need only their own marker width and the four-point label separation.
  set list(
    marker: ([•], [*–*], [∗], [·]),
    indent: paragraph-indent + 6.5 * tex-pt, body-indent: 4 * tex-pt, spacing: leading,
  )
  set enum(numbering: "(1.a.i.A)", indent: paragraph-indent, body-indent: 4 * tex-pt, spacing: leading)
  let lists = selector(list).or(enum)
  show lists: it => {
    set list(indent: 0pt)
    set enum(indent: 0pt)
    block(spacing: leading + .175 * baseline, it)
  }
  set footnote.entry(
    separator: line(length: 48 * tex-pt, stroke: .4 * tex-pt),
    clearance: 7 * tex-pt, gap: 1.7 * tex-pt,
  )
  show footnote.entry: set text(size: 7 * tex-pt)
  show footnote.entry: set par(leading: 1.7 * tex-pt, first-line-indent: 0pt)
  show math.equation.where(block: true): set block(spacing: medium-skip)

  // Use the natural amsart skips. Keep the outer space out of the
  // illustration's own blocks, and leave placement and scope to the author.
  let figures = selector(figure.where(kind: image)).or(figure.where(kind: table))
  show figures: set figure(gap: 12 * tex-pt)
  show figures: set place(clearance: 15 * tex-pt)
  // The body box already includes the descender. Restore leading on return to text.
  let in-text = 12 * tex-pt
  show figures: it => {
    if it.placement == none {
      block(width: 100%, above: in-text, below: in-text + leading, it)
    } else { it }
  }
  set table(inset: (x: 5 * tex-pt, y: leading / 2), stroke: .4 * tex-pt)
  show table: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show captions: set figure.caption(separator: [.#h(.5em)])
  // The caption strut uses a 70/30 split above and below its baseline.
  let caption-line = 10 * tex-pt
  show captions: set text(
    font: display, size: 8 * tex-pt,
    top-edge: .7 * caption-line, bottom-edge: -.3 * caption-line,
  )
  show captions: set par(leading: 0pt, first-line-indent: 0pt, justify: true)
  show captions: it => layout(region => {
    if measure(it).width > region.width {
      align(start, block(width: 100%, it))
    } else {
      align(center, it)
    }
  })
  show bibliography: set text(size: 6.97pt)
  show bibliography: set par(first-line-indent: 0pt, leading: 1.70pt, spacing: 1.70pt)
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: serif)
    it
  }

  place(top + left, float: true, scope: "parent", clearance: 5.9pt, {
    set text(font: display)
    set par(justify: false, first-line-indent: 0pt, leading: 8.19pt, spacing: 0pt)
    text(size: 17.215pt, top-edge: 8.3pt, title)
    if review or authors.len() > 0 { v(9 * tex-pt) }
    set text(size: 11.96pt)
    set par(leading: 3.19pt, spacing: 3.19pt)
    if review {
      [ANONYMOUS AUTHOR(S) #linebreak() SUBMISSION ID: #paper-id]
    } else {
      for a in authors {
        par[#credits.name(a, uppercase: true)#if a.affiliation != "" {
          [, #text(size: 9.96pt, a.places.join([, ]))]
        }]
      }
      credits.notes(authors)
    }
    if teaser != none {
      v(.7 * baseline)
      teaser
    }
  })

  // Reserve bottom-of-column space for publication details without
  // assigning a license or a DOI to an unpublished draft.
  place(bottom + left, float: true, clearance: 7pt, block(width: 100%, {
    set text(size: 6.97pt)
    set par(leading: 1.7pt, spacing: 2pt, first-line-indent: 0pt)
    line(length: 100%, stroke: 0.4pt)
    if production and rights != none { rights; parbreak() }
    [#emph(journal)]
    if not review {
      let emails = authors.map(a => a.at("email", default: "")).filter(e => e != "")
      if emails.len() > 0 { [ Authors’ addresses: #emails.join(", ").] }
    }
    if production and doi != none { linebreak(); acm.doi-link(doi) }
  }))

  {
    set text(size: 7.97pt)
    set par(leading: 2.79pt, spacing: medium-skip, first-line-indent: 0pt)
    abstract
    if concepts != none { par[*CCS Concepts:* #concepts] }
    if keywords.len() > 0 { par[Additional Key Words and Phrases: #keywords.join(", ")] }
  }
  if print-reference {
    block(above: medium-skip, below: leading + .7 * baseline, {
      set text(size: 7.97pt)
      set par(leading: 2.79pt, first-line-indent: 0pt)
      let pages = context {
        let n = counter(page).final().first()
        [#n #if n == 1 [page] else [pages].]
      }
      [*ACM Reference Format:* #linebreak()
        #byline. #year. #title#period-after(title) #emph(journal) #pages]
      if production and doi != none { [ #acm.doi-link(doi)] }
    })
  }
  paper-settings.update((venue: "siggraph", private: review))
  report("siggraph", authors, review, paper-id,
    features: (ccs: concepts not in (none, "", []), keywords: keywords.len() > 0))
  show: algo.styles.with(separator: [ ], clearance: 15 * tex-pt)
  statements(body)
}
