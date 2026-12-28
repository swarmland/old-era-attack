"""Build game-ready cues from the three CC0 archives listed in README.md."""

import io
from pathlib import Path
from zipfile import ZipFile

import numpy as np
import soundfile as sf

SOURCE = Path(".tmp/kenney")
DEST = Path("sfx")
RATE = 44100
samples = {}
for filename in ("pack", "kenney", "fantasy"):
    with ZipFile(SOURCE / (filename + ".zip")) as archive:
        for path in archive.namelist():
            if path.startswith("__") or not path.endswith((".ogg", ".wav")):
                continue
            samples[Path(path).stem] = archive.read(path)

mixes = {}


def cue(name, *layers):
    signal = np.zeros(4 * RATE)
    end = 0
    for stem, offset, speed, gain in layers:
        x, rate = sf.read(io.BytesIO(samples[stem]), always_2d=True)
        x = x.mean(axis=1)
        x -= x.mean()
        peak = np.max(np.abs(x))
        onset = np.argmax(np.abs(x) > peak * 0.04)
        x = x[max(0, onset - int(0.005 * rate)) :] / peak
        part = np.interp(
            np.arange(0, len(x), rate * speed / RATE), np.arange(len(x)), x
        )
        pos = round(offset * RATE)
        size = min(len(part), len(signal) - pos)
        signal[pos : pos + size] += gain * part[:size]
        end = max(end, pos + size)
    signal = signal[:end]
    signal[:90] *= np.linspace(0, 1, 90)
    signal[-1100:] *= np.linspace(1, 0, 1100)
    # Keep transient headroom when multiple armies collide.
    signal = 0.81 * np.tanh(signal * min(2.4, 0.155 / np.sqrt(np.mean(signal**2))))
    sf.write(DEST / (name + ".ogg"), signal, RATE, compression_level=0.43)
    mixes[name] = signal


cue("click", ("interface1", 0, 1.2, 1), ("wood_02", 0, 1.3, 0.42))
cue("page", ("bookFlip3", 0, 1.05, 1))
cue("start", ("sword-unsheathe2", 0, 0.92, 0.7), ("item_gem_04", 0.16, 0.82, 0.57))
cue("reward", ("coin3", 0, 1, 0.8), ("item_coins_01", 0.06, 1.16, 0.62))
cue(
    "victory",
    ("metal-ringing", 0, 0.83, 0.64),
    ("item_coins_02", 0.08, 1, 0.75),
    ("spell_01", 0.15, 0.94, 0.48),
)
cue(
    "level",
    ("magic1", 0, 0.93, 0.8),
    ("item_gem_03", 0.1, 1, 0.60),
    ("item_gem_03", 0.24, 1.26, 0.56),
    ("item_gem_03", 0.38, 1.5, 0.54),
    ("item_gem_03", 0.55, 2, 0.48),
)
cue("critical", ("metal-small3", 0, 1.25, 1), ("blade_01", 0, 1.5, 0.55))
cue("hit", ("chop", 0, 1.28, 1))
cue("draw", ("beltHandle1", 0, 1.12, 0.6), ("metalLatch", 0.06, 1, 1))
cue(
    "reload",
    ("metalClick", 0, 0.86, 0.68),
    ("chain_02", 0.22, 1.45, 0.3),
    ("metalLatch", 0.58, 0.9, 0.78),
)
for i in range(3):
    cue(f"step{i}", (f"footstep0{i}", 0, 0.94, 1), ("cloth2", 0, 1.3, 0.16))
    cue(
        f"clash{i}",
        (["swing", "swing2", "swing3"][i], 0, 0.95, 0.65),
        (f"metal_0{i + 1}", 0.078, 0.91, 0.75),
        ("chop", 0.08, 0.69, 0.42),
    )
    cue(
        f"bolt{i}",
        ("wood_03", 0, 0.7, 1),
        (f"spell_fire_0{i + 5}", 0, 1.75, 0.62),
        ("metalClick", 0.015, 1.65, 0.35),
    )
cue("shield", ("metal-ringing", 0, 0.7, 0.74), ("metal_01", 0, 0.85, 1))
cue(
    "arc",
    ("swing3", 0, 0.6, 0.6),
    ("spell_02", 0.04, 0.87, 0.76),
    ("item_gem_02", 0.14, 1.3, 0.44),
)
cue("heal", ("magic1", 0, 1.25, 0.8), ("item_gem_04", 0.13, 1.25, 0.56))
cue(
    "build",
    ("wood_01", 0, 0.84, 0.8),
    ("wood_02", 0.13, 0.88, 0.66),
    ("metal-small1", 0.28, 0.86, 0.48),
)
cue(
    "blast",
    ("wood_01", 0, 0.48, 0.86),
    ("stones_01", 0.03, 0.76, 0.74),
    ("spell_fire_01", 0, 0.72, 1),
)
cue(
    "roar",
    ("creature_roar_03", 0, 0.7, 0.87),
    ("creature_roar_02", 0.11, 0.51, 0.53),
    ("spell_fire_04", 0.27, 0.83, 0.48),
)
cue("flame", ("spell_fire_03", 0, 0.9, 1), ("swing", 0, 0.52, 0.58))
cue(
    "storm",
    ("stones_03", 0, 0.72, 0.7),
    ("spell_01", 0, 1.38, 0.85),
    ("metal_03", 0.045, 0.59, 0.38),
)
cue("rush", ("swing", 0, 0.7, 0.7), ("blade_02", 0.025, 0.8, 0.75))
preview = np.zeros(19 * RATE)
for pos, key in [
    (0, "page"),
    (0.5, "start"),
    (1.9, "step0"),
    (2.2, "step1"),
    (2.5, "step2"),
    (2.9, "clash0"),
    (3.5, "clash2"),
    (4.1, "shield"),
    (5, "reward"),
    (5.85, "build"),
    (6.8, "draw"),
    (7.4, "bolt1"),
    (7.75, "bolt2"),
    (8.1, "critical"),
    (8.6, "reload"),
    (9.9, "arc"),
    (10.9, "heal"),
    (12, "storm"),
    (13.7, "roar"),
    (14.8, "flame"),
    (15.7, "blast"),
    (17, "level"),
]:
    start = round(pos * RATE)
    preview[start : start + len(mixes[key])] += mixes[key]
sf.write(SOURCE / "preview.wav", np.tanh(preview), RATE)
