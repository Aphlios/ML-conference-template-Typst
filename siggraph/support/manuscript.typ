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

// These disclosures may be required in blind review. They never inherit the
// suppression of author credits. Authors supply the actual statement text.
#let disclosure(kind, body) = context {
  let venue = paper-settings.get().venue
  let heading-title = if kind == "ai" {
    (icml: [AI Disclosure Statement], iclr: [AI use statement], cvpr: [LLM Usage Statement])
      .at(venue, default: [Use of AI])
  } else if kind == "impact" {
    if venue == "icml" { [Impact Statement] } else { [Broader Impact Statement] }
  } else if kind == "ethics" {
    if venue == "iclr" { [Ethics statement] } else { [Ethical Statement] }
  } else { [Reproducibility statement] }
  let level = if venue == "iclr" { 2 } else if venue in ("rlj", "tmlr") { 3 } else { 1 }
  assert(body not in (none, [], ""), message: "Supply the text of your statement.")
  heading(level: level, numbering: none, heading-title)
  body
}

#let ai-disclosure = disclosure.with("ai")
#let impact = disclosure.with("impact")
#let ethics = disclosure.with("ethics")
#let reproducibility = disclosure.with("reproducibility")
