// The venue determines which content is visible. A bare import never reveals it.
#let paper-settings = state("ml-paper.settings", (venue: "", private: true))

#let named-only(body) = context {
  if not paper-settings.get().private { body }
}

#let credit-section(kind, body) = context {
  let settings = paper-settings.get()
  if not settings.private {
    let venue = settings.venue
    let title = if kind == "acknowledgments" and venue in ("neurips", "jmlr") {
      [Acknowledgments and Disclosure of Funding]
    } else if kind == "contributions" and venue == "ijcai" {
      [Contribution Statement]
    } else {
      (acknowledgments: [Acknowledgments], funding: [Funding],
       contributions: [Author Contributions]).at(kind)
    }
    let level = if venue in ("iclr", "rlj", "tmlr") { 3 } else { 1 }
    heading(level: level, numbering: none, title)
    body
  }
}

#let acknowledgments = credit-section.with("acknowledgments")
#let funding = credit-section.with("funding")
#let author-contributions = credit-section.with("contributions")
