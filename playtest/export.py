"""Render a single chronological game feed from a Tide squad session."""
import json
import os
import re
import shutil
import subprocess as sp
import sys
import time
from pathlib import Path

from finish import transition_filter

root = Path(__file__).resolve().parent.parent
os.chdir(root)
session = sys.argv[1] if len(sys.argv) > 1 else "squad"
if not session.isidentifier() or not session.isascii():
    raise SystemExit("Use a local session name")
take = Path("recordings") / session
camera = int(sys.argv[2]) if len(sys.argv) > 2 else -1
if camera not in range(-1, 4):
    raise SystemExit("Choose -1 for automatic cuts or 0 through 3 for a player")
label = ["Warrior", "Shooter", "Wizard", "King"][camera] if camera >= 0 else ""
temp = Path(".tmp") / session / ("film" + label)
temp.mkdir(parents=True, exist_ok=True)
godot = os.getenv("GODOT", "/Applications/Godot-4.7.2.app/Contents/MacOS/Godot")
os.environ["HOME"] = str(root / ".tmp")
step = 3600
parts = []
dest = take / ("Tide-Council" + ("-" + label if label else "") + ".mp4")
if dest.exists():
    raise SystemExit("Keep the existing film. Choose another destination.")

def ready(end):
    for line in reversed((take / "trace.jsonl").read_text().splitlines()[-4:]):
        try:
            r = json.loads(line)
        except ValueError:
            continue
        if r["s"] >= 4500 and r["winner"] < 0:
            raise SystemExit("Match reached the safety limit without a winner")
        return r["s"] >= end / 10 + 65 or r["winner"] >= 0
    return False

def probe(path):
    data = sp.check_output(["ffprobe", "-v", "error", "-show_entries",
                            "stream=duration,nb_frames,width,height,pix_fmt,codec_name", "-of", "json", path])
    return json.loads(data)["streams"]

for start in range(0, 46000, step):
    end = start + step
    stem = temp / str(start)
    avi = stem.with_suffix(".avi")
    log = stem.with_suffix(".log")
    mp4 = stem.with_suffix(".mp4")
    parts.append(mp4)
    if not mp4.exists():
        while not ready(end):
            if (take / "stop").exists():
                raise SystemExit("Capture cancelled")
            time.sleep(4)
        if shutil.disk_usage(".").free < 3 * 1024**3 or avi.exists():
            raise SystemExit("Check free space and existing intermediates")
        print("Rendering", start, flush=True)
        with log.open("w") as output:
            sp.run([godot, "--minimized", "--disable-vsync", "--fixed-fps", "10", "--write-movie", avi,
                    "--script", "playtest/watch.gd", "--", str(camera), str(start), str(end), session],
                   check=True, stdout=output, stderr=sp.STDOUT)
    result = log.read_text()
    if "ERROR" in result or "DONE" not in result:
        raise RuntimeError(result[-1500:])
    finish, winner = map(int, re.search(r"DONE (\d+) winner (-?\d+)", result).groups())
    frames = finish - start
    if not mp4.exists():
        cuts = {int(n) - start - 1 for n in re.findall(r"^CUT (\d+) \d+$", result, re.M)
                if start + 1 < int(n) < finish}
        filters = transition_filter(cuts) + ",scale=in_range=pc:out_range=tv,format=yuv420p"
        tmp = stem.with_suffix(".part.mp4")
        sp.run(["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", avi, "-t", str(frames/10),
                "-vf", filters, "-c:v", "libx264", "-threads", "5",
                "-preset", "veryfast", "-crf", "20", "-g", "30", "-c:a", "aac", "-b:a", "96k", tmp], check=True)
        assert int(probe(tmp)[0]["nb_frames"]) == frames
        tmp.rename(mp4)
        avi.unlink()
    print("Encoded", start, frames, winner, flush=True)
    if winner >= 0:
        break
assert winner >= 0
manifest = temp / "parts.txt"
manifest.write_text("".join(f"file '{p.name}'\nduration {step/10}\n" for p in parts))
sp.run(["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-f", "concat", "-safe", "0", "-i", manifest,
        "-c:v", "copy", "-af", "aresample=async=1:first_pts=0", "-c:a", "aac", "-b:a", "96k",
        "-t", str(finish/10), "-movflags", "+faststart", dest], check=True)
video, audio = probe(dest)[:2]
print(video, audio, flush=True)
assert int(video["nb_frames"]) == finish and abs(float(audio["duration"]) - finish / 10) < .1
sp.run(["ffmpeg", "-v", "error", "-nostdin", "-xerror", "-i", dest, "-f", "null", "-"], check=True)
print("Validated", dest)
