"""Aggregate the paired release probes. Uses only the Python standard library."""
import argparse
import json
import os
from collections import defaultdict
from pathlib import Path
from statistics import fmean

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / "artifacts/perf"
OUTPUT = ROOT / "docs/73-optimization/performance.md"
SCENES = {
    "base": "基地静置", "jobs": "满队列", "min": "最小化", "world": "世界",
    "reports": "400 条战报", "1x": "战斗 1×", "4x": "战斗 4×",
}
MIB = 1024 ** 2


def scene(rows, event, cpus):
    """One tagged interval, with synchronized samples of [CPU s, private MiB, RSS MiB, writes, reads]."""
    start, end = rows[0], rows[-1]
    seconds = end[0] - start[0]
    gaps = [b[0] - a[0] for a, b in zip(rows, rows[1:])]
    if seconds < 55 or seconds > 65 or min(gaps) <= 0:
        raise ValueError(f"进程采样时长或时间戳异常，采样窗 {seconds:.2f} s")
    result = dict(samples=len(rows), seconds=seconds, gap=max(gaps), frames=event["n"],
                  med=event["med"], p95=event["p95"], gpu=event["gpuMiB"], cycles=event["cycles"])
    for i, key in [(2, "game"), (3, "node")]:
        result[key + "Cpu"] = 100 * (end[i][0] - start[i][0]) / (seconds * cpus)
        result[key + "Writes"] = (end[i][3] - start[i][3]) / 1024
        for field, col in [("Private", 1), ("Working", 2)]:
            values = [r[i][col] for r in rows]
            # Nonuniform polling. Integrate using the midpoint of consecutive measurements.
            result[key + field] = sum(
                dt * (v1 + v2) / 2 for dt, v1, v2 in zip(gaps, values, values[1:])
            ) / seconds
            result[key + field + "Peak"] = max(values)
    for field in ("Cpu", "Private", "Writes"):
        result["total" + field] = result["game" + field] + result["node" + field]
    result["totalPrivatePeak"] = max(game[1] + node[1] for _, _, game, node in rows)
    calls = event["rpc"]
    result["rpcOps"] = {op for op, _, _ in calls}
    times = sorted(t for _, t, _ in calls)
    result["rpcCount"] = len(times)
    result["rpcMiB"] = sum(size for _, _, size in calls) / MIB
    if times:
        result["rpcMed"] = times[len(times) // 2]
        result["rpcP95"] = times[int(len(times) * .95)]
        result["rpcKiB"] = result["rpcMiB"] * 1024 / len(times)
    return result


def read_turn(directory, cpus):
    log = (directory / "game.log").read_text(encoding="utf-8-sig").splitlines()
    marks = {}
    for line in log:
        if line.startswith(("ERROR:", "SCRIPT ERROR:", "Bad fixture")):
            raise ValueError(f"{directory} 日志异常，{line[:160]}")
        if line.startswith("PROBE "):
            mark = json.loads(line[6:])
            if mark["tag"] in marks:
                raise ValueError(f"{directory} 重复记录 {mark['tag']}")
            marks[mark["tag"]] = mark
    rows = defaultdict(list)
    with (directory / "raw.jsonl").open(encoding="utf-8") as samples:
        for line in samples:
            row = json.loads(line)
            rows[row[1]].append(row)
    ready = marks["ready"]
    boot = [r for r in ready["calls"] if r[0] == "boot"]
    if not boot or ready["size"] != "(1920, 1080)":
        raise ValueError(f"{directory} 启动条件不符")
    # ready and warm-base are only a few milliseconds apart, shorter than one poll.
    launch = (rows["ready"] or rows["warm-base"])[0][0]
    switch = marks["post-switch"]
    rest = marks["rest"]
    if rest["remaining"] or "720" not in rest["toast"]:
        raise ValueError(f"{directory} 休整未正常结算，{rest}")
    summary = dict(engine=log[0].split(" - ")[0], gpu=ready["gpu"], ready=ready["t"] / 1000,
                   launch=launch, boot=boot[-1][1], bootKiB=boot[-1][2] / 1024,
                   switchMed=switch["med"], switchP95=switch["p95"], rest=rest["elapsed"],
                   switchSeconds=(switch["t"] - marks["pre-switch"]["t"]) / 1000)
    for marker, key in [("pre-switch", "pre"), ("post-switch", "post")]:
        _, _, game, node = rows[marker][0]
        summary[key + "Game"] = game[1]
        summary[key + "Node"] = node[1]
        summary[key + "Total"] = game[1] + node[1]
    summary["switchDelta"] = summary["postTotal"] - summary["preTotal"]
    for name in SCENES:
        start, stop = marks[name], marks["stop-" + name]
        page = {"jobs": "base", "min": "base", "1x": "battle", "4x": "battle"}.get(name, name)
        warm = start["t"] - marks["warm-" + name]["t"]
        duration = stop["t"] - start["t"]
        if (start["page"] != page or start["mode"] != int(name == "min")
                or start["size"] != ready["size"] or warm < 29900
                or not 59900 <= duration <= 65000 or not rows[name] or stop["n"] <= 0):
            raise ValueError(f"{directory} 场景、时长或进程采样异常，{start}")
        summary[name] = scene(rows[name], stop, cpus)
    return summary


def report(before, after, turns, cpus, dry_run):
    runs = before + after
    if len({(r["engine"], r["gpu"]) for r in runs}) != 1:
        raise ValueError("引擎或显卡型号不同，无法直接比较")
    lines = ["# Windows 双进程性能对照", ""]
    if dry_run:
        lines.extend(["> 自检用同源数据，不作为版本对照。", ""])
    lines += [
        f"{before[0]['engine']}，{before[0]['gpu']}，1920×1080，{cpus} 个逻辑处理器。"
        f"每版 {len(turns)} 次独立启动，按轮次 {'、'.join(map(str, turns))} 对照。"
        "每个场景先预热 30 秒，再记录 60 秒。",
        "",
        "下表给出逐轮测量值的算术平均，方括号内为该版各轮最小值至最大值。"
        "峰值、帧中位数和 P95 也先逐轮计算。变化按未取整的均值计算，负号代表降低。"
        "破折号表示没有样本或分母为零。",
        "",
    ]

    def series(field, name=""):
        def values(group):
            records = (r[name] if name else r for r in group)
            return [obj[field] for obj in records if field in obj]
        return values(before), values(after)

    def fmt(values, digits):
        if not values:
            return "—"
        average = f"{fmean(values):,.{digits}f}"
        bounds = f"{min(values):,.{digits}f}～{max(values):,.{digits}f}"
        return average + " [" + bounds + "]"

    def row(label, field, digits=2, name=""):
        a, b = series(field, name)
        change = "—"
        if a and b and fmean(a) and field != "switchDelta":
            change = f"{100 * (fmean(b) / fmean(a) - 1):+.1f}%"
        lines.append(f"|{label}|{fmt(a, digits)}|{fmt(b, digits)}|{change}|")

    def heading(title, description=""):
        lines.extend(["## " + title, ""])
        if description:
            lines.extend([description, ""])
        lines.extend(["|指标|基线|候选|变化|", "|---|---:|---:|---:|"])

    heading("重点指标")
    row("基地合计 CPU %", "totalCpu", 3, "base")
    row("战报合计私有峰值 MiB", "totalPrivatePeak", 1, "reports")
    row("100 次切页反馈 P95 ms", "switchP95")
    row("启动 ready 秒", "ready", 3)
    for key in ("1x", "4x"):
        row(SCENES[key] + " 帧 P95 ms", "p95", 3, key)
    lines.append("")
    for title, field, name, target in [
        ("基地合计 CPU 下降 30%", "totalCpu", "base", .7),
        ("400 条战报合计私有峰值下降 15%", "totalPrivatePeak", "reports", .85),
        ("切页反馈 P95 不超过 100 ms", "switchP95", "", None),
    ]:
        a, b = series(field, name)
        passed = fmean(b) <= (target * fmean(a) if target else 100)
        lines.append(f"- {title}，按各轮均值{'达到' if passed else '未达到'}建议目标。")
    flags = []
    for title, field, name in [
        ("启动 ready", "ready", ""), ("启动至读标", "launch", ""),
        ("切页 P95", "switchP95", ""), ("休整", "rest", ""),
        *[(SCENES[k] + " 帧 " + f, f, k) for k in ("1x", "4x") for f in ("med", "p95")],
    ]:
        a, b = series(field, name)
        slower = [str(i) for i, x, y in zip(turns, a, b) if y > x * 1.05]
        if slower:
            flags.append(f"{title}（第 {'、'.join(slower)} 轮）")
    lines += ["- 对两种启动计时、切页 P95、休整、两种倍速的帧中位数和帧 P95 逐轮检查，"
              + "比同轮基线慢 5% 以上的记录" + ("有" + "、".join(flags) if flags else "为零")
              + "。切页中位数另见下表。轮间波动和外部负载仍需结合原始样本判断。", ""]

    lines += ["## 启动与连续操作", "",
              "|版 / 轮次|启动至读标秒|ready 秒|boot ms|boot KiB|切页中位 ms|切页 P95 ms|720 小时休整 ms|",
              "|---|---:|---:|---:|---:|---:|---:|---:|"]
    for label, group in [("基线", before), ("候选", after)]:
        for i, r in zip(turns, group):
            lines.append(f"|{label} {i}|{r['launch']:.3f}|{r['ready']:.3f}|{r['boot']:.2f}|"
                         f"{r['bootKiB']:.2f}|{r['switchMed']:.2f}|{r['switchP95']:.2f}|{r['rest']}|")
    lines += ["", "每轮使用独立 APPDATA。第 1 轮为首轮样本，轮号用于配对，重测时实际顺序可能变化。"
              "未清空系统文件缓存，不能将首轮视为严格冷启动。"
              "ready 是 Godot 内部时钟从引擎启动到取得有效状态并完成首帧绘制。"
              "启动至读标按外部创建进程至首次读到 ready 或基地预热标记计，有轮询延迟。", ""]
    heading("切页前后私有内存及操作延迟",
            "回基地静置 3 秒后记录起点。按世界、战报、编队、基地循环 25 次，末次回基地再静置 5 秒。"
            "前后各取相应标记下第一组同步样本。切页从程序发起导航计到下一帧绘制完成，"
            "未测鼠标硬件和屏幕扫描延迟。随后执行 720 小时休整并等待响应，验证等待队列清空。")
    for field, label in [
        ("launch", "启动至读标秒"), ("boot", "boot ms"), ("bootKiB", "boot KiB"),
        ("switchMed", "切页中位 ms"), ("switchP95", "切页 P95 ms"),
        ("switchSeconds", "切页前后标记间隔秒，含静置"),
        ("preGame", "切页前游戏 MiB"), ("postGame", "切页后游戏 MiB"),
        ("preNode", "切页前 Node MiB"), ("postNode", "切页后 Node MiB"),
        ("preTotal", "切页前合计 MiB"), ("postTotal", "切页后合计 MiB"),
        ("switchDelta", "切页后减切页前 MiB"), ("rest", "720 小时休整 ms"),
    ]:
        row(label, field)
    lines.append("")

    for title, fields in [
        ("进程采样与 CPU", [
            ("samples", "进程样本", 1), ("seconds", "首尾秒", 2), ("gap", "最长样本间隔秒", 3),
            ("gameCpu", "游戏 %", 3), ("nodeCpu", "Node %", 3), ("totalCpu", "合计 %", 3)]),
        ("私有内存，MiB", [
            ("gamePrivate", "游戏均值", 1), ("gamePrivatePeak", "游戏峰值", 1),
            ("nodePrivate", "Node 均值", 1), ("nodePrivatePeak", "Node 峰值", 1),
            ("totalPrivate", "合计均值", 1), ("totalPrivatePeak", "同时合计峰值", 1)]),
        ("工作集与引擎显存，MiB", [
            ("gameWorking", "游戏均值", 1), ("gameWorkingPeak", "游戏峰值", 1),
            ("nodeWorking", "Node 均值", 1), ("nodeWorkingPeak", "Node 峰值", 1),
            ("gpu", "引擎显存", 2)]),
        ("帧间隔与回放", [
            ("frames", "帧数", 1), ("med", "中位 ms", 3), ("p95", "P95 ms", 3),
            ("cycles", "回放结束次数", 1)]),
        ("RPC 与 Windows 进程写入", [
            ("rpcCount", "响应次数", 1), ("rpcMed", "中位 ms", 2), ("rpcP95", "P95 ms", 2),
            ("rpcKiB", "单次均值 KiB", 2), ("rpcMiB", "响应合计 MiB", 3),
            ("gameWrites", "游戏写入 KiB", 2), ("nodeWrites", "Node 写入 KiB", 2),
            ("totalWrites", "写入合计 KiB", 2)]),
    ]:
        heading(title)
        for name, label in SCENES.items():
            for field, metric, digits in fields:
                if field != "cycles" or name in ("1x", "4x"):
                    row(label + " · " + metric, field, digits, name)
        lines.append("")
    ops = ["、".join(sorted(set().union(*(r[k]["rpcOps"] for r in group for k in SCENES))))
           or "无" for group in (before, after)]
    lines += [
        "## 测量边界", "",
        "- 使用带探针的 Godot 导出程序与同版规则进程，满负载档种子 41，"
        "七项建设并行，制造、改装、维修和科研共 15 个等待订单。战报档在此基础上含 400 条记录。"
        "两种倍速都播放种子 2751 的同一场六对六混编战报，完成后循环，统计窗未必覆盖完整一场。",
        "- psutil 对 TankStorm.exe 与其子进程 runtime/node.exe 逐次配对采样，循环间休眠约 0.2 秒。"
        "只取同一稳态标签下首尾之间的墙钟差。CPU 按用户与内核时间增量之和除以墙钟差和逻辑处理器数。"
        "内存均值按相邻样本间隔加权，峰值取观测最大值，短时尖峰可能漏采。"
        "合计峰值先在每次采样内加总两进程私有内存，再取最大值。工作集可能含共享页，分开列示。",
        "- 写入量取 Windows 进程 I/O 累计写字节的首尾差，含通信与缓存写入。"
        "未测物理磁盘落盘量。显存为稳态结束时 Godot RenderingServer 自报用量，未测 GPU 使用率或显存峰值。",
        "- 帧间隔取相邻 process_frame 的单调时钟差，最小化时只反映循环间隔。"
        "探针在每个稳态窗口开始时检查页面、分辨率及窗口模式，采样过程中未连续跟踪焦点。",
        f"- 稳态期间收到的 RPC 操作，基线为 {ops[0]}，候选为 {ops[1]}。"
        "RPC 计时从客户端发起到响应回调入口，含排队及调度等待，不含后续 JSON 解析与绘制。"
        "传输量取采样期完成的响应正文，不含请求、协议头及预热阶段已完成的响应。"
        "没有响应的轮次记零次，延迟和单次大小按有样本的轮次统计。"
        "帧、切页和 RPC 的中位数与 P95 均按升序后从零计的 ⌊0.5n⌋ 与 ⌊0.95n⌋ 位置读取。",
    ]
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--suite", help="Use the same identifier as build.py")
    parser.add_argument("--before", type=Path)
    parser.add_argument("--after", type=Path)
    parser.add_argument("--turns", type=int, nargs="+", default=[1, 2, 3])
    parser.add_argument("--cpus", type=int, default=os.cpu_count())
    parser.add_argument("--output", "-o", type=Path, default=OUTPUT)
    args = parser.parse_args()
    base = DATA
    if args.suite:
        from paths import workspace
        if args.before or args.after:
            parser.error("--suite cannot be combined with --before or --after")
        base = workspace(args.suite)
    args.before = args.before or base / "before"
    args.after = args.after or base / "after"
    if not args.cpus or args.cpus < 1 or len(set(args.turns)) != len(args.turns):
        parser.error("请提供测试机逻辑处理器数和互不重复的轮次")
    same = args.before.resolve() == args.after.resolve()
    if (same or args.turns != [1, 2, 3]) and args.output.resolve() == OUTPUT.resolve():
        parser.error("同源自检或部分轮次请用 --output 指定临时文件")
    try:
        baseline = [read_turn(args.before / str(i), args.cpus) for i in args.turns]
        candidate = baseline if same else [read_turn(args.after / str(i), args.cpus) for i in args.turns]
        text = report(baseline, candidate, args.turns, args.cpus, same)
    except (ValueError, OSError, IndexError, KeyError) as exc:
        parser.error(f"请检查日志和采样是否完整，{exc}")
    args.output.parent.mkdir(exist_ok=True, parents=True)
    args.output.write_text(text, encoding="utf-8")
    print(args.output)


if __name__ == "__main__":
    main()
