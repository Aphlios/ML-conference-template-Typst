# CVPR, ICCV, ECCV and IJCAI review comparisons

Use a clean folder for each venue. Copy the indicated entry point, `front.tex`, `body.tex` and `references.bib` from this directory. Add the files in the third column from the linked kit. Keep each kit's bibliography style local to that folder.

| Official kit | Entry point | Files from the kit | Expected pages |
| --- | --- | --- | --- |
| [CVPR 2027](https://media.eventhosts.cc/Conferences/CVPR2027/author-kit-CVPR2027-v1-latex.zip) | `cvpr.tex` | `cvpr.sty`, `ieeenat_fullname.bst` | 2 |
| [ICCV 2025](https://media.eventhosts.cc/Conferences/ICCV2025/ICCV2025-Author-Kit-Feb.zip) | `iccv.tex` | `iccv.sty`, `ieeenat_fullname.bst` | 2 |
| [ECCV 2026](https://github.com/paolo-favaro/paper-template) | `eccv.tex` | `eccv.sty`, `llncs.cls`, `splncs04.bst` | 3 |
| [IJCAI 2027](https://ijcai.org/sites/default/files/Guidelines/FormattingGuidelines-IJCAI-27.zip) | `ijcai.tex` | `ijcai27.sty`, `named.bst` | 2 |

With a full TeX Live installation, run the following commands in the prepared folder. Set `venue` to the filename without its extension.

```sh
venue=cvpr
pdflatex -no-shell-escape -halt-on-error "$venue.tex"
bibtex "$venue"
for pass in 1 2 3; do
  pdflatex -no-shell-escape -halt-on-error "$venue.tex"
done
```

The extra passes settle cross-references, page links and line numbers. ECCV uses the cropped review page, the `axessibility` package and the abbreviated figure reference. IJCAI places the table caption below the table. CVPR and IJCAI include the sample disclosure.

With TeX Live 2024, all nine pages matched the original LaTeX comparisons in extracted text and rendering at 144 dpi. PDF timestamps vary. The IJCAI comparison driver omits the official submission metadata field `TemplateVersion`. Use the conference's complete author kit for a submission.
