# Windows 双进程性能复测

这套工具为基线和候选版各导出一个带测量探针的 Godot 客户端。每个客户端使用其对应发布包里的规则与 Node 运行时。两个客户端顺序执行同一组操作，最后由 Python 汇总。适用于 0.40.0 和 0.41.0 的接口。

## 准备输入

使用同一台 Windows x64 电脑、同一种电源模式、同一桌面分辨率和缩放。保证窗口能完整显示 1920×1080。测量期间保持桌面会话连接，不主动最小化、拖动窗口或切换焦点。两版不要同时运行。

每版需要两份匹配的只读输入。

- 完整的 `native/` 源码目录，包含原始 PNG、WAV、导入配置、脚本和导出预设。当前开发分支在工程根目录执行 `npm run assets:restore` 和 `npm run assets:check`。对旧版本请准备对应版本的素材。v0.41.0 原标签可将[源码素材 ZIP](https://github.com/bei-li16/TankStorm/releases/download/v0.41.0/TankStorm-v0.41.0-source-assets.zip)直接解压到干净检出的根目录。
- 对应版本解压后的目录，包含 `README.txt`、`rules/bridge.cjs` 和 `runtime/node.exe`。脚本核对说明首行与 `project.godot` 的版本。不要拿候选规则替代基线规则。

在当前工程根目录使用 PowerShell、Node.js 24、Python 3.11 或更高版本。以下命令只需在依赖缺失时执行。下载器使用工程锁定的 Godot 4.6.2。

```powershell
npm ci
python native/bootstrap-godot.py
python -m venv .tools/perf41-venv
.tools/perf41-venv/Scripts/python.exe -m pip install psutil==7.2.2
```

## 导出两个测试副本

按实际位置调整前四个路径。示例将全部测试产物保存在 `artifacts/perf-repeat/`。使用新标签可并存多次实验，同一标签禁止重复构建同一侧。

```powershell
$oldNative = 'G:/TankStorm-baseline/native'
$oldPackage = 'G:/TankStorm-baseline/release/TankStorm-v0.40.0'
$newNative = 'native'
$newPackage = 'release/TankStorm-v0.41.0'
$py = '.tools/perf41-venv/Scripts/python.exe'
$tests = 'native/tests/perf41'
$suite = 'perf-repeat'
& $py -B "$tests/build.py" before --suite $suite --native $oldNative --release $oldPackage
& $py -B "$tests/build.py" after --suite $suite --native $newNative --release $newPackage
```

构建脚本复制源工程，跳过测试目录、规则源码和 Godot 缓存。在副本中改用 `TankStormBench41` 名称并接入 `probe.gd.inc`，通过导入、脚本检查和 Release 导出。探针文件没有独立的 `.gd` 扩展名。原生工程、正式发布目录和启动器均不写入。失败时检查各侧的 `export.log` 和缺失文件提示。如果游戏入口变化导致注入位置不唯一，需要先适配 `instrument()`。

首次构建用当前工程规则和锁定的 esbuild 生成一套两版共用的临时档。种子 41 的满队列档包含七项建设和十五项等待订单。战报档另有 400 条记录。种子 2751 的回放使用双方各六组 VII 阶战车。导入时沿用游戏本身的离线推进，请在同一测试时段完成两版测量。若积压量已变，探针会报 `Bad fixture`，此时需选择新标签并重测两版。

## 执行与复测

先做短测确认导入、场景切换、休整和退出能走通。短测每场预热 1 秒、测量 3 秒，输出在各侧的 `test/`，不进入统计。正式运行每场预热 30 秒、采样 60 秒，每版默认三轮。每轮独立启动，约需 11 分钟。上一条命令成功退出后再运行下一条。

```powershell
& $py -B "$tests/run.py" before --suite $suite --short
& $py -B "$tests/run.py" after --suite $suite --short
& $py -B "$tests/run.py" before --suite $suite
& $py -B "$tests/run.py" after --suite $suite
```

若某轮被外部窗口打断可只重测该轮。样本先写入独立工作目录，通过进程退出、日志、场景和时长校验后才切换为对应轮次目录。原有样本保存在同侧名称以 `-previous` 结尾的目录。若之前没有有效结果，补跑缺失轮次无需 `--retry`。

```powershell
& $py -B "$tests/run.py" before --suite $suite --turns 2 --retry
& $py -B "$tests/run.py" after --suite $suite --turns 2 3
```

## 统计口径

每个轮次目录含 `game.log`、`raw.jsonl` 和隔离的 APPDATA。默认标签为 `perf`。不使用标签时也可用 `--before`、`--after` 分别指定已有采样目录。处理其他电脑的样本时用 `--cpus` 指定采样机逻辑处理器数。先指定临时输出查看结果，省略 `--output` 会更新工程 `docs/73-optimization/performance.md`。

```powershell
& $py -B "$tests/summary.py" --suite $suite --output "artifacts/$suite/report.md"
```

- 按基地、满队列、最小化、世界、战报、1× 和 4× 回放顺序记录。进程样本包含单调时钟秒、场景标签、游戏和 Node 各一组计数。每组依次为累计 CPU 秒、私有 MiB、工作集 MiB、累计写入字节和累计读取字节。进程 I/O 包含通信，无法直接推出物理磁盘写入。
- 每轮 APPDATA 独立。首次与后续启动均列出读标时间和引擎 ready 时间。未清系统文件缓存。切页延迟为发起导航至下一帧绘制完成，另比较 100 次切页前后静置时的私有内存。
- 探针在每个稳态窗口起点核对页面和窗口状态。RPC 记录回调时间及正文大小。显存为 Godot 自报值。CPU 按逻辑处理器数归一，合计峰值从同步私有内存之和选取。报告中保留轮间范围及各项限制。
- 文件夹含客户端副本、原始样本及临时导入档，均为可再生成的测试产物。核验完成后按工程清理规则处理本轮标签对应的目录，保留本目录下测试源码。

## 核对存档写入

生成战报档后，可在工程根目录运行以下命令。可只传一个版本的发布目录。脚本用隔离档和固定时间推进 60 次，再保存编队并重放同一请求。记录每次原子替换后目标文件的大小，包括备份，不含套接字、文件系统元数据或设备缓存。

```powershell
node native/tests/perf41/writes.mjs "artifacts/$suite/archive.json" $oldPackage $newPackage
```
