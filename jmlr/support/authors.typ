// Keep names as strings for PDF metadata and running heads. Rendering a
// byline is the only operation that adds notes, affiliation marks or links.
#let address(value) = {
  if type(value) != dictionary { return value }
  let parts = ("department", "institution", "city", "state", "country")
    .map(k => value.at(k, default: none)).filter(p => p != none and p != "")
  assert(parts.len() > 0, message: "An affiliation record needs an institution or address.")
  if parts.all(p => type(p) == str) { parts.join(", ") } else { parts.join([, ]) }
}

#let prepare(records, affiliations) = {
  assert(type(affiliations) == dictionary, message: "Use affiliations: (key: [Institution], ...).")
  let notes = records.map(a => a.at("note", default: none)).filter(n => n != none).dedup()
  records.map(a => {
    let raw = a.at("affiliations", default: a.at("affiliation", default: ()))
    let items = if type(raw) == array { raw } else { (raw,) }
    let places = items.filter(x => x != "" and x != none).map(x => {
      if type(x) == str and x in affiliations { address(affiliations.at(x)) }
      else if "affiliations" in a and affiliations.len() > 0 and type(x) == str {
        panic("Unknown affiliation key: " + x)
      } else { address(x) }
    }).dedup()
    let note = a.at("note", default: none)
    let id = if note == none { none } else { numbering("a", notes.position(n => n == note) + 1) }
    a + (
      places: places,
      affiliation: if places.len() == 0 { "" } else { places.join(linebreak()) },
      equal: a.at("equal", default: false), corresponding: a.at("corresponding", default: false),
      email: a.at("email", default: ""), note: note, note-id: id,
    )
  })
}

#let institutions(authors) = authors.map(a => a.places).flatten().dedup()

#let marks(a, places, always: false, separator: [,]) = {
  if (always or places.len() > 1) and a.places.len() > 0 {
    super(a.places.map(p => str(places.position(value => value == p) + 1)).join(separator))
  }
}

#let name(a, icon: none, contact: true, uppercase: false, print-id: false) = {
  if uppercase { upper(a.name) } else { a.name }
  let flags = ()
  if a.equal { flags.push("*") }
  if contact and a.corresponding { flags.push("†") }
  if a.note-id != none { flags.push(a.note-id) }
  if flags.len() > 0 { super(flags.join([,])) }
  let id = a.at("orcid", default: none)
  if id != none and id != "" {
    let value = id.replace(regex("^https://orcid.org/"), "")
    assert(value.match(regex("^[0-9]{4}(-[0-9]{4}){2}-[0-9]{3}[0-9X]$")) != none,
      message: "Use a hyphenated ORCID iD or its https://orcid.org/ URL.")
    h(.15em)
    if print-id { super(value) } else {
      link("https://orcid.org/" + value, if icon == none { super[ORCID] } else { icon })
    }
  }
}

#let notes(authors, contact: true, inline: false) = {
  let notes = ()
  if authors.any(a => a.equal) { notes.push([#super("*")Equal contribution.]) }
  let count = authors.filter(a => a.corresponding).len()
  if contact and count > 0 {
    let text = if count == 1 { [Corresponding author.] } else { [Corresponding authors.] }
    notes.push([#super("†")#text])
  }
  for a in authors {
    if a.note != none { notes.push([#super(a.note-id)#a.note]) }
  }
  if notes.len() > 0 {
    if inline { notes.dedup().join([ ]); h(.3em) } else {
      block(above: .55em, below: 0pt, text(size: .84em, weight: "regular", notes.dedup().join([ ])))
    }
  }
}

#let contacts(authors, choice) = {
  let selected = if choice == auto {
    let flagged = authors.filter(a => a.corresponding)
    if flagged.len() == 0 { authors.slice(0, 1) } else { flagged }
  } else if choice == none {
    ()
  } else {
    let indices = if type(choice) == array { choice } else { (choice,) }
    indices.dedup().map(i => {
      assert(type(i) == int and i >= 0 and i < authors.len(),
        message: "corresponding expects a zero-based author index or an array of indices.")
      authors.at(i)
    })
  }
  selected.map(a => if a.email == "" { a.name } else { [#a.name \<#a.email>] })
}
