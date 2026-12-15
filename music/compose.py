"""Old Era Attack — The Roads of the Vale. 48 bars, 6/8, dotted quarter = 60."""

from math import pi, sin
from pathlib import Path
from random import Random

OUT = Path(".tmp/score")
OUT.mkdir(exist_ok=True, parents=True)
# Root voicings around D3. V lifts the leading tone to C sharp.
CHORDS = dict(
    d=(50, 53, 57),
    b=(46, 50, 53),
    f=(41, 45, 48),
    c=(48, 52, 55),
    g=(43, 46, 50),
    a=(45, 48, 52),
    V=(45, 49, 52),
    e=(40, 43, 46),
)
ROAD = "dbfcgdVVacbgfdgV" + "fgdcbbgVdcfgbegV" + "dbfcgdbVfgdcgbVd"
# Each cell lasts one bar. Capitals begin at C5, lowercase at C4.
# A period breathes, a dash holds the previous pitch, h = B flat, x = C sharp.
MELODIES = {
    "crown": """
    d-fa-D F--D-- C-a-gf g---.e f-gh-a a--fd- e--x-e a----.
    a-cE-D C--g-- h-a-fd g---hf a-g-fc d-f-aD H--Ag- e--x-.
    f-aC-a h--D-F A--F-D G---EC F--D-h f--hd- g--h-D e----.
    D--a-f g--e-c f-aC-F G--Dh- f-d-hf g---h- D--h-g a--ex-
    d-fa-D F--D-- A--G-F E--C-- h-a-gh a--df- h--D-F E----.
    C--a-f g-hD-F A--FD- C---ge d-gh-D F--Dh- a-gex- d-----""",
    "vale": """
    .-aD-F D--h-f a-gf-c e--g-. d---gh a---.f e-xe-a .-----
    e-a-Cg e--c-. d-fh-a g----d c-fa-g f--d-a h-a-gd e----.
    a--f-c d--g-h a--D-. C--eg- f-hD-F D--h-- g-hg-d e---.x
    d--f-a g--c-e f---aC D-h-gd h--f-d e-g-hd g---h- a---.-
    D--F-A H--F-D C--a-g e---g- h--D-h a--f-d h---f- e-----
    .-fa-C h--D-g f-d-aD C--ge- g---hd f--d-h a--gx- d-----""",
    "sea": """
    a--fed h---d- c--fa- g----. h--gah a----f e--x-- a---.-
    a-eg-a c--eg- f--dh- d--g-- a---gf f--ad- g---h- e-----
    C---a- D---h- F--D-a g--ce- d--fah D---f- g--h-d e-----
    a---D- C---g- f--a-C D--h-g f--h-d g---he d--gh- e----.
    a--fed h---d- c--faC g---ec d--gah a----f h--D-h a----.
    C--a-f g--dh- a--D-F E--C-g h--g-d f---h- e--x-- d-----""",
    "isles": """
    D-aDf- h-D-FD C-a-fc g--e-g h-Dhg- a-f-df e--axe a--.--
    C-ae-a g-ec-g f-h-Dh g-d-hd a-fC-a D--af- h-gDh- a----.
    f-aC-F D-gh-D F-Da-f e--g-C h-fDh- f--D-- g-hD-g a--ex-
    D-a-fd e-g-Cg a--C-F D-hg-d f--h-D h-g-eh D-h-gd e---.-
    F-DA-F D-h-FD C-af-C g--e-g h-Dhg- a-f-df h-fD-h e--.--
    a-CF-a h-Dg-h a-f-Da g-eC-g h-DG-D F-D-hf e-ax-e d-----""",
    "den": """
    d----- .--fd- c----- e--g-- h---g- a----- x--e-- .-----
    a--e-- g----- f--d-- g--h-- a---f- d----- h--g-- e----.
    f----- g---d- a--fd- e----- f--h-- d----- g--d-- x-----
    d---a- g---c- f--a-- h--g-- f--d-- e--h-- g---d- e-----
    d--a-- h--f-- a--c-- g---e- d--gh- a--fd- f--h-- x-----
    c--f-- d--h-- a--fd- e----- g---h- f--d-- x--e-- d-----""",
}
PITCH = dict(zip("cdefgahx", [60, 62, 64, 65, 67, 69, 70, 61], strict=True))
PITCH.update({k.upper(): v + 12 for k, v in PITCH.items()})
# General MIDI instrument, stereo position and relative gain.
PARTS = {
    48: (-20, 49),
    49: (23, 51),
    46: (-33, 64),
    45: (30, 54),
    60: (12, 76),
    68: (-9, 52),
    73: (-12, 82),
    71: (9, 67),
    52: (22, 48),
    42: (12, 62),
    47: (-5, 85),
    128: (8, 60),
    61: (16, 46),
    9: (30, 33),
    70: (-7, 65),
}


def compose(name):
    rng = Random(name)
    events = []

    def note(part, beat, length, pitch, velocity):
        pan, gain = PARTS[part]
        frame = max(0, round((bar * 6 + beat) * 14700) + rng.randint(-350, 350))
        strength = min(120, round(velocity * expression) + rng.randint(-3, 3))
        events.extend(
            [
                (frame, part, pitch, strength, pan, gain),
                (frame + round(length * 14700), part, pitch, 0, pan, gain),
            ]
        )

    for bar, chord in enumerate(ROAD):
        root, third, fifth = CHORDS[chord]
        bass = root - 12 if root >= 45 else root
        expression = 0.91 + 0.12 * sin(pi * (bar % 8) / 8) + [0, -0.06, 0.05][bar // 16]
        if name in MELODIES:
            cell = MELODIES[name].split()[bar]
            assert len(cell) == 6, (name, bar, cell)
            lead = {
                "crown": [60, 68, 60],
                "vale": [68, 71, 73],
                "sea": [71, 73, 71],
                "isles": [73, 68, 73],
                "den": [70, 42, 60],
            }[name][bar // 16]
            for i, key in enumerate(cell):
                if key in ".-":
                    continue
                length = 1
                while i + length < 6 and cell[i + length] == "-":
                    length += 1
                pitch = PITCH[key] - (12 if name == "den" or lead == 60 else 0)
                note(lead, i, length - 0.08, pitch, 81 if i in (0, 3) else 70)
                if name == "crown" and bar >= 32:
                    note(48, i, length - 0.08, pitch + 12, 64)
                if name == "isles" and i == 0 and bar % 4 == 0:
                    note(9, i, 2, pitch + 12, 58)
            note(49, 0, 5.94, bass, 67)
            for k, p in enumerate([root, third, fifth]):
                note(
                    49,
                    k * 0.04,
                    5.82,
                    p + 12 if p < 48 else p,
                    49 if name != "den" else 58,
                )
            if name == "den":
                note(52, 0, 5.8, third + 12, 58)
                note(52, 0.12, 5.8, fifth + 12, 56)
                note(47, 0, 2, bass, 65)
                if bar % 4 in (2, 3):
                    note(47, 4, 0.8, bass, 48)
                    note(47, 5, 0.8, bass, 58)
                continue
            arp = [root, fifth, third + 12, root + 12, fifth + 12, third + 12]
            if bar % 4 >= 2:
                arp = [root, third + 12, fifth, root + 12, third + 12, fifth]
            for i, p in enumerate(arp):
                if (
                    name == "crown"
                    and i in (1, 4)
                    or name == "vale"
                    and bar % 4 == 3
                    and i > 2
                ):
                    continue
                note(
                    46,
                    i,
                    1.64,
                    p + (12 if name == "isles" else 0),
                    74 if i % 3 == 0 else 57,
                )
            if name in ("isles", "crown"):
                note(45, 0, 0.82, root, 75)
                note(45, 3, 0.76, fifth, 68)
            if name == "sea" or name == "vale" and bar >= 16:
                note(42, 0, 2.85, root, 57)
                note(42, 3, 2.86, fifth if bar % 2 == 0 else third, 55)
            if name == "crown" and 8 <= bar < 32 or name == "vale" and bar >= 32:
                note(48, 0, 5.8, fifth + 12, 53)
        elif name == "pursuit":
            for i, p in enumerate(
                [root, fifth, root + 12, third + 12, fifth, root + 12]
            ):
                note(48, i, 0.67, p, 91 if i % 3 == 0 else 68)
                if i in (0, 3, 5):
                    note(45, i, 0.65, bass + 12, 85)
            note(47, 0, 1.9, bass, 90)
            note(47, 3, 0.9, bass + 7, 72)
            if bar % 2:
                note(47, 5, 0.65, bass, 66)
            if bar % 8 in (4, 5, 6):
                note(60, 0, 2.36, root + 12, 78)
                note(60, 3, 1.8, fifth + 12, 73)
        else:
            for i in [0, 1.5, 3, 4, 5]:
                note(128, i, 0.45, 36 if i in (0, 3) else 41, 104 if i == 0 else 87)
            for i in [2, 4.5, 5] if bar % 2 else [2, 5]:
                note(128, i, 0.42, 38, 76 if i == 2 else 61)
            if bar % 8 == 0:
                note(128, 0, 4, 49, 76)
            for p in [root, third, fifth]:
                note(61, 0, 1.3, p + 12, 83)
                note(61, 3, 2.55 if bar % 4 == 3 else 0.9, p + 12, 72)
                if bar % 4 in (1, 2):
                    note(61, 4.5, 0.9, p + 12, 68)
            if bar % 8 >= 4:
                note(52, 0, 5.94, root + 12, 81)
                note(52, 0, 5.94, fifth + 12, 76)
            for i in range(12):
                if i in (5, 11) and bar % 2:
                    continue
                note(
                    48,
                    i * 0.5,
                    0.37,
                    [root, root, fifth, root + 12][i % 4] + 12,
                    78 if i % 3 == 0 else 60,
                )
    (OUT / (name + ".notes")).write_text(
        "".join(" ".join(map(str, e)) + "\n" for e in sorted(events))
    )


for track in [*MELODIES, "pursuit", "siege"]:
    compose(track)
