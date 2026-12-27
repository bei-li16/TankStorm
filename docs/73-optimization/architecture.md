# v0.41.1 架构与详细设计章节索引

本次增补已合入原有的[架构设计](../70-architecture-design/TankStorm-Architecture-v0.41.1.pdf)和[详细设计](../71-detailed-design/TankStorm-Detailed-Design-v0.41.1.pdf)。两册共用 [v0.41.1 发布源码](https://github.com/bei-li16/TankStorm/tree/92d41d3d1aa3c326eed96996a5ab63e4f8c0a212)。下表按原增补主题定位，便于从问题追到实现和测试。

| 主题 | 《架构设计》 | 《详细设计》 | 代码或验证入口 |
| --- | --- | --- | --- |
| 双进程启动、握手、端口和超时 | [第 2 章](../70-architecture-design/chapters/02-runtime.tex) | [第 2 章](../71-detailed-design/chapters/02-protocol.tex) | [game.gd](../../native/scripts/game.gd) |
| 令牌、字段替换、目录压缩、丢包恢复 | [第 3 章](../70-architecture-design/chapters/03-modules.tex) | [第 2 章](../71-detailed-design/chapters/02-protocol.tex) | [projection.ts](../../native/rules/projection.ts) |
| 切档、请求重试、战报冻结与复用 | [第 4 章](../70-architecture-design/chapters/04-transactions.tex) | [第 1 章](../71-detailed-design/chapters/01-data-model.tex)、[第 10 章](../71-detailed-design/chapters/10-traces.tex) | [RPC 与存档回归](../../tests/rpc-optimization.test.ts) |
| 订单、加速报价、休整与归队入库 | [第 5 章](../70-architecture-design/chapters/05-time.tex) | [第 3 章](../71-detailed-design/chapters/03-jobs-time.tex)、[第 4 章](../71-detailed-design/chapters/04-economy-industry.tex)、[第 7 章](../71-detailed-design/chapters/07-world-campaign.tex) | [交互场景](../../native/tests/ux41.gd) |
| 清单复用、绘制、贴图预取、地形与音频 | [第 6 章](../70-architecture-design/chapters/06-presentation.tex) | [第 6 章](../71-detailed-design/chapters/06-battle.tex)、[第 8 章](../71-detailed-design/chapters/08-ui-archive.tex) | [导出资源检查](../../native/tests/render41.gd) |
| 文件替换、编码缓存、迁移与恢复 | [第 7 章](../70-architecture-design/chapters/07-storage.tex) | [第 9 章](../71-detailed-design/chapters/09-validation.tex) | [bridge.ts](../../native/rules/bridge.ts) |
| 构建、独立解压和验收 | [第 8 章](../70-architecture-design/chapters/08-delivery.tex)、[第 9 章](../70-architecture-design/chapters/09-evolution.tex) | [第 10 章](../71-detailed-design/chapters/10-traces.tex) | [portable41.py](../../native/tests/portable41.py) |
| 地图标签与小窗口交互 | [第 6 章](../70-architecture-design/chapters/06-presentation.tex) | [第 7 章](../71-detailed-design/chapters/07-world-campaign.tex) | [地图回归](../../native/tests/ux41.gd) |
| 音效退出与混音器释放 | [第 2 章](../70-architecture-design/chapters/02-runtime.tex) | [第 6 章](../71-detailed-design/chapters/06-battle.tex) | [音频退出测试](../../native/tests/audio_exit41.gd) |
| 素材下载、校验与离线恢复 | [第 8 章](../70-architecture-design/chapters/08-delivery.tex) | [第 10 章](../71-detailed-design/chapters/10-traces.tex) | [源码素材恢复](../../native/source_assets.py) |

性能原始统计、规则回归与核验过程分别见[双进程性能](performance.md)、[数值与战斗](balance.md)和[原生宿主与存档](bridge.md)。[发布时的增补原文](https://github.com/bei-li16/TankStorm/blob/v0.41.0/docs/73-optimization/architecture.md)保留在标签中。后续更正请维护两册 LaTeX 正文及[生成工具](../README-design-docs.md)。
