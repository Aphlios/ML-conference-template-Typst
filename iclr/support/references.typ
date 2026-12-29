// Use @key for ordinary references. refs() handles lists, including forward
// references. Keep native ref links for each displayed endpoint.
#import "manuscript.typ": paper-settings

#let names = (
  figure: ("Figure", "Figures", "Fig.", "Figs."),
  table: ("Table", "Tables", "Tab.", "Tabs."),
  equation: ("Equation", "Equations", "Eq.", "Eqs."),
  section: ("Section", "Sections", "Sec.", "Secs."),
  appendix: ("Appendix", "Appendices", "App.", "Apps."),
  algorithm: ("Algorithm", "Algorithms", "Alg.", "Algs."),
  listing: ("Listing", "Listings", "Listing", "Listings"),
)

#let target(key) = {
  let hits = query(key)
  assert(hits.len() == 1, message: "Expected one reference target for " + repr(key))
  let elem = hits.first()
  if elem.func() == heading and elem.numbering == none {
    return (key: key, kind: "title", title: elem.body)
  }
  let kind = if elem.func() == heading {
    if elem.supplement == [Appendix] { "appendix" } else { "section" }
  } else if elem.func() == math.equation {
    "equation"
  } else if elem.func() == figure {
    if elem.kind == image or elem.kind == "subfigure" { "figure" }
    else if elem.kind == table or elem.kind == "subtable" { "table" }
    else if elem.kind == raw { "listing" }
    else if elem.kind in ("algorithm", "listing") { elem.kind }
  }
  let index = if kind == none or type(elem.numbering) != str { none }
    else if elem.func() == figure { elem.counter.at(elem.location()) }
    else { counter(elem.func()).at(elem.location()) }
  (key: key, kind: kind, index: index, pattern: elem.at("numbering", default: none))
}

#let next-to(a, b) = a.index != none and b.index != none and a.pattern == b.pattern and (
  a.index.slice(0, -1) == b.index.slice(0, -1) and a.index.last() + 1 == b.index.last()
)

#let formatted(group, short, compress) = {
  let kind = group.first().kind
  if kind == "title" { return group.map(t => link(t.key, t.title)).join([, ], last: [ and ]) }
  if kind == none { return group.map(t => ref(t.key)).join([, ], last: [ and ]) }
  let name = names.at(kind).at((if short { 2 } else { 0 }) + int(group.len() > 1))
  let num(t) = {
    let n = ref(t.key, supplement: none)
    if kind == "equation" { [(#n)] } else { n }
  }
  let pieces = ()
  let i = 0
  while i < group.len() {
    let j = i
    while compress and j + 1 < group.len() and next-to(group.at(j), group.at(j + 1)) {
      j += 1
    }
    if j - i >= 2 {
      pieces.push([#num(group.at(i))–#num(group.at(j))])
      i = j + 1
    } else {
      pieces.push(num(group.at(i)))
      i += 1
    }
  }
  [#name~#pieces.join([, ], last: [ and ])]
}

#let refs(style: auto, compress: true, ..labels) = context {
  assert(style in (auto, "short", "long"), message: "Choose short or long labels.")
  assert(labels.named().len() == 0 and labels.pos().len() > 0,
    message: "Pass one or more labels to refs().")
  let short = if style == auto {
    paper-settings.get().venue in ("cvpr", "iccv", "eccv")
  } else { style == "short" }
  let groups = ()
  for key in labels.pos().dedup() {
    let t = target(key)
    if groups.len() == 0 or groups.last().first().kind != t.kind { groups.push(()) }
    groups.last().push(t)
  }
  groups.map(group => formatted(group, short, compress)).join([, ], last: [ and ])
}
