# ML Conference Templates for Typst

[中文说明](README.zh-CN.md) · [Preview gallery](previews/README.md) · [NeurIPS 2026 quick start](neurips/main.typ) · [LaTeX comparisons and measurements](comparison/README.md)

**15 conference layouts and 3 journal layouts.** Each folder stands alone. The examples use the same short manuscript so you can compare headings, equations, tables, figures, citations and page breaks across venues.

| NeurIPS 2026 | ICML 2027 | CVPR 2027 |
| :---: | :---: | :---: |
| [![NeurIPS review](previews/neurips.png)](previews/neurips-review.pdf) | [![ICML review](previews/icml.png)](previews/icml-review.pdf) | [![CVPR review](previews/cvpr.png)](previews/cvpr-review.pdf) |

> These are unofficial drafting templates. Several venues, including [NeurIPS](https://neurips.cc/Conferences/2026/MainTrackHandbook), require their own LaTeX files. Check the linked author instructions before submitting. A matching PDF appearance does not establish eligibility.

## Start a paper

Install Typst (tested with 0.15.1), then copy the whole folder for one venue. In the Typst web app, upload the folder contents together and open `main.typ`. For the CLI, run these commands from the repository root.

```sh
typst compile neurips/main.typ draft.pdf
typst compile --input mode=final neurips/main.typ named.pdf
typst watch neurips/main.typ draft.pdf
```

1. Edit the title, authors, keywords, abstract and venue options in `main.typ`. Change the example paper ID where applicable.
2. Replace `paper.typ` and `references.bib`. Keep `lib.typ` and the folder's CSL files with your project. No online Typst packages are required.
3. Review the venue notes and replace sample disclosures. Check acknowledgments, links, self-citations, figures and supplements for identifying information. JMLR retains names by default.
4. For NeurIPS, [enable the required 16-item checklist](neurips/NOTES.md#required-checklist) from the 2026 kit. The brief preview leaves it out. For RLJ, also edit the cover contributions.

## Template index

Checked 20 December 2026. Editions refer to the latest published kits located for each venue. ICCV uses 2025, and KR and COLT use 2026 while their next author kits are pending. The journal styles follow their own release schedules. Each **Notes** link identifies the primary references and known differences.

| Template source | Edition | Layout | PDFs | Sources |
| --- | --- | --- | --- | --- |
| [NeurIPS](neurips/) | 2026 | Main track and additional tracks | [Review](previews/neurips-review.pdf) · [Final](previews/neurips-final.pdf) | [Notes](neurips/NOTES.md) · [Compare](comparison/neurips.pdf) |
| [ICML](icml/) | 2027 | Two columns, affiliation footnote | [Review](previews/icml-review.pdf) · [Final](previews/icml-final.pdf) | [Notes](icml/NOTES.md) · [Compare](comparison/icml.pdf) |
| [ICLR](iclr/) | 2027 | Small caps and gray ruler | [Review](previews/iclr-review.pdf) · [Final](previews/iclr-final.pdf) | [Notes](iclr/NOTES.md) · [Compare](comparison/iclr.pdf) |
| [AAAI](aaai/) | 2027 | AAAI Press technical track | [Review](previews/aaai-review.pdf) · [Final](previews/aaai-final.pdf) | [Notes](aaai/NOTES.md) · [Compare](comparison/aaai.pdf) |
| [ICAPS](icaps/) | 2027 | AAAI-27 kit | [Review](previews/icaps-review.pdf) · [Final](previews/icaps-final.pdf) | [Notes](icaps/NOTES.md) · [Compare](comparison/icaps.pdf) |
| [IJCAI](ijcai/) | 2027 | Two columns, optional ID | [Review](previews/ijcai-review.pdf) · [Final](previews/ijcai-final.pdf) | [Notes](ijcai/NOTES.md) · [Compare](comparison/ijcai.pdf) |
| [AAMAS](aamas/) | 2027 | Research track, IFAAMAS | [Review](previews/aamas-review.pdf) · [Final](previews/aamas-final.pdf) | [Notes](aamas/NOTES.md) · [Compare](comparison/aamas.pdf) |
| [KR](kr/) | 2026 | Content areas in blind review | [Review](previews/kr-review.pdf) · [Final](previews/kr-final.pdf) | [Notes](kr/NOTES.md) · [Compare](comparison/kr.pdf) |
| [COLT](colt/) | 2026 | PMLR, theorem and proof helpers | [Review](previews/colt-review.pdf) · [Final](previews/colt-final.pdf) | [Notes](colt/NOTES.md) · [Compare](comparison/colt.pdf) |
| [CVPR](cvpr/) | 2027 | Review without an ID | [Review](previews/cvpr-review.pdf) · [Final](previews/cvpr-final.pdf) | [Notes](cvpr/NOTES.md) · [Compare](comparison/cvpr.pdf) |
| [ICCV](iccv/) | 2025 | Review with an ID | [Review](previews/iccv-review.pdf) · [Final](previews/iccv-final.pdf) | [Notes](iccv/NOTES.md) · [Compare](comparison/iccv.pdf) |
| [ECCV](eccv/) | 2026 | Cropped LNCS review format | [Review](previews/eccv-review.pdf) · [Final](previews/eccv-final.pdf) | [Notes](eccv/NOTES.md) · [Compare](comparison/eccv.pdf) |
| [KDD](kdd/) | 2027 | Research track, ACM sigconf | [Review](previews/kdd-review.pdf) · [Final](previews/kdd-final.pdf) | [Notes](kdd/NOTES.md) · [Compare](comparison/kdd.pdf) |
| [The Web Conference (WWW)](www/) | 2027 | Research track, ACM sigconf | [Review](previews/www-review.pdf) · [Final](previews/www-final.pdf) | [Notes](www/NOTES.md) · [Compare](comparison/www.pdf) |
| [SIGGRAPH](siggraph/) | 2027 | Technical papers, ACM acmtog | [Review](previews/siggraph-review.pdf) · [Final](previews/siggraph-final.pdf) | [Notes](siggraph/NOTES.md) · [Compare](comparison/siggraph.pdf) |
| [JMLR](jmlr/) | jmlr2e | Named draft by default | [Review](previews/jmlr-review.pdf) · [Final](previews/jmlr-final.pdf) | [Notes](jmlr/NOTES.md) · [Compare](comparison/jmlr.pdf) |
| [RLC / RLJ](rlj/) | 2026.8.11 | Separate cover and contributions | [Review](previews/rlj-review.pdf) · [Final](previews/rlj-final.pdf) | [Notes](rlj/NOTES.md) · [Compare](comparison/rlj.pdf) |
| [TMLR](tmlr/) | TMLR | Journal review and preprint | [Review](previews/tmlr-review.pdf) · [Final](previews/tmlr-final.pdf) | [Notes](tmlr/NOTES.md) · [Compare](comparison/tmlr.pdf) |

Coverage follows the [reference Overview](https://github.com/daskol/typst-templates#overview). Both WWW entries refer to The Web Conference. RLC and RLJ share the journal kit. ACL and [EMNLP](https://2026.emnlp.org/calls/main_conference_papers/) are covered separately by the existing [tracl template](https://typst.app/universe/package/tracl/).

## Fonts and fidelity

For the default setup, install Times New Roman, Arial and Courier New. Several templates use Typst's bundled New Computer Modern or Libertinus Serif. For a portable build with only bundled fonts, add `--input fonts=builtin`. The fallback can change line and page breaks.

The checked-in previews use TeX Live's Linux Libertine and Biolinum for the ACM family, and Latin Modern for JMLR and TMLR. See the venue notes for individual font switches. Publisher identifiers, license notices and editorial data require verification. Math spacing, float positions, last-column balancing, references and PDF metadata may differ from the official output. In particular, the IJCAI and KR previews omit publisher-specific PDF tags.

## Comparison with native LaTeX

The [18 side-by-side PDFs](comparison/README.md) show every page of the same review manuscript. The table reports the previous and current deviations from native LaTeX. The [test sources](comparison/tex/README.md) and the [raw coordinates](comparison/measurements.csv) are included. The measurements apply only to this paper with the indicated fonts.

## Regression checks

With Python 3.10+, [PyMuPDF](https://pypi.org/project/PyMuPDF/) and Typst installed, run the portable suite from the repository root.

```sh
python3 scripts/check.py --builtin
```

The suite builds 36 paper PDFs in `build/`. It rejects compiler warnings and checks page dimensions, title baselines, sample author visibility in the PDF and metadata, key content, off-page text, selected review rulers and the RLJ cover. It rasterizes every page. To rebuild the gallery on a machine with the system fonts and TeX Live, run `python3 scripts/check.py --tex --thumbs --out previews`.

## License

[MIT](LICENSE) for the original code. See [third-party credits](THIRD_PARTY.md) for citation style history and author kit sources. The sample manuscript is fictional and generated for typesetting tests.
