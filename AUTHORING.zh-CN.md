# 论文写作与本地检查

[English](AUTHORING.md) · [模板列表](README.zh-CN.md#模板与版本) · [长文审稿版](previews/papers-review.pdf) · [长文署名版](previews/papers-final.pdf)

复制任意一套模板的**完整目录**，保留 `support/`、`amsthmst/` 和 CSL 文件。`main.typ` 管理版本、作者和论文结构，`paper.typ` 放正文。保留 `main.typ`、`paper.typ`、`supplementary.typ` 首行的 `#import "lib.typ": *`，即可在各文件中直接使用模板函数。用 `#include` 引入同目录的新章节时，在新文件中也加上这一行。每份文档只需应用一次 `paper.with`。长文合集的首页可直接跳到各模板的算法、代码和三联图。

## 作者与机构

在现有 `paper.with` 里替换作者和机构。下面是可单独编译的 ICML 示例。已有稿件请保留原来的 `review` 变量和会场专用参数。

```typst
#import "lib.typ": *

#show: paper.with(
  title: [Counting repeated patches],
  affiliations: (
    uni: "Example University",
    lab: (institution: "Example Lab", city: "Lima", country: "Peru"),
  ),
  authors: (
    (name: "Mira Chen", affiliations: ("uni", "lab"), equal: true,
     corresponding: true, email: "mira@example.org"),
    (name: "Sam Rivera", affiliations: ("lab",), equal: true,
     note: [Work completed during a visit to Example Lab.]),
  ),
  review: true,
)

= Introduction
How much attention goes to a repeated patch?
```

- 原有的 `affiliation: "Example University"` 仍然可用。多个作者可以复用同一机构键。地址还可写 `department`、`state`。使用键表时，`affiliations` 中拼错的键会报错。
- 用 `equal: true` 标注共同贡献，用 `corresponding: true` 标注通讯作者。相同的 `note` 合并显示。`orcid` 接受带连字符的标识符或完整的 `https://orcid.org/` 地址。AAAI 和 ICAPS 用纯文本显示标识符。
- ICML 支持 `corresponding: (0, 1)` 这样的零起始索引，也可以在作者记录中逐个标记。默认取第一个作者，`corresponding: none` 隐藏联系行。
- KDD、WWW、SIGGRAPH 的 `concepts` 支持普通内容或 `((area: [Computing methodologies], topic: [Neural networks], weight: 500),)`。同一领域排在一起。权重大于 499 用粗体，300 至 499 用斜体。DOI、ISBN、卷期和版权信息按各模板的 `NOTES.md` 填写，只在相应的署名终稿中显示。

## 伪代码与代码清单

把下例放在 `paper.typ`。算法和代码清单分开计数，每段的行号独立。`listing` 和直接使用 `figure(raw(...))` 的清单共享编号。

```typst
#algorithm(caption: [First count to reach half], line-numbers: true)[
  #input[Positive integer weights $a$ and $b$]
  #step[$m <- 1$]
  #while-loop[$m a < b$][#step[$m <- m + 1$]]
  #return-value[$m$]
] <count>

#listing("def count(a, b):\n    return (b + a - 1) // a",
  lang: "python", line-numbers: true, caption: [Integer division.]) <code>

Compare @count with @code.
```

还可直接使用 `output`、`for-loop`、`if-else`、`repeat-until` 和 `comment`。例如 `#if-else([$a > b$], [#step[Use $a$]], otherwise: [#step[Use $b$]])`。行尾注释用 `#step(comment: [Initialize])[$m <- 1$]`。`algo.state` 是 `step` 的别名。清单可用 `start: 40` 指定起始行。长代码要按栏宽断行，超长算法可以拆成多个有标题的步骤。

## 子图、子表和引用

```typst
#subfigures(
  subfigure(label: <bar:a>, caption: [Original], alt: "A bar at 40 percent.")[
    #rect(width: 40%, height: 8pt, fill: teal)
  ],
  subfigure(label: <bar:b>, caption: [Repeated], alt: "A bar at 57 percent.")[
    #rect(width: 57%, height: 8pt, fill: teal)
  ],
  caption: [Group share of attention.],
) <bars>

Compare #refs(<bar:a>, <bar:b>) in @bars.
```

子图可单独用 `@bar:a` 引用。子表使用 `subtables` 和 `subtable`，表格放在子表内容里。`columns: (1fr, 1fr)` 指定两列。`refs` 默认合并连续三个及以上的同类编号，`compress: false` 可关闭。`style: "short"` 和 `style: "long"` 分别指定缩写和全称。普通引用仍用 `@标签`。

这些组件都沿用 Typst 的 `figure` 排版。默认跟随正文，显式设置 `placement: top`、`bottom` 或 `auto` 才会浮动。双栏通栏用 `placement: top, scope: "parent"`。外层 `alt` 描述整组图。如果省略它且每幅子图都有描述，模板会合并各面板的描述。

## 匿名、声明和文献

请在主文件中按会场要求安排致谢、作者贡献、经费和各类声明。下面的署名内容只作示例，按需要选用。

```typst
#named-only[Project contact: mira\@example.org.]
#acknowledgments[We thank the lab for access to its computers.]
#funding[Example University funded the visit.]
#author-contributions[M. Chen ran the analysis. S. Rivera checked the results.]
```

双盲模式会隐藏上面的内容。NeurIPS 投稿模式还会隐藏具名赛道的致谢。JMLR 默认署名，双盲时需设置 `anonymous: true`。这些函数无法识别任意正文、文件名、图中像素、外链目标或手写的作者信息。

`ai-disclosure`、`impact`、`ethics`、`reproducibility` 生成不编号的声明标题，匿名时仍保留。请替换示例里的实际文字，按各会场要求决定是否使用。作者需自行核实每项陈述。

主文件使用 `#bibliography(bib-data(read("references.bib")), style: bib-style)`。`bib-data` 处理常见的旧式 `howpublished` 链接、带 arXiv 来源的 `eprint` 和软件或数据集版本。已有的 `url` 优先。尽量每条记录另起一行，使用标准 BibTeX 字段。复杂宏请先展开。原生 `#bibliography("references.bib", style: bib-style)` 仍可使用，会跳过字段整理。引用和文献排序由 Typst 和会场 CSL 处理，标点与 BibTeX 仍可能有差异。

## 编译其他版本

所有模板默认使用 `mode=review`，`mode=final` 生成署名校样。命令行通过 `--input` 传参，网页版也可直接改 `main.typ` 的 `mode` 默认值。

| 模板 | 其他入口 |
| --- | --- |
| ICML、JMLR、NeurIPS、TMLR | `mode=preprint`。ICML 可设 `preprint-date`，JMLR 另支持 `bib=short` |
| RLC / RLJ | `mode=preprint` 跳过封面，保留作者信息。每页显示 `running-title` 页眉和居中页码，正文从第 1 页开始。 |
| AAAI、ICAPS | `mode=preprint` 或 `mode=draft` 生成无版权栏的署名稿 |
| CVPR、ICCV | `mode=rebuttal` 读取 `response.typ`，`page-numbers=on` 可显示页码 |
| AAAI、ICAPS、AAMAS、IJCAI、KR | 在 `supplementary.typ` 中写内容。`mode=supplement` 仍通过 `supplement.typ` 应用附录规则并生成独立匿名稿 |
| CVPR、ICCV、RLJ | 在参考文献后同时取消 `#show: supplementary` 和 `#include "supplementary.typ"` 的注释，生成合并校样 |
| SIGGRAPH | 在 `supplementary.typ` 中填写投稿编号并单独编译该文件 |
| COLT、ECCV、ICLR、ICML、JMLR、KDD、NeurIPS、TMLR、WWW | 在 `main.typ` 标出的位置同时取消 `#show: appendix` 和 `#include "supplementary.typ"` 的注释 |
| KDD、WWW、IJCAI | 具名审稿赛道可在 `paper.with` 中设 `anonymous: false` 并保留审稿行号 |

RLJ 的 `supplementary.typ` 从 A 开始，若参考文献前已有附录 A 和 B，则从 C 继续。CVPR 和 ICCV 沿用参考文献前的章节编号。AAAI 和 ICAPS 默认不显示章节号。

单独生成的答辩和补充稿有自己的计数器和文献表。用这些入口时不能直接引用另一份文档中的标签。

### 投稿问卷

- **NeurIPS** 按[会场说明](neurips/NOTES.md#required-checklist)放好官方 `checklist.tex`。在 `main.typ` 末尾填入 16 组答案和理由，先用 `--input checklist=on` 检查版面，再改用 `--input checklist=strict`。
- **AAAI、ICAPS** 把原始 `ReproducibilityChecklist.tex` 放到该模板的 `checklist.typ` 旁。在 Typst 文件中填入 `"1.1": "yes"` 或 `"1.1": ("partial", [See Section 2.])`。在该目录中运行 `typst compile --input checklist=strict checklist.typ answers.pdf`。检查器按源文件限定选项，并根据 2.1、3.1、4.1 判断后续问题是否适用。ICAPS 的这份问卷为可选项。

问卷按文本读取，不执行 TeX，不代答。仓库不附带官方问卷。若会场要求在官方原件上作答，请将答案填回指定位置。

## 本地投稿检查

在仓库根目录运行下列命令。检查脚本需要 Python、PyMuPDF 和 Typst，位置参数可传模板目录或自己的 `main.typ` 路径。示例检查会提示样稿文字，`--strict` 遇到警告也会返回非零退出码。

```sh
typst compile --input mode=preprint icml/main.typ preprint.pdf
typst compile --input mode=rebuttal cvpr/main.typ response.pdf
typst compile --input mode=supplement aaai/main.typ appendix.pdf
python3 scripts/preflight.py icml --builtin
python3 scripts/preflight.py cvpr --mode rebuttal --json
python3 scripts/preflight.py www --short --max-total 4 --strict
```

- 把 `#end-main()` 放在最后一段计入正文页限的内容之后，按会场规定安排附录。脚本会分别报告正文页数和 PDF 总页数。RLJ 封面只计入总页数。缺少标记或标记重复时，脚本不会猜测正文页数。
- `--max-pages` 和 `--max-total` 覆盖默认页限。`--short` 适用于 WWW、KR 和 ICAPS。`--position` 适用于 ICML 立场论文。`--ai-used` 启用 IJCAI 的 AI 声明检查。`--input` 可以重复传入其他 Typst 参数。检查时请用与交稿时相同的字体和输入。
- 结果包含潜在身份泄漏、样稿占位、缺少图像描述、声明顺序以及部分 PDF 字段检查。退出码 0 表示没有阻断项，1 表示检查有误或严格模式存在警告，2 表示参数或编译失败。
- 脚本无法证明稿件符合投稿资格。IJCAI 和 KR 要求的 `/TemplateVersion` 不由这些模板生成，检查会报错。AAAI 格式的终稿也会提示使用官方工具包。若会场规定必须提交 LaTeX 或指定源文件，请按官方要求完成投稿。

维护公共代码时，修改 `shared/` 后运行 `python3 scripts/sync_support.py`。用 `--check` 检查副本。`python3 scripts/check_features.py --builtin` 和 `python3 scripts/check_modes.py` 分别测试写作功能、版本以及预期报错。
