// Read the four sections of the official AAAI-27 source as data, never as code.
// A missing answer is visible in a draft and rejected in strict mode.
#let reproducibility-checklist(source, answers: (:), strict: false) = {
  let groups = source.split("% The questions start here").last().split("\\checksubsection{").slice(1)
  let counts = (3, 8, 7, 13)
  assert(groups.len() == counts.len(), message: "Expected the four AAAI-27 checklist sections.")
  let questions = regex("\\\\question\\{([^{}]+)\\}\\{\\(([^)]+)\\)\\}")
  let known = ()
  set page(paper: "us-letter", margin: 1in, numbering: "1")
  set text(size: 10pt, lang: "en")
  set par(justify: false, leading: .5em)
  set document(title: [Reproducibility Checklist], author: ())
  heading(numbering: none)[Reproducibility Checklist]
  for (i, raw) in groups.enumerate() {
    let title = raw.split("}").first()
    let items = raw.matches(questions)
    assert(items.len() == counts.at(i), message: "Unexpected question count in " + title)
    heading(level: 2, numbering: none, title)
    let skip = false
    for (j, item) in items.enumerate() {
      let id = str(i + 1) + "." + str(j + 1)
      known.push(id)
      let (prompt, options) = item.captures
      let response = answers.at(id, default: none)
      let value = if type(response) == array { response.first() } else { response }
      let reason = if type(response) == array { response.at(1, default: none) }
      if value != none {
        let key = lower(value.trim()).replace("n/a", "na")
        assert(key in lower(options).split("/"), message: id + " expects " + options)
        value = if key == "na" { "NA" } else { key }
      }
      assert(not strict or skip or value != none, message: "Missing checklist answer " + id)
      if i > 0 and j == 1 { emph[If yes, please address the following points.] }
      block(breakable: false, above: .8em, below: .4em, {
        strong(id)
        h(.5em)
        [#prompt (#options)]
        linebreak()
        if value != none {
          text(fill: rgb("#154382"), strong(value))
          if reason != none { h(.5em); reason }
        } else if skip {
          emph[Not applicable to the preceding answer.]
        } else {
          text(fill: red)[TODO]
        }
      })
      if i > 0 and j == 0 { skip = value == "no" }
    }
  }
  for key in answers.keys() {
    assert(key in known, message: "Unknown checklist question " + key)
  }
}
