// Keep parsing and citation grouping in Typst. Normalize BibTeX fields
// before handing off to bibliography(). An explicit URL always takes priority.
#let bib-data(source) = {
  let text = if type(source) == bytes { str(source) } else { source }
  let legacy = regex("(?i)\\bhowpublished\\s*=\\s*[{\"]\\s*(?:\\\\url\\{)?(https?://[^}\\s\"]+)\\}?\\s*[}\"]")
  let preprint = regex("(?i)\\beprint\\s*=\\s*[{\"](?:arxiv:)?([a-z.-]+/\\d{7}|\\d{4}\\.\\d{4,5})(v\\d+)?[}\"]")
  let release = regex("(?i)\\bversion\\s*=\\s*[{\"]([^\"{}]+)[}\"]")
  if not text.contains(legacy) and not text.contains(preprint) and not text.contains(release) {
    return bytes(text)
  }

  let starts = text.matches(regex("(?im)^[ \\t]*@[a-z]+\\s*[({]")).map(m => m.start)
  if starts.len() == 0 { return bytes(text) }
  let out = text.slice(0, starts.first())
  for (i, start) in starts.enumerate() {
    let entry = text.slice(start, starts.at(i + 1, default: text.len()))
    let old = entry.match(legacy)
    if old != none {
      // Unconverted howpublished values can otherwise be printed as raw TeX notes.
      let field = if entry.contains(regex("(?i)\\burl\\s*=")) {
        "xlegacyurl"
      } else { "url" }
      entry = entry.replace(old.text, field + " = {" + old.captures.first() + "}", count: 1)
    } else if not entry.contains(regex("(?i)\\burl\\s*=")) and (
      entry.contains(regex("(?i)\\b(archiveprefix|eprinttype)\\s*=\\s*[{\"]arxiv[}\"]"))
    ) {
      let arxiv = entry.match(preprint)
      if arxiv != none {
        let (id, version) = arxiv.captures
        let url = "https://arxiv.org/abs/" + id + if version == none { "" } else { version }
        entry = entry.replace(arxiv.text, arxiv.text + ", url = {" + url + "}", count: 1)
      }
    }
    // Typst 0.15 does not expose BibTeX software versions to CSL.
    if entry.contains(regex("(?i)^\\s*@(software|dataset)\\s*[({]")) and (
      not entry.contains(regex("(?i)\\bnote\\s*="))
    ) {
      let v = entry.match(release)
      if v != none {
        entry = entry.replace(v.text, v.text + ", note = {Version " + v.captures.first() + "}", count: 1)
      }
    }
    out += entry
  }
  bytes(out)
}
