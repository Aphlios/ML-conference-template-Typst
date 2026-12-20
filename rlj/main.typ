#import "lib.typ": paper, bib-style

// Compile with --input mode=final to check the author block.
#let review = sys.inputs.at("mode", default: "review") != "final"

#show: paper.with(
  review: review,
  paper-id: "0042",
  title: [Memory Limits in Delayed Prediction],
  running-title: [Memory for Delayed Prediction],
  authors: (
    (name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),
    (name: "Sam Rivera", affiliation: "Example Institute", email: "sam@example.org"),
  ),
  contributions: (
    (
      claim: [We give the optimal accuracy for a reader restricted to a window of independent fair bits.],
      contextualization: [The calculation uses conditional probability. It provides a reference score for a memory task.],
    ),
    (
      claim: [Two query distributions with maximum delay eight need different window sizes to reach 75% accuracy.],
      contextualization: [The comparison holds the reader and the distribution of bits fixed. The scores are analytical.],
    ),
  ),
  keywords: ("sequence prediction", "memory", "finite windows"),
  abstract: [
    We study a binary prediction task in which the answer is a past observation.
    A predictor receives the delay and a fixed window of recent bits. For
    independent fair bits and a uniformly sampled delay, each additional
    observation increases optimal accuracy by the same amount until the window
    covers every delay. A second distribution with the same maximum delay puts
    half of its mass on the most recent bit. Comparing the two cases shows why
    a benchmark should report the delay distribution alongside its maximum.
  ],
)

#include "paper.typ"

#bibliography("references.bib", style: bib-style, title: [References])
