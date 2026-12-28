"""Master circular stereo loops and assemble a continuous listening preview."""

import json
from pathlib import Path

import numpy as np
import soundfile as sf
from instruments import RATE, render

WORK = Path(".tmp/score")
N = RATE * 192
rng = np.random.default_rng(791)
# Each wall has an independent response. Circular convolution carries every
# reflection across the loop boundary without an audible gap or fade to silence.
t = np.arange(RATE * 3) / RATE
rooms = []
for channel in range(2):
    tail = rng.normal(size=len(t)) * np.exp(-2.65 * t) * np.clip((t - .028) * 34, 0, 1)
    tail = np.convolve(tail, np.hanning(13), "same")
    tail *= .31 / np.linalg.norm(tail)
    for delay, gain in [(0, 1), (.019, .18), (.037, .118), (.063, .09)]:
        tail[int(RATE * delay * (1 + channel * .16))] += gain
    rooms.append(np.fft.rfft(tail, N))


def master(name):
    x, rate = sf.read(WORK / (name + ".caf"),dtype="float32")
    assert rate == RATE and x.shape == (N+RATE*5, 2)
    events=json.loads((WORK/(name+".json")).read_text())
    x+=render(events,sum(map(ord,name)),len(x))
    x[: len(x) - N] += x[N:]
    x = x[:N]
    for c in range(2):
        x[:, c] = np.fft.irfft(np.fft.rfft(x[:, c]) * rooms[c], N)
    x *= .095 / np.sqrt(np.mean(x * x))
    x = np.tanh(x * 1.06) * .94
    path = Path("music") / (name + ".ogg")
    with sf.SoundFile(path, "w", RATE, 2, compression_level=.55) as stream:
        for pos in range(0, N, 4096):
            stream.write(x[pos : pos + 4096])
    y, rate = sf.read(path, dtype="float32")
    assert rate == RATE and len(y) == N and np.max(np.abs(y)) < .99
    print(name, len(y), round(float(np.max(np.abs(y))), 3), flush=True)


if __name__=="__main__":
    for track in ["crown","vale","sea","isles","den","pursuit","siege"]:
        master(track)
