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

// ICLR 2027. The review ruler is a fixed page overlay in the official style.
#let bib-style = read("iclr.csl", encoding: none)
// Use the font's own small capitals and kerning.
#let caps(body) = smallcaps(body)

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

// TeX lengths use 72.27 points per inch. Typst leading excludes the text box.
#let tex-pt = 1in / 72.27
#let leading = (11 - 6.8) * tex-pt
#let paragraph-gap = leading + 6 * tex-pt

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  show heading.where(numbering: "A.1"): it => context {
    let number = counter(heading).display(it.numbering)
    let prefix = number + h(1em)
    let title = caps(it.body)
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + title))
  }
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

// Retain the named theorem styles for templates importing these helpers.
#let compact = thm.plain-style.format-head
#let tight = (
  plain: thm.plain-style + (format-head: compact),
  definition: thm.definition-style + (format-head: compact),
)
#let statements = thm.amsthmst.with(
  base-styles: tight,
  above: leading + 4 * tex-pt, below: leading + 4 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  let authors = credits.prepare(authors, affiliations)
  set document(title: title, keywords: keywords, author: if review { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Cancel the default 0.8em scaling for inline code.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: paragraph-gap)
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
      // Keep the fixed number of marks inside a shorter, rotated sheet.
      let height = if page.flipped { page.width } else { page.height }
      let pitch = calc.min(12 * tex-pt, (height - 81.78pt - 1in) / 53)
      for i in range(54) {
        let n = str(start + i)
        place(top + left, dx: 73.13pt, dy: 81.78pt + pitch * i, "0" * calc.max(0, 3 - n.len()) + n)
      }
    } },
  )
  set math.equation(numbering: "(1)")
  // Keep the default equation tag in the text face, with math glyphs unchanged.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  // Reserve the marker and label separation inside the first-level margin.
  let item-space = leading + 2 * tex-pt
  let margin = 36 * tex-pt
  set list(indent: margin - 1em, body-indent: .5em, spacing: item-space)
  set enum(indent: margin - 1.25em, body-indent: .5em, spacing: item-space)
  show selector(list).or(enum): it => block(spacing: paragraph-gap + 4 * tex-pt, it)
  show math.equation.where(block: true): set block(spacing: 7 * tex-pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "regular", hyphenate: false)
  show heading: set par(justify: false)
  // The section skips are specified in Times x-heights (0.45em at 10pt).
  let ex = 4.5 * tex-pt
  // A 12pt section title sits on a 14pt baseline.
  let section-leading = (14 - 12 * .68) * tex-pt
  let section-gap = section-leading + (paragraph-gap - leading) + 2 * ex
  show heading.where(level: 1): set par(leading: section-leading)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading: set par(spacing: paragraph-gap + 1.5 * ex)
  show heading: set block(above: auto, below: paragraph-gap + .5 * ex, sticky: true)
  show heading.where(level: 2): set par(spacing: paragraph-gap + 1.8 * ex)
  show heading.where(level: 2): set block(below: paragraph-gap + .8 * ex)
  show heading.where(level: 1): set text(size: 12 * tex-pt)
  show heading.where(level: 1): set block(above: section-gap, below: paragraph-gap + 1.5 * ex)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    caps(it.body)
  })
  set footnote.entry(separator: line(length: 144 * tex-pt, stroke: .4pt), clearance: 9 * tex-pt, gap: 4 * tex-pt)
  show footnote.entry: set text(size: 9 * tex-pt)
  show footnote.entry: set par(leading: (10 - 9 * .68) * tex-pt)

  // Keep in-flow spacing outside the artwork. Typst handles all placements,
  // including parent-scoped floats. Theorem anchors use a separate kind.
  let visuals = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  // The image caption starts on a fresh baseline after the class's caption skip.
  show figure.where(kind: image): set figure(gap: 10 * tex-pt + leading)
  show figure.where(kind: table): set figure(gap: 10 * tex-pt)
  show visuals: set place(clearance: 20 * tex-pt)
  // Body boxes end at the baseline. Allow for descenders before the art and leading after it.
  let in-text = 12 * tex-pt
  show visuals: it => {
    if it.placement == none {
      block(above: in-text + .2em, below: in-text + leading, it)
    } else { it }
  }
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show visuals: set figure.caption(separator: [: ])
  show captions: set par(first-line-indent: 0pt, justify: true)
  show captions: it => layout(region => {
    if measure(it).width <= region.width {
      align(center, it)
    } else {
      align(start, block(width: 100%, it))
    }
  })

  // Put the title before any top figures, leaving page styles and breaks
  // in the manuscript under the author's control.
  let quote-skip = (4 + 1) * tex-pt // topsep + partopsep
  let has-abstract = abstract != none and abstract != []
  let front = block(width: 100%, {
    block(width: 100%, below: paragraph-gap + quote-skip + .5 * ex, {
      set par(justify: false, leading: 8.2pt, spacing: 0pt)
      text(size: 17.215pt, hyphenate: false, caps(title))
      if review or authors.len() > 0 { v(24 * tex-pt) }
      set par(leading: 4.18pt)
      pad(x: 6 * tex-pt, if review {
        [*Anonymous authors* \ Paper under double-blind review]
      } else if authors.len() > 0 {
        grid(columns: (1fr,) * calc.min(2, authors.len()), gutter: 10pt,
          ..authors.map(a => [
            *#credits.name(a)* \ #a.affiliation
            #if a.email != "" { linebreak() + text(font: mono, size: 8.966pt, a.email) }
          ]))
        credits.notes(authors)
      })
      if has-abstract {
        v(.3in + .075in + 6 * tex-pt)
        align(center, text(size: 11.955pt, caps[Abstract]))
      }
    })
    if has-abstract {
      pad(x: 36pt, bottom: quote-skip, abstract)
    }
  })
  context {
    let margin = page.margin
    let width = page.width - margin.left.length - margin.right.length
    let height = page.height - margin.top.length - margin.bottom.length
    if measure(front, width: width).height + section-gap <= height {
      place(top + start, float: true, clearance: section-gap, front)
    } else {
      // Let a long author list or abstract break across pages.
      front
    }
  }
  paper-settings.update((venue: "iclr", private: review))
  report("iclr", authors, review, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
