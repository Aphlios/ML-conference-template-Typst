#import "lib.typ": paper, bib-style, bib-data, appendix, end-main, ai-disclosure, impact, acknowledgments

// Compile with --input mode=final to check the author block.
#let mode = sys.inputs.at("mode", default: "review")
#assert(mode in ("review", "final", "preprint"), message: "Invalid mode for this template.")
#let review = mode == "review"

#show: paper.with(
  review: review,
  preprint: mode == "preprint",
  title: [When Attention Sees Double],
  running-title: [When Attention Sees Double],
  authors: (
    (name: "Mira Chen", affiliation: "Example University", email: "mira@example.org"),
    (name: "Sam Rivera", affiliation: "Example Institute", email: "sam@example.org"),
  ),
  keywords: ("self-attention", "token merging", "softmax"),
  abstract: [
    A query assigns 40% of its attention to an image patch containing a red
    kite. What happens if the model sees the same patch twice? With each
    key's score held fixed, the two copies together receive 57.1%. Duplicating
    every patch restores the original 40%. We derive both results from the
    softmax denominator and use a scalar example to show how one extra copy
    can reverse the sign of the output. We then examine when a single token
    can represent several patches exactly.
  ],
)

#include "paper.typ"

#end-main()

// #acknowledgments[Add acknowledgments and funding here.]

#ai-disclosure[
  OpenAI Codex generated this example manuscript to test the template.
  The authors and affiliations are fictional.
]

#impact[
  Repeated image regions can change the weight a model assigns to an object.
  The calculation isolates one possible effect of a tiling error. Assessing
  its impact on real predictions requires testing the full model.
]

#bibliography(bib-data(read("references.bib")), style: bib-style, title: [References])

// Optional single-column appendix. Use appendix.with(columns: 2) for two columns.
// #show: appendix
// = Proofs <app:proofs>
// == Additional lemmas
