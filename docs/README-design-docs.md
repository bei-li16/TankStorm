# 坦克风云 v0.41.1 架构与详细设计

两册以 [v0.41.1 应用提交 92d41d3](https://github.com/bei-li16/TankStorm/tree/92d41d3d1aa3c326eed96996a5ab63e4f8c0a212) 为基线，编制日期为 2026-12-27。地图等级与点选、音频释放、素材并发恢复和导出均已并入原章节。可从[主题索引](73-optimization/architecture.md)追溯正文与代码位置。

| 文档 | 页数（含封面、目录） | 查阅重点 | LaTeX 入口 |
| --- | ---: | --- | --- |
| [架构设计 PDF](70-architecture-design/TankStorm-Architecture-v0.41.1.pdf) | 20 | 运行进程、模块边界、命令事务、统一时钟、绘制与资源、存档恢复、交付和演进 | [main.tex](70-architecture-design/main.tex) |
| [详细设计 PDF](71-detailed-design/TankStorm-Detailed-Design-v0.41.1.pdf) | 44 | 字段和协议、订单和经济、科研与统率、战斗结算、远征与副本、交互与档案、兼容校验、场景追踪和规则表 | [main.tex](71-detailed-design/main.tex) |

[源码清单](70-architecture-design/generated/baseline.json)记录了 217 个文件的摘要及本次 44 个测试文件、916 项测试的结果。[规则附表](71-detailed-design/generated/rules-tables.tex)从实际模块导出，覆盖 28 款车型、27 项科技、主线 36 章 576 关、核心 20 章 320 关和 11 档 VIP。源码清单另核对了 40 篇图书馆条目。页数、文件摘要和版面检查结果见[验收记录](design-docs-verification.txt)。

[性能数据](73-optimization/performance.md)保留 v0.41.0 发布时与 v0.40.0 的实测对比，比较基准为 [f7e22ed](https://github.com/bei-li16/TankStorm/commit/f7e22ed6cff57f8b595a4aa8116161364238ce33)。旧版文档可从 [v0.41.0 Release](https://github.com/bei-li16/TankStorm/releases/tag/v0.41.0) 或[历史提交](https://github.com/bei-li16/TankStorm/tree/a7af9b6c4e1b8c94a6087a99ae9b1643ca8fc704/docs)查阅。

## 使用已有附表编译

在 Windows 上使用 PowerShell 7 和 XeLaTeX。本次使用 MiKTeX，需安装 ctex、fontspec、TikZ、longtable、tabularx、hyperref 等宏包及 SimSun、Microsoft YaHei、KaiTi、Times New Roman、Segoe UI、Consolas 字体。两册共用[排版设置](latex-tools/design-layout.tex)与[版本宏](70-architecture-design/generated/edition.tex)。请保留目录结构，从工程根目录运行下列命令。

```powershell
pwsh -NoProfile -File docs/latex-tools/build-design-docs.ps1
```

[编译脚本](latex-tools/build-design-docs.ps1)先检查版本宏和清单中文件的 SHA-256。摘要按 UTF-8 读取并将 CRLF 统一为 LF。每册至少编译三遍，最多五遍，比较辅助文件并检测引用、缺字和溢出。两册都通过后才将 PDF 写入各自目录。默认清理本次构建目录，调试时可加 `-KeepIntermediate` 并按输出路径检查日志。

## 更新源码基线和附表

仅修改正文时可直接复编。更换软件版本时，先在[采集脚本](latex-tools/collect-evidence.mjs)中更新 `commit` 与 `documentDate`，核对版本、模块范围、定位符和正文，再从对应版本的工作树执行下列命令。本次使用 Node.js 24。测试入口会通过 Python 3.10 或更高版本恢复缺失素材，离线环境可按[素材说明](../README.md#源码素材与离线构建)先从本地压缩包恢复。

```powershell
npm ci --no-fund --no-audit
New-Item -ItemType Directory -Path tmp/design-docs -Force
npm test -- --maxWorkers=1 --reporter=json --outputFile=tmp/design-docs/tests.json
node docs/latex-tools/collect-evidence.mjs
pwsh -NoProfile -File docs/latex-tools/build-design-docs.ps1
```

采集脚本核对目标提交、工作树和测试结果，重新生成源码清单、版本宏、[源码定位表](70-architecture-design/generated/source-map.tex)与规则附表。正文、测量条件和示例仍需人工复核。文档提交与它描述的软件提交可以不同。

## 版面与链接复核

在安装了 `pypdf`、`pdfplumber`、`pypdfium2` 和 `Pillow` 的 Python 环境执行[检查脚本](latex-tools/inspect-design-docs.py)。

```powershell
python -X utf8 -B docs/latex-tools/inspect-design-docs.py tmp/design-docs/visual
```

检查 `inspection.json` 中的页数、书签、目录跳转、文本与边界，再逐页查看 PNG 缩略图，放大查看流程图、公式、长字段和跨页表。变更排版后重新检查受影响的页面并更新验收记录。完成后清理本次生成的编译目录、测试 JSON、临时导出包和渲染图片，保留两册 PDF、LaTeX 源文件及 `generated/` 内的基线与附表。
