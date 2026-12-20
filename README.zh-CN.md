# 机器学习会议与期刊 Typst 模板

[English](README.md) · [全部首页预览](previews/README.md) · [NeurIPS 2026 示例源码](neurips/main.typ)

共 **15 套会议模板、3 套期刊模板和 1 套幻灯片模板**。每个目录都可以单独复制。所有论文示例使用同一篇原创测试稿，方便比较标题、行号、图表、公式、参考文献和跨页效果。

| NeurIPS 2026 | ICML 2027 | CVPR 2027 |
| :---: | :---: | :---: |
| [![NeurIPS review](previews/neurips.png)](previews/neurips-review.pdf) | [![ICML review](previews/icml.png)](previews/icml-review.pdf) | [![CVPR review](previews/cvpr.png)](previews/cvpr-review.pdf) |

> 这是非官方排版工具。包括 [NeurIPS 2026](https://neurips.cc/Conferences/2026/MainTrackHandbook) 在内的多个会议要求使用官方 LaTeX 文件。请按各会要求准备正式投稿。终稿预览只供检查署名与版面。

## 快速开始

使用 Typst 0.15.1 验证。复制目标会议的完整目录，或把目录里的所有文件一起上传到 Typst 网页版，打开 `main.typ`。也可以在仓库根目录执行以下命令。

```sh
typst compile neurips/main.typ draft.pdf
typst compile --input mode=final neurips/main.typ named.pdf
typst watch neurips/main.typ draft.pdf
```

1. 在 `main.typ` 修改标题、作者、单位、邮箱、摘要、关键词和会议选项。需要稿件编号的会议还要修改 `paper-id`。
2. 用自己的论文替换 `paper.typ` 和 `references.bib`。保留同目录的 `lib.typ` 和引用样式文件。示例无需在线下载 Typst 包。
3. 默认生成审稿稿件，`--input mode=final` 切换到署名预览。JMLR 默认保留姓名，可设 `anonymous: true`。匿名审稿还需手动检查致谢、链接、自引、图片和补充材料。
4. NeurIPS 的简短示例未附检查清单。请按[导入说明](neurips/NOTES.md#required-checklist)把官方 2026 版 `checklist.tex` 放入 `neurips/`，再执行 `typst compile --input checklist=on neurips/main.typ draft.pdf`，逐项填写 16 个答案及理由。RLC/RLJ 的封面贡献说明在 `main.typ` 修改。

## 模板与版本

截至 2026 年 12 月 20 日，ICCV 沿用可核实的 2025 版，KR、COLT 沿用 2026 版。这三场会议的 2027 年主会样式包尚未查到。各行的说明链接给出官方依据、参数和已知差异。

| 模板源码 | 样式依据 | 版面 | PDF | 核对说明 |
| --- | --- | --- | --- | --- |
| [NeurIPS](neurips/) | 2026 | 主赛道及其他赛道 | [审稿](previews/neurips-review.pdf) · [终稿](previews/neurips-final.pdf) | [说明](neurips/NOTES.md) |
| [ICML](icml/) | 2027 | 双栏，作者单位脚注 | [审稿](previews/icml-review.pdf) · [终稿](previews/icml-final.pdf) | [说明](icml/NOTES.md) |
| [ICLR](iclr/) | 2027 | 小型大写，灰色行号 | [审稿](previews/iclr-review.pdf) · [终稿](previews/iclr-final.pdf) | [说明](iclr/NOTES.md) |
| [AAAI](aaai/) | 2027 | AAAI Press 技术赛道 | [审稿](previews/aaai-review.pdf) · [终稿](previews/aaai-final.pdf) | [说明](aaai/NOTES.md) |
| [ICAPS](icaps/) | 2027 | 使用 AAAI-27 样式 | [审稿](previews/icaps-review.pdf) · [终稿](previews/icaps-final.pdf) | [说明](icaps/NOTES.md) |
| [IJCAI](ijcai/) | 2027 | 双栏，可选稿件编号 | [审稿](previews/ijcai-review.pdf) · [终稿](previews/ijcai-final.pdf) | [说明](ijcai/NOTES.md) |
| [AAMAS](aamas/) | 2027 | 研究赛道，IFAAMAS | [审稿](previews/aamas-review.pdf) · [终稿](previews/aamas-final.pdf) | [说明](aamas/NOTES.md) |
| [KR](kr/) | 2026 | 匿名稿在署名区显示研究方向 | [审稿](previews/kr-review.pdf) · [终稿](previews/kr-final.pdf) | [说明](kr/NOTES.md) |
| [COLT](colt/) | 2026 | PMLR，含定理和证明格式 | [审稿](previews/colt-review.pdf) · [终稿](previews/colt-final.pdf) | [说明](colt/NOTES.md) |
| [CVPR](cvpr/) | 2027 | 审稿版不显示稿件编号 | [审稿](previews/cvpr-review.pdf) · [终稿](previews/cvpr-final.pdf) | [说明](cvpr/NOTES.md) |
| [ICCV](iccv/) | 2025 | 审稿版显示稿件编号 | [审稿](previews/iccv-review.pdf) · [终稿](previews/iccv-final.pdf) | [说明](iccv/NOTES.md) |
| [ECCV](eccv/) | 2026 | LNCS，审稿版裁切页面 | [审稿](previews/eccv-review.pdf) · [终稿](previews/eccv-final.pdf) | [说明](eccv/NOTES.md) |
| [KDD](kdd/) | 2027 | 研究赛道，ACM sigconf | [审稿](previews/kdd-review.pdf) · [终稿](previews/kdd-final.pdf) | [说明](kdd/NOTES.md) |
| [The Web Conference (WWW)](www/) | 2027 | 研究赛道，ACM sigconf | [审稿](previews/www-review.pdf) · [终稿](previews/www-final.pdf) | [说明](www/NOTES.md) |
| [SIGGRAPH](siggraph/) | 2027 | 技术论文，ACM acmtog | [审稿](previews/siggraph-review.pdf) · [终稿](previews/siggraph-final.pdf) | [说明](siggraph/NOTES.md) |
| [JMLR](jmlr/) | jmlr2e | 默认保留作者姓名 | [审稿](previews/jmlr-review.pdf) · [终稿](previews/jmlr-final.pdf) | [说明](jmlr/NOTES.md) |
| [RLC / RLJ](rlj/) | 2026.8.11 | 独立封面和贡献说明 | [审稿](previews/rlj-review.pdf) · [终稿](previews/rlj-final.pdf) | [说明](rlj/NOTES.md) |
| [TMLR](tmlr/) | TMLR | 期刊审稿和预印本 | [审稿](previews/tmlr-review.pdf) · [终稿](previews/tmlr-final.pdf) | [说明](tmlr/NOTES.md) |

另有 [Skoltech 幻灯片](skoltech/slides/) 和[六页示例](previews/skoltech.pdf)。

范围按[参考仓库的 Overview](https://github.com/daskol/typst-templates#overview)整理。合并了重复列出的 WWW，RLC 与 RLJ 共用一套。ACL 和 [EMNLP](https://2026.emnlp.org/calls/main_conference_papers/) 可使用已有的 [tracl 模板](https://typst.app/universe/package/tracl/)。

## 字体和复测

默认字体包括 Times New Roman、Arial 和 Courier New，幻灯片使用 Futura。缺少系统字体时，可在编译命令加上 `--input fonts=builtin`，使用 Typst 内置字体。换字体可能改变断行和页数。仓库里的 ACM 系列和 JMLR、TMLR 预览使用了 TeX Live 中对应的字体，重建方法见各目录的说明。

在已安装 Python 3.10 或更高版本、PyMuPDF 和 Typst 的环境中，运行 `python3 scripts/check.py --builtin` 即可生成并复测 37 份 PDF。每份都会检查编译警告、纸张尺寸、文字越界、标题位置和作者显示等项目。双栏末页平衡、公式间距、浮动位置、参考文献和出版元数据仍可能与官方输出不同。IJCAI 和 KR 预览不含出版方的专用 PDF 标记。

项目沿用 [MIT 许可证](LICENSE)。引用样式与幻灯片的来源和许可见[第三方声明](THIRD_PARTY.md)。示例论文由 OpenAI Codex 生成，署名及单位均为虚构。
