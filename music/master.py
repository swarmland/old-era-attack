"""Master circular stereo loops and assemble a continuous listening preview."""

from pathlib import Path

import numpy as np
import soundfile as sf

WORK = Path(".tmp/score")
RATE = 44100
N = RATE * 96
rng = np.random.default_rng(791)
# Each wall has an independent response. Circular convolution carries every
# reflection across the loop boundary without an audible gap or fade to silence.
t = np.arange(RATE * 3) / RATE
rooms = []
for channel in range(2):
    tail = rng.normal(size=len(t)) * np.exp(-3.2 * t) * np.clip((t - 0.032) * 30, 0, 1)
    tail = np.convolve(tail, np.hanning(11), "same")
    tail *= 0.19 / np.linalg.norm(tail)
    for delay, gain in [(0, 1), (0.024, 0.14), (0.041, 0.105), (0.071, 0.08)]:
        tail[int(RATE * delay * (1 + channel * 0.16))] += gain
    rooms.append(np.fft.rfft(tail, N))


def master(name):
    x, rate = sf.read(WORK / (name + ".caf"))
    assert rate == RATE and x.shape == (RATE * 101, 2)
    x[: len(x) - N] += x[N:]
    x = x[:N]
    for c in range(2):
        x[:, c] = np.fft.irfft(np.fft.rfft(x[:, c]) * rooms[c], N)
    x *= 0.095 / np.sqrt(np.mean(x * x))
    x = np.tanh(x * 1.06) * 0.94
    path = Path("music") / (name + ".ogg")
    with sf.SoundFile(path, "w", RATE, 2, compression_level=0.55) as stream:
        for pos in range(0, N, 4096):
            stream.write(x[pos : pos + 4096])
    y, rate = sf.read(path, dtype="float32")
    assert rate == RATE and len(y) == N and np.max(np.abs(y)) < 0.99
    print(name, len(y), round(float(np.max(np.abs(y))), 3), flush=True)
    return y


# The demo travels from the hall to sea, islands, inland and into the raid.
mix = np.zeros((N, 2), dtype="float32")
for track, start, end in [
    ("crown", 0, 16),
    ("sea", 16, 32),
    ("isles", 32, 48),
    ("vale", 48, 64),
    ("den", 64, 88),
    ("crown", 88, 96),
    ("pursuit", 54, 88),
    ("siege", 72, 86),
]:
    y = master(track) if start != 88 else sf.read("music/crown.ogg", dtype="float32")[0]
    a, b = max(0, start - 2) * RATE, min(96, end + 2) * RATE
    times = np.arange(a, b) / RATE
    fade = np.clip(np.minimum(times - start + 2, end + 2 - times) / 4, 0, 1)
    if not start:
        fade = np.clip((end + 2 - times) / 4, 0, 1)
    if end == 96:
        fade = np.clip((times - start + 2) / 4, 0, 1)
    mix[a:b] += (
        y[a:b]
        * (np.sin(fade * np.pi / 2) * (0.70 if track in ("siege", "pursuit") else 1))[
            :, None
        ]
    )
mix[-RATE * 3 :] *= np.linspace(1, 0, RATE * 3)[:, None]
sf.write(WORK / "roads.wav", 0.95 * np.tanh(mix * 1.3), RATE)
