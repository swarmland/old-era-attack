"""Keep the last complete frame over Godot's one-frame camera/HUD mismatch."""
import json
import re
import subprocess as sp
import sys
from pathlib import Path


def transition_filter(cuts):
    if not cuts:
        return "null"
    # Preserve timestamps so fps repeats the preceding frame across each gap.
    terms = [f"eq(n,{frame})" for frame in sorted(cuts)]
    # Bound the depth of FFmpeg's expression parser for long matches.
    skip = "+".join("(" + "+".join(terms[i:i + 16]) + ")" for i in range(0, len(terms), 16))
    return f"select='not({skip})',fps=10"


def finish(source, folder, target):
    cuts = set()
    for log in folder.glob("*.log"):
        for match in re.finditer(r"^CUT (\d+) \d+$", log.read_text(), re.M):
            frame = int(match.group(1))
            if frame != int(log.stem):
                cuts.add(frame - 1)
    if not cuts:
        raise ValueError("No camera changes in this session")
    stream = json.loads(sp.check_output([
        "ffprobe", "-v", "error", "-show_entries", "stream=nb_frames,duration", "-of", "json", source
    ]))["streams"][0]
    sp.run(["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", source,
            "-vf", transition_filter(cuts), "-c:v", "libx264", "-threads", "8",
            "-preset", "veryfast", "-crf", "17", "-g", "30", "-pix_fmt", "yuv420p",
            "-c:a", "copy", "-movflags", "+faststart", target], check=True)
    video, audio = json.loads(sp.check_output([
        "ffprobe", "-v", "error", "-show_entries", "stream=nb_frames,duration,codec_name,pix_fmt,width,height", "-of", "json", target
    ]))["streams"][:2]
    if video["nb_frames"] != stream["nb_frames"] or abs(float(audio["duration"]) - float(video["duration"])) > .06:
        raise ValueError("Check video timing")
    print("Clean transitions", len(cuts), video, audio, flush=True)
    sp.run(["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", target, "-f", "null", "-"], check=True)
    print("Decoded entire file", flush=True)


if __name__ == "__main__":
    finish(Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3]))
