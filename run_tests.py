"""Run each Godot test in its own process. Only Python's standard library is needed."""
import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def find_godot():
    candidates = [
        os.environ.get("GODOT"),
        shutil.which("godot"),
        shutil.which("godot4"),
        "/Applications/Godot-4.7.2.app/Contents/MacOS/Godot",
        "/Applications/Godot.app/Contents/MacOS/Godot",
    ]
    return next((p for p in candidates if p and os.access(p, os.X_OK)), None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--network", action="store_true", help="include the localhost ENet and voice test")
    parser.add_argument("--full", action="store_true", help="also finish a simulated bot match")
    parser.add_argument("--godot", default=find_godot(), help="Godot executable path")
    args = parser.parse_args()
    if not args.godot:
        parser.error("Set GODOT to the path of the Godot executable.")
    logs = ROOT / ".tmp" / "tests"
    logs.mkdir(parents=True, exist_ok=True)
    tests = ROOT / "tests"
    suites = [tests / "test.gd", *sorted(tests.glob("test_*.gd"))]
    if not args.network:
        suites.remove(tests / "test_comms.gd")
    failed = []
    total = 0
    for suite in suites:
        command = [args.godot, "--headless", "--script", suite.relative_to(ROOT).as_posix()]
        full = args.full and suite.name == "test.gd"
        if full:
            command.extend(["--", "full"])
        log = logs / (suite.stem + ".log")
        with log.open("w") as output:
            try:
                result = subprocess.run(command, check=False, cwd=ROOT, stdout=output, stderr=subprocess.STDOUT,
                                        timeout=600 if full else 120)
                code = result.returncode
            except subprocess.TimeoutExpired:
                code = "timeout"
        lines = log.read_text(errors="replace").splitlines()
        passed = sum(line.startswith("PASS ") for line in lines)
        total += passed
        # Godot can exit successfully after an exception in a callback.
        errors = [line for line in lines if "SCRIPT ERROR:" in line or "SHADER ERROR:" in line]
        if code or errors or not passed:
            failed.append(suite.name)
            print(f"FAIL {suite.name} (exit {code}) — see {log}", flush=True)
            print("\n".join((errors or lines[-10:])[:10]))
        else:
            print(f"{suite.name} — {passed} passed", flush=True)
    print(f"{total} checks passed across {len(suites)} suites, {len(failed)} suites failed")
    return int(bool(failed))


if __name__ == "__main__":
    sys.exit(main())
