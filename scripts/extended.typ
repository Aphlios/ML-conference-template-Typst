// Insert before the conclusion of the attention example in render_papers.py.
#import "lib.typ": theorem, proof, subfigures, subfigure, refs, listing
#import "lib.typ": algorithm, input, step, while-loop, return-value

= Detecting incomplete merges

An engineer merging patches can check a single number per head before
looking at downstream accuracy. Hold the query fixed and sum the attention
assigned to each group of identical keys. A merge that keeps one copy and
discards its count can pass a test on uniformly repeated inputs. To see
the error, vary the number of copies of just one patch.

#theorem[Recovery from the group share][
  Let $0 < p < 1$ be a patch's original share. If the patch appears $m$
  times and all other keys stay fixed, its new group share $q$ determines
  the number of instances uniquely.
] <thm:recovery>

#proof[
  The ratio of the group's weight to the remaining weight changes from
  $p / (1 - p)$ to $m p / (1 - p)$. Since the second ratio also equals
  $q / (1 - q)$, solving for the count gives
  $ m = (q (1 - p)) / (p (1 - q)). $ <recovered>
  Both factors in the denominator are positive. The ratio therefore has
  exactly one value for the given pair of shares.
]

For the kite we observe $p = 2/5$ and $q = 4/7$. Substituting these
fractions into @recovered returns two instances. Substitution of the
largest individual weight, $2/7$, would give a count below one. That
answer flags a mistake in the measurement.#footnote[
  All probabilities here come from the example's four weights.
  The calculations use fractions before rounding for display.
]

== A controlled sweep

We can expose the same error without knowing the values attached to the
keys. Begin with three attention heads that allocate 10%, 20% and 40%
to the test patch. For each head, increase its count from one to eight.
At every step compute the group share twice, once by repeating the patch
and once by retaining one key and adding the logarithm of its count to
its score. The two calculations give the same points in @sweep.

// The plotted coordinates use the same mass function as the example's heatmap.
#let panel(p, ink) = block(width: 100%)[
  #set text(size: 8pt)
  #set par(justify: false, first-line-indent: 0pt)
  #layout(region => {
    let w = region.width - 30pt
    let x(i) = 24pt + w * (i - 1) / 7
    let y(q) = 5pt + 64pt * (1 - q)
    block(width: 100%, height: 86pt, {
      for t in (0, .5, 1) {
        place(top + left, dy: y(t) - 3pt, box(width: 21pt, align(right, [#calc.round(t * 100)%])))
        place(top + left, dx: x(1), dy: y(t),
          line(length: w, stroke: if t == .5 { .7pt + rgb("#778893") } else { .45pt + rgb("#bac7c8") }))
      }
      for i in range(1, 9) {
        let v = y(mass(p, i))
        if i > 1 {
          place(top + left, line(start: (x(i - 1), y(mass(p, i - 1))), end: (x(i), v), stroke: 1.35pt + ink))
        }
        place(top + left, dx: x(i) - 2pt, dy: v - 2pt, circle(radius: 2pt, fill: ink))
        place(top + left, dx: x(i) - 3pt, dy: 74pt, box(width: 6pt, align(center, str(i))))
      }
    })
  })
]

#subfigures(
  subfigure(label: <sweep:low>, caption: [Initial share 10%],
    alt: "The share stays below half through eight copies.")[#panel(.1, rgb("#146574"))],
  subfigure(label: <sweep:mid>, caption: [Initial share 20%],
    alt: "The share reaches half at four copies.")[#panel(.2, rgb("#665596"))],
  subfigure(label: <sweep:high>, caption: [Initial share 40%],
    alt: "The share exceeds half at two copies.")[#panel(.4, rgb("#af421c"))],
  gutter: 1em,
  placement: top,
  scope: if sys.inputs.at("wide", default: "no") == "yes" { "parent" } else { "column" },
  alt: "Three rising curves start at 10, 20 and 40 percent. Only the last crosses half after the first duplication.",
  caption: [Share of attention in percent as the number of instances increases.
    Each dot represents an integer count. The middle horizontal line marks
    half the attention budget. Only the rightmost head crosses that line
    with a single extra copy.],
) <sweep>

The first head still assigns less than half its attention to the patch at
eight copies. The second reaches exactly half at four copies. The third
crosses half at two. Looking only at whether a prediction changes would
miss the large shift in the first head, whose share rises from 10% to
about 47%.

== Crossing the halfway mark

How many copies would give the first head half of the attention?
Let $a$ be the positive integer weight of one copy and $b$ the total
weight of the other patches in the same units. At half or more, the
copies must carry at least as much weight as the rest, so $m a >= b$.
We can find the first such count by increasing $m$ in @threshold.

#algorithm(caption: [First count to reach half], line-numbers: true)[
  #input[Positive integer weights $a$ and $b$]
  #step[$m <- 1$]
  #while-loop[$m a < b$][
    #step[$m <- m + 1$]
  ]
  #return-value[$m$]
] <threshold>

With $a = 1$ and $b = 9$, the first head reaches half at nine copies,
one beyond the plot. For #refs(<sweep:mid>, <sweep:high>), the weight
pairs $(1, 4)$ and $(2, 3)$ give four and two copies. These counts are
the ceiling of $b/a$. Adding $a-1$ before integer division gives the
same answer in @threshold-code without a loop.

#listing("def first_count(a, b):\n    return (b + a - 1) // a",
  lang: "python", line-numbers: true, caption: [Integer implementation in Python.]) <threshold-code>

== Two ways to lose information

Consider a pair of patches with values zero and one. A query can give the
second patch a score advantage, a tie, or a disadvantage. Hold the total
weight of the pair constant and change only the ratio of the two weights.
The rows of @pair-weights show how much of the group each patch receives.

#let pairs = ((1, 3), (2, 2), (3, 1))
#figure(
  grid(
    columns: (auto, 1fr, auto), column-gutter: .8em, row-gutter: .45em,
    align: (left + horizon, left + horizon, right + horizon),
    ..pairs.map(((a, b)) => (
      [#a to #b],
      grid(columns: (a * 1fr, b * 1fr),
        block(width: 100%, height: 1.2em, fill: rgb("#146574")),
        block(width: 100%, height: 1.2em, fill: rgb("#af421c"))),
      percent(b / (a + b)),
    )).flatten(),
  ),
  alt: "The heavier the second patch, the more it should influence the merged value.",
  caption: [Weight of the second patch.],
) <pair-weights>

#figure(
  table(columns: (auto, 1fr, 1fr, 1fr), stroke: none, align: (left, right, right, right),
    table.hline(stroke: .75pt),
    table.header([*Ratio*], [*Exact*], [*Mean*], [*Error*]),
    table.hline(stroke: .4pt),
    ..pairs.map(((a, b)) => {
      let value = b / (a + b)
      ([#a to #b], fixed(value, 2), [0.50], fixed(.5 - value, 2))
    }).flatten(),
    table.hline(stroke: .75pt)),
  caption: [Signed error from using the arithmetic mean for the merged value.
    Positive entries indicate that the merge overestimates the contribution
    of the second patch.],
) <pair-error>

The first and last errors in @pair-error cancel when averaged. A test
that reports only the mean signed error would declare this merge exact.
The largest absolute error is 0.25. Measuring each query separately makes
the discrepancy visible.

A practical test can distinguish the two failure modes with three checks.

+ Compare the observed group share against @mass before changing the values.
+ Use @thm:recovery to recover the multiplicity when the unchanged keys
  provide a reference.
+ Replace the two values by zero and one. The output within the group
  now measures the second patch’s relative weight directly.

The second check fails if all keys are copied together. In that case
the reference weight grows as well, and the attention distribution
contains no information about the common multiplier. A separate count
in the tokenizer is enough to distinguish those inputs.
