# 机器学习会议与期刊 Typst 模板

[English](README.md) · [模板列表](#模板与版本) · [全部预览](previews/README.md) · [LaTeX 对照](comparison/README.zh-CN.md)

收录 **15 套会议模板和 3 套期刊模板**。复制任一模板目录即可开始写作。

| NeurIPS 2026 | ICML 2027 | CVPR 2027 |
| :---: | :---: | :---: |
| [![NeurIPS review](previews/neurips.png)](previews/neurips-review.pdf) | [![ICML review](previews/icml.png)](previews/icml-review.pdf) | [![CVPR review](previews/cvpr.png)](previews/cvpr-review.pdf) |

> 这些模板均为非官方版本，投稿前请核对会议或期刊要求。[NeurIPS 2026](https://neurips.cc/Conferences/2026/MainTrackHandbook) 要求使用官方 LaTeX 模板。

## 快速开始

1. 复制所需模板的完整目录，或将目录内的所有文件上传到 Typst 网页版。
2. 在 `main.typ` 中修改标题、作者和摘要，用自己的正文和参考文献替换 `paper.typ` 和 `references.bib`。
3. 在网页版打开 `main.typ`，或在仓库根目录编译。以下用 Typst 0.15.1 生成 [NeurIPS 示例](neurips/main.typ)的审稿版和署名版。

```sh
typst compile neurips/main.typ review.pdf
typst compile --input mode=final neurips/main.typ final.pdf
```

NeurIPS 需另行[添加投稿检查清单](neurips/NOTES.md#required-checklist)。JMLR 默认显示作者姓名。

在附录前加 `#show: appendix`，再用 `=` 和 `==` 分节，具体位置见各模板的 `main.typ`。[RLJ](rlj/NOTES.md#appendices)、CVPR 和 ICCV 还支持 `#show: supplementary`。

## 模板与版本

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

安装 Python 3.10 或更高版本、PyMuPDF 和 Typst 后，运行 `python3 scripts/check.py --builtin` 即可检查全部 36 份 PDF。加上 `--appendices` 可同时测试附录和补充材料。已安装 TeX Live 时，可将 `--builtin` 换成 `--tex` 核对嵌入字体。

</details>

[参考项目](https://github.com/daskol/typst-templates#overview) · [ACL 和 EMNLP 模板](https://typst.app/universe/package/tracl/) · [MIT License](LICENSE)
