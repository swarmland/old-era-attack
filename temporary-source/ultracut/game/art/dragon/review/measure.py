"""Measure projected forefoot drift and iris occlusion on render_veyra.gd frames."""
import subprocess
from pathlib import Path

import numpy as np

frames = Path(__file__).resolve().parents[3] / ".tmp/scale-review/latest"


def crop(first, count, x, y, w, h):
    raw = subprocess.run([
        "ffmpeg", "-loglevel", "error", "-start_number", str(first), "-i",
        str(frames / "pose%03d.jpg"), "-frames:v", str(count),
        "-vf", f"crop={w}:{h}:{x}:{y}", "-pix_fmt", "rgb24", "-f", "rawvideo", "-",
    ], capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.uint8).reshape(count, h, w, 3)


# Search +/- 6 pixels against the first full-body frame, using the claw tips.
for x, y in [(490, 622), (710, 662)]:
    region = crop(90, 60, x, y, 80, 48).mean(axis=-1)
    ref = region[0, 6:-6, 6:-6]
    errors = np.array([
        np.abs(region[:, j:j+36, i:i+68] - ref).mean(axis=(1, 2))
        for j in range(13) for i in range(13)
    ])
    shifts = np.array(np.unravel_index(errors.argmin(axis=0), (13, 13))) - 6
    print(f"Forefoot at {x},{y} maximum drift {np.linalg.norm(shifts, axis=0).max():.2f} px")

# Compare the amber pixels in the same eye crop around the first blink.
eye = crop(20, 17, 690, 400, 136, 116)
red, green, blue = eye.transpose(3, 0, 1, 2)
amber = ((red > 165) & (green > 85) & (blue < 80)).sum(axis=(1, 2))
print("Amber pixels in frames 20, 28 and 36", amber[[0, 8, 16]].tolist())
