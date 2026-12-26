"""Restrict probe builds and samples to a dedicated directory inside artifacts."""
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]


def workspace(suite):
    if not re.fullmatch(r"perf(?:-[a-zA-Z0-9_-]+)?", suite):
        raise ValueError("Use perf or perf-<label> for the suite name.")
    path = ROOT / "artifacts" / suite
    if path.resolve() != path:
        raise ValueError(f"Refusing a redirected output path: {path}")
    return path
