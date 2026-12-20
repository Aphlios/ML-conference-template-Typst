// Shared review manuscript. Run comparison/render.py from the repository root.
#let venue = sys.inputs.venue
#import ("/" + venue + "/lib.typ"): paper, bib-style

#let options = if venue == "rlj" {
  (contributions: (
    (
      claim: [We give the optimal accuracy for a reader restricted to a window of independent fair bits.],
      contextualization: [The calculation uses conditional probability. It provides a reference score for a memory task.],
    ),
    (
      claim: [Two query distributions with maximum delay eight need different window sizes to reach 75% accuracy.],
      contextualization: [The comparison holds the reader and the distribution of bits fixed. The scores are analytical.],
    ),
  ))
} else if venue == "jmlr" {
  (anonymous: false)
} else { (:) }

#show: paper.with(
  review: true,
  ..options,
  paper-id: if venue not in ("kdd", "www") { "0042" },
  title: [Memory Limits in Delayed Prediction],
  running-title: [Memory for Delayed Prediction],
  authors: (
    (name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),
    (name: "Sam Rivera", affiliation: "Example Institute", email: "sam@example.org"),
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

#if venue == "iclr" [
  #heading(level: 2, numbering: none)[AI use statement]
  OpenAI Codex generated this fictional example, including its text and
  typesetting code. It illustrates a probability calculation without running
  experiments or using private data.

  #heading(level: 2, numbering: none)[Reproducibility statement]
  The table and chart can be regenerated from the equations in Section 2
  and the two delay distributions in Section 3.
] else if venue in ("cvpr", "icml", "ijcai") [
  #let titles = (cvpr: [LLM Usage Statement], icml: [AI Disclosure Statement], ijcai: [Use of AI])
  #heading(numbering: none, titles.at(venue))
  OpenAI Codex generated this example manuscript to test the template.
  The authors and affiliations are fictional.
]

#if venue == "icml" [
  #heading(numbering: none)[Impact Statement]
  This toy calculation assumes independent bits. Using it to choose a retention
  period for real sensor logs could lead to storing unnecessary personal data.
  No personal records were used in this example.
]

#bibliography("../tex/references.bib", style: bib-style, title: [References])
