// acmart 2.22 groups CCS nodes by general area and styles the specific
// terms according to their significance. Existing free-form content also works.
#let ccs(values) = {
  if type(values) != array { return values }
  let areas = values.map(v => v.area).dedup()
  if areas.len() == 0 { return none }
  let groups = areas.map(area => {
    let entries = values.filter(v => v.area == area and v.at("topic", default: none) not in (none, "", []))
    let topics = entries.map(v => {
      let weight = v.at("weight", default: 100)
      assert(type(weight) == int, message: "Use a numeric CCS significance.")
      if weight > 499 { strong(v.topic) }
      else if weight > 299 { emph(v.topic) }
      else { v.topic }
    })
    [•~#strong(area)#if topics.len() > 0 [ $arrow.r$ #topics.join([; ])]]
  })
  [#groups.join([; ]).]
}

#let doi-link(doi) = {
  let id = doi.trim().replace(regex("(?i)^(?:https?://(?:dx\\.)?doi\\.org/|doi:\\s*)"), "")
  if id != "" { link("https://doi.org/" + id) }
}

#let journal-info(journal, volume, issue, article-number, publication-date) = {
  let parts = (journal,)
  if volume != none { parts.push([Vol. #volume]) }
  if issue != none { parts.push([No. #issue]) }
  if article-number != none { parts.push([Article #article-number]) }
  if publication-date != none { parts.push(publication-date) }
  parts.join([, ])
}
