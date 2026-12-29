// Compile main.typ with --input mode=supplement for a separate anonymous file.
// This document has its own counters and references.
#import "lib.typ": appendix, bib-style, bib-data

#show: appendix
= Additional experiments
Replace this paragraph with the supplemental details.

// #bibliography(bib-data(read("references.bib")), style: bib-style)
