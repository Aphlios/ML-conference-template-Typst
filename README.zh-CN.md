# 机器学习会议与期刊 Typst 模板

[English](README.md) · [模板列表](#模板与版本) · [写作指南](AUTHORING.zh-CN.md) · [全部预览](previews/README.md) · [LaTeX 对照](comparison/README.zh-CN.md)

收录 **15 套会议模板和 3 套期刊模板**。复制任一模板目录即可开始写作。

| NeurIPS 2026 | ICML 2027 | CVPR 2027 |
| :---: | :---: | :---: |
| [![NeurIPS review](previews/neurips.png)](previews/neurips-review.pdf) | [![ICML review](previews/icml.png)](previews/icml-review.pdf) | [![CVPR review](previews/cvpr.png)](previews/cvpr-review.pdf) |

> 这些模板均为非官方版本，投稿前请核对会议或期刊要求。[NeurIPS 2026](https://neurips.cc/Conferences/2026/MainTrackHandbook) 要求使用官方 LaTeX 模板。

## 快速开始

1. 复制所需模板的完整目录，或将目录内的所有文件上传到 Typst 网页版。
2. 在 `main.typ` 中填写标题、作者和摘要，在 `paper.typ` 中写正文，在 `references.bib` 中维护参考文献。保留 `main.typ`、`paper.typ` 和 `supplementary.typ` 首行的 `#import "lib.typ": *`，三个文件都可直接使用定理、证明和算法。
3. 在网页版打开 `main.typ`，或在仓库根目录编译。以下用 Typst 0.15.1 生成 [NeurIPS 示例](neurips/main.typ)的审稿版和署名版。

```sh
typst compile neurips/main.typ review.pdf
typst compile --input mode=final neurips/main.typ final.pdf
```

NeurIPS 需另行[添加投稿检查清单](neurips/NOTES.md#required-checklist)。JMLR 默认显示作者姓名。

在 `supplementary.typ` 中写附录或补充材料，按各模板 `main.typ` 中的说明启用。[写作指南](AUTHORING.zh-CN.md#编译其他版本)列出了合并和单独编译的方式。[RLJ](rlj/NOTES.md#appendices) 的示例会从 A 开始，或接续参考文献前已有的附录编号。

## 写作功能

复制模板时请保留 `support/` 和 `amsthmst/`。参见[写作指南](AUTHORING.zh-CN.md)，了解多机构作者、ORCID、双盲致谢、声明、文献字段和其他稿件版本。指南包含 `algorithm`、`listing`、`subfigures`、`subtables` 和 `refs` 的用法。

在仓库根目录运行 `python3 scripts/preflight.py icml --builtin` 可做本地检查。把 `icml` 换成模板目录或自己的 `main.typ` 路径即可。脚本分开报告正文和 PDF 总页数，并检查可能的身份泄漏、缺少的声明和部分 PDF 字段。投稿前还需核对相应赛道和源文件要求。

## 图表与间距

直接用 Typst 的 `#figure` 即可。默认按源码顺序排，当前栏放不下时自然换栏或换页。图注和表题的位置、字号、间距由各模板设置，具体数值见对应的 `NOTES.md`。

```typst
#figure(image("result.pdf", width: 100%), alt: "三轮试验的准确率逐步提升。", caption: [实验结果。]) <result>
#figure(table(columns: 2, [方法], [得分], [A], [92]), caption: [评测得分。])
```

需要浮动时，给该图加 `placement: top`、`bottom` 或 `auto`。双栏通栏图用 `placement: top, scope: "parent"`。单独调整图注距离用 `gap: 4pt`。要调整后续所有图片的图注距离，在正文里写 `#show figure.where(kind: image): set figure(gap: 4pt)`。Typst 决定断行和分页，页数可能与 LaTeX 不同。

模板按各自的行高换算 TeX 间距。`gap` 控制图片与图注文本框之间的距离，从图片下缘量到图注首行基线时，还要算上文字本身的高度。一级标题后可直接写二级标题，连续标题沿用前一个标题的后距，无需手动加 `#v`。

同一篇扩展稿已用 18 套模板分别排版，见[审稿版合集](previews/papers-review.pdf)和[署名版合集](previews/papers-final.pdf)。点击首页目录中的页码，直接查看每篇的首页、定理、三联图、算法或代码清单。运行 `python3 scripts/render_papers.py --tex` 可在 `build/papers/` 重新生成合集和各套单独的 PDF。省略 `--tex` 使用内置字体。

## 定理与证明

各模板随附 [amsthmst](https://github.com/Aphlios/amsthmst) 0.1.0。复制模板时保留 `amsthmst/` 子目录即可，无需另行安装。模板的 `paper` 规则会自动启用排版。在 `paper.typ` 的章节标题后加入以下示例。

```typst
#theorem[Parity][The sum of two even integers is even.] <thm:sum>
#proof[For integers $a$ and $b$, we have
  $ 2a + 2b = 2(a + b). #qedhere $
]
By @thm:sum, adding an even integer preserves evenness.
```

还可直接使用 `lemma`、`proposition`、`corollary`、`definition`、`assumption`、`example`、`remark`、`new-theorem` 和 `qed-square`。正文可写成 `#lemma[正文]` 或 `#lemma[附加标题][正文]`。除 ECCV 外，证明末尾默认带方块。短证明可用 `#proof(breakable: false)[...]` 保持在同一栏或同一页。

| 示例编号方式 | 模板 |
| --- | --- |
| 按节共享 | ICML、AAMAS、KDD、WWW、SIGGRAPH |
| 全文共享，Example 单独编号 | JMLR、COLT |
| 各环境独立编号 | 其余模板 |

这些设置供示例使用。调整样式时，在模板 `lib.typ` 的 `statements` 中调用[公共 API](https://github.com/Aphlios/amsthmst#template-authors)。运行 `python3 scripts/check_theorems.py --builtin` 可检查定理排版。维护者可用 Python 3.11+ 运行 `python3 scripts/sync_amsthmst.py --check /path/to/amsthmst` 核对各模板随附的源码，去掉 `--check` 即可同步。

## 模板与版本

预览和[新版 LaTeX 同稿对照](previews/LaTeX-Typst-18.pdf)使用当前模板。「对照」链接保留了改用原生间距前的同稿排版，供查阅历史测量结果。

| 模板 | 版本 | PDF 预览 | 详情 |
| --- | --- | --- | --- |
| [NeurIPS](neurips/) | 2026 | [审稿](previews/neurips-review.pdf) · [终稿](previews/neurips-final.pdf) | [说明](neurips/NOTES.md) · [对照](comparison/neurips.pdf) |
| [ICML](icml/) | 2027 | [审稿](previews/icml-review.pdf) · [终稿](previews/icml-final.pdf) | [说明](icml/NOTES.md) · [对照](comparison/icml.pdf) |
| [ICLR](iclr/) | 2027 | [审稿](previews/iclr-review.pdf) · [终稿](previews/iclr-final.pdf) | [说明](iclr/NOTES.md) · [对照](comparison/iclr.pdf) |
| [AAAI](aaai/) | 2027 | [审稿](previews/aaai-review.pdf) · [终稿](previews/aaai-final.pdf) | [说明](aaai/NOTES.md) · [对照](comparison/aaai.pdf) |
| [ICAPS](icaps/) | 2027 | [审稿](previews/icaps-review.pdf) · [终稿](previews/icaps-final.pdf) | [说明](icaps/NOTES.md) · [对照](comparison/icaps.pdf) |
| [IJCAI](ijcai/) | 2027 | [审稿](previews/ijcai-review.pdf) · [终稿](previews/ijcai-final.pdf) | [说明](ijcai/NOTES.md) · [对照](comparison/ijcai.pdf) |
| [AAMAS](aamas/) | 2027 | [审稿](previews/aamas-review.pdf) · [终稿](previews/aamas-final.pdf) | [说明](aamas/NOTES.md) · [对照](comparison/aamas.pdf) |
| [KR](kr/) | 2026 | [审稿](previews/kr-review.pdf) · [终稿](previews/kr-final.pdf) | [说明](kr/NOTES.md) · [对照](comparison/kr.pdf) |
| [COLT](colt/) | 2026 | [审稿](previews/colt-review.pdf) · [终稿](previews/colt-final.pdf) | [说明](colt/NOTES.md) · [对照](comparison/colt.pdf) |
| [CVPR](cvpr/) | 2027 | [审稿](previews/cvpr-review.pdf) · [终稿](previews/cvpr-final.pdf) | [说明](cvpr/NOTES.md) · [对照](comparison/cvpr.pdf) |
| [ICCV](iccv/) | 2025 | [审稿](previews/iccv-review.pdf) · [终稿](previews/iccv-final.pdf) | [说明](iccv/NOTES.md) · [对照](comparison/iccv.pdf) |
| [ECCV](eccv/) | 2026 | [审稿](previews/eccv-review.pdf) · [终稿](previews/eccv-final.pdf) | [说明](eccv/NOTES.md) · [对照](comparison/eccv.pdf) |
| [KDD](kdd/) | 2027 | [审稿](previews/kdd-review.pdf) · [终稿](previews/kdd-final.pdf) | [说明](kdd/NOTES.md) · [对照](comparison/kdd.pdf) |
| [The Web Conference (WWW)](www/) | 2027 | [审稿](previews/www-review.pdf) · [终稿](previews/www-final.pdf) | [说明](www/NOTES.md) · [对照](comparison/www.pdf) |
| [SIGGRAPH](siggraph/) | 2027 | [审稿](previews/siggraph-review.pdf) · [终稿](previews/siggraph-final.pdf) | [说明](siggraph/NOTES.md) · [对照](comparison/siggraph.pdf) |
| [JMLR](jmlr/) | jmlr2e | [审稿](previews/jmlr-review.pdf) · [终稿](previews/jmlr-final.pdf) | [说明](jmlr/NOTES.md) · [对照](comparison/jmlr.pdf) |
| [RLC / RLJ](rlj/) | 2026.8.11 | [审稿](previews/rlj-review.pdf) · [终稿](previews/rlj-final.pdf) | [说明](rlj/NOTES.md) · [对照](comparison/rlj.pdf) |
| [TMLR](tmlr/) | TMLR | [审稿](previews/tmlr-review.pdf) · [终稿](previews/tmlr-final.pdf) | [说明](tmlr/NOTES.md) · [对照](comparison/tmlr.pdf) |

<details>
<summary>字体与本地检查</summary>

模板会自动选择可用字体，优先级见各目录的 `NOTES.md`。若 Typst 提示缺少字体，可用 `--font-path` 指定字体目录，或用 `--input fonts=builtin` 仅使用内置字体。

安装 Python 3.10 或更高版本、PyMuPDF 和 Typst 后，运行 `python3 scripts/check.py --builtin` 即可检查全部 36 份 PDF。加上 `--appendices` 可同时测试附录和补充材料。已安装 TeX Live 时，可将 `--builtin` 换成 `--tex` 核对嵌入字体。运行 `python3 scripts/check_layout.py` 可检查图表间距、题注、浮动与分页，加 `--tex` 可在 TeX Live 字体下复测。

运行 `python3 scripts/check_features.py --builtin` 测试写作功能，`python3 scripts/check_modes.py` 测试版本、问卷与报错。运行 `python3 scripts/sync_support.py --check` 核对各模板的公共代码是否与 `shared/` 同步。

</details>

[参考项目](https://github.com/daskol/typst-templates#overview) · [ACL 和 EMNLP 模板](https://typst.app/universe/package/tracl/) · [MIT License](LICENSE)
