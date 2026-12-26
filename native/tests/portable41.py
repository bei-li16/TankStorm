"""Build and verify the Windows portable package. Run from the project root.

Requires a native build and node native/tests/defense39.mjs. All sessions and
unpacked files are isolated under artifacts. This script never reads user saves.
"""
from contextlib import contextmanager
from hashlib import sha256
from pathlib import Path
from statistics import median
from tempfile import mkdtemp
from urllib.request import build_opener, ProxyHandler, Request
from zipfile import ZipFile, ZIP_DEFLATED
import argparse
import json
import os
import secrets
import subprocess as sp
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
VERSION = json.loads((ROOT / "package.json").read_text(encoding="utf8"))["version"]
NAME = "TankStorm-v" + VERSION
BUILD = ROOT / "release" / NAME
PACKAGE = BUILD.with_name(NAME + "-portable.zip")
CHECKSUM = PACKAGE.with_suffix(".zip.sha256")
FILES = sorted(["TankStorm.exe", "README.txt", "runtime/node.exe", "rules/bridge.cjs",
                "licenses/Node.txt", "licenses/Godot.txt"])


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def digest(path):
    h = sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()


def package(create):
    files = sorted(p.relative_to(BUILD).as_posix() for p in BUILD.rglob("*") if p.is_file())
    require(files == FILES, f"Unexpected distribution contents {files}")
    guide = (BUILD / "README.txt").read_text(encoding="utf8")
    require(guide == (ROOT / "native/PLAYER_GUIDE.txt").read_text(encoding="utf8")
            and VERSION in guide.splitlines()[0], "Guide version mismatch")
    require(NAME in (ROOT / "start-game.cmd").read_text(), "Stale launcher")
    if create:
        # Never overwrite a previously verified archive.
        require(not PACKAGE.exists() and not CHECKSUM.exists(), "Package already exists")
        with ZipFile(PACKAGE, "x", compression=ZIP_DEFLATED, compresslevel=9) as archive:
            for name in FILES:
                archive.write(BUILD / name, NAME + "/" + name)
        with CHECKSUM.open("x", encoding="ascii", newline="\n") as output:
            output.write(f"{digest(PACKAGE)}  {PACKAGE.name}\n")
    checksum = CHECKSUM.read_text(encoding="ascii").strip()
    require(checksum == f"{digest(PACKAGE)}  {PACKAGE.name}", "Invalid checksum")
    parent = ROOT / "artifacts"
    parent.mkdir(exist_ok=True)
    test = Path(mkdtemp(prefix="portable-", dir=parent))
    with ZipFile(PACKAGE) as archive:
        require(sorted(archive.namelist()) == [NAME + "/" + n for n in FILES], "ZIP file list")
        require(all(info.file_size == (BUILD / Path(info.filename).relative_to(NAME)).stat().st_size
                    for info in archive.infolist()), "ZIP size mismatch")
        archive.extractall(test)
    for name in FILES:
        require(digest(test / NAME / name) == digest(BUILD / name), f"Unpacked mismatch {name}")
    print(test, checksum, flush=True)
    print("zip bytes", PACKAGE.stat().st_size, "unpacked", sum((BUILD / n).stat().st_size for n in FILES))
    return test


@contextmanager
def service(test):
    # A disposable parent exits at the end of the session. The shipped service
    # observes its normal parent-exit condition and flushes without a forced kill.
    parent = sp.Popen([sys.executable, "-c", "input()"], stdin=sp.PIPE)
    folder = test / NAME
    saves = test / "app/TankStormClassic/saves"
    saves.mkdir(parents=True, exist_ok=True)
    token = secrets.token_hex(24)
    ready = saves / "ready-test.json"
    opener = build_opener(ProxyHandler({}))
    proc = sp.Popen([folder / "runtime/node.exe", folder / "rules/bridge.cjs", "--serve",
                     saves, ready, token, str(parent.pid)], cwd=folder)
    try:
        for _ in range(600):
            if ready.exists() or proc.poll() is not None:
                break
            time.sleep(.05)
        data = json.loads(ready.read_text(encoding="utf8"))
        require(data.get("pid") == proc.pid, "Rule service failed to initialize")

        def rpc(op, **payload):
            body = json.dumps({"op": op, **payload}).encode()
            request = Request(f"http://127.0.0.1:{data['port']}/rpc", data=body,
                              headers={"Authorization": "Bearer " + token,
                                       "Content-Type": "application/json"})
            with opener.open(request, timeout=60) as response:
                result = json.load(response)
            require(result["ok"], f"Failed {op}")
            return result

        yield rpc
    finally:
        parent.communicate(input=b"\n", timeout=5)
        require(proc.wait(timeout=20) == 0 and not (saves / "session.lock").exists()
                and not ready.exists(), "Service did not close cleanly")


def restart_game(test, index, saved_id, count):
    app = test / "app"
    folder = test / NAME
    log = test / f"launch-{index}.log"
    saves = app / "TankStormClassic/saves"
    primary = saves / (saved_id + ".json")
    revision = json.loads(primary.read_text(encoding="utf8"))["revision"]
    sp.run([folder / "TankStorm.exe", "--resolution", "1280x720", "--quit-after", "480",
            "--log-file", log], env={**os.environ, "APPDATA": str(app)}, cwd=folder,
           check=True, timeout=90)
    for _ in range(200):
        if not (saves / "session.lock").exists():
            break
        time.sleep(.1)
    require(not (saves / "session.lock").exists() and not list(saves.glob("ready-*.json")),
            "Game left a lock or child process")
    text = log.read_text(encoding="utf8")
    require("Godot Engine" in text and "ERROR:" not in text and "WARNING:" not in text, text[-700:])
    actual = json.loads(primary.read_text(encoding="utf8"))
    require(actual["revision"] > revision and len(actual["reports"]) == count
            and actual["id"] == saved_id, "Game did not reload the selected profile")
    print("native restart", index, "reports", count, "revision", revision, actual["revision"], flush=True)


def check(test):
    fixture = (ROOT / "artifacts/native-v39/legacy-save.json").read_text(encoding="utf8")
    old = json.loads(fixture)["state"]["reports"][0]
    require(old["ruleset"] == "classic-combat-v0.31", "Unexpected legacy fixture")
    with service(test) as rpc:
        rpc("boot", compactEnemies=True)
        saved = rpc("import", text=fixture)["state"]
        saved_id = saved["id"]
        require(saved["reports"][0]["id"] == old["id"], "Missing old report")
    restart_game(test, 1, saved_id, 1)
    times = []
    with service(test) as rpc:
        state = rpc("boot", compactEnemies=True)["state"]
        require(state["id"] == saved_id and state["tech"]["defense"] == 0, "Legacy conversion")
        for stage in range(100):
            action = dict(id=f"consecutive-{stage}", command=dict(type="battle", stage=stage))
            start = time.perf_counter()
            battle = rpc("command", **action)
            times.append((time.perf_counter() - start) * 1000)
            require(battle["report"]["winner"] == 0 and stage in battle["state"]["cleared"]
                    and len(battle["state"]["reports"]) == stage + 2, f"Stage {stage}")
            if stage in (0, 49, 99):
                replay = rpc("command", **action)
                require(replay["state"] == battle["state"] and replay["report"] == battle["report"],
                        f"Duplicate settlement at {stage}")
        rpc("save")
        saved = json.loads(rpc("export")["text"])["state"]
        require(saved["reports"][-1] == old, "Legacy report changed")
    restart_game(test, 2, saved_id, 101)
    with service(test) as rpc:
        state = rpc("boot", compactEnemies=True)["state"]
        reread = json.loads(rpc("export")["text"])["state"]
        for field in ["reports", "commander", "cleared", "available", "receipts", "damaged"]:
            require(saved[field] == reread[field], f"Unexpected change in {field}")
        require(state["id"] == saved_id and state["wallet"]["gold"] == saved["wallet"]["gold"],
                "Active save or gold mismatch on restart")
    print("PORTABLE_PASS", len(times), "consecutive stage RPC median/P95 ms",
          round(median(times), 2), round(sorted(times)[95], 2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--create", action="store_true", help="Create the ZIP and checksum first")
    parser.add_argument("--extract-only", action="store_true", help="Verify package without running it")
    options = parser.parse_args()
    output = package(options.create)
    if not options.extract_only:
        check(output)
