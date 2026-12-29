// Appended to each standalone paper preamble by check_layout.py.
#let venue = sys.inputs.venue
#let pt = 1in / 72.27
#let acm = venue in ("aamas", "kdd", "siggraph", "www")
#let clearance = if acm { 15 * pt } else { (eccv: 8mm, ijcai: 16 * pt).at(venue, default: 20 * pt) }
#let gap = if acm or venue == "tmlr" { 12 * pt } else {
  (neurips: 7 * pt, icml: .1in).at(venue, default: 10 * pt)
}
#let table-gap = if venue == "colt" { 13.6 * pt } else { gap }
#let table-position = if venue in ("aaai", "icaps", "ijcai", "kr", "jmlr") { bottom } else { top }
#let art = image(bytes("<svg xmlns='http://www.w3.org/2000/svg' width='80' height='15'><rect width='80' height='15' fill='#3d7c96'/></svg>"), format: "svg", width: 80pt)

// Check the native place created by figure, including the larger IJCAI page float.
#show place: it => {
  if it.float {
    let expected = if it.scope == "parent" and venue == "ijcai" { 18 * pt } else { clearance }
    assert.eq(it.clearance, expected)
  }
  it
}

= Openingcheck

#if sys.inputs.wide == "no" [
  #figure(art, placement: top, numbering: none, caption: [Earlytop.])
]

#pagebreak(to: "odd")
Baselinecheck. \
Beforeline.

#figure(art, caption: [Shortcaption.]) <still>

Afterline.

#figure(
  table(columns: 2, [Firstcell], [Value], [A], [2]),
  caption: [Tablecaption. #context assert.eq(figure.caption.position, table-position)],
) <scores>

#figure(art, placement: none, caption: [
  Longcaption describes the main result and gives the units for each measurement.
  The description must wrap at the edge of the column, even with a narrow image.
  #box[Endcaption.]
]) <long>

Resumedline.

#figure(art, gap: 3pt, numbering: none, caption: figure.caption(position: top)[Unnumbered.]) <plain>

See @still, @long and @scores. A note.#footnote[See Footnotetext.]
- A short item
- A second item

+ One
+ Two

$ a + b = b + a $ <identity>

#figure(art, placement: top, caption: [Columnfloat.]) <column>
#figure(table(columns: 2, [Data], [B]), placement: bottom, caption: [Bottomtable.]) <bottom-table>
#figure(art, placement: auto, caption: [Autofloat.]) <auto-fig>
#if sys.inputs.wide == "yes" [
  #figure(rect(width: 100%, height: 10pt), placement: top, scope: "parent", caption: [Widefloat.]) <wide>
]
#lorem(160)

#context {
  let get(l) = query(l).first()
  for label in (<still>, <long>, <scores>, <plain>) {
    assert.eq(get(label).placement, none)
  }
  // These classes insert a normal line after the skip below an image.
  let image-gap = if venue in ("colt", "iclr", "jmlr", "neurips", "tmlr") {
    (if venue == "neurips" { 7 * pt } else { 10 * pt }) + par.leading
  } else { gap }
  assert.eq(get(<still>).gap, image-gap)
  assert.eq(get(<scores>).gap, table-gap)
  assert.eq(get(<plain>).gap, 3pt)
  assert.eq(get(<column>).placement, top)
  assert.eq(get(<bottom-table>).placement, bottom)
  assert.eq(get(<auto-fig>).placement, auto)
  if sys.inputs.wide == "yes" {
    assert.eq(get(<wide>).scope, "parent")
    assert.eq(get(<wide>).placement, top)
  }
  for (label, n) in ((<still>, 1), (<scores>, 1), (<long>, 2), (<column>, 3), (<bottom-table>, 2)) {
    let el = get(label)
    assert.eq(el.counter.at(el.location()), (n,))
  }
}

#place.flush()
#pagebreak(weak: true)
= Maincheck \ Wrappedcheck
== Joinedcheck
=== Thirdcheck
Firstsentence.

== Separatecheck
Middleline.

=== Latercheck
Lastsentence.

#set page(flipped: true)
Landscapecheck.

#show figure.where(kind: image): set figure(gap: 4pt)
#figure(art, caption: [Adjusted.]) <adjusted>
#context assert.eq(query(<adjusted>).first().gap, 4pt)

#if venue in ("colt", "jmlr") [
  #figure(art, gap: 0pt, caption: [Zerogap. #lorem(55)])
  #figure(art, caption: [Stylegap. #lorem(55)])
]
