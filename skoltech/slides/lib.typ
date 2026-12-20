// 16:9 Skoltech talk layout. Palette and motif adapted from daskol/typst-templates.
// See LICENSE.upstream for the original MIT terms.
#import "palette.typ": palette

#let section-color(index) = palette.at(1 + calc.rem((index - 1) * 5, 29))

#let backdrop(colors, wide: false) = {
  let unit = 121.5pt
  let edge = if wide { 4 } else { 3 }
  rect(width: 100%, height: 100%, fill: colors.first(), stroke: none)
  place(top + left, dx: 27pt, dy: 27pt, {
    polygon((unit, 0pt), (edge * unit, 0pt), (0pt, 3 * unit), fill: colors.at(1), stroke: none)
    place(top + left, dy: 3 * unit, square(size: unit, fill: colors.at(1), stroke: none))
  })
}

#let builtin = sys.inputs.at("fonts", default: "") == "builtin"
#let slides(
  title: [], author: "", role: [], institution: [], year: datetime.today().year(),
  font: if builtin { "Libertinus Serif" } else { "Futura" }, title-size: 96pt, closing: [Thx], body,
) = {
  set document(title: title, author: author)
  set page(width: 960pt, height: 540pt, margin: 27pt)
  set text(font: font, size: 24pt, top-edge: .76em, bottom-edge: -.1em, lang: "en")
  set par(leading: .41em, spacing: .8em)
  let green = palette.first()
  page(margin: 54pt, background: backdrop(green, wide: true), footer: align(center, text(size: 14pt)[#institution, #year]), {
    set par(leading: 36pt)
    text(size: title-size, weight: "bold", title)
    v(1fr)
    align(right, block[
      *#author* \
      #role
    ])
  })
  show heading.where(level: 1): it => context {
    let n = counter(heading).at(it.location()).first()
    let colors = section-color(n)
    page(background: backdrop(colors), {
      set par(leading: 20pt)
      set text(size: 108pt, bottom-edge: -.1em, weight: "bold", fill: if color.luma(colors.first()).components().first() < 48% { white } else { black })
      if n < 10 { [0] }
      str(n)
      v(1fr)
      it.body
    })
  }
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    block(below: 42pt, text(size: 44pt, weight: "bold", it.body))
  }
  set heading(numbering: "1.1")
  body
  if closing != none {
    page(fill: green.first(), {
      v(1fr)
      text(size: 236pt, bottom-edge: -.2em, weight: "bold", closing)
      h(8pt)
      box(width: 90pt, height: 174pt, baseline: 0pt, {
        polygon((0pt, 0pt), (88pt, 0pt), (0pt, 130.5pt), fill: black, stroke: none)
        place(top + left, dy: 130.5pt, square(size: 43.5pt, fill: black, stroke: none))
      })
    })
  }
}
