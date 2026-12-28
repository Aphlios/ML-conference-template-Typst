// Head, optional parenthesized note and body are independent inline runs.
// Only the name and number are tied together, so a long note can wrap.
#let upright(body) = text(weight: "regular", style: "normal", body)
#let italic(body) = text(weight: "regular", style: "italic", body)
#let bold(body) = text(weight: "bold", style: "normal", body)

#let plain-style = (
  format-head: bold,
  format-note: upright,
  format-body: italic,
  punctuation: [.],
  head-gap: .5em,
  indent: 0pt,
)
#let definition-style = plain-style + (format-body: upright)
#let remark-style = definition-style + (format-head: italic)

#let style-names = (plain: plain-style, definition: definition-style, remark: remark-style)

#let render(style, name, number, note, body, above, below, breakable) = {
  let s = plain-style + style
  block(width: 100%, breakable: breakable, above: above, below: below, {
    // Indent later paragraphs according to the document, even when the
    // document normally indents the first paragraph after a block.
    set par(first-line-indent: (all: false,))
    if s.indent != 0pt { h(s.indent) }
    (s.format-head)({
      name
      if number != none { [~#number] }
      if note != none { [ #(s.format-note)([(#note)])] }
      s.punctuation
    })
    h(s.head-gap, weak: true)
    (s.format-body)(body)
  })
}
