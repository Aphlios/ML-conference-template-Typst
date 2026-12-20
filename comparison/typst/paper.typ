// A self-contained mathematical example. The numbers below are exact, not runs.
= Introduction

A sensor records one bit per second. When an operator asks what the sensor
reported four seconds ago, a buffer holding the last eight readings can
supply the answer. A buffer holding only the last two readings must rely on
a guess. How much does the longer buffer help if the operator usually asks
about the most recent reading?

Recurrent networks can carry information from earlier observations into
later predictions @elman @lstm. Evaluating such a model on a delayed query
mixes two questions. How often is the requested information still available?
How reliably can the model retrieve it when it is available? A simple buffer
separates these effects because its contents are known exactly.

We derive a reference score for an ideal reader of a finite buffer. The
score depends on the probability that the requested position lies inside
the buffer. We then compare two query distributions over the same eight
positions. All values in this example follow from the probability model.

= Task and decision rule

== Observations

Let $X_1, dots, X_T$ be independent fair bits. At time $t > D$, a query
supplies a delay $d$ drawn independently of the sequence from the integers
$1, dots, D$. The target is $X_(t-d)$. The predictor can inspect the $w$
observations immediately preceding the query. It has no other state. In
particular, the newest available reading corresponds to $d = 1$.

== Optimal accuracy

Write $F(w) = Pr(d <= w)$ for the probability of a hit. On a hit, the
reader returns the stored bit. On a miss, independence leaves the target
uniform even after conditioning on every visible bit @cover. Either answer
therefore succeeds with probability one half. Combining the two cases gives
the optimal accuracy
$ A(w) = F(w) + (1 - F(w)) / 2. $ <score>

A reader can attain @score by returning zero on every miss. Random guessing
achieves the same expectation. No other rule operating on the same window
can improve the conditional success probability in either case.

= Two query distributions

// The original ACM-family examples used inline slashes instead of stacked fractions.
#let ratio(stacked, inline) = if sys.inputs.venue in ("aamas", "kdd", "siggraph", "www") {
  inline
} else { stacked }
For the uniform distribution each delay has probability #ratio($1/D$, $1\/D$). For the
second distribution, called recent, the most recent position has probability
#ratio($1/2$, $1\/2$) and each of the other seven positions has probability
#ratio($1/14$, $1\/14$). We set
$D = 8$ in both cases and evaluate the same reader at each window size.

#figure(
  table(
    columns: (1fr, auto, 1fr),
    align: (left, right, right),
    stroke: none,
    inset: (x, y) => (right: if x == 2 { 6pt } else { 0pt }, y: 3pt),
    table.hline(stroke: 0.8pt),
    table.header([*Window*], [*Uniform*], [*Recent*]),
    table.hline(stroke: 0.45pt),
    ..(0, 1, 2, 4, 8).map(w => (
      [#w #if w == 1 [bit] else [bits]],
      [#(50 + 6.25 * w)%],
      [#(if w == 0 { 50 } else { calc.round(75 + 25 * (w - 1) / 7, digits: 2) })%],
    )).flatten(),
    table.hline(stroke: 0.8pt),
  ),
  caption: [Optimal accuracy for eight possible delays. Values are rounded to two decimal places.],
) <scores>

The one-bit reader in @scores answers three quarters of recent queries
correctly. To reach the same score under uniform queries, it would have to
store four bits. Both readers reach perfect accuracy at eight bits, so a
test at the maximum window alone cannot distinguish these workloads.

== Marginal value of a bit

Subtracting the score at width $w$ from the score at width $w + 1$ leaves
half the mass at delay $w+1$. For uniform queries this gain is 6.25
percentage points per bit. For recent queries it falls from 25 points for
the first bit to about 3.57 points for each subsequent bit.

#figure(
  block(width: 100%, inset: (y: 3pt))[
    #set text(size: 9pt)
    #set par(leading: 4pt)
    #for (name, gain) in (("First bit", 25), ("Second bit", 25 / 7), ("Third bit", 25 / 7)) {
      grid(
        columns: (4.8em, 1fr, 4.2em), align: (left, left, right),
        [#name], rect(width: (gain / 25) * 100%, height: 0.76em, fill: black),
        [#calc.round(gain, digits: 2) pp],
      )
      v(4pt)
    }
  ],
  caption: [Gain in percentage points (pp) from extending the window under recent queries.],
) <gains>

The largest bar in @gains comes from a single frequently requested delay.
The remaining observations each cost one more bit to store and yield the
same smaller gain. A system with a storage cost above four percentage points
per bit would stop after the first bit for recent queries.

= Checks and limitations

== Boundary cases

With an empty window, every query misses and accuracy is exactly one half.
A window of length $D$ contains every possible target. These endpoints also
give a quick check on indexing. If a reader stores the current bit in place
of the oldest required bit, it will miss the longest delay even when its
nominal capacity equals $D$.

== Dependent observations

Independence is essential to the calculation on misses. Consider a sensor
that repeats its first reading forever. A one-bit buffer then suffices for
every query. The delay distribution is unchanged, yet the reader can infer
any missing observation from the newest one. For a real sensor, estimating
success on misses would require a model of temporal dependence.

= Conclusion

A finite buffer gives an exact baseline when the sequence consists of
independent fair bits. The entire accuracy curve can be computed by summing
the probabilities of the delays that fit. Reporting these probabilities and
scores by delay makes it possible to distinguish changes in the workload
from changes in retrieval quality.
