"""Build one instrumented Windows client per side without editing either input."""
import argparse
import json
import os
import re
import shutil
import subprocess
from pathlib import Path

from paths import HERE, ROOT, workspace

TOOLS = ROOT / ".tools"
EDITOR = TOOLS / "godot/Godot_v4.6.2-stable_win64_console.exe"


def instrument(source):
    anchors = [
        ("\n\t\t\t_smoke_test()\n", "\n\t\t\t_profile()\n"),
        ("\n\tcurrent_request = payload",
         "\n\tprobe_start = Time.get_ticks_usec()\n\tcurrent_request = payload"),
        ("func _response(result, _code, _headers, body):",
         "func _response(result, _code, _headers, body):\n"
         "\tprobe_calls.append([current_request.op, "
         "(Time.get_ticks_usec() - probe_start) / 1000.0, body.size()])"),
    ]
    for old, new in anchors:
        if source.count(old) != 1:
            raise ValueError(f"Expected a unique game.gd probe hook for {old.strip()}")
        source = source.replace(old, new, 1)
    return source + "\n" + (HERE / "probe.gd.inc").read_text(encoding="utf-8")


def prepare(work):
    # Never reuse a directory created by another runner or a partially built suite.
    if work.exists():
        for name in ("perf41.json", "full.json", "archive.json", "battle.json"):
            p = work / name
            if p.resolve() != p or not p.is_file():
                raise ValueError(f"Not an initialized suite: {work}. Choose a new --suite.")
        return
    work.mkdir(parents=True)
    bundle = work / "fixture.cjs"
    subprocess.run(
        ["node", ROOT / "node_modules/esbuild/bin/esbuild", HERE / "fixture.ts",
         "--bundle", "--platform=node", "--format=cjs", "--target=node24", f"--outfile={bundle}"],
        cwd=ROOT, check=True,
    )
    subprocess.run(["node", bundle], cwd=work, check=True)
    (work / "perf41.json").write_text(json.dumps({"cpus": os.cpu_count()}), encoding="utf-8")


def build(side, work, native, release):
    native, release = native.resolve(), release.resolve()
    project = work / (side + "-project")
    out = work / side
    for origin in (native, release):
        if work.is_relative_to(origin) or origin.is_relative_to(work):
            raise ValueError(f"Input and output trees must be disjoint: {origin} / {work}")
    if project.exists() or out.exists():
        raise FileExistsError(f"{side} already exists. Choose a new --suite to rebuild.")
    for path in (EDITOR, TOOLS / "templates/windows_release_x86_64.exe",
                 release / "runtime/node.exe", release / "rules/bridge.cjs",
                 native / "assets/emblem.png"):
        if not path.is_file():
            raise FileNotFoundError(path)
    for path in (native / "assets").rglob("*.import"):
        if not path.with_suffix("").is_file():
            raise FileNotFoundError(f"Missing source for {path}. Restore the matching source art/audio.")
    source = instrument((native / "scripts/game.gd").read_text(encoding="utf-8"))
    config = (native / "project.godot").read_text(encoding="utf-8")
    guide = (release / "README.txt").read_text(encoding="utf-8-sig").splitlines()[0]
    version = re.search(r'^config/version="([^"]+)"', config, re.MULTILINE)
    if not version or not guide.strip().endswith(" " + version[1]):
        raise ValueError(f"Client and packaged release versions do not agree: {guide}")
    config, count = re.subn(r'^config/name="[^"]+"', 'config/name="TankStormBench41"',
                            config, flags=re.MULTILINE)
    if count != 1:
        raise ValueError("Expected a unique project name")
    preset = (native / "export_presets.cfg").read_text(encoding="utf-8")
    preset = preset.replace("../.tools/", TOOLS.as_posix() + "/")
    exe = out / "TankStorm.exe"
    preset, count = re.subn(r'^export_path="[^"]+"', f'export_path="{exe.as_posix()}"',
                            preset, flags=re.MULTILINE)
    if count != 1:
        raise ValueError("Expected a unique export path")

    prepare(work)
    shutil.copytree(native, project, ignore=shutil.ignore_patterns(
        ".godot", "tests", "rules", "export_credentials.cfg", "__pycache__"))
    out.mkdir()
    (project / "scripts/game.gd").write_text(source, encoding="utf-8")
    (project / "project.godot").write_text(config, encoding="utf-8")
    (project / "export_presets.cfg").write_text(preset, encoding="utf-8")
    for folder in ("rules", "runtime"):
        shutil.copytree(release / folder, out / folder)
    commands = [
        ["--editor", "--import"],
        ["--script", "res://scripts/game.gd", "--check-only"],
        ["--export-release", "Windows Desktop", exe],
    ]
    with (out / "export.log").open("x", encoding="utf-8") as log:
        for command in commands:
            subprocess.run([EDITOR, "--headless", "--path", project, *command], cwd=project,
                           stdout=log, stderr=subprocess.STDOUT, check=True, timeout=240)
    if not exe.is_file():
        raise FileNotFoundError(exe)
    (out / "probe.json").write_text(json.dumps({"version": version[1], "side": side}), encoding="utf-8")
    print(exe)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("side", choices=["before", "after"])
    parser.add_argument("--native", type=Path, required=True, help="Source native/ directory")
    parser.add_argument("--release", type=Path, required=True, help="Matching unpacked release")
    parser.add_argument("--suite", default="perf", help="Fresh artifacts subdirectory perf[-label]")
    args = parser.parse_args()
    build(args.side, workspace(args.suite), args.native, args.release)
