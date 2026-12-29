// One native image/table figure owns the overall caption and its placement.
// The children are separate figure kinds, so they don't consume parent numbers.
#import "manuscript.typ": paper-settings

#let panel(kind, label: none, caption: [], alt: none, body) = (
  kind: kind, key: label, caption: caption, alt: alt, body: body,
)
#let subfigure = panel.with("subfigure")
#let subtable = panel.with("subtable")

#let panels(kind, caption: none, columns: auto, gutter: .8em, row-gutter: .65em,
            gap: 3pt, numbering: "1", placement: none, scope: "column",
            alt: none, ..items) = {
  let children = items.pos()
  let child-kind = if kind == image { "subfigure" } else { "subtable" }
  assert(items.named().len() == 0, message: "Unknown subfigure group option.")
  assert(children.len() > 0 and children.all(c => c.kind == child-kind),
    message: "Provide at least one matching " + child-kind + "().")
  assert(numbering != none, message: "A group of referenceable panels needs numbering.")

  // Preserve a description on the outer figure if every panel supplies one.
  if alt == none and kind == image and children.all(c => type(c.alt) == str and c.alt.trim() != "") {
    alt = children.enumerate().map(((i, item)) => {
      std.numbering("(a)", i + 1) + " " + item.alt
    }).join(" ")
  }
  figure(kind: kind, caption: caption, alt: alt, placement: placement,
    scope: scope, numbering: numbering, context {
      let venue = paper-settings.get().venue
      let above = kind == table and venue not in ("aaai", "icaps", "ijcai", "kr", "jmlr")
      let prefix = if kind == table { [Table] }
        else if venue in ("eccv", "siggraph") { [Fig.] } else { [Figure] }
      // Resolve once here, so a forward reference sees its own parent's number.
      let parent = std.numbering(numbering, ..counter(figure.where(kind: kind)).get())
      let cells = children.enumerate().map(((i, item)) => {
        let letter = std.numbering("(a)", i + 1)
        show figure.caption.where(kind: child-kind): it => {
          set text(size: if venue in ("cvpr", "iccv") { 8pt } else { .9em })
          set par(first-line-indent: 0pt, justify: false)
          align(center, [#letter #it.body])
        }
        let child = figure(item.body, kind: child-kind, supplement: prefix,
          numbering: _ => [#parent#letter], alt: item.alt, gap: gap,
          caption: figure.caption(position: if above { top } else { bottom }, item.caption))
        if item.key == none { child } else { [#child#item.key] }
      })
      grid(columns: if columns == auto { (1fr,) * children.len() } else { columns },
        column-gutter: gutter, row-gutter: row-gutter, align: center + top, ..cells)
    })
}

#let subfigures = panels.with(image)
#let subtables = panels.with(table)
