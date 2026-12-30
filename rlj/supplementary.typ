#import "lib.typ": *

// Start at A or continue the appendices before the references.
#show: body => context {
  if heading.supplement == [Appendix] { body } else { appendix(body) }
}

= Additional experiments <app:experiments>

Replace this paragraph with the supplemental details.
