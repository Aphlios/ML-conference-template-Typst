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

// TMLR uses Latin Modern with bold sans-serif display type.
#let bib-style = read("tmlr.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  sans: ("Latin Modern Sans", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
  equation: ("Latin Modern Math", "New Computer Modern Math"),
)
#let font-mode = sys.inputs.at("fonts", default: "auto")
#let builtin = font-mode == "builtin"
#let lm = not builtin and sys.inputs.at("lm-fonts", default: "") == "tex"
#let families(role) = {
  let names = font-order.at(role)
  if builtin { return names.last() }
  if lm {
    if role in ("equation", "mono") { return names.last() }
    return names.first()
  }
  names
}

// Typst leading excludes the height of the text box.
#let tex-pt = 1in / 72.27
#let leading = (12 - 10 * .68) * tex-pt
#let paragraph-gap = leading + 6 * tex-pt

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  show heading.where(numbering: "A.1"): it => context {
    let prefix = counter(heading).display(it.numbering) + h(1.1em)
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + it.body))
  }
  body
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
  publication-date: none, openreview: none, preprint: sys.inputs.at("mode", default: "") == "preprint",
  font: families("serif"),
  sans: families("sans"),
  body,
) = {
  let authors = credits.prepare(authors, affiliations)
  let anonymous = review and not preprint
  // A named proof alone does not establish publication.
  let date = if type(publication-date) == str { publication-date.trim() } else { publication-date }
  let published = not review and not preprint and date not in (none, "", [])
  set document(title: title, keywords: keywords, author: if anonymous { () } else { authors.map(a => a.name) })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: paragraph-gap)
  // At document start article restores its list and display skips. TMLR
  // keeps a 3pc margin including the marker and its separation from the text.
  let margin = 36 * tex-pt
  let item-gap = leading + 4 * tex-pt
  set list(indent: margin - 1em, body-indent: .5em, spacing: item-gap)
  set enum(indent: margin - 1.25em, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: paragraph-gap + 8 * tex-pt, it)
  let status = if anonymous { [Under review as submission to TMLR] } else if published {
    [Published in Transactions on Machine Learning Research (#date)]
  }
  set page(
    paper: "us-letter", margin: (x: 1in, top: 81.9pt, bottom: 62.1pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: {
      place(top + left, dy: 28.6pt, status)
      place(top + left, dy: 39.15pt, line(length: 100%, stroke: .4pt))
    },
    footer: context place(top + center, dy: 23.1pt, counter(page).display()),
  )
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 10 * tex-pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(font: sans, size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  // The kit expresses section skips in the body font's x-height.
  let ex = 4.3055 * tex-pt
  // A 12pt section title sits on a 14pt baseline.
  let section-leading = (14 - 12 * .68) * tex-pt
  let section-gap = section-leading + (paragraph-gap - leading) + 2 * ex
  show heading.where(level: 1): set par(leading: section-leading)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading: set par(spacing: paragraph-gap + 1.5 * ex)
  show heading: set block(sticky: true, above: auto, below: paragraph-gap + .5 * ex)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 1): set block(above: section-gap, below: paragraph-gap + 1.5 * ex)
  show heading.where(level: 2): set par(spacing: paragraph-gap + 1.8 * ex)
  show heading.where(level: 2): set block(below: paragraph-gap + .8 * ex)
  show heading: it => block(sticky: true, {
    if it.numbering != none {
      counter(heading).display(it.numbering)
      h(1em)
    }
    it.body
  })

  set footnote.entry(separator: line(length: 2in, stroke: .4pt), clearance: 9 * tex-pt, gap: 4 * tex-pt)
  show footnote.entry: set text(size: 8 * tex-pt)
  show footnote.entry: set par(leading: (9.5 - 8 * .68) * tex-pt, spacing: 4 * tex-pt)

  // Scope article's intextsep and textfloatsep to native illustrations and tables.
  // The outer block leaves the spacing inside any embedded plot untouched.
  let visuals = selector(figure.where(kind: image)).or(figure.where(kind: table))
  show visuals: set place(clearance: 20 * tex-pt)
  // Body boxes end at the baseline. Allow for descenders before the art and leading after it.
  let in-text = 12 * tex-pt
  show visuals: it => {
    if it.placement == none {
      block(above: in-text + .2em, below: in-text + leading, it)
    } else { it }
  }
  // The image caption starts on a fresh baseline after the class's caption skip.
  show figure.where(kind: image): set figure(gap: 10 * tex-pt + leading)
  show figure.where(kind: table): set figure(gap: 12 * tex-pt)
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show visuals: set figure.caption(separator: [: ])
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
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
  let quote-skip = (8 + 1) * tex-pt // topsep + partopsep
  let has-abstract = abstract != none and abstract != []
  let front = block(width: 100%, {
    block(width: 100%, below: paragraph-gap + quote-skip + .5 * ex, {
      set par(justify: false, leading: 10.2pt, spacing: 0pt)
      text(font: sans, weight: "bold", size: 17.215pt, top-edge: .692em, hyphenate: false, title)
      if anonymous or authors.len() > 0 { v(.3in + paragraph-gap) }
      set par(leading: 5.18pt)
      if anonymous {
        [*Anonymous authors \ Paper under double-blind review*]
      } else {
        for (i, a) in authors.enumerate() {
          if i > 0 { v(leading + .08in) }
          [*#credits.name(a)*#h(1fr)#text(size: 9pt, style: "italic", a.email)\
            #text(size: 9pt, style: "italic", a.affiliation)]
        }
        credits.notes(authors)
        if published and openreview != none {
          v(leading + 12 * tex-pt)
          [*Reviewed on OpenReview:* #link(openreview)]
        }
      }
      if has-abstract {
        v(.3in + .075in + 6 * tex-pt)
        align(center, text(font: sans, size: 11.955pt, weight: "bold")[Abstract])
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
  paper-settings.update((venue: "tmlr", private: anonymous))
  report("tmlr", authors, anonymous, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
