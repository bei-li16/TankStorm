"""Rehydrate only missing source media, without overwriting local artwork."""
import argparse
from hashlib import sha256
import json
import os
from pathlib import Path
import shutil
import sys
from tempfile import NamedTemporaryFile, TemporaryDirectory
from urllib.request import urlopen
from zipfile import ZipFile, ZipInfo

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "native/source-assets.json"
RELEASES = "https://github.com/bei-li16/TankStorm/releases/download"


def sources(root):
    # Use the tracked import settings, never sweep untracked art, saves or logs.
    assets = root / "native/assets"
    images = assets.glob("*.png.import")
    sounds = (assets / "audio").glob("*.wav.import")
    names = [p.with_suffix("").relative_to(root).as_posix() for p in (*images, *sounds)]
    return sorted([*names, "public/art/base.png"])


def digest(path):
    hasher = sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            hasher.update(block)
    return hasher.hexdigest()


def pack():
    """Maintainer operation. Use fixed ZIP metadata so identical inputs reproduce the lock."""
    version = json.loads((ROOT / "package.json").read_text("utf8"))["version"]
    filename = f"TankStorm-v{version}-source-assets.zip"
    target = ROOT / "tmp" / filename
    target.parent.mkdir(exist_ok=True)
    files = {}
    with ZipFile(target, "x") as archive:
        for name in sources(ROOT):
            data = (ROOT / name).read_bytes()
            if not (data.startswith(b"\x89PNG\r\n\x1a\n") if name.endswith(".png")
                    else data.startswith(b"RIFF") and data[8:12] == b"WAVE"):
                raise ValueError(f"Invalid image or sound: {name}")
            entry = ZipInfo(name)
            entry.create_system = 3
            archive.writestr(entry, data)
            files[name] = sha256(data).hexdigest()
    lock = dict(tag=f"v{version}", archive=filename, bytes=target.stat().st_size,
                sha256=digest(target), files=files)
    LOCK.write_text(json.dumps(lock, indent=2) + "\n", encoding="utf8", newline="\n")
    print(target, len(files), "files", lock["sha256"])


def install_missing(archive, name, target, checksum):
    """Commit only a complete file. Never replace another build's output or local art."""
    target.parent.mkdir(parents=True, exist_ok=True)
    with archive.open(name) as src:
        temp = NamedTemporaryFile(dir=target.parent, suffix=".tmp", delete=False)
        path = Path(temp.name)
        try:
            with temp:
                shutil.copyfileobj(src, temp)
            try:
                if os.name == "nt":
                    # On Windows rename refuses existing targets, including on exFAT.
                    os.rename(path, target)
                else:
                    os.link(path, target)
            except FileExistsError:
                if target.resolve() != target or digest(target) != checksum:
                    raise ValueError(f"Source media changed during restore: {name}") from None
        finally:
            path.unlink(missing_ok=True)


def restore(root, lock, archive_path=None, check=False):
    expected = lock["files"]
    if set(sources(root)) != set(expected):
        raise ValueError("Source media lock disagrees with Godot imports. Check native/source-assets.json.")
    missing, modified = [], []
    for name, checksum in expected.items():
        path = root / name
        if path.resolve() != path:
            raise ValueError(f"Refusing redirected media path: {path}")
        if not path.exists():
            missing.append(name)
        elif digest(path) != checksum:
            modified.append(name)
    if modified:
        print("Keeping local changes to: " + ", ".join(modified), file=sys.stderr)
    if check and (missing or modified):
        raise ValueError("Source media check failed. Missing: " + (", ".join(missing) or "none"))
    if not missing:
        return
    with TemporaryDirectory(prefix="tankstorm-assets-") as tmp:
        if archive_path is None:
            url = f"{RELEASES}/{lock['tag']}/{lock['archive']}"
            print(f"Missing {len(missing)} media files. Downloading {url}", flush=True)
            archive_path = Path(tmp) / "assets.zip"
            with urlopen(url, timeout=180) as response, archive_path.open("xb") as out:
                for block in iter(lambda: response.read(1024 * 1024), b""):
                    if out.tell() + len(block) > lock["bytes"]:
                        raise ValueError("Unexpected source archive size")
                    out.write(block)
        if archive_path.stat().st_size != lock["bytes"] or digest(archive_path) != lock["sha256"]:
            raise ValueError(f"Wrong archive size or SHA-256. Expected {lock['archive']}")
        with ZipFile(archive_path) as archive:
            if sorted(archive.namelist()) != sorted(expected):
                raise ValueError("Unexpected file list in source archive")
            # Verify before writing anything. Only known destinations can be created.
            for name in missing:
                if sha256(archive.read(name)).hexdigest() != expected[name]:
                    raise ValueError(f"Wrong SHA-256: {name}")
            for name in missing:
                install_missing(archive, name, root / name, expected[name])
        print(f"Restored {len(missing)} verified media files.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--archive", type=Path, help="Restore from a local ZIP instead of GitHub")
    mode.add_argument("--check", action="store_true", help="Require exact hashes, no download")
    mode.add_argument("--pack", action="store_true", help="Create a new ZIP in tmp and refresh the lock")
    options = parser.parse_args()
    try:
        if options.pack:
            pack()
        else:
            baseline = json.loads(LOCK.read_text("utf8"))
            restore(ROOT, baseline, options.archive, options.check)
            if options.check:
                print("Verified", len(baseline["files"]), "source media files.")
    except (OSError, ValueError) as exc:
        sys.exit(f"TankStorm media: {exc}")
