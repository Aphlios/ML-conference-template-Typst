// Independent file. Place the unmodified AAAI-27 ReproducibilityChecklist.tex
// next to it. Use --input checklist=strict to reject missing applicable answers.
#import "lib.typ": reproducibility-checklist
#let answers = (:
  // Use "1.1": "yes", or "1.1": ("partial", [See Section 2.]).
  // Answer 2.1, 3.1 and 4.1 before the conditional questions in each section.
)
#reproducibility-checklist(
  read("ReproducibilityChecklist.tex"),
  answers: answers,
  strict: sys.inputs.at("checklist", default: "draft") == "strict",
)
