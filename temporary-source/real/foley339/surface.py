"""Render terrain contacts and two cadences with the game's instruments."""

from pathlib import Path

import numpy as np
import soundfile as sf

from music.instruments import RATE, TAU, bell, noise, pluck, skin

DEST = Path(__file__).parent


def save(name, wave):
    wave[:70] *= np.linspace(0, 1, 70)
    wave[-1800:] *= np.linspace(1, 0, 1800)
    wave = 0.85 * np.tanh(wave * 0.133 / np.sqrt(np.mean(wave**2)))
    sf.write(DEST / (name + ".ogg"), wave, RATE, compression_level=0.43)


def stride(i):
    rng = np.random.default_rng(857 + i)
    step, rate = sf.read(DEST / f"step{i}.ogg")
    assert rate == RATE
    step = np.pad(step, (0, int(0.41 * RATE)))
    t = np.arange(len(step)) / RATE
    # A short hard heel followed by grit under the toe.
    heel = skin(t, 139 + i * 6, rng, True) * np.exp(-25 * t)
    grit = noise(t, rng, 8) * np.exp(-31 * abs(t - 0.079))
    save(f"road{i}", step + 0.36 * heel + 0.09 * grit)
    # Displaced water, then a fan of droplets. Short, overlapping noise
    # bursts keep the return splash from resolving into pitched chirps.
    wash = noise(t, rng, 82) + 0.33 * noise(t, rng, 18)
    wet = 0.37 * step + 0.135 * wash * np.exp(-21 * abs(t - 0.043))
    spray = noise(t, rng, 12) + 0.38 * noise(t, rng, 5)
    for _ in range(78):
        start = 0.014 + 0.284 * rng.random() ** 2
        age = np.maximum(0, t - start)
        burst = np.minimum(1, 1900 * age) * np.exp(-rng.uniform(85, 270) * age)
        wet += spray * burst * rng.uniform(0.012, 0.039) * (1 - 2.4 * start)
    # Air escaping between the boot and water produces rising resonances.
    # A few larger bubbles outlast the initial spray.
    for _ in range(22):
        age = np.maximum(0, t - rng.uniform(0.032, 0.255))
        pitch = rng.uniform(330, 1630)
        phase = TAU * pitch * age * (1 + 0.18 * (1 - np.exp(-54 * age)))
        wet += rng.uniform(0.012, 0.046) * np.sin(phase) * np.exp(-(38 + pitch * 0.052) * age)
    # End the splash with the stride so the next contact starts a clean voice.
    save(f"wade{i}", wet[:round(0.34 * RATE)])


def hoof(i):
    """A diagonal pair of hoof contacts with a softer second landing."""
    rng = np.random.default_rng(4123 + i)
    t = np.arange(round(RATE * 0.32)) / RATE
    dirt, rate = sf.read(DEST / f"step{i}.ogg")
    assert rate == RATE
    for hard, family in [(False, "hoof"), (True, "clop")]:
        wave = np.zeros_like(t)
        wave[: min(len(dirt), len(t))] = dirt[: len(t)] * (0.52 if hard else 0.74)
        for delay, strength in [(0, 1.0), (rng.uniform(0.037, 0.069), rng.uniform(0.48, 0.84))]:
            age = np.maximum(0, t - delay)
            f = rng.uniform(103, 122)
            # Earth damps the short shell resonances faster than paving.
            thud = np.sin(TAU * f * age * (1 + 0.43 * np.exp(-51 * age)))
            shell = sum(
                np.sin(TAU * f * ratio * age) * gain
                for ratio, gain in [(3.7, 0.63), (6.4, 0.45), (10.1, 0.32)]
            )
            snap = noise(t, rng, 7 if hard else 22) * np.exp(-174 * age)
            wave += strength * np.minimum(1, age * 1800) * (
                0.80 * thud * np.exp(-48 * age)
                + 0.25 * noise(t, rng, 138) * np.exp(-33 * age)
                + (0.35 if hard else 0.15) * shell * np.exp(-(57 if hard else 93) * age)
                + (0.42 if hard else 0.26) * snap
            )
            # A hoof rolls onto its toe, scattering loose dirt or tapping
            # the shoe against stone. Keep the short tail on the same voice.
            toe = np.maximum(0, age - rng.uniform(0.012, 0.037))
            grit = noise(t, rng, 8 if hard else 18)
            wave += strength * np.minimum(1, toe * 840) * (
                0.115 * grit * np.exp(-47 * toe)
                + (0.14 if hard else 0.035) * shell * np.exp(-86 * toe)
            )
        if not hard:
            wave += 0.035 * noise(t, rng, 14) * np.exp(-22 * abs(t - 0.099))
        save(f"{family}{i}", wave)


def cadence(won):
    rng = np.random.default_rng(96)
    t = np.arange(4 * RATE) / RATE
    notes = [146.83, 220, 293.66, 369.99, 440] if won else [293.66, 261.63, 220, 146.83]
    wave = 0.43 * skin(t, 73.42, rng, False)
    for i, note in enumerate(notes):
        start = round(RATE * i * (0.168 if won else 0.34))
        age = t[: len(t) - start]
        wave[start:] += 0.41 * pluck(age, note, rng, won)
    wave[start:] += bell(age, 587.33 if won else 146.83)
    save("triumph" if won else "lament", wave)


if __name__ == "__main__":
    for variant in range(3):
        stride(variant)
        hoof(variant)
    cadence(True)
    cadence(False)
