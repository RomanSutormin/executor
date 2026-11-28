#!/usr/bin/env python3
"""Run the standalone client script against a small Roblox API test double."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--luau", help="Path to the official Luau CLI interpreter")
    args = parser.parse_args()
    luau = args.luau or shutil.which("luau")
    cached = ROOT / ".cache" / "luau" / "luau"
    if not luau and cached.is_file():
        luau = str(cached)
    if not luau:
        parser.error("Luau CLI is required. Install it or pass --luau /path/to/luau")

    # The CLI's require sandbox does not share injected globals. Assemble a
    # lexical scope instead; the production file stays standalone and unchanged.
    source = (ROOT / "src" / "LocalMonster.client.luau").read_text(encoding="utf-8")
    mock = (ROOT / "tests" / "roblox_mock.luau").read_text(encoding="utf-8")
    assertions = (ROOT / "tests" / "local_monster.spec.luau").read_text(encoding="utf-8")
    suite = mock + "\nlocal function launch()\n" + source + "\nend\n" + assertions
    with tempfile.TemporaryDirectory(prefix="local-monster-tests-") as directory:
        path = Path(directory) / "suite.luau"
        path.write_text(suite, encoding="utf-8")
        return subprocess.run([luau, str(path)], check=False).returncode


if __name__ == "__main__":
    raise SystemExit(main())
