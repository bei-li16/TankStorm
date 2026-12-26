"""Sample the instrumented Godot and Node processes, one suite and side at a time."""
import argparse
import json
import os
import subprocess
import tempfile
import time
from pathlib import Path

from paths import workspace
from summary import read_turn


def metrics(proc):
    with proc.oneshot():
        cpu = proc.cpu_times()
        mem = proc.memory_info()
        io = proc.io_counters()
        return [cpu.user + cpu.system, mem.private / 1048576, mem.rss / 1048576,
                io.write_bytes, io.read_bytes]


def sample(side, dest, short):
    import psutil

    marker = side / "mark.json"
    if marker.resolve() != marker:
        raise ValueError(f"Unexpected marker path: {marker}")
    marker.write_text("{}", encoding="utf-8")
    env = {**os.environ, "PROBE_DIR": side.as_posix(), "APPDATA": str(dest),
           "PROBE_SHORT": "yes" if short else "no"}
    args = [side / "TankStorm.exe", "--resolution", "1920x1080", "--position", "50,50",
            "--log-file", dest / "game.log", "--", "--smoke"]
    node = None
    tag = "startup"
    with (dest / "raw.jsonl").open("x", encoding="utf-8") as output:
        start = time.monotonic()
        process = subprocess.Popen(args, env=env, cwd=side)
        try:
            game = psutil.Process(process.pid)
            while process.poll() is None:
                if time.monotonic() - start > (240 if short else 1200):
                    raise TimeoutError(f"Probe timeout at {tag}. See {dest}")
                try:
                    if node is None:
                        node = next((p for p in game.children() if p.name().lower() == "node.exe"), None)
                    # The marker is intentionally overwritten at each phase boundary.
                    tag = json.loads(marker.read_text(encoding="utf-8")).get("tag", tag)
                    if node:
                        row = [round(time.monotonic() - start, 4), tag, metrics(game), metrics(node)]
                        output.write(json.dumps(row) + "\n")
                        output.flush()
                except (psutil.NoSuchProcess, PermissionError, json.JSONDecodeError):
                    pass
                time.sleep(.2)
        finally:
            if process.poll() is None:
                process.terminate()
                process.wait(15)
            if node is not None:
                node.wait(15)
    tag = json.loads(marker.read_text(encoding="utf-8"))["tag"]
    if process.returncode or node is None or tag != "rest":
        raise RuntimeError(f"Probe failed, exit={process.returncode}, last mark={tag}. See {dest}")
    if not short:
        read_turn(dest, os.cpu_count())
    else:
        log = (dest / "game.log").read_text(encoding="utf-8")
        if "ERROR:" in log or '"remaining":0' not in log:
            raise ValueError(f"Short probe failed. See {dest}")


def run(work, label, turns, short, retry):
    side = work / label
    if side.resolve() != side or not (side / "probe.json").is_file():
        raise ValueError(f"Use build.py first: {side}")
    if json.loads((work / "perf41.json").read_text(encoding="utf-8"))["cpus"] != os.cpu_count():
        raise ValueError("Hardware changed since the suite was initialized")
    for turn in turns:
        target = side / ("test" if short else str(turn))
        if target.resolve() != target:
            raise ValueError(f"Unexpected result path: {target}")
        if target.exists() and not retry:
            raise FileExistsError(f"Existing samples: {target}. Use --retry for an explicit rerun.")
        dest = Path(tempfile.mkdtemp(prefix=target.name + "-run-", dir=side))
        print("Running", target, "in", dest, flush=True)
        sample(side, dest, short)
        # Publish only after successful exit and validation. Keep earlier evidence.
        if target.exists():
            archived = dest.with_name(dest.name + "-previous")
            print("Preserving earlier samples in", archived, flush=True)
            target.rename(archived)
        dest.rename(target)
        print("Completed", target, flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("side", choices=["before", "after"])
    parser.add_argument("--suite", default="perf", help="Identifier used by build.py")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--short", action="store_true", help="One quick test, excluded from results")
    group.add_argument("--turns", type=int, nargs="+", choices=[1, 2, 3])
    parser.add_argument("--retry", action="store_true", help="Keep replaced samples as *-previous")
    args = parser.parse_args()
    turns = [1] if args.short else args.turns or [1, 2, 3]
    if len(set(turns)) != len(turns):
        parser.error("Duplicate turn")
    if os.name != "nt":
        parser.error("This probe requires Windows x64.")
    run(workspace(args.suite), args.side, turns, args.short, args.retry)
