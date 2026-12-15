"""Master circular stereo loops and assemble a continuous listening preview."""

import json
from pathlib import Path

import numpy as np
import soundfile as sf
from compose import TRACKS
from instruments import RATE, render

WORK = Path(".tmp/score")
N = RATE * 192
rng = np.random.default_rng(791)
# Each wall has an independent response. Circular convolution carries every
# reflection across the loop boundary without an audible gap or fade to silence.
t = np.arange(RATE * 3) / RATE
rooms = []
for channel in range(2):
    tail = rng.normal(size=len(t)) * np.exp(-2.65 * t) * np.clip((t - 0.028) * 34, 0, 1)
    tail = np.convolve(tail, np.hanning(13), "same")
    tail *= 0.31 / np.linalg.norm(tail)
    for delay, gain in [(0, 1), (0.019, 0.18), (0.037, 0.118), (0.063, 0.09)]:
        tail[int(RATE * delay * (1 + channel * 0.16))] += gain
    rooms.append(np.fft.rfft(tail, N))


def master(name):
    x, rate = sf.read(WORK / (name + ".caf"), dtype="float32")
    assert rate == RATE and x.shape == (N + RATE * 5, 2)
    events = json.loads((WORK / (name + ".json")).read_text())
    x += render(events, sum(map(ord, name)), len(x))
    x[: len(x) - N] += x[N:]
    x = x[:N]
    for c in range(2):
        x[:, c] = np.fft.irfft(np.fft.rfft(x[:, c]) * rooms[c], N)
    x *= (0.063 if name == "stillwater" else 0.095) / np.sqrt(np.mean(x * x))
    x = np.tanh(x * 1.06) * 0.94
    path = Path("music") / (name + ".ogg")
    with sf.SoundFile(path, "w", RATE, 2, compression_level=0.55) as stream:
        for pos in range(0, N, 4096):
            stream.write(x[pos : pos + 4096])
    y, rate = sf.read(path, dtype="float32")
    assert rate == RATE and len(y) == N and np.max(np.abs(y)) < 0.99
    print(name, len(y), round(float(np.max(np.abs(y))), 3), flush=True)


def preview():
    # Travel both movements, first under siege, then as a quiet journey.
    # Use the same regional crossfade curve and combat balance as score.gd.
    route = [
        ("crown", 0, 16),
        ("sea", 16, 32),
        ("isles", 32, 48),
        ("vale", 48, 64),
        ("den", 64, 88),
        ("crown", 88, 96),
        ("vale", 96, 112),
        ("isles", 112, 128),
        ("stillwater", 128, 144),
        ("den", 144, 160),
        ("crown", 160, 192),
    ]
    mix = np.zeros((N, 2), dtype="float32")
    times = np.arange(N, dtype="float32") / RATE
    chase = np.clip(np.minimum((times - 54) * 1.7, (88 - times) * 0.44), 0, 1)
    battle = np.clip(np.minimum((times - 72) * 1.7, (86 - times) * 0.44), 0, 1)
    for name, start, end in route:
        a, b = max(0, int((start - 1.2) * RATE)), min(N, int((end + 1.2) * RATE))
        data, _ = sf.read(f"music/{name}.ogg", start=a, stop=b, dtype="float32")
        t = times[a:b]
        fade = np.clip(
            np.minimum(t - start if start else 2, end - t if end < 192 else 2) * 0.42
            + 0.5,
            0,
            1,
        )
        gain = fade / np.sqrt(fade**2 + (1 - fade) ** 2)
        mix[a:b] += (
            data * (gain * (1 - 0.14 * chase[a:b] - 0.15 * battle[a:b]))[:, None]
        )
    for name, amount in [("pursuit", chase), ("siege", battle)]:
        data, _ = sf.read(f"music/{name}.ogg", dtype="float32")
        mix += data * (0.72 * amount)[:, None]
    mix[-RATE * 3 :] *= np.linspace(1, 0, RATE * 3)[:, None]
    sf.write(WORK / "roads.wav", 0.95 * np.tanh(mix * 1.3), RATE)


if __name__ == "__main__":
    for track in TRACKS:
        master(track)
    preview()
