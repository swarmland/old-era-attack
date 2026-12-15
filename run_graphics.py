"""Run the display-backed smoke test or an extended local bot render, without capture."""
import argparse
import subprocess
import sys

from run_tests import ROOT, find_godot


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=find_godot(), help="Godot executable")
    parser.add_argument("--seconds", type=int, default=0, help="render a bot match for up to this long")
    parser.add_argument("--client", action="store_true", help="simulate missed updates with team vision and HUD at 4.6x speed")
    parser.add_argument("--position", help="optional window coordinates as X,Y")
    parser.add_argument("--resolution", default="1920x1080")
    args = parser.parse_args()
    if not args.godot:
        parser.error("Set GODOT to the executable path.")
    if args.seconds < 0:
        parser.error("Duration must be non-negative.")
    if args.client and not args.seconds:
        parser.error("--client requires a positive --seconds duration")
    command = [args.godot, "--windowed", "--audio-driver", "Dummy", "--max-fps", "60",
               "--resolution", args.resolution]
    if args.position:
        command.extend(["--position", args.position])
    command.extend(["--script", "graphics_check.gd", "--", str(args.seconds)])
    if args.client:
        command.append("--client")
    log_name = "graphics_soak.log" if args.seconds else "graphics_driver.log"
    log = ROOT / ".tmp" / "tests" / ("graphics_client.log" if args.client else log_name)
    log.parent.mkdir(parents=True, exist_ok=True)
    print(f"Writing driver output to {log}", flush=True)
    with log.open("w") as output:
        try:
            code = subprocess.run(command, check=False, cwd=ROOT, stdout=output,
                                  stderr=subprocess.STDOUT, timeout=120 + args.seconds).returncode
        except subprocess.TimeoutExpired:
            code = "timeout"
    lines = log.read_text(errors="replace").splitlines()
    errors = [line for line in lines if "ERROR:" in line or "Program linking failed" in line]
    if code or errors or "Graphics checks complete" not in lines:
        print(f"Graphics check failed (exit {code})", file=sys.stderr)
        print("\n".join((errors or lines[-10:])[:10]), file=sys.stderr)
        return 1
    print("\n".join(lines[-6:]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
