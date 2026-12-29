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

// Journal of Machine Learning Research. Journal metadata is supplied by the editor.
#let bib-short = read("short.csl", encoding: none)
#let bib-style = read("references.csl", encoding: none)
// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Latin Modern Roman", "New Computer Modern"),
  display: ("Latin Modern Roman 12", "Latin Modern Roman", "New Computer Modern"),
  caps: ("Latin Modern Roman Caps", "Latin Modern Roman", "New Computer Modern"),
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
#let leading = (13.6 - 10.95 * .68) * tex-pt

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1", supplement: [Appendix])
  show heading.where(numbering: "A.1"): it => context {
    // Only top-level titles carry the prefix. Keep it out of the reference number.
    let number = counter(heading).display(it.numbering)
    let prefix = if it.level == 1 {
      [Appendix~#number.#h(.488em)]
    } else {
      number + h(if it.level == 3 { .552em } else { .575em })
    }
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

// Example has its own sequence. Other statements share one counter.
#let journal-head = thm.plain-style.format-head
#let journal-style = thm.plain-style + (format-note: journal-head, punctuation: [])
// The 11pt article class uses topsep + partopsep for a list starting a paragraph.
#let list-skip = (9 + 3) * tex-pt
#let statement-gap = leading + list-skip
#let statements = thm.amsthmst.with(
  shared: true, groups: (example: "example"),
  base-styles: (plain: journal-style, definition: journal-style, remark: journal-style),
  above: statement-gap, below: statement-gap,
  proof: (
    format-head: journal-head, punctuation: [], head-gap: .383em,
    above: leading, below: leading + 13.6 * tex-pt + 2mm, qed: box(width: .67em, height: .67em, fill: black),
  ),
)

#let paper(
  preprint: sys.inputs.at("mode", default: "") == "preprint",
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  editor: auto, volume: none, year: none, history: none, article-url: none,
  short-authors: none, anonymous: false,
  font: families("serif"),
  body,
) = {
  let authors = credits.prepare(authors, affiliations)
  assert(preprint or volume == none or year != none, message: "Supply year together with volume.")
  let names = authors.map(a => a.name)
  let short = if running-title == none { title } else { running-title }
  let byline = if anonymous { [Anonymous] } else if short-authors != none { short-authors } else {
    names.map(n => n.split().last()).join(", ", last: " and ")
  }
  set document(title: title, keywords: keywords, author: if anonymous { () } else { names })
  // The class selects CMBX12 for the title, abstract and main headings.
  // Keep an explicitly supplied typeface in all three places.
  let display = if font == families("serif") { families("display") } else { font }
  let caps = if font == families("serif") { families("caps") } else { font }
  set text(font: font, size: 10.91pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Cancel the default 0.8em scaling for inline code.
  show raw.where(block: false): set text(size: 1.25em)
  // The 11pt article class uses 13.6pt baselines and no extra paragraph skip.
  set par(justify: true, first-line-indent: 17 * tex-pt, leading: leading, spacing: leading)
  let item-gap = leading + 4.5 * tex-pt
  set list(indent: 1.5em, body-indent: .5em, spacing: item-gap)
  set enum(indent: 1.25em, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: leading + 9 * tex-pt, it)
  set page(
    paper: "us-letter", margin: (x: 1.25in, top: 90.8pt, bottom: 89pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: context {
      let p = counter(page).get().first()
      if p == 1 and not preprint {
        place(top + left, dy: 42.6pt, block(width: 100%)[
          #set text(size: 7.97pt)
          Journal of Machine Learning Research#h(.5em)
          #if not review and volume != none [#volume (#year) 1–#counter(page).final().first()]
          #h(1fr)#if not review [#history]
        ])
      } else if p > 1 {
        place(top + center, dy: 41.2pt, text(font: caps, size: 9.963pt, features: ("smcp",),
          if calc.even(p) { byline } else { short }))
      }
    },
    footer: context {
      if counter(page).get().first() == 1 {
        if not review and not anonymous and not preprint and year != none {
          place(top + left, dy: 24.5pt, block(width: 100%)[
            #set text(size: 7.97pt)
            #set par(leading: 4pt)
            © #year #names.join(", ", last: " and ").\
            License: #link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]
            #if article-url != none [ · #link(article-url)]
          ])
        }
      } else {
        place(top + center, dy: 22.5pt, counter(page).display())
      }
    },
  )
  set math.equation(numbering: "(1)")
  // Keep the default equation tag in the text face, with math glyphs unchanged.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 11 * tex-pt)
  set heading(numbering: "1.1")
  // jmlr2e and the PMLR class add these skips to the normal line gap.
  show heading: set par(justify: false, first-line-indent: 0pt)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading: set par(spacing: leading + .18in)
  show heading: set block(sticky: true, above: auto, below: leading + .08in)
  let section-leading = (14 - 12 * .68) * tex-pt
  show heading.where(level: 1): set par(leading: section-leading)
  show heading.where(level: 1): set block(above: section-leading + .24in, below: leading + .10in)
  show heading.where(level: 2): set par(spacing: leading + .20in)
  show heading: set text(size: 10.91pt, weight: "bold", hyphenate: false)
  show heading.where(level: 1): set text(font: display, size: 11.955pt)
  show heading.where(level: 3): set text(font: caps, weight: "regular", features: ("smcp",))
  // natbib adds article's first-level itemsep and parsep between entries.
  show bibliography: set par(first-line-indent: 0pt, spacing: leading + 9 * tex-pt)

  // The class sets the mark in a 15pt hanging margin.
  set footnote.entry(separator: line(length: 2.4in, stroke: .4pt),
    clearance: 10 * tex-pt, gap: 5 * tex-pt, indent: 0pt)
  show footnote.entry: it => {
    set text(size: 9 * tex-pt)
    set par(leading: (11 - 9 * .68) * tex-pt, first-line-indent: 0pt)
    let loc = it.note.location()
    let marker = if it.note.numbering == "1" { "1." } else { it.note.numbering }
    grid(columns: (15 * tex-pt, 1fr),
      link(loc, counter(footnote).display(at: loc, marker)),
      it.note.body,
    )
  }

  // Scope article's intextsep and textfloatsep to native illustrations and tables.
  // The outer block leaves the spacing inside any embedded plot untouched.
  let visuals = selector(figure.where(kind: image)).or(figure.where(kind: table))
  show visuals: set place(clearance: 20 * tex-pt)
  // Body boxes end at the baseline. Allow for descenders before the art and leading after it.
  let in-text = 12 * tex-pt
  let caption-skip = 10 * tex-pt
  let image-gap = caption-skip + leading
  show visuals: it => {
    // Make per-figure gap overrides visible inside the caption rule.
    show figure.caption: set figure(gap: it.gap)
    if it.placement == none {
      block(above: in-text + .2em, below: in-text + leading, it)
    } else { it }
  }
  // The image caption starts on a fresh baseline after the class's caption skip.
  show figure.where(kind: image): set figure(gap: image-gap)
  show figure.where(kind: table): set figure(gap: caption-skip)
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  show visuals: set figure.caption(separator: [: ])
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  show captions: set par(first-line-indent: 0pt, justify: true)
  show captions: it => layout(region => {
    if measure(it).width <= region.width {
      align(center, it)
    } else if it.numbering == none or it.supplement == none {
      align(start, block(width: 100%, it))
    } else {
      // A native caption starts its own block, so hang the description in a
      // paragraph using the caption's resolved label, counter and separator.
      let label = [#it.supplement~#it.counter.display(it.numbering)#it.separator]
      let width = measure(label + box([])).width
      let indent = if width < region.width / 2 { width } else { 0pt }
      // The hanging list's opening replaces the smaller default caption skip.
      // A custom gap wins. Only bottom captions need the closing list space.
      let default-gap = if it.kind == image { image-gap } else { caption-skip }
      let head = if it.position == bottom and figure.gap == default-gap {
        list-skip - caption-skip
      } else { 0pt }
      let tail = if it.position == bottom { list-skip - .2em } else { 0pt }
      align(start, block(width: 100%, inset: (top: head, bottom: tail),
        par(justify: true, hanging-indent: indent, label + it.body)))
    }
  })

  // The centered title contributes a list skip before the class's aftertitskip.
  let after-title = list-skip + .1in
  let before-editor = (13.6 - 10 * .68) * tex-pt + .3in
  let small-leading = (12 - 6.8) * tex-pt
  let ex = 4.715 * tex-pt // x-height of the 11pt Computer Modern body
  let front = block(width: 100%, {
    block(width: 100%, inset: (top: 12.2pt), below: small-leading + .7 * ex, {
      set par(justify: false, first-line-indent: 0pt, leading: 8.2pt, spacing: 0pt)
      align(center, text(font: display, size: 14.346pt, weight: "bold", hyphenate: false, title))
      if anonymous {
        v(after-title + leading)
        strong[Anonymous authors]
      } else {
        for (i, a) in authors.enumerate() {
          // The class ends intermediate author paragraphs in small type.
          // Closing the author group restores normal line spacing for the last one.
          let pitch = if i + 1 < authors.len() { 12 * tex-pt } else { 13.6 * tex-pt }
          let skip = if i == 0 { after-title } else { .08in }
          v(skip + pitch - 10.95 * .68 * tex-pt)
          set par(leading: pitch - 10 * .68 * tex-pt)
          [*#credits.name(a)*#h(1fr)#text(font: caps, size: 9.963pt, features: ("smcp",), a.email)\
            #text(size: 9.963pt, style: "italic", a.affiliation)]
        }
        credits.notes(authors)
      }
      if not anonymous and not preprint and editor != none {
        v(before-editor)
        text(size: 10 * tex-pt, bottom-edge: "bounds")[*Editor:* #if review or editor == auto [Unassigned] else [#editor]]
      }
      if abstract != none and abstract != [] {
        v(.3in + (13.6 - 12 * .68) * tex-pt)
        align(center, text(font: display, size: 11.955pt, weight: "bold")[Abstract])
      }
    })
    pad(x: 20 * tex-pt, {
      set text(size: 9.963pt)
      set par(leading: small-leading, first-line-indent: 0pt, spacing: small-leading + .25 * ex)
      abstract
      if keywords.len() > 0 {
        parbreak()
        [*Keywords:* #keywords.join(", ")]
      }
    })
  })
  context {
    let margin = page.margin
    let width = page.width - margin.left.length - margin.right.length
    let height = page.height - margin.top.length - margin.bottom.length
    let gap = section-leading + .24in
    if measure(front, width: width).height + gap <= height {
      place(top + start, float: true, clearance: gap, front)
    } else {
      // Let a long author list or abstract break across pages.
      front
    }
  }
  paper-settings.update((venue: "jmlr", private: anonymous))
  report("jmlr", authors, anonymous, paper-id)
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
