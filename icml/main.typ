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

#heading(numbering: none)[AI Disclosure Statement]
OpenAI Codex generated this example manuscript to test the template.
The authors and affiliations are fictional.

#heading(numbering: none)[Impact Statement]
This toy calculation assumes independent bits. Using it to choose a retention
period for real sensor logs could lead to storing unnecessary personal data.
No personal records were used in this example.

#bibliography("references.bib", style: bib-style, title: [References])
