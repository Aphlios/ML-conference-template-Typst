#import "lib.typ": slides

#show: slides.with(
  title: [Memory for \ delayed prediction],
  author: "Mira Chen",
  role: [Machine Learning Seminar],
  institution: [Example University],
  title-size: 78pt,
)

= The task

== Which bit did the sensor report?
#let readings = ("1", "0", "1", "1", "0", "0", "1", "0")
#grid(
  columns: (1fr,) * 8, gutter: 8pt,
  ..readings.enumerate().map(((i, bit)) => block(width: 100%, {
    align(center, text(size: 18pt)[#(8 - i) s ago])
    v(13pt)
    block(fill: if i == 4 { rgb("#98db2c") } else if i > 4 { rgb("#e1f5bf") } else { luma(242) },
      width: 100%, inset: (y: 25pt), align(center, text(size: 46pt, weight: "bold", bit)))
  })),
)
#v(1fr)
A four-bit buffer contains the reading from four seconds ago. \
A two-bit buffer has to guess.

= The result

== The value of one more bit
#grid(
  columns: (1fr, 1fr), gutter: 50pt,
  [
    *Uniform delays* \
    #text(size: 80pt, weight: "bold")[4 bits]

    Each of eight delays is equally likely.
    Four bits cover half of the requests.
  ],
  [
    *Recent delays* \
    #text(size: 80pt, weight: "bold")[1 bit]

    The newest bit alone answers half
    of the requests.
  ],
)
#v(1fr)
#block(width: 100%, fill: rgb("#d2de26"), inset: 18pt)[
  Both readers reach *75% accuracy* by guessing on the remaining requests.
]
