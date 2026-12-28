"""Offline acoustic colours for The Roads of the Vale. No sample files needed."""

import numpy as np

RATE = 44100
TAU = 2 * np.pi


def noise(t, rng, width):
    # A short, smoothed burst for the fingers, breath or drum skin.
    window = np.hanning(width)
    return np.convolve(rng.standard_normal(len(t)), window / np.linalg.norm(window), "same")


def pluck(t, f, rng, metal):
    # A pair of strings on one course. Picking nearer the bridge brings out
    # upper partials, which decay faster than the fundamental.
    position = rng.uniform(.11, .16) if metal else rng.uniform(.18, .27)
    decay = (.84 if metal else 1.72) * (f / 260) ** .32
    wave = np.zeros_like(t)
    detune = rng.uniform(.0014, .0031)
    for n in range(1, min(16, int(16500 / f))):
        phase = TAU * f * n * (1 + n*n*(.000035 if metal else .000008)) * t
        phase += rng.uniform(-1.5,1.5)
        amplitude = np.sin(np.pi * position * n) / (n ** (1.05 if metal else 1.22))
        pair = np.sin(phase) + .66 * np.sin(phase * (1 + detune) + .67*n)
        wave += amplitude * pair * np.exp(-decay * (1 + .32 * n) * t)
    attack = .34 * noise(t, rng, 14) + .36 * np.sin(TAU * 191 * t)
    attack += .2 * np.sin(TAU * 327 * t) + .25 * noise(t, rng, 57)
    return wave * np.minimum(1, t * 310) + attack * np.exp(-83 * t)


def whistle(t, f, rng, duration):
    # Ease up into a note and let vibrato emerge on the held tones.
    vibrato = np.sin(TAU * rng.uniform(4.6, 5.4) * t) * np.clip((t - .16) * 3, 0, 1)
    pitch = 1 - .016 * np.exp(-48 * t) + .003 * vibrato
    phase = TAU * f * np.cumsum(pitch) / RATE
    air = noise(t, rng, 9) - noise(t, rng, 37) * .3
    tone = np.sin(phase) + .22 * np.sin(2 * phase) + .12 * np.sin(3 * phase)
    tone += .045 * np.sin(4 * phase) + .03 * np.sin(5 * phase)
    tone += air * (.044 + .17 * np.exp(-32 * t))
    return tone * (1 + .045 * vibrato) * np.clip(t * 24, 0, 1) * np.clip((duration - t) * 12, 0, 1)


def skin(t, f, rng, rim):
    # Inharmonic membrane modes and the initial bend of a struck drum.
    phase = TAU * f * (t + .0026 * (1 - np.exp(-95 * t)))
    body = np.sin(phase) * np.exp(-6 * t)
    edge = np.sin(1.59 * phase) * np.exp(-11 * t) + .72 * np.sin(2.14 * phase) * np.exp(-14 * t)
    slap = noise(t, rng, 10 if rim else 23) * np.exp(-56 * t)
    edge += .51*np.sin(3.6*phase)*np.exp(-19*t) + .35*np.sin(5.33*phase)*np.exp(-29*t)
    return body + (.95 if rim else .75) * edge + (.89 if rim else .56) * slap


def render(events, seed, frames):
    """Sum the hand-played parts in stereo, including their release tails."""
    rng = np.random.default_rng(seed)
    stereo = np.zeros((frames, 2), dtype=np.float32)
    for start, part, length, key, velocity, pan in events:
        duration = length / RATE
        t = np.arange(length) / RATE
        f = 440 * 2 ** ((key - 69) / 12)
        if part == "pipe":
            wave = whistle(t, f, rng, duration)
        elif part in ("lute", "psaltery"):
            wave = pluck(t, f, rng, part == "psaltery")
            wave *= np.clip((duration - t) * 9, 0, 1)
        elif part in ("dum", "tak"):
            wave = skin(t, f, rng, part == "tak")
        elif part == "seeds":
            grains = noise(t, rng, 5)
            wave = np.diff(grains, prepend=0) * np.sin(np.pi * t / duration) ** 3
        else:
            raise ValueError(part)
        wave *= np.clip(np.minimum(t, duration - t) * 550, 0, 1)
        angle = (1 + pan / 100) * np.pi / 4
        wave *= .032 * (velocity / 80) ** 1.6
        stereo[start:start + length, 0] += wave * np.cos(angle)
        stereo[start:start + length, 1] += wave * np.sin(angle)
    return stereo
