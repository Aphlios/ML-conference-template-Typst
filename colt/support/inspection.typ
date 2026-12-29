// Collect facts only for "typst query" called by scripts/preflight.py.
// The published PDF never needs to carry author names for this check.
#let inspect = sys.inputs.at("inspect-paper", default: "off") == "on"

#let text-of(value) = {
  if type(value) == str { value }
  else if type(value) != content { "" }
  else if value.has("text") { value.text }
  else if value.has("children") { value.children.map(text-of).join("") }
  else if value.has("body") { text-of(value.body) }
  else { " " }
}

#let checkpoint(kind) = if inspect {
  context metadata((paper-check: kind, page: here().page()))
}

// Place this marker at the last line that counts toward the main-text limit.
// Include any earlier figures that Typst has placed on a later page.
#let end-main() = if inspect {
  context {
    let floats = query(selector(figure).before(here())).map(f => f.location().page())
    metadata((paper-check: "end", page: calc.max(here().page(), ..floats)))
  }
}

#let report(venue, authors, blind, paper-id, track: "main") = if inspect {
  context {
    let identities = if blind {
      authors.map(a => (a.name, a.email, a.at("orcid", default: "")))
        .flatten().filter(x => type(x) == str and x != "")
    } else { () }
    let headings = query(heading).map(h => (
      title: text-of(h.body), page: h.location().page(), numbered: h.numbering != none,
    ))
    let images = query(figure.where(kind: image)).filter(f => {
      let alt = f.at("alt", default: none)
      let child = f.body.at("alt", default: none)
      (alt == none or alt.trim() == "") and (child == none or child.trim() == "")
    }).map(f => f.location().page())
    let refs = query(bibliography).map(b => b.location().page())
    metadata((paper-check: "paper", venue: venue, track: track, blind: blind,
      identities: identities, id: paper-id, headings: headings,
      undescribed: images, references: refs, pages: counter(page).final().first()))
  }
}
