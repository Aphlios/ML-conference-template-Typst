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

// NeurIPS 2026, using the dimensions of neurips_2026.sty in PDF points.
#let bib-style = read("natbib.csl", encoding: none)

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
  sans: ("Nimbus Sans", "TeX Gyre Heros", "Arial", "Liberation Sans", "DejaVu Sans Mono"),
  mono: ("Latin Modern Mono", "Courier New", "DejaVu Sans Mono"),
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
#let leading = (10.95 - 6.8) * tex-pt
#let paragraph-gap = leading + 5.5 * tex-pt

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  show heading.where(numbering: "A.1"): it => context {
    let prefix = counter(heading).display(it.numbering) + h(1em)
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
  above: leading + 4 * tex-pt, below: leading + 4 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
)

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  preprint: sys.inputs.at("mode", default: "") == "preprint", track: "main", workshop-title: none, anonymous: auto,
  font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  let authors = credits.prepare(authors, affiliations)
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
      place(top + left, dy: 14.67pt, text(size: 7.970pt, notice))
    } else {
      place(top + center, dy: 23.115pt, counter(page).display())
    },
  )
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Undo Typst's 0.8 scale for inline code, including code inside footnotes.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: paragraph-gap)
  set math.equation(numbering: "(1)")
  // LaTeX uses the surrounding text face for the tag. Keep the string
  // numbering pattern so references still use Typst's standard trimming.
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
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, hyphenate: false, weight: "bold")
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
    it.body
  })

  // Keep in-flow spacing outside the artwork. Typst handles all placements,
  // including parent-scoped floats. Theorem anchors use a separate kind.
  let visuals = selector(figure.where(kind: image)).or(figure.where(kind: table))
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  // The image caption starts on a fresh baseline after the class's caption skip.
  show figure.where(kind: image): set figure(gap: 7 * tex-pt + leading)
  show figure.where(kind: table): set figure(gap: 7 * tex-pt)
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
  show visuals: set par.line(numbering: none)
  show visuals: set figure.caption(separator: [: ])
  show captions: set par(first-line-indent: 0pt, justify: true)
  show captions: it => layout(region => {
    if measure(it).width <= region.width {
      align(center, it)
    } else {
      align(start, block(width: 100%, it))
    }
  })

  set footnote.entry(separator: line(length: 144 * tex-pt, stroke: .4pt), clearance: 9 * tex-pt, gap: 4 * tex-pt)
  show footnote: set super(typographic: false, size: 6.974pt, baseline: -3.615pt)
  show footnote.entry: set super(typographic: false, size: 5.978pt, baseline: -2.81pt)
  show footnote.entry: set text(size: 7.970pt)
  show footnote.entry: set par(leading: 4.04pt)
  show bibliography: set text(size: 8.966pt)
  show bibliography: set par(leading: (10 - 9 * .68) * tex-pt, spacing: paragraph-gap)

  set par.line(
    numbering: n => text(font: sans, size: 5.978pt, weight: "regular", str(n)),
    number-margin: left, number-align: right, number-clearance: 9.963pt,
  ) if submission
  // Put the title before any top figures, leaving page styles and breaks
  // in the manuscript under the author's control.
  let quote-skip = (4 + 1) * tex-pt // topsep + partopsep
  let has-abstract = abstract != none and abstract != []
  let front = block(width: 100%, {
    // Title rules and author strut from the NeurIPS title box.
    block(width: 100%, inset: (top: .1in), below: paragraph-gap + quote-skip + .5 * ex, {
      set align(center)
      set par.line(numbering: none)
      set par(justify: false, leading: 8.2pt, spacing: 0pt)
      rect(width: 100%, height: 4 * tex-pt, fill: black, stroke: none)
      v(.25in)
      text(size: 17.215pt, weight: "bold", hyphenate: false, title)
      // Text ends on its baseline. Reserve the title descenders before the rule.
      let parskip = paragraph-gap - leading
      v(.29in - parskip + .2 * 17.28 * tex-pt)
      rect(width: 100%, height: 1 * tex-pt, fill: black, stroke: none)
      if anonymous or authors.len() > 0 {
        // The first author baseline includes the kit's 24pt tabular strut.
        v(.09in + parskip + (24 - 6.8) * tex-pt)
      }
      set par(leading: 4.18pt)
      if anonymous {
        [*Anonymous Author(s)* \ Affiliation \ Address \ #text(font: mono)[email]]
      } else if authors.len() > 0 {
        grid(columns: (1fr,) * calc.min(2, authors.len()), gutter: 10pt,
          ..authors.map(a => [
            *#credits.name(a)* \ #a.affiliation
            #if "address" in a { linebreak() + a.address }
            #if a.email != "" { linebreak() + text(font: mono, a.email) }
          ]))
        credits.notes(authors)
      }
      if has-abstract {
        v(.3in + .075in + parskip)
        text(weight: "bold", size: 11.955pt)[Abstract]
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
  paper-settings.update((venue: "neurips", private: submission))
  report("neurips", authors, anonymous, paper-id, track: track)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
