"""Offline acoustic colours for The Roads of the Vale. No sample files needed."""

import numpy as np

RATE = 44100
TAU = 2 * np.pi


def noise(t, rng, width):
    # A short, smoothed burst for the fingers, breath or drum skin.
    window = np.hanning(width)
    return np.convolve(
        rng.standard_normal(len(t)), window / np.linalg.norm(window), "same"
    )


def pluck(t, f, rng, metal):
    # A pair of strings on one course. Picking nearer the bridge brings out
    # upper partials, which decay faster than the fundamental.
    position = rng.uniform(0.11, 0.16) if metal else rng.uniform(0.18, 0.27)
    decay = (0.71 if metal else 1.82) * (f / 260) ** 0.32
    wave = np.zeros_like(t)
    detune = rng.uniform(0.0014, 0.0031)
    for n in range(1, min(16, int(16500 / f))):
        phase = TAU * f * n * (1 + n * n * (0.000052 if metal else 0.000008)) * t
        phase += rng.uniform(-1.5, 1.5)
        # A struck wire rings on a third, slightly flat course.
        if metal:
            phase += 0.2 * n * (1 - np.exp(-43 * t))
        amplitude = np.sin(np.pi * position * n) / (n ** (1.05 if metal else 1.22))
        pair = np.sin(phase) + 0.66 * np.sin(phase * (1 + detune) + 0.67 * n)
        if metal:
            pair += 0.43 * np.sin(phase * (1 - detune * 0.91) - n * 0.4)
        wave += amplitude * pair * np.exp(-decay * (1 + 0.32 * n) * t)
    attack = 0.34 * noise(t, rng, 14) + 0.36 * np.sin(TAU * 191 * t)
    attack += 0.2 * np.sin(TAU * 327 * t) + 0.25 * noise(t, rng, 57)
    return wave * np.minimum(1, t * 310) + attack * np.exp(-83 * t)


def woodwind(t, f, rng, duration, reed):
    # Ease up into a note and let vibrato emerge on the held tones.
    vibrato = np.sin(TAU * rng.uniform(4.6, 5.4) * t) * np.clip((t - 0.16) * 3, 0, 1)
    pitch = 1 - rng.uniform(0.008, 0.024) * np.exp(-48 * t) + 0.003 * vibrato
    pitch += 0.0009 * np.sin(11 * t) + rng.uniform(-0.001, 0.001)
    phase = TAU * f * np.cumsum(pitch) / RATE
    air = noise(t, rng, 9) - noise(t, rng, 37) * 0.3
    if reed:
        tone = (
            0.85 * np.sin(phase) + 0.14 * np.sin(2 * phase) + 0.42 * np.sin(3 * phase)
        )
        tone += (
            0.16 * np.sin(5 * phase)
            + 0.09 * np.sin(7 * phase)
            + 0.055 * np.sin(9 * phase)
        )
    else:
        tone = np.sin(phase) + 0.22 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase)
    tone += 0.045 * np.sin(4 * phase) + 0.03 * np.sin(5 * phase)
    tone += air * (0.044 + 0.17 * np.exp(-32 * t))
    swell = 0.82 + 0.18 * np.sin(np.pi * t / duration)
    return (
        tone
        * swell
        * (1 + 0.045 * vibrato)
        * np.clip(t * 24, 0, 1)
        * np.clip((duration - t) * 12, 0, 1)
    )


def bell(t, f):
    # A low hum, the strike pitch, a minor third and the bell's crown.
    wave = np.zeros_like(t)
    for ratio, gain, decay in [
        (0.5, 0.37, 0.85),
        (1, 0.8, 0.98),
        (1.19, 0.16, 2.3),
        (1.5, 0.25, 1.8),
        (2.004, 0.33, 1.15),
        (2.71, 0.13, 3.7),
        (4.09, 0.09, 6.0),
    ]:
        wave += gain * np.sin(TAU * f * ratio * t) * np.exp(-decay * t)
    return wave * np.clip(t * 90, 0, 1) * np.clip((t[-1] - t) * 4, 0, 1)


def skin(t, f, rng, rim):
    # Inharmonic membrane modes and the initial bend of a struck drum.
    phase = TAU * f * (t + 0.0026 * (1 - np.exp(-95 * t)))
    body = np.sin(phase) * np.exp(-6 * t)
    edge = np.sin(1.59 * phase) * np.exp(-11 * t) + 0.72 * np.sin(
        2.14 * phase
    ) * np.exp(-14 * t)
    slap = noise(t, rng, 10 if rim else 23) * np.exp(-56 * t)
    edge += 0.51 * np.sin(3.6 * phase) * np.exp(-19 * t) + 0.35 * np.sin(
        5.33 * phase
    ) * np.exp(-29 * t)
    return body + (0.95 if rim else 0.75) * edge + (0.89 if rim else 0.56) * slap


def render(events, seed, frames):
    """Sum the hand-played parts in stereo, including their release tails."""
    rng = np.random.default_rng(seed)
    stereo = np.zeros((frames, 2), dtype=np.float32)
    for start, part, length, key, velocity, pan in events:
        duration = length / RATE
        t = np.arange(length) / RATE
        f = 440 * 2 ** ((key - 69) / 12)
        if part in ("pipe", "reed"):
            wave = woodwind(t, f, rng, duration, part == "reed")
        elif part in ("lute", "psaltery"):
            wave = pluck(t, f, rng, part == "psaltery")
            wave *= np.clip((duration - t) * 9, 0, 1)
        elif part in ("dum", "tak"):
            wave = skin(t, f, rng, part == "tak")
        elif part == "bell":
            wave = bell(t, f)
        elif part == "seeds":
            grains = noise(t, rng, 7)
            wave = np.diff(grains, prepend=0) * np.sin(np.pi * t / duration) ** 2
            wave *= 0.7 + 0.22 * np.sin(150 * t)
        else:
            raise ValueError(part)
        wave *= np.clip(np.minimum(t, duration - t) * 550, 0, 1)
        angle = (1 + pan / 100) * np.pi / 4
        wave *= 0.032 * (velocity / 80) ** 1.6
        stereo[start : start + length, 0] += wave * np.cos(angle)
        stereo[start : start + length, 1] += wave * np.sin(angle)
    return stereo
