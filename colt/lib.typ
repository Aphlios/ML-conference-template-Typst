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

// COLT 2026. The published class loads the 11 pt PMLR body style,
// even though the sample passes a 12pt option to the outer COLT class.
#let bib-style = read("references.csl", encoding: none)

#let capitals(body) = smallcaps(body)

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

// The last family in each list ships with Typst. The default searches in order.
#let font-order = (
  serif: ("Nimbus Roman", "TeX Gyre Termes", "Times New Roman", "Liberation Serif", "Libertinus Serif"),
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
#let leading = (13.6 - 10.95 * .68) * tex-pt

// Kept for papers that imported the earlier manuscript wrapper directly.
#let manuscript(body) = body

#let appendix(body) = {
  checkpoint("appendix")
  counter(heading).update(0)
  set heading(numbering: "A.1.", supplement: [Appendix])
  show heading.where(numbering: "A.1."): it => context {
    // Only top-level titles carry the prefix. Keep it out of the reference number.
    let number = counter(heading).display(it.numbering)
    let prefix = if it.level == 1 { [Appendix~#number#h(.5em)] } else { number + h(.5em) }
    let title = if it.level == 3 { capitals(it.body) } else { it.body }
    block(sticky: true, par(hanging-indent: measure(prefix).width, prefix + title))
  }
  body
}

// The standalone copy of amsthmst uses the same public API as the package.
#import "amsthmst/lib.typ" as thm
#import thm: (
  lemma, proposition, corollary, definition, assumption, example, remark,
  proof, qedhere, qed-square, new-theorem,
)

// Keep the original kind: and title: calls alongside the two-bracket form.
#let theorem(kind: "Theorem", title: none, ..args) = {
  let env = new-theorem(lower(kind), kind)
  if title == none { env(..args) } else { env(note: title, ..args) }
}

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
    format-head: journal-head, punctuation: [], head-gap: .25em,
    above: leading, below: leading + 12 * tex-pt, qed: box(width: .67em, height: .67em, fill: black),
  ),
)

#let paper(
  title: [], authors: (), affiliations: (:), abstract: [], keywords: (),
  review: true, paper-id: "0000", running-title: none,
  font: families("serif", system: "Times New Roman"),
  year: 2026, volume: auto, editors: auto,
  running-authors: auto, copyright-authors: auto,
  body,
) = {
  let authors = credits.prepare(authors, affiliations)
  let names = authors.map(a => a.name)
  let surnames = names.map(name => name.split().last())
  let short-authors = if running-authors == auto { surnames.join(" ") } else { running-authors }
  let copyright-line = if copyright-authors == auto {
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
  show math.equation: set text(font: families("equation"))
  show raw: set text(font: families("mono"))
  // Match inline \texttt at the surrounding size, undoing Typst's 80% scaling.
  show raw.where(block: false): set text(size: 1.25em)
  set page(
    paper: "us-letter",
    margin: (x: 1.25in, top: 94.4pt, bottom: 89.14pt),
    header-ascent: 46.44pt, footer-descent: 24.47pt,
    header: context {
      let n = counter(page).get().first()
      if n == 1 {
        set text(size: 7.97pt)
        let last = counter(page).final().first()
        let page-link(n) = link((page: n, x: 0pt, y: 0pt), text(fill: rgb("#0000ff"), str(n)))
        [Proceedings of Machine Learning Research#if vol != none [ vol #vol:] else [ ]#box[#page-link(1)–#page-link(last), #year]]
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
          let by = if measure([© #year #copyright-line.]).width > 6in { [#credit(authors.first()) _et al._] } else { copyright-line }
          [ #by.]
        }
      } else {
        align(center, text(size: 9.963pt, counter(page).display()))
      }
    },
  )
  paper-settings.update((venue: "colt", private: review))
  // The 11pt article class uses 13.6pt baselines and no extra paragraph skip.
  set par(justify: true, first-line-indent: 17 * tex-pt, leading: leading, spacing: leading)
  let item-gap = leading + 4.5 * tex-pt
  set list(indent: 1.5em, body-indent: .5em, spacing: item-gap)
  set enum(indent: 1.25em, body-indent: .5em, spacing: item-gap)
  show selector(list).or(enum): it => block(spacing: leading + 9 * tex-pt, it)
  set math.equation(numbering: "(1)")
  // TeX uses the surrounding text face for the equation tag.
  show math.equation.where(block: true, numbering: "(1)"): it => {
    show regex("^\\([0-9]+\\)$"): set text(font: font)
    it
  }
  show math.equation.where(block: true): set block(spacing: 11 * tex-pt)
  show ref: it => {
    show regex("\\b[A-Z](\\.[0-9]+)*\\b|[0-9]+"): set text(fill: rgb("#0000ff"))
    it
  }
  show cite: it => {
    set text(fill: rgb("#0000ff"))
    show regex("[();,]"): set text(fill: black)
    it
  }
  // natbib adds article's first-level itemsep and parsep between entries.
  show bibliography: set par(first-line-indent: 0pt, spacing: leading + 9 * tex-pt)
  set heading(numbering: "1.1.")
  // jmlr2e and the PMLR class add these skips to the normal line gap.
  show heading: set par(justify: false, first-line-indent: 0pt)
  // Adjacent headings use the preceding heading's own trailing space.
  show heading: set par(spacing: leading + .18in)
  show heading: set block(sticky: true, above: auto, below: leading + .08in)
  let section-leading = (14 - 12 * .68) * tex-pt
  show heading.where(level: 1): set par(leading: section-leading)
  show heading.where(level: 1): set block(above: section-leading + .24in, below: leading + .10in)
  show heading.where(level: 2): set par(spacing: leading + .20in)
  show heading.where(level: 1): set text(size: 11.955pt)
  show heading.where(level: 2): set text(size: 10.909pt)
  show heading.where(level: 3): set text(size: 10.909pt, weight: "regular")
  show heading.where(level: 3): it => capitals(it)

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
  set table(inset: (x: 6 * tex-pt, y: leading / 2))
  show table: set par(first-line-indent: 0pt, justify: false)
  // PMLR's tableconts places the title one baseline above the table.
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(gap: 13.6 * tex-pt)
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
  let after-title = leading + list-skip + .1in
  let before-editor = (13.6 - 10 * .68) * tex-pt + .3in
  let small-leading = (12 - 6.8) * tex-pt
  let ex = .45 * 10.95 * tex-pt // Times x-height in the 11pt class
  let front = block(width: 100%, {
    set par(first-line-indent: 0pt, spacing: 0pt, justify: false)
    align(center)[
      #set text(size: 14.346pt, weight: "bold", top-edge: 7.42pt)
      #set par(leading: 8.175pt)
      #title
    ]
    if review or authors.len() > 0 { v(after-title) }
    if review {
      strong[author names withheld]
    } else {
      for (i, author) in authors.enumerate() {
        if i > 0 { v(leading + .08in) }
        strong(credits.name(author))
        h(1fr)
        text(size: 9.963pt, capitals(author.at("email", default: "")))
        let affiliation = author.at("affiliation", default: "")
        let shared = i + 1 < authors.len() and author.places == authors.at(i + 1).places
        if not shared and affiliation != "" {
          v(leading)
          text(size: 9.963pt, style: "italic", affiliation)
        }
      }
      credits.notes(authors)
    }
    if review or editors != none {
      v(before-editor)
      text(size: 9.963pt, if review {
        [*Editor:* Under Review for COLT #year]
      } else { [*Editors:* #editors] })
    }
    if abstract != none and abstract != [] or keywords.len() > 0 {
      v(.3in + section-leading)
    }
    if abstract != none and abstract != [] {
      align(center, text(size: 11.955pt, weight: "bold")[Abstract])
      v(small-leading + .7 * ex)
    }
    block(inset: (x: 20 * tex-pt), spacing: 0pt)[
      #set text(size: 9.963pt)
      #set par(justify: true, leading: small-leading, spacing: small-leading + .25 * ex)
      #abstract

      #if keywords.len() > 0 [*Keywords:* #keywords.join(", ")]
    ]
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
  report("colt", authors, review, paper-id)
  show: algo.styles.with(separator: [: ], clearance: 20 * tex-pt)
  statements(body)
}
