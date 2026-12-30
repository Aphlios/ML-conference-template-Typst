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

// RLJ rolling submission kit. The cover is a separate, unnumbered sheet.
#let bib-style = read("rlj.csl", encoding: none)

#let panel(label, body) = block(
  width: 100%, inset: 10.6pt, fill: rgb("#f1f4f7"),
  stroke: .6pt + rgb("#d8dce1"), radius: 3pt, breakable: false, {
    set par(spacing: 0pt, justify: true)
    align(center, text(size: 14.346pt, weight: "bold", label))
    v(15.1pt)
    body
  },
)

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

// Typst leading excludes the height of the text box.
#let tex-pt = 1in / 72.27
#let leading = (12 - 10 * .68) * tex-pt
#let paragraph-gap = leading + 6 * tex-pt

// Like \appendix in article.cls, change only the section counter and its format.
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

// RLJ's \beginSupplementaryMaterials starts a new sheet without resetting
// section, equation, page or review line numbers.
#let supplementary(body) = {
  pagebreak(weak: true)
  checkpoint("supplement")
  block(width: 100%, breakable: false, sticky: true, below: paragraph-gap, {
    set align(center)
    set par(spacing: 0pt, justify: false)
    text(size: 17.215pt, weight: "bold")[Supplementary Materials]
    v(leading + 1mm)
    emph[The following content was not necessarily subject to peer review.]
    v(leading + 4 * tex-pt)
    box(width: 100%, height: 0pt, line(length: 100%, stroke: .4pt))
  })
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  theorem, lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

#let compact = thm.plain-style.format-head
#let tight = (
  plain: thm.plain-style + (format-head: compact),
  definition: thm.definition-style + (format-head: compact),
)
#let statements = thm.amsthmst.with(
  above: leading + 8 * tex-pt, below: leading + 8 * tex-pt,
  proof: (above: leading + 6 * tex-pt, below: leading + 6 * tex-pt),
  base-styles: tight,
)

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, preprint: false, paper-id: "0000", running-title: none,
  summary: auto, contributions: (), font: families("serif", system: "Times New Roman"),
  sans: families("sans", system: "Arial"),
  mono: families("mono", system: "Courier New"),
  body,
) = {
  let review = review and not preprint
  let authors = credits.prepare(authors, affiliations)
  let names = authors.map(a => a.name)
  set document(title: title, keywords: keywords, author: if review { () } else { names })
  set text(font: font, size: 9.963pt, lang: "en", top-edge: .68em, bottom-edge: 0pt, overhang: false)
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: mono)
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set par(justify: true, leading: leading, spacing: paragraph-gap)
  let short = if running-title == none { title } else { running-title }
  let warning = [In submission – Do not distribute]
  let header(content) = {
    if preprint {
      // Anchor the last line above the rule when the running title wraps.
      place(top + left, block(width: 100%, height: 37.7pt + .68em, align(bottom, content)))
    } else {
      place(top + left, dy: 37.7pt, block(width: 100%, content))
    }
    place(top + left, dy: 48.3pt, line(length: 100%, stroke: .4pt))
  }
  set page(
    paper: "us-letter", margin: (x: 1.5in, top: 73pt, bottom: 71pt),
    header-ascent: 0pt, footer-descent: 0pt,
    header: if review { header([#warning#h(1fr)*| Cover Page*]) },
  )
  paper-settings.update((venue: "rlj", private: review))
  if not preprint {
    let cover = block(width: 100%, breakable: false, {
      set par(justify: false, spacing: 0pt, leading: 8.2pt)
      align(center, text(size: 17.215pt, weight: "bold", hyphenate: false, title))
      v(15.8pt)
      set par(leading: 5.18pt)
      align(center, text(size: 11.955pt, if review {
        set par(leading: 3.82pt)
        [*Anonymous authors* \ Paper under double-blind review]
      } else { strong(names.join(", ")) }))
      v(15.1pt)
      align(center)[*Keywords:* #keywords.join(", ")]
      v(22.2pt)
      panel([Summary], if summary == auto { abstract } else { summary })
      v(20.4pt)
      panel([Contribution(s)], {
        set enum(body-indent: 5pt, spacing: 5pt)
        enum(..contributions.map(c => [#c.claim \ *Context:* #c.contextualization]))
      })
    })
    context {
      assert(measure(cover, width: 5.5in).height <= 9in,
        message: "RLJ cover exceeds one page. Shorten the summary or contributions.")
      cover
    }
    pagebreak()
  }
  set page(
    header: if preprint {
      header(short)
    } else if review {
      context header(if calc.even(here().page()) { short } else { warning })
    },
    footer: if review or preprint { context place(top + center, dy: 23pt, counter(page).display()) },
  )
  counter(page).update(1)
  show cite: set text(fill: rgb("#0000b3"))
  show ref: set text(fill: rgb("#0000b3"))
  show link: set text(fill: rgb("#0000b3"))
  // The enumitem settings in rlj.sty combine 6pt parsep with -2pt itemsep.
  let item-gap = leading + 4 * tex-pt
  set list(indent: 0pt, body-indent: .5em, spacing: item-gap)
  set enum(indent: 0pt, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: paragraph-gap, it)
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 10 * tex-pt)
  show cite: set text(hyphenate: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 9.963pt, weight: "bold", hyphenate: false)
  show heading: set par(justify: false)
  // The kit expresses section skips in the body font's x-height.
  let ex = 4.5 * tex-pt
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
  // Body boxes end at the baseline. Reserve the normal depth here and
  // leave it in the caption leading so it is counted only once.
  let body-depth = .2 * 10 * tex-pt
  let in-text = 12 * tex-pt
  show visuals: it => {
    if it.placement == none {
      block(above: in-text + body-depth, below: in-text + leading, it)
    } else { it }
  }
  show visuals: set par.line(numbering: none)
  // The kit loads subcaption with the article class's default caption skip.
  show visuals: set figure(gap: 10 * tex-pt)
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind: table): set figure.caption(position: top)
  show visuals: set figure.caption(separator: [: ])
  let captions = selector(figure.caption.where(kind: image)).or(figure.caption.where(kind: table))
  // The caption strut uses a 70/30 split above and below its baseline.
  let caption-line = 12 * tex-pt
  show captions: set text(top-edge: .7 * caption-line, bottom-edge: body-depth - .3 * caption-line)
  show captions: set par(leading: body-depth, first-line-indent: 0pt, justify: true)
  show captions: it => layout(region => {
    if measure(it).width <= region.width {
      align(center, it)
    } else {
      align(start, block(width: 100%, it))
    }
  })

  set par.line(
    numbering: n => text(font: sans, size: 8.966pt, fill: rgb("#7f7f7f"), weight: "regular", str(n)),
    number-margin: left, number-align: right, number-clearance: 10.96pt,
  ) if review
  // Put the title before any top figures, leaving page styles and breaks
  // in the manuscript under the author's control.
  let quote-skip = (8 + 2) * tex-pt // topsep + partopsep
  let has-abstract = abstract != none and abstract != []
  let front = block(width: 100%, {
    block(width: 100%, inset: (top: .15in + 6 * tex-pt), below: paragraph-gap + quote-skip - 1.5 * ex, {
      set par.line(numbering: none)
      set par(justify: false, leading: 8.2pt, spacing: 0pt)
      text(size: 17.215pt, weight: "bold", hyphenate: false, title)
      set par(leading: 5.18pt)
      if review {
        v(.25in + paragraph-gap)
        [*Anonymous authors* \ Paper under double-blind review]
      } else {
        v(.2in + 6 * tex-pt)
        let institutions = credits.institutions(authors)
        let mark(a) = super(str(1 + institutions.position(i => i == a)))
        text(size: 11.955pt, authors.map(a => [*#credits.name(a)*#credits.marks(a, institutions, always: true)]).join([, ]))
        // Preprints can have a names-only byline. Preserve the final layout.
        let emails = authors.map(a => a.email)
        if preprint { emails = emails.filter(email => email not in (none, "", [])) }
        if not preprint or emails.len() > 0 {
          v(paragraph-gap - .06in)
          text(font: mono, size: 9.963pt, emails.join(", "))
        }
        if not preprint or institutions.len() > 0 {
          v(leading + .1in)
          institutions.map(a => [#mark(a)#a]).join(linebreak())
        }
        credits.notes(authors)
      }
      if has-abstract {
        // The anonymous byline ends with an extra line break in rlj.sty.
        v(.3in + .05in + (12 - 12 * .68) * tex-pt + if review { 12 * tex-pt } else { 0pt })
        align(center, text(size: 11.955pt, weight: "bold")[Abstract])
      }
    })
    if has-abstract {
      pad(x: 24.9pt, bottom: quote-skip, abstract)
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
  report("rlj", authors, review, paper-id, features: (cover: not preprint,))
  show: algo.styles.with(separator: [ ], clearance: 20 * tex-pt)
  statements(body)
}
