# TankStorm · 坦克风云经典归来

一个面向 **Windows x64** 的原生单机策略游戏项目，重现早期基地建设、四兵种生产和六格编队的游玩体验。当前分支为 **0.42.0 开发版**，使用 Godot 4.6.2 绘制界面与战斗，通过本地 TypeScript 规则进程完成确定性结算和存档。

**开发进度**　稳定版仍为 v0.41.1。开发分支加入按仓容提前返航、随指挥中心等级增加的每日统率书，以及镜像战斗修正。运行 `npm run audit:balance` 可复测全部 896 个关卡、兵种对局、基地供需和远征。详见[平衡性审计与后续计划](docs/74-balance-audit/README.md)。试验中的歼击车倍率仅用于离线对照。

本项目是个人怀旧重制，非官方客户端。图片、图标和音效使用项目自制素材；部分经典玩法参考公开资料，未核实的原版数值和细节明确标记为单机适配。

**Windows x64 免安装版**　[下载 v0.41.1 便携 ZIP](https://github.com/bei-li16/TankStorm/releases/download/v0.41.1/TankStorm-v0.41.1-portable.zip) · [发布说明与校验文件](https://github.com/bei-li16/TankStorm/releases/tag/v0.41.1)。完整解压后双击 `TankStorm.exe`，保留包内所有文件。无需另装 Godot 或 Node.js。GitHub 的 Source code 压缩包仅供查阅源码。

**v0.41.1 稳定性修复**　世界地图等级随窗口缩放，在密集区域悬停图标即可查看等级与坐标。关闭游戏时等待混音器释放音效。开发环境可以按需下载并校验[源码素材](#源码素材与离线构建)，玩家无需额外操作。

**v0.41.0 性能与存档优化**　原生客户端按需刷新页面，分批预取常用地图与战斗图集。采集前可检查预计入库及溢出，归队入口直接筛选收据。大存档的常规轮询仅同步变化字段，重复命令保留原操作前备份。详见[优化与复测](docs/73-optimization/README.md)及[v0.41.1 架构设计与详细设计](docs/README-design-docs.md)。

v0.37—v0.40 的更新汇总见 [v0.40.0 发布说明](docs/69-v040-release.txt)。

**v0.40.0 紧凑作业清单（已包含在 v0.40.0）：** 主基地右侧科研与建设清单压缩空白，每项保留等级、收益或升级目标、工时、完整材料、直接操作与详情入口；工作项原位置显示倒计时与金币加速。滚轮位置和建筑、科研独立记忆保持不变。车辆基础防御通过战斗技术中的反应装甲升级，每级+2%，和纵深防护的比例减伤分开显示。详见 [说明与验证](docs/68-v040-compact-operations.txt)。

**v0.39.0 基础防御与伤害结算（已包含在 v0.40.0）：** 28款车辆自带基础防御，先扣目标组总防御，再计算暴击、克制、光环与比例减伤；连击先减半攻击。反应装甲强化基础防御，纵深防护保留已有减伤收益。未破防显示明确提示；十一项属性表、敌军情报、图书馆与战报同步更新，旧报告不重算。详见 [机制与验证](docs/67-v039-vehicle-defense.txt)。

**v0.38.0 副本导航与敌军情报（已包含在 v0.40.0）：** 主线与核心章节支持独立左右翻页，同一位置切换副本并保留选择。副本、侦察档案与战前部署可查看敌军加成和车系光环；战斗顶部显示双方指挥官先手、连击值与概率。两类副本首通和重复声望均按原产出×5，旧战报不追补。详见 [实现与验证](docs/66-v038-campaign-intel.txt)。截图：[左右翻页](docs/images/campaign-v038.png)、[核心导航](docs/images/core-v038.png)、[敌军加成](docs/images/enemy-attributes-v038.png)、[战斗指挥属性](docs/images/battle-tactics-v038.png)。

**v0.37.0 持续成长与战斗科研（已包含在 v0.40.0）：** 胜利后“下一关”直接开战；三项指挥技能移除120级上限；统率每十级提高带兵增量。战斗科技从4项扩充到10项，命中、闪避、暴击率、暴击额外伤害、抗暴装甲和防御减伤接入实际战斗、属性贡献表、历史快照与图书馆。详见 [机制、兼容与验证](docs/65-v037-combat-growth.txt)。截图：[战斗科研](docs/images/research-v037.png)、[属性贡献](docs/images/attributes-v037.png)、[持续成长](docs/images/skills-v037.png)、[下一关](docs/images/next-stage-v037.png)。

**v0.36.0 基地原地科研：** 主基地右侧「科研中心」原地展开科技清单，支持滚轮浏览、直接研究与金币加速。操作、倒计时刷新、收起重开及详情返回均保留位置；与建筑清单独立记忆，换存档重置。详见 [实现与验证](docs/63-v036-base-research.txt)，[实际界面](docs/images/base-research-v036.png)。

**v0.35.0 科研调度与持续远征：** 科研直接安排后，同一行显示倒计时与金币加速；点击立即完成，后续等待项目自动开工，保留当前列表位置。主线36章576关、核心20章320关；新增敌军兵力和核心守军科技继续增长，难度不封顶，已有关卡和存档不改写。详见 [曲线与验证](docs/62-v035-research-chapters.txt)。

截图：[科研即时加速](docs/images/research-queue-v035.png)、[第36章](docs/images/campaign-v035.png)、[核心第20章](docs/images/core-v035.png)。

**v0.34.0 连续作业与培养：** 资源消耗点击即执行；基地建设清单支持滚轮，升级与加速保留位置。统率提供1/10/100/1000次；统率和声望不设玩法等级上限，120级后军衔、成功率保持不变。详见 [实现与验证](docs/61-v034-operations-command.txt)。

**v0.33.0 统率与矿储：** 核心重复通关声望减半、无统率书，经验和随机核心不变。矿储按地区参考满编运力与基础产量扩充，75级钛矿由1.63M提高到34.71M；旧矿保留剩余比例，在途目标归队后更新。统率提供1/10/100次按钮，全部升级记录倒序分页并可查看逐次结果。详见 [实现与验证](docs/60-v033-command-supply.txt)。

**v0.32.0 基地导航与休整：** 顶栏合并库存、保护线、容量与产率；移除基地底部重复资源板。建筑升级下方显示倒计时与金币加速；科研树、独立车间和工具页面可返回原区域并保留建筑选择。休整改为记忆输入的1—720整数小时，直接结算，带图标浮窗点击任意处关闭。普通主线18章288关、核心9章144关；旧关卡定义与奖励不变。详见 [实现与验证](docs/59-v032-base-rest-chapters.txt)。

截图：[精简基地](docs/images/base-v032.png)、[升级倒计时](docs/images/upgrade-v032.png)、[休整浮窗](docs/images/rest-v032.png)、[第18章](docs/images/campaign-v032.png)、[核心第9章](docs/images/core-v032.png)。

**v0.31.0 指挥官与归队档案：** 先手、二次开火由指挥官技能和科技统一提供，换车和空位不改变它们；出征时保存属性快照。总运力移至战前标题区。休整归队新增独立收据，采集资源只按剩余仓容入库，溢出丢弃。战报按主线、核心、攻矿、突袭和归队分类，支持成功/失败筛选，统一保留400条。左上角与窗口标题显示版本和构建日期。详见 [实现与验证](docs/58-v031-expeditions.txt)。本次公开发布同时包含此前v0.26—v0.30的本地更新。

v0.31 截图：[显眼的出征运力](docs/images/departure-v031.png)、[分类战报](docs/images/archive-v031.png)、[归队入库收据](docs/images/receipt-v031.png)、[满仓溢出](docs/images/overflow-v031.png)、[8小时休整汇总](docs/images/rest-v031.png)。

**v0.30.0 独立车间与战斗反馈：** 制造/改装每单500辆，快捷50/100/500/MAX；各工厂从基地建筑进入独立车间，显示单辆材料与工时、整批工时、等待和预计交付。仓储条标记保护线，普通/暴击数字区分，敌我换手停顿增加50%。经典战役重复胜利不再给金币、书或技能点，声望减半、经验正常。详见 [修改与验证](docs/57-v030-workshops-rewards.txt)。

**v0.29.0 连续部署与规则手册：** 候选车型在部署和切换阵位后保持选中，每次重新计算可分配库存。图书馆全面核对现行机制，从26篇增至39篇，新增科研精确材料/前置表、区域调度、仓储保护、声望军衔、预设与操作说明，并修正声望及省料适用范围。科研钛费在v0.28报价上再提高50%，已付订单不补扣；制造与改装费用不变。详见 [修改与验证](docs/56-v029-formation-library-research.txt)。

v0.30 截图：[独立制造车间](docs/images/workshop-v030.png)、[改装车间](docs/images/refit-v030.png)、[小窗口120%字号](docs/images/workshop-small-v030.png)、[仓储保护线](docs/images/protection-v030.png)、[普通命中](docs/images/hit-normal-v030.png)、[暴击](docs/images/hit-critical-v030.png)、[重复挑战奖励](docs/images/campaign-repeat-v030.png)。

v0.29 截图：[连续部署](docs/images/continuous-deployment-v029.png)、[39篇分类图书馆](docs/images/library-v029.png)、[科研钛矿报价](docs/images/research-cost-v029.png)、[小窗口120%字号](docs/images/formation-small-v029.png)。

**v0.28.0 区域地图与仓储保护：** 基地改为地图热点，进入资源、工业、指挥科研三张新绘制区域地图，点击建筑就地升级或进入车间。主线增加五章至192关；新增订单钛费用提高50%，既有付费订单保持原价。容量条使用可辨识枪灰空槽与边框；仓库保护额度为容量的20%—40%，随等级成长。世界NPC据点按保护额度结算掠夺；当前单机没有真人攻击或自动来袭。详见 [改动与验收](docs/55-v028-districts-campaign-storage.txt)、[主基地](docs/images/base-v028.png)、[资源区](docs/images/resources-v028.png)、[工业区](docs/images/industry-v028.png)。

**v0.27.1 编队加载：** 库存不足时提示逐阵位缺额，自动按当前可用量载入；同型号共享库存、遵守统率上限，原命名预设数量保持不变。补兵后重新加载可恢复原计划。详见 [修改与验证](docs/53-v0271-preset-loading.txt)、[缺额提示](docs/images/preset-shortage-v0271.png)、[实际出战编队](docs/images/preset-loaded-v0271.png)。

**v0.27.0 材料与音效：** 科研新增石油和钛矿成本；四系制造材料按主料与采集工时重分配，提高钛占比。火箭命中改为独立密集爆炸声，新增通用击毁声；奖励不再因余额不足标红，技能点用尽后点击保持当前页面。轻型车与科技前5级不耗钛，旧订单按原价完成/退款。详见 [配方、预算与验收](docs/52-v027-materials-audio.txt)。

本轮截图：[五项研究材料](docs/images/research-v027.png)、[战役奖励颜色](docs/images/rewards-v027.png)、[小窗口技能页面](docs/images/skills-v027.png)。

**v0.26.0 基地区域与统一工位：** 基地分为指挥、资源、工业、科研四区；右栏建设清单可直接升级，调度中心同时提供直接安排与专用页面入口。各厂、科研与维修固定 **1 工作 + 3 等待**，不再随 VIP 增减等待位；旧档已付超额订单保留。战后与车间统一为按队列交付的“批量送修”。战术指挥明示120级上限，新增120级军衔/声望表及温和的攻防加成；新连击使用50%攻击力。详见 [规则、兼容与验收](docs/51-v026-workstations.txt)。

本轮截图：[四区基地](docs/images/base-v026.png)、[资源区](docs/images/resources-v026.png)、[建设直办](docs/images/construction-v026.png)、[维修工作与等待](docs/images/repair-queue-v026.png)、[军衔与声望](docs/images/prestige-v026.png)、[小窗口技能卡](docs/images/skills-small-v026.png)。

**v0.25.2 实玩复核：** 收窄通知条并放入资源栏下方间隙，战报列表沿用结算页的独立成长奖励标识，清除维修完成后的重复红色提示。详见 [v0.24.3 实玩与迭代报告](docs/49-v0252-playtest.txt)，涵盖问题分类、改进依据、实玩数据及验证边界。

**v0.25.1 重新编译发布：** 从当前源码重新构建 Windows 原生程序，统一应用与 EXE 版本号。沿用 v0.25.0 的功能、规则和存档格式；独立输出目录保留旧版程序。[发布说明](docs/48-v0251-release.txt)。

**v0.25.0 维修、结算与侦察体验：** 维修默认只展示当前待修和维修中的车型，历史损失可单独切换。结算同屏展示十项奖励，经验、声望与统率书使用独立标识；无损胜利提示及下一关备战入口更明确。新增六阵位侦察卡，改进弹窗尺寸、编队数值、休整归队记录和地图筛选反馈。战斗数值及存档格式保持兼容。[发布说明与验证](docs/47-v025-release.txt)。

本版截图：[完整结算](docs/images/settlement-v025.png)、[六阵位侦察](docs/images/intel-v025.png)、[当前维修列表](docs/images/repair-v025.png)。

**v0.24.4 重新构建与版本同步：** 修正 Windows 文件属性仍显示旧版本的问题。构建脚本统一从 `package.json` 同步 Godot 应用版本及 EXE 文件/产品版本。沿用 v0.24.3 的玩法、战斗规则与存档格式。[发布说明](docs/46-v0244-release.txt)。

**v0.24.3 战斗提示与回合上限：** 左侧只显示当前攻击方与兵种，VS下方只显示当前大回合/上限。新战斗最多50个大回合，第50回合双方行动和连击完成后仍未分胜负，判先手方失败；回合内歼灭仍正常获胜。旧战报保留40回合上限和原结果。通过508项测试与原生窗口验收。[修改与验证](docs/44-v0243-round-hud.txt)。

**v0.24.2 高位跨射修正：** 自行火炮和火箭车沿炮口方向直线射出，分别以60°和45°斜向下命中。远空段在折叠视野外省略，弹道与拖尾平滑淡出/淡入，不再贴着地面折叠线急转；坦克和歼击车保持原平射。延续0.24.1密集齐射音效和地面弹坑。[调整与验证说明](docs/43-v0242-indirect-fire.txt)。

**v0.24.1 火箭齐射修正：** 一轮六发只播放一次原发射音与一次原连环爆炸音；六枚火箭密集发射，首末着弹间隔由约2.6秒缩短为0.42秒。逐发命中、闪避和空地弹坑保留，坦克/歼击/火炮时序不变。通过33组原生回放场景、96次射击、双方阵营、连击、全闪避、1/2/4倍速、跳过、逐行动、历史快照和弹坑位移验证。[调整与验证说明](docs/42-v0241-rocket-salvo.txt)。


![v0.24.3 当前攻击方与50回合上限](docs/images/battle-hud-v0243.png)

![v0.24 五章核心战线与双核心掉落](docs/images/core-chapters-v024.png)

![v0.24 核心行动首通结算](docs/images/core-settlement-v024.png)

![v0.23 基地七工位实时总览](docs/images/dispatch-base-v023.png)

![v0.23 独立工厂作业及等待顺序](docs/images/dispatch-factory-v023.png)

![v0.23 远征阶段与归队倒计时](docs/images/dispatch-expeditions-v023.png)

![v0.21 七阶60级工业解锁](docs/images/industry-unlocks-v021.png)

![v0.22 坦克逐列选敌图解](docs/images/doctrine-v022.png)

![v0.19 顶部容量条与跨天建设](docs/images/capacity-v019.png)

![v0.19 每批100辆与实际制造时间](docs/images/production-v019.png)

![v0.17 120级成长与科技](docs/images/research-v017.png)

![v0.16 战地图书馆](docs/images/library-v016.png)

![v0.14 七章战役](docs/images/campaign-v014.png)

![v0.14 统率与战术指挥](docs/images/commander-v014.png)

![v0.15 核心行动](docs/images/cores-v015.png)

![v0.15 属性战力一览](docs/images/attributes-v015.png)

此前实机截图：[维修数量](docs/images/repair-v013.png)、[战地档案](docs/images/reports-v013.png)、[成长与荣誉](docs/images/objectives-v013.png)、[休整预览](docs/images/rest-preview-v013.png)。

## 已实现功能

- **基地与作业调度**：四个区域入口取代散布的建筑标签；资源区独立管理五矿场与仓库，工业区集中两厂、改装与维修。右侧七类作业实时显示工位、剩余时间和等待订单。建设清单直接升级；完整调度支持直接制造、改装、维修、研究，以及前往专用页面。Q 打开，Esc 返回，Tab/Enter 导航。

- **v0.21 工业解锁**：四系I—VII阶门槛为 **1 / 6 / 14 / 24 / 36 / 48 / 60级**。两座制造厂各看本厂等级；改装厂与任一制造厂须同时满足目标阶门槛。核心主线门槛36 / 48 / 54 / 60级，旧已通关保留重打。已有车辆和已付订单保留，新订单使用新门槛。

- **v0.22 四系射击**：坦克每列优先前排，前排空则打同列后排，整列空则跳过，共1—3发。只有火箭固定六阵位六发；空位着弹形成随地面后移的弹坑，不计伤害、闪避或击毁。火炮优先正对列存活目标，每人一发；歼击车打该列首个存活目标。整列为空才找最近邻列，同距先较小列号。图解和图书馆同步。
- **维修水晶重算**：按制造材料的基础产出价值折算水晶后取40%，再计材料科技减免；最高阶坦克基础2902、满材料科技1161水晶/辆。普通维修、全部修复、MAX和预览共享报价；已付旧订单不补扣。
- **v0.19 全等级曲线**：重做完整1—120级的产量、仓储、科研收益、建设/科研成本与时间。101—120级升级实际工期控制在12小时—5天范围内，已计科技与VIP；不同设施和科研项目有不同工期。材料节省每级0.5%，最高60%。
- **跨天军备与批量上限**：新制造/改装每批最多500辆，MAX同时考虑材料、核心、原车及批次限制。最高阶100辆约40—63小时，按车型、工厂、科技和VIP变化；保留固定工序与可加速工序。旧档已付款的1000辆等大订单仍按原快照完成。
- **仓储容量条**：顶部五矿产显示存量/容量、满仓/超仓状态；悬停显示精确值与比例。新仓储支持跨天成长，已获得的超仓物资保留。
- **分级世界与运力**：五类矿产和敌军据点覆盖1—120级，驻军兵阶、数量、科技随固定区域增强；采速由矿点等级决定。新资源点应用本版曲线，已在途的旧目标延迟迁移。v0.21按新解锁兵阶参考编队抽样计入维修、补造材料与往返后，净收益约为同期自产4.1—7.9倍，实际受战损与兵力影响。
- **120级成长**：建筑、两座制造工厂、改装厂、全部科研、指挥官经验上限120；统率、声望与三项指挥技能无固定玩法等级上限。各厂效率从1级0%连续提升至120级100%；指挥中心21级起每日补给额外1技能点。
- **大额资源简写**：资源栏、成本、产量、仓储、采集、奖励等使用K/M/G/T；截取两位小数避免夸大余额，悬停或详情可查看完整整数。输入、扣费与存档维持精确值。
- **战地图书馆**：七类40篇机制，分类、关键词搜索、公式与算例、关联条目及功能入口。基地/设置或 F1 打开；独立文章阅读位置，战斗中打开暂停，返回继续。

- **批量送修**：维修与结算页共用1工作+3等待；按空位安排车型订单，预览总材料与时间后扣料，按顺序逐辆交付，只有符合VIP免费时长才即时完成。未排入的车辆保留待修；已付订单不重复扣费或提前交付。
- **属性一览**：单车、当前编队和满编上限三种口径，逐项显示实际属性、来源和战力增量，总分严格相符。
- **v0.24 核心主线**：五章各16关，共80关；外围回收、军械基地、精密防线、钢铁要塞、终极试验场。制造门槛从36级逐步升至120级，守军从V阶过渡到VII阶并增强科技和数量。每关掉落同车系两种核心，首通固定、重复随机；第五章重复VI为24—35、VII为22—33。章节进度、具体门槛、守军科技/战力、全部奖励和补给预算可直接查看。保留旧16关ID、库存和首通领取状态。详见 [曲线与验收](docs/41-v024-core-chapters.txt)。
- **资源一览**：46 项资源，分类/车系/零库存筛选，区分可用、已投入订单、在途和战车各状态。
- **战后结算**：双方有效伤害与承伤、逐阵位损耗、可修复与永久战损、物资和成长奖励；根据本场记录给出调整建议，核心奖励直接显示图标。
- **状态与历史**：生产、改装、维修和归队共享同一库存快照；远征保留实际归队凭据，原始战报和当前运输状态分别展示，旧档缺少凭据时明确标注。
- **基地与经济**：建筑升级、资源产出、仓储、科研、生产、改装及维修，开始前显示计入 VIP 免费时长的预计耗时。
- **树状科研**：经济、工业、后勤、战斗四分支，共 21 项科技；前置等级、科研中心门槛与实际加成。
- **资源重平衡**：重算五资源产出、仓储、采矿和运力；覆盖 28 种战车的整批筹料预算。
- **VIP 自动完成**：建设、科研、整批制造/改装/维修及采集进入免费时长即自动完成；往返行军照常计时。
- **四兵种七阶**：坦克、歼击车、自行火炮、火箭车，共 28 种战车；高阶制造和改装消耗副本核心。
- **战前编队**：战役、副本和世界出征前换车、调整数量与阵位、预览已知敌军；卡片显示实际属性与克制，支持库存筛选、替换对比和六格攻击图解。取消不出战；战后“再次挑战”直接用当前可用编队开战。
- **六格战斗**：横排、单体、纵列、全体攻击与兵种克制；斜向等距战场、中央视野折叠、炮口弹道、击毁动画及随地面后移的残骸。
- **大小回合与连发**：每个大回合双方各存活阵位行动一次；小回合交替开火，少阵位一方等待。连击归属当前小回合，坦克横排逐发、火炮纵列逐发。克制界面明示 +25% 与部分弱势关系 −20%。
- **战力与排布**：同阶四车系白板单车等分，实际分数计入战斗科技和指挥官技能；区分当前编队、库存最大可编和当前成长六格满编上限，支持最大战力与最高兵阶排布。
- **统率培养**：无玩法等级上限且不超过声望等级，书籍19金币一本；用书或金币逐次独立升级，10级后概率下降至0.1%，无保底。批量成功即停，实际次数扣费；经典战役与核心本仅首通可产书。
- **战斗回放**：暂停、1/2/4 倍速、逐次完整攻击、跳过和重播；读取原始快照，不重复结算。战场有阵位、生命、行动者与目标标记，四车系分别具有发射与命中音效。
- **野战指挥台 UI**：统一墨绿、枪灰与黄铜主题；独立弹窗阅读位置、Tab/Enter 导航、音量和 100%/110%/120% 正文缩放。工业、油田、要塞、试验场使用不同地表，八种核心恢复早期发光机械风格，并标注 VI/VII 阶。
- **维修与作业反馈**：维修进入、切换与库存变化时重新校验数量；整批队列进度、满仓提示、休整前预计与结束后实际汇总。
- **战地档案与预设**：日期、类型、损失和核心奖励，类型/胜负筛选，新记录手动刷新以保持点击位置；预设支持加载、重命名、确认覆盖与删除。
- **后期目标**：真实进度驱动的成长计划、四兵种限定精英挑战与低战损荣誉；高阶成本计划计算材料、核心缺额、预计胜场、原车和时间。核心掉落升级为分段随机区间，战斗属性公式不变。
- **世界与休整**：地图按资源、等级、情报筛选；区分下一队计划和已出征队伍，展示采集量、运力、速度、分段时间及实际入库记录；休整后汇总资源与完成项目。
- **单人内容**：36 章 ×16 关经典战役、20 章 ×16 关核心主线、世界侦察与采集、战损修复、指挥官成长和任务奖励。
- **本地存档**：自动保存、新建、切换、复制、重命名、备份恢复、JSON 导入导出与离线进度结算。
- **单机便利功能**：休整推进时间、VIP 建造/远征容量与加速福利、本机 root 模拟充值入口。没有真实支付。

游戏面向离线单人体验，没有真人联机、在线账号或军团系统。发布客户端不使用 HTML、WebView 或 Electron；历史网页原型源码仍保留作参考。

## 从源码运行

### 环境

| 工具     | 要求                                                                   |
| -------- | ---------------------------------------------------------------------- |
| 操作系统 | Windows x64；图形界面需支持 Godot Compatibility 渲染器                 |
| Node.js  | **24.x x64**，原生桥接构建目标为 Node 24，构建时会复制当前 Node 运行时 |
| npm      | 使用 Node.js 随附版本，依赖由 `package-lock.json` 锁定                 |
| Python   | 3.10 或更新版本，用于下载固定版本的 Godot 工具链                       |
| Godot    | 4.6.2 stable Windows x64，按下面的脚本准备                             |

首次安装 npm 依赖、准备源码素材和下载 Godot 时需要网络。依赖和素材就绪后可离线构建。玩家使用便携版无需下载源码素材。

```powershell
git clone https://github.com/bei-li16/TankStorm.git
cd TankStorm
npm ci
npm run assets:restore
python native/bootstrap-godot.py
npm run dev
```

`bootstrap-godot.py` 从 Godot 官方发布下载固定版本编辑器和 Windows 导出模板，保存到忽略目录 `.tools/`。脚本校验编辑器的官方 SHA-512，并由 ZIP 读取器校验解压文件 CRC。

`npm run dev` 会构建本地规则进程、准备开发运行时、导入素材并启动 Godot 窗口。游戏入口为 [native/project.godot](native/project.godot)。

### 构建 Windows 便携版

```powershell
npm run build:native
npm start
```

构建输出位于 `release/TankStorm-v<package.json 中的版本>/`。运行其中的 `TankStorm.exe` 即可游玩，也可使用构建生成的 `start-game.cmd`。

分发时需保留整个输出目录，包括 `runtime/`、`rules/` 和 `licenses/`；不能只复制主 EXE。完整便携目录内置依赖，玩家无需安装 Godot 或 Node.js。存档保存在 Windows 用户目录，不会随构建覆盖。

**Git 跟踪源码、文档、素材清单与 Godot 导入设置。** PNG、WAV、EXE、DLL、PCK、ZIP、引擎缓存和已打包游戏均留在忽略目录或由 Release 分发。

### 源码素材与离线构建

从干净检出开始时，`npm run build:native`、`npm run build`、`npm run dev`、网页开发与构建、`npm test` 及其报告和监听命令会先检查素材。缺少文件时自动下载 [v0.41.0 源码素材 ZIP](https://github.com/bei-li16/TankStorm/releases/download/v0.41.0/TankStorm-v0.41.0-source-assets.zip)，校验包大小、SHA-256、成员清单和待写文件的摘要，按需补齐。已有文件即使修改过也会保留，内容差异会列出提示。直接调用 Godot、Vitest 或专项脚本前，先运行一次 `npm run assets:restore`。

离线环境可以预先保存同一份 ZIP，在工程根目录执行以下命令。第二条仅在本地核对全部 52 份文件，遇到缺失或变更会以非零状态退出。

```powershell
python -B native/source_assets.py --archive "D:\Downloads\TankStorm-v0.41.0-source-assets.zip"
npm run assets:check
```

[校验清单](native/source-assets.json)固定素材所属的版本，代码版本可以独立更新。维护者发布新素材时，先核对导入设置和原始文件，再运行 `python -B native/source_assets.py --pack`。脚本在 `tmp/` 下生成 ZIP 并刷新清单。新包需作为对应版本的 Release 附件提供，Git 中只更新清单和相关源码。

## 开发与验证

v0.26.0：520 项规则测试通过，Windows 导出程序通过本轮隔离验收。新增脚本 `node native/tests/workstations26.mjs` 生成合成存档；然后启动游戏并传入 `-- --smoke --workstations26-only --qa-output=<绝对输出目录>`。覆盖直接施工/制造/科研、维修排队与取消、战后送修、读档、四种窗口及100%/120%字号；详见本轮报告。

```powershell
npm run check         # TypeScript 检查及源码格式检查
npm test              # 确定性规则、成长、存档、队列及原生桥接测试
npm run test:report   # JSON 结果写入 artifacts/（不提交）
node native/tests/pacing120.mjs  # 当前时长矩阵/经济台账/世界战斗抽样，输出至 artifacts/native-v19/
```

准备 Godot 后，可单独验证 GDScript 语法与炮口弹道：

```powershell
& ./.tools/godot/Godot_v4.6.2-stable_win64_console.exe --headless --path native --script res://scripts/game.gd --check-only
& ./.tools/godot/Godot_v4.6.2-stable_win64_console.exe --headless --path native --script res://tests/aim.gd
```

v0.24.0 共499项规则、存档与桥接测试通过，类型与格式检查通过。核心主线覆盖80关解锁、单系双掉落、首通与重复、奖励幂等、80关存档读取和原16关兼容；原有库存、维修、生产、改装、多队列及远征检查保留。另以80关×100种子×2种编队进行16,000场平衡模拟。实际Windows导出程序通过四种分辨率、100%/120%字号和全屏检查，使用隔离存档，详见 [v0.24 核心章节](docs/41-v024-core-chapters.txt)。

核心章节专项及平衡数据：

```powershell
node native/tests/core24.mjs
npm run build:native
& ./release/TankStorm-v0.24.0/TankStorm.exe --log-file "$((Resolve-Path artifacts/native-v24).Path)/godot.log" -- --smoke --core-chapters-only --qa-output="$((Resolve-Path artifacts/native-v24).Path)"
```

调度专项使用隔离副本：

```powershell
node native/tests/dispatch23.mjs
& ./release/TankStorm-v0.23.0/TankStorm.exe --log-file "$((Resolve-Path artifacts/native-v23).Path)/godot.log" -- --smoke --dispatch-only --qa-output="$((Resolve-Path artifacts/native-v23).Path)"
```

```powershell
node native/tests/targeting22.mjs
npm run build:native
& ./release/TankStorm-v0.22.0/TankStorm.exe --log-file "$((Resolve-Path artifacts/native-v22).Path)/godot.log" -- --smoke --tank-targets-only --qa-output="$((Resolve-Path artifacts/native-v22).Path)"
```

评测使用独立存档，旧战报夹具按原事件回放，不访问玩家主存档。[v0.21工厂解锁与旧订单验收](docs/38-v021-factory-unlocks.txt)保留为历史记录，相关规则测试继续通过。

以下为v0.19历史验收记录；完整1—120曲线与兼容测试在本轮继续通过。

本轮专项32张截图、日志与统计记录保留在忽略目录 `artifacts/native-v19/`。Windows原生操作覆盖四种窗口、100%/120%文字缩放与全屏；两厂四批100辆、改装100辆、维修12辆跨96小时结算并读档，归队回放未重复奖励。评测使用独立存档，未操作玩家主存档。尚未进行多日人类完整成长追踪。

原有完整原生流程也已通过 `NATIVE_SMOKE_PASS`；416张回归截图与日志保留在 `artifacts/native-v19-regression/`。

```powershell
npx vitest run --reporter=json --outputFile=artifacts/test-results-v19.json
npm run build:native
node native/tests/pacing120.mjs
& ./release/TankStorm-v0.19.0/TankStorm.exe --log-file "$((Resolve-Path artifacts/native-v19).Path)/godot.log" -- --smoke --pacing-only --qa-output="$((Resolve-Path artifacts/native-v19).Path)"
```

`--pacing-only` 验证当前曲线、容量条、旧大订单及世界归队；原有全流程入口保留，需要对应历史场景的评测夹具。评测程序始终使用隔离的测试存档。

| 命令                                     | 用途                                       |
| ---------------------------------------- | ------------------------------------------ |
| `npm run dev`                            | 运行 Windows 原生开发版                    |
| `npm run build:native` / `npm run build` | 构建 Windows 便携目录                      |
| `npm start` / `npm run preview`          | 启动已构建版本                             |
| `npm run check`                          | 检查类型与格式                             |
| `npm test` / `npm run test:watch`        | 运行测试 / 监听测试                        |
| `npm run dev:web`                        | 运行历史网页原型，不代表当前原生客户端功能 |

## 项目结构

```text
TankStorm/
├─ native/
│  ├─ project.godot          Godot 工程
│  ├─ scripts/game.gd       原生界面、输入、战斗回放与音频调度
│  ├─ rules/bridge.ts       本地规则进程、文件存档与客户端桥接
│  ├─ assets/               图片、音效、图集坐标及素材来源清单
│  ├─ tests/aim.gd          炮口与弹道验证
│  ├─ licenses/             第三方运行时许可
│  ├─ bootstrap-godot.py    固定版本工具链下载脚本
│  └─ build.mjs             原生构建与便携目录生成
├─ src/core/                游戏规则、经济、战斗、队列与存档校验
├─ src/client/              历史网页原型的本地通信代码
├─ src/ui/                  历史网页原型界面
├─ tests/                   自动化测试
├─ design/                  机器可读规则配置
├─ docs/                    研究、需求、设计及版本说明
├─ references/              公开资料来源索引
├─ public/                  历史网页原型源素材
└─ package-lock.json        锁定的 npm 依赖
```

原生客户端只与本机规则进程通信，监听地址为 `127.0.0.1` 的随机端口，并使用会话令牌；不提供公网服务。战斗结算先保存事件，回放消费已保存事件，不重复发奖。

当前工业区为两座制造工厂加一座独立改装厂，第二工厂与改装厂在指挥中心 13 级开放建设。维修车间集中展示待修车辆；正式战损按同型号合计的 80% 向上取整进入待修。[查看维修车间截图](docs/images/repair-v08.png)。

## 存档与操作

存档目录：`%APPDATA%/TankStormClassic/saves`。右上角“存档 / 设置”支持多存档管理及导入导出。换电脑时请导出 JSON 并在新电脑导入；复制游戏目录本身不会复制存档。

- `1–8`：切换主要界面；`F11`：全屏；`Esc`：返回。
- `F5`：保存，包括正在编辑的编队；`空格`：暂停 / 恢复战斗回放。
- 世界地图：滚轮缩放、右键拖动，支持坐标定位。
- 单机 root：顶部 VIP 面板进入，初始配置及使用方法见 [玩家指南](native/PLAYER_GUIDE.txt)。本机密码配置和玩家存档均不提交 Git。

v0.17起等级上限为120，旧存档正常读取；已排队作业保留原费用和时间。含v0.24新增核心关卡的存档需使用v0.24或后续兼容客户端。保留旧通关进度、8种核心库存、维修订单及统率，不追补旧首通奖励。新战斗使用 `classic-combat-v0.37`（新战斗科研、连击50%攻击力、50个大回合，超时先手方负），历史战报保留原事件与结果。车辆仍为七阶，经典战役576关，核心主线320关；旧16关映射到前四章各自前四关，已通关节点继续开放，新插入关卡正常解锁。

## 设计资料

| 文档                                                                   | 内容                                       |
| ---------------------------------------------------------------------- | ------------------------------------------ |
| [v0.24.1 火箭齐射](docs/42-v0241-rocket-salvo.txt) | 整轮音效、420毫秒密集着弹、空地弹坑、连击及旧回放验证 |
| [v0.24 核心章节](docs/41-v024-core-chapters.txt) | 五章80关、难度与双核心产出曲线、16,000场模拟、旧档映射与实机验证 |
| [v0.22 坦克选敌](docs/39-v022-tank-column-targeting.txt) | 每列前排优先、后排补位、空列跳过、1—3次独立开火与历史回放 |
| [v0.23 基地作业调度](docs/40-v023-base-dispatch.txt) | 七工位常驻总览、逐工位展开、等待顺序、独立厂线及远征阶段 |
| [v0.21 工业解锁](docs/38-v021-factory-unlocks.txt) | 四系解锁曲线、60级VII阶、核心主线门槛、旧订单与实机验证 |
| [v0.20 武器与维修](docs/37-v020-weapons-and-repair.txt) | 固定3/6发、按列选敌、地面弹坑、水晶费用与验证 |
| [v0.19 全等级曲线与工业节奏](docs/36-v019-pacing120-and-capacity.txt) | 12小时—5天升级、100辆批次、仓储条与兼容验证 |
| [v0.18 经济与世界调整](docs/35-v018-economy-world-rebalance.txt) | 历史平衡依据与分级世界 |
| [v0.16 战地图书馆](docs/33-v016-field-library.txt) | 七类机制、搜索、公式、独立阅读与实机验收 |
| [v0.15 修复、核心与属性](docs/32-v015-repair-core-campaign-attributes.txt) | 即时维修、16关双掉落、属性贡献与验证 |
| [v0.14 大小回合与成长](docs/31-v014-rounds-power-campaign-command.txt) | 战力公式、112关、统率概率/费用、迁移与验证 |
| [研究证据与来源](docs/01-research-evidence.md)                         | 官方资料、社区记录与证据边界               |
| [产品需求](docs/03-product-requirements.md)                            | 功能范围与验收要求                         |
| [系统设计](docs/04-system-design.md)                                   | 建筑、经济、科技、行军与成长               |
| [战斗设计](docs/05-battle-design.md)                                   | 六格、攻击范围、克制与战损                 |
| [Windows 架构](docs/14-native-windows.md)                              | Godot 客户端、本地规则进程与实现边界       |
| [七阶战车与核心副本](docs/15-arsenal-and-battle-v04.md)                | 车型、解锁及改装                           |
| [VIP 与队列设计](docs/17-v06-VIP-and-fixes.txt)                        | 等级福利、队列与模拟充值                   |
| [v0.9.1 战前编队](docs/22-v091-prebattle-deployment.txt)               | 调整、敌军预览、确认出战、取消与原子结算   |
| [v0.10.0 交替回合](docs/23-v010-turns-and-sequential-fire.txt)         | 逐发射击、先手、二次开火和历史战报兼容     |
| [v0.11.0 后勤与结算](docs/24-v011-depot-and-settlement.txt)            | 直接升级、资源总览、战后明细、八种核心图标 |
| [v0.9 经济与科研](docs/20-v09-economy-research.txt)                    | 资源曲线、免费完成、科技树及兼容规则       |
| [完整数值审计](docs/21-v09-economy-audit.txt)                          | 28 车型筹料/制造/维修、仓储与建设预算      |
| [v0.8 维修与工业区](docs/19-v08-recovery-and-industry.txt)             | 80% 战损、维修车间、两制造一改装与旧档兼容 |
| [v0.7 战斗更新](docs/18-v07-combat-and-presentation.txt)               | 经典攻击核对、残骸、声音与外形             |
| [原版待核实规则](docs/11-open-questions.md)                            | 已知差异和仍待验证的细节                   |
| [规则配置](design/classic-prototype-rules.json)                        | 当前单机参数                               |

部分历史文档指向本地 `artifacts/` 或 `release/` 文件；这些目录有意不入库。仓库内的说明和源素材可直接查阅，运行与构建以本 README 为准。

## 素材与许可

图片使用内置 imagegen 生成，图集和炮口元数据在仓库内。四车系音效由 [native/generate_audio.py](native/generate_audio.py) 确定性合成。普通构建从源码素材包恢复 PNG 和 WAV，无需图像生成服务或 API 密钥。重新生成音效时另需 Python 的 NumPy。

- [美术来源与提示词](native/assets/manifest.json)
- [音效说明与散列](native/assets/audio/manifest.json)
- [MIT License](LICENSE)：沿用本仓库原有许可证。
- [Godot 许可](native/licenses/Godot.txt)、[Node.js 许可](native/licenses/Node.txt)：随本地便携构建保留。

公开参考资料、原游戏名称及其商标仍归各自权利人所有。
